import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

typedef ElementRun = ({
  List<List<int>> route,
  bool won,
  bool recovered,
  int renewals,
  int stars,
  int traceMoves,
  int traceGain,
  int outlineMoves,
  int outlineGain,
});

enum ElementPlayStyle { search, local, beginner }

double elementWinTarget(PuzzleDefinition puzzle) {
  if (int.parse(puzzle.id) <= 11) return 1;
  return switch (puzzle.difficulty) {
    PuzzleDifficulty.normal => .75,
    PuzzleDifficulty.hard => .50,
    PuzzleDifficulty.superHard => .25,
  };
}

ElementRun probeElementLevel(
  PuzzleDefinition puzzle,
  int seed, {
  ElementPlayStyle style = ElementPlayStyle.search,
  ElementDeal? startingDeal,
}) {
  final deal = startingDeal ?? ElementDeal(puzzle), random = Random(seed);
  final route = <List<int>>[];
  var recovered = false, renewals = 0;
  var missedVisibleGain = false;
  var traceMoves = 0, traceGain = 0, outlineMoves = 0, outlineGain = 0;
  while (!deal.finished) {
    final options = deal
        .options(traceDepth: seed % 5 == 0 ? 7 : 4)
        .where(
          (move) =>
              deal.lesson != null ||
              style != ElementPlayStyle.search ||
              seed % 6 != 3 ||
              move.kind != ElementMove.renew,
        )
        .toList();
    if (options.isEmpty) options.addAll(deal.options(traceDepth: 2));
    if (options.isEmpty) {
      throw StateError(
        'No playable stroke for ${puzzle.id} after ${route.length} moves',
      );
    }
    if (style != ElementPlayStyle.search && deal.lesson == null) {
      final shapes =
          options
              .where(
                (m) =>
                    m.kind == ElementMove.rectangle ||
                    m.kind == ElementMove.diamond,
              )
              .toList()
            ..shuffle(random);
      final cards =
          options
              .where(
                (m) =>
                    m.kind == ElementMove.make ||
                    m.kind == ElementMove.tap ||
                    m.kind == ElementMove.renew ||
                    m.kind == ElementMove.transmute ||
                    m.kind == ElementMove.sweep ||
                    m.kind == ElementMove.grow ||
                    m.kind == ElementMove.order ||
                    m.kind == ElementMove.crackFire,
              )
              .toList()
            ..shuffle(random);
      final traces =
          options
              .where(
                (m) =>
                    m.kind == ElementMove.trace || m.kind == ElementMove.spark,
              )
              .toList()
            ..shuffle(random);
      options
        ..clear()
        ..addAll(shapes.take(style == ElementPlayStyle.beginner ? 1 : 3))
        ..addAll(cards.take(style == ElementPlayStyle.beginner ? 1 : 2))
        ..addAll(traces.take(style == ElementPlayStyle.beginner ? 2 : 4));
    }
    final gains = [for (final move in options) deal.gains(move)];
    final bestGain = gains.reduce(max);
    final weak =
        style == ElementPlayStyle.search &&
        (seed % 7 == 6 ||
            seed % 4 == 1 && !recovered && gains.any((n) => n < bestGain));
    final missingRanks = {
      for (final goal in deal.level.goals.entries)
        if (goal.key.numbered && (deal.progress[goal.key] ?? 0) < goal.value)
          goal.key.rank,
    };
    final ranksToMake = {
      for (final rank in missingRanks)
        if (!deal.board.any((tile) => tile.rank == rank)) rank,
    };
    var best = -double.infinity, choice = 0;
    for (var i = 0; i < options.length; i++) {
      final move = options[i];
      final softMiss = puzzle.elements!.saltEvery > 0 && weak && seed % 7 != 6;
      if (softMiss && gains[i] == bestGain) continue;
      final salt = move.cells.where((cell) => deal.board[cell].grain).length;
      final preparesRank =
          move.kind == ElementMove.make &&
          ranksToMake.contains(move.path.length - 1);
      final firesRequestedRank =
          missingRanks.isNotEmpty &&
          move.resolutions.any((wave) {
            final origin = wave.origin;
            return origin != null &&
                missingRanks.contains(
                  (wave.refillBefore?.board ?? deal.board)[origin].rank,
                );
          });
      final weight =
          (preparesRank ? 4.0 : 0.0) +
          (firesRequestedRank ? 3.0 : 0.0) +
          gains[i] * 5 +
          (move.kind == ElementMove.renew ? 1.8 : salt * .8) +
          (move.kind == ElementMove.make ? 1.7 : 0) +
          (move.kind == ElementMove.tap ? 1 : 0) +
          move.cells.length * .16;
      final score =
          (weak && !softMiss ? -weight : weight) +
          random.nextDouble() * (1 + seed % 5);
      if (score > best) {
        best = score;
        choice = i;
      }
    }
    if (style == ElementPlayStyle.beginner &&
        deal.lesson == null &&
        random.nextInt(4) == 0) {
      choice = random.nextInt(options.length);
    }
    final move = options[choice];
    if (deal.lesson == null) {
      if (move.kind == ElementMove.trace || move.kind == ElementMove.spark) {
        traceMoves++;
        traceGain += gains[choice];
      } else if (move.kind == ElementMove.rectangle ||
          move.kind == ElementMove.diamond) {
        outlineMoves++;
        outlineGain += gains[choice];
      }
    }
    if (gains[choice] < bestGain) missedVisibleGain = true;
    if (weak && gains[choice] < bestGain) recovered = true;
    if (move.kind == ElementMove.renew) renewals++;
    if (!deal.play(move.path)) {
      throw StateError('Probe chose an illegal stroke for ${puzzle.id}');
    }
    route.add(move.path);
  }
  return (
    route: route,
    won: deal.won,
    recovered: missedVisibleGain,
    renewals: renewals,
    stars: deal.stars,
    traceMoves: traceMoves,
    traceGain: traceGain,
    outlineMoves: outlineMoves,
    outlineGain: outlineGain,
  );
}

bool clearsByImmediateScore(PuzzleDefinition puzzle, {Random? tieBreaker}) {
  final d = ElementDeal(puzzle);
  while (!d.finished) {
    final options = d.options(traceDepth: 4).toList();
    if (tieBreaker != null) options.shuffle(tieBreaker);
    var best = options.first;
    var bestGain = d.gains(best);
    for (final move in options.skip(1)) {
      final gain = d.gains(move);
      if (gain > bestGain) {
        best = move;
        bestGain = gain;
      }
    }
    if (!d.play(best.path)) throw StateError('Illegal scoring move');
  }
  return d.won;
}
