import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

enum Learning { benchmark, delayed, retained }

List<List<int>> _run(String source, int first, int end) {
  final puzzles = PuzzleCatalog.parse(source).puzzles;
  final rows = List.generate(
    puzzles.length * Learning.values.length,
    (_) => List.filled(9, 0),
  );
  for (var n = first; n < end; n++) {
    final seed = 60000 + n;
    for (final mode in Learning.values) {
      final player = calibrationPlayer(
        Persona.average,
        seed,
        delayedLearning: mode != Learning.benchmark,
      );
      final history = CampaignPace();
      for (final (i, puzzle) in puzzles.indexed) {
        final row = rows[i * Learning.values.length + mode.index];
        final draw = puzzle.elements.chooseRefillSeed(
          Random(seed ^ (i * 0x9e3779b9)),
        );
        player.beginDeal(seed);
        final missed = <Tile>{};
        final restored = <Tile>{};
        final result = playBlind(
          puzzle,
          player,
          history: history,
          refillSeed: draw,
          recordChoices: false,
          onTurn: (before, stroke, after, considered) {
            if (before.hint != null) return;
            final gains = before.goals.keys
                .where((goal) => (after[goal] ?? 0) < before.goals[goal]!)
                .toSet();
            if (gains.length > 1) row[3]++;
            row[4]++;
            restored.addAll(missed.intersection(gains));
            if (gains.isNotEmpty) {
              missed.addAll(before.goals.keys.where((g) => !gains.contains(g)));
            }
          },
        );
        row[0]++;
        row[1] += result.stars > 0 ? 1 : 0;
        row[2] += result.independentMoves;
        row[5] += missed.length;
        row[6] += restored.length;
        if (result.stars > 0) continue;
        final retry = mode == Learning.retained ? player : player.fork();
        final rng = Random((seed + 1000000) ^ (i * 0x9e3779b9));
        retry.beginDeal(
          rng.nextInt(1 << 31),
          retry: true,
          unfinished: result.left.keys,
        );
        final pace = history.paceFor(puzzle);
        final again = playBlind(
          puzzle,
          retry,
          startingDeal: ElementDeal(
            pace.targets(puzzle),
            pace: pace,
            practicedShapes: history.practicedShapes,
            refillSeed: puzzle.elements.chooseRefillSeed(rng),
          ),
          recordChoices: false,
        );
        row[7]++;
        if (again.stars > 0) row[8]++;
      }
    }
  }
  return rows;
}

Future<void> main(List<String> args) async {
  final players = args.isEmpty ? 64 : int.parse(args.single);
  if (players < 1) throw ArgumentError('Expected a positive player count');
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final workers = min(8, players);
  final batches = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () =>
            _run(source, i * players ~/ workers, (i + 1) * players ~/ workers),
      ),
  ]);
  stdout.writeln(
    'level,mode,attempts,wins,independent_moves,multi_goal_turns,unprompted_turns,goals_deferred,resumed,retries,retry_wins',
  );
  for (final (i, row) in batches.first.indexed) {
    for (final batch in batches.skip(1)) {
      for (var j = 0; j < row.length; j++) {
        row[j] += batch[i][j];
      }
    }
    stdout.writeln(
      '${(i ~/ Learning.values.length + 1).toString().padLeft(3, "0")},${Learning.values[i % Learning.values.length].name},${row.join(",")}',
    );
  }
}
