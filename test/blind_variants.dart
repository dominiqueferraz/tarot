import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

enum Variant { authored, refill, setup }

final _source = File(PuzzleCatalog.assetPath).readAsStringSync();
final _campaign = PuzzleCatalog.parse(_source).puzzles;

bool _swapSuits(Map<String, dynamic> level, Random random) {
  if ((level['lesson'] as List).isNotEmpty) return false;
  final rows = level['board'] as List;
  final cards = level['openingValues'] as Map? ?? {};
  final cells = <(int, int)>[];
  for (var y = 0; y < rows.length; y++) {
    final row = rows[y] as String;
    var x = 0;
    for (final token in RegExp(r'#[0-9]*|.').allMatches(row)) {
      final label = '${String.fromCharCode(65 + x)}${y + 1}';
      if ('COWS'.contains(token[0]!) && !cards.containsKey(label)) {
        cells.add((y, token.start));
      }
      x++;
    }
  }
  cells.shuffle(random);
  if (cells.isEmpty) return false;
  final (y, x) = cells.first;
  final a = rows[y][x] as String;
  for (final (r, c) in cells.skip(1)) {
    final b = rows[r][c] as String;
    if (a == b) continue;
    rows[y] = rows[y].replaceRange(x, x + 1, b);
    rows[r] = rows[r].replaceRange(c, c + 1, a);
    return true;
  }
  return false;
}

class Sample {
  int wins = 0, big = 0, units = 0, productive = 0, combos = 0;
  int families = 0, mixed = 0;
  final openings = <String, int>{};
  double get diversity => openings.isEmpty
      ? 0
      : exp(
          -openings.values.fold(
            0.0,
            (sum, n) => sum + n / wins * log(n / wins),
          ),
        );
  void play(PuzzleDefinition puzzle, BlindPlayer player) {
    var long = false;
    final result = playBlind(
      puzzle,
      player,
      onTurn: (view, move, after, options) {
        if (!move.cascades || view.hint != null && !view.optional) return;
        combos++;
        var delta = 0;
        for (final goal in view.goals.entries) {
          delta += goal.value - (after[goal.key] ?? 0);
        }
        if (delta <= 0) return;
        productive++;
        if (move.resolutions.length >= 3) {
          long = true;
          units += delta;
        }
      },
    );
    families += result.choices.used.length;
    if (result.choices.used.length >= 3) mixed++;
    if (long) big++;
    if (result.stars > 0) {
      wins++;
      final family = result.choices.opening?.split('@').first;
      if (family != null) {
        openings.update(family, (v) => v + 1, ifAbsent: () => 1);
      }
    }
  }
}

List<String> _run(Variant variant, int draw, int count) {
  final source = jsonDecode(_source);
  final changed = <String>{};
  for (final level in source['puzzles']) {
    final id = level['id'] as String;
    final seed = Random(draw * 65537 + int.parse(id)).nextInt(1 << 30);
    if (variant != Variant.authored && (level['lesson'] as List).length < 2) {
      level['seed'] = seed;
    }
    if (variant == Variant.setup && _swapSuits(level, Random(seed))) {
      changed.add(id);
    }
  }
  final puzzles = PuzzleCatalog.parse(jsonEncode(source)).puzzles;
  final samples = [for (final _ in puzzles) Sample()];
  for (var i = 0; i < count; i++) {
    final seed = 20000 + draw * count + i;
    final player = calibrationPlayer(Persona.average, seed);
    for (final (index, puzzle) in puzzles.indexed) {
      player.beginDeal(seed);
      samples[index].play(puzzle, player);
    }
  }
  return [
    for (final (i, s) in samples.indexed)
      [
        puzzles[i].id,
        CampaignTarget.forPuzzle(_campaign[i]).name,
        variant.name,
        draw,
        changed.contains(puzzles[i].id),
        count,
        s.wins,
        s.big,
        s.units,
        s.productive,
        s.combos,
        s.diversity.toStringAsFixed(3),
        puzzles[i].elements.seed != _campaign[i].elements.seed,
        s.families,
        s.mixed,
        s.openings.entries.map((e) => '${e.key}=${e.value}').join(' '),
      ].join(','),
  ];
}

Future<void> main(List<String> args) async {
  final count = args.isEmpty ? 32 : int.parse(args.single);
  if (count < 1) throw ArgumentError('Expected a positive sample size');
  stdout.writeln(
    'level,group,variant,draw,swapped,attempts,wins,long_combo_attempts,long_combo_goal_units,productive_combos,combos,winning_families_effective,seed_changed,total_families,mixed_attempts,winning_openings',
  );
  for (final variant in Variant.values) {
    final batches = await Future.wait([
      for (var i = 1; i <= 8; i++) Isolate.run(() => _run(variant, i, count)),
    ]);
    for (final batch in batches) {
      stdout.writeln(batch.join('\n'));
    }
  }
}
