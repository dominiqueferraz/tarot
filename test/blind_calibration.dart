import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_player.dart';

Map<Tile, int> remaining(ElementDeal d) => {
  for (final g in d.level.goals.entries)
    if (g.value > (d.progress[g.key] ?? 0))
      g.key: g.value - (d.progress[g.key] ?? 0),
};

View visible(ElementDeal d) => (
  size: d.size,
  board: List.unmodifiable(d.board),
  goals: Map.unmodifiable(remaining(d)),
  moves: d.remaining,
  hint: d.lesson == null ? null : List.unmodifiable(d.lesson!),
  optional: d.level.optionalGuide,
  rank: d.level.maxRank,
  diamonds: d.puzzle.allowsDiamonds,
  sparks: d.level.sulfurLines,
  anchored: Set.unmodifiable({...d.rooted, ...d.presses}),
);

typedef Result = ({int stars, int moves, int rejected, Map<Tile, int> left});
Result playBlind(PuzzleDefinition puzzle, BlindPlayer player) {
  final d = ElementDeal(puzzle);
  var misses = 0;
  while (!d.finished) {
    final view = visible(d);
    final rejected = <List<int>>[];
    while (true) {
      final path = player.choose(view, rejected: rejected);
      if (path == null || rejected.length >= 32) {
        throw StateError(
          'Stalled at ${puzzle.id} turn ${d.moves} with $rejected',
        );
      }
      if (d.play(path)) break;
      rejected.add(path);
      misses++;
    }
    player.observe(remaining(d));
  }
  return (stars: d.stars, moves: d.moves, rejected: misses, left: remaining(d));
}

class Stats {
  int wins = 0, moves = 0, rejected = 0, three = 0;
  final blockers = <Tile, int>{};
  void add(Result r) {
    rejected += r.rejected;
    if (r.stars > 0) {
      wins++;
      moves += r.moves;
    }
    if (r.stars == 3) three++;
    for (final key in r.left.keys) {
      blockers[key] = (blockers[key] ?? 0) + 1;
    }
  }

  void merge(Stats s) {
    wins += s.wins;
    moves += s.moves;
    rejected += s.rejected;
    three += s.three;
    for (final e in s.blockers.entries) {
      blockers[e.key] = (blockers[e.key] ?? 0) + e.value;
    }
  }
}

List<Stats> batch(int start, int end, bool campaign, int interest) {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final totals = List.generate(
    puzzles.length * Persona.values.length,
    (_) => Stats(),
  );
  for (var n = start; n < end; n++) {
    final seed = n.isEven ? n ~/ 2 : 10000 + n ~/ 2;
    for (final p in Persona.values) {
      final persistent = BlindPlayer(p, seed, interest: interest);
      for (final (i, puzzle) in puzzles.indexed) {
        persistent.beginDeal(seed);
        totals[i * Persona.values.length + p.index].add(
          playBlind(
            puzzle,
            campaign ? persistent : BlindPlayer(p, seed, interest: interest),
          ),
        );
      }
    }
  }
  return totals;
}

Future<void> main(List<String> args) async {
  final count = int.parse(args.first);
  if (count < 2 || count > 512 || count.isOdd) {
    throw ArgumentError('Use an even attempt count between 2 and 512');
  }
  final campaign = args.contains('--campaign');
  var interest = 0;
  for (final arg in args.skip(1)) {
    if (arg == '--campaign') continue;
    if (!arg.startsWith('--interest=')) {
      throw ArgumentError('Unknown option $arg');
    }
    interest = int.parse(arg.substring('--interest='.length));
  }
  if (interest < 0 || interest > 100) {
    throw ArgumentError('Interest must be between 0 and 100');
  }
  final workers = min(count, max(1, Platform.numberOfProcessors - 4));
  final batches = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () => batch(
          i * count ~/ workers,
          (i + 1) * count ~/ workers,
          campaign,
          interest,
        ),
      ),
  ]);
  final totals = batches.first;
  for (final part in batches.skip(1)) {
    for (final (i, s) in part.indexed) {
      totals[i].merge(s);
    }
  }
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final baseline = jsonDecode(
    File('test/element_calibration_baseline.json').readAsStringSync(),
  );
  stdout.writeln(
    'level,tier,mode,persona,attempts,wins,three_stars,winning_moves,rejected,baseline_average,baseline_learner,unfinished',
  );
  for (final (i, puzzle) in puzzles.indexed) {
    final scores = baseline[puzzle.id]['scores'];
    for (final p in Persona.values) {
      final s = totals[i * Persona.values.length + p.index];
      stdout.writeln(
        [
          puzzle.id,
          puzzle.difficulty.name,
          [
            campaign ? 'campaign' : 'isolated',
            if (interest > 0) 'interest$interest',
          ].join('-'),
          p.name,
          count,
          s.wins,
          s.three,
          s.moves,
          s.rejected,
          scores[0],
          scores[1],
          s.blockers.entries.map((e) => '${e.key.name}=${e.value}').join(' '),
        ].join(','),
      );
    }
  }
}
