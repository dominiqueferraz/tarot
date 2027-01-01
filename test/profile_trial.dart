import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart' show OrchardFence;
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

Future<void> main(List<String> args) async {
  if (args.length != 2) {
    throw ArgumentError('Expected PAIRS OFFSET');
  }
  final pairs = int.parse(args[0]);
  final offset = int.parse(args[1]);
  if (pairs < 1 || pairs > calibrationAttempts || offset < 0) {
    throw ArgumentError();
  }
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final seeds = [
    for (final start in calibrationSeeds)
      for (var n = 0; n < pairs; n++) start + n + offset,
  ];
  final workers = min(4, seeds.length);
  final batches = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () => sample(source, [
          for (var n = i; n < seeds.length; n += workers) seeds[n],
        ]),
      ),
  ]);
  stdout.writeln(
    jsonEncode({
      'version': PuzzleCatalog.boardVersion,
      'players': {for (final batch in batches) ...batch},
    }),
  );
}

Map<String, Object> sample(String source, List<int> seeds) {
  final puzzles = calibrationCatalog(source).puzzles;
  const levels = int.fromEnvironment('levels', defaultValue: 35);
  RangeError.checkValueInInterval(levels, 1, puzzles.length, 'levels');
  final players = <String, Object>{};
  for (final seed in seeds) {
    final player = calibrationPlayer(Persona.average, seed);
    final pace = CampaignPace();
    final outcomes = <String, Object>{};
    for (final (i, puzzle) in puzzles.take(levels).indexed) {
      player.beginDeal(seed);
      final supply = puzzle.elements.chooseRefillSeed(
        Random(seed ^ (i * 0x9e3779b9)),
      );
      final difficulty = pace.paceFor(puzzle);
      final deal = CampaignLaunch(puzzle, pace).start(refillSeed: supply);
      var pips = 0, isolated = 0, groups = 0;
      try {
        final mix = <String, int>{};
        final pending = <String, int>{};
        final result = playBlind(
          puzzle,
          player,
          history: pace,
          startingDeal: deal,
          onTurn: (view, stroke, after, considered) {
            if (!deal.finished) {
              for (final i in deal.suppliedCells) {
                final tile = deal.board[i];
                if (!tile.pip || deal.covered(i)) continue;
                pips++;
                final seen = {i};
                final queue = [i];
                while (queue.isNotEmpty && seen.length < 4) {
                  final j = queue.removeLast();
                  for (final k in deal.size.neighbours(j)) {
                    if (deal.board[k] == tile &&
                        !deal.covered(k) &&
                        !deal.fenced(j, k) &&
                        seen.add(k)) {
                      queue.add(k);
                    }
                  }
                }
                if (seen.length == 1) isolated++;
                if (seen.length >= 4) groups++;
              }
            }
            final path = stroke.path;
            if (view.hint == null || view.optional) {
              final key = stroke.kind.name == 'trace'
                  ? 't${min(4, path.length)}'
                  : stroke.kind.name;
              mix[key] = (mix[key] ?? 0) + 1;
              if (view.goals.containsKey(Tile.scroll)) {
                pending[key] = (pending[key] ?? 0) + 1;
              }
            }
          },
          refillSeed: supply,
          recordChoices: false,
        );
        outcomes[puzzle.id] = {
          'pips': pips,
          'isolated': isolated,
          'groups': groups,
          'mix': mix,
          'scrollPending': pending,
          'moves': result.moves,
          'stars': result.stars,
          'won': result.stars > 0,
          'supply': supply,
          'pace': difficulty.name,
          'left': result.left.keys.map((k) => k.name).toList(),
        };
      } on StateError catch (error) {
        outcomes[puzzle.id] = {'error': error.toString(), 'supply': supply};
        break;
      }
    }
    players['$seed'] = outcomes;
  }
  return players;
}
