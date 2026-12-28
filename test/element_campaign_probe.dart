import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

typedef ElementRun = ({List<List<int>> route, bool won});

enum ElementPlayStyle { search, local }

ElementRun probeElementLevel(
  PuzzleDefinition puzzle,
  int seed, {
  ElementPlayStyle style = ElementPlayStyle.search,
  ElementDeal? startingDeal,
  bool includeElementEnds = true,
}) {
  final deal = startingDeal ?? ElementDeal(puzzle), random = Random(seed);
  final route = <List<int>>[];
  var recovered = false;
  while (!deal.finished) {
    final missingRanks = {
      for (final goal in deal.level.goals.entries)
        if (goal.key.numbered && (deal.progress[goal.key] ?? 0) < goal.value)
          goal.key.rank,
    };
    final ranksToMake = {
      for (final rank in missingRanks)
        if (!deal.board.any((tile) => tile.rank == rank)) rank,
    };
    final options = deal
        .options(
          traceDepth: seed % 5 == 0 ? 7 : ranksToMake.fold(4, max),
          includeElementEnds: includeElementEnds,
        )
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
      final seesDiamonds = random.nextInt(4) == 0;
      final shapes =
          options
              .where(
                (m) =>
                    m.kind == ElementMove.rectangle ||
                    seesDiamonds && m.kind == ElementMove.diamond,
              )
              .toList()
            ..shuffle(random);
      final cards =
          options
              .where(
                (m) =>
                    m.kind == ElementMove.make ||
                    m.kind == ElementMove.tap ||
                    m.kind == ElementMove.revolution ||
                    m.kind == ElementMove.renew ||
                    m.kind == ElementMove.transmute ||
                    m.kind == ElementMove.sweep ||
                    m.kind == ElementMove.grow ||
                    m.kind == ElementMove.order ||
                    m.kind == ElementMove.attract ||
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
      final build = cards
          .where(
            (move) =>
                move.kind == ElementMove.make &&
                ranksToMake.contains(move.path.length - 1),
          )
          .firstOrNull;
      if (build != null) {
        cards.remove(build);
        cards.insert(0, build);
      }
      if (shapes.isNotEmpty || cards.isNotEmpty || traces.isNotEmpty) {
        options
          ..clear()
          ..addAll(shapes.take(3))
          ..addAll(cards.take(2))
          ..addAll(traces.take(4));
      }
    }
    final gains = [for (final move in options) deal.gains(move)];
    final bestGain = gains.reduce(max);
    final weak =
        style == ElementPlayStyle.search &&
        (seed % 7 == 6 ||
            seed % 4 == 1 && !recovered && gains.any((n) => n < bestGain));
    var best = -double.infinity, choice = 0;
    for (var i = 0; i < options.length; i++) {
      final move = options[i];
      final softMiss = puzzle.elements.saltEvery > 0 && weak && seed % 7 != 6;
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
    if (style != ElementPlayStyle.search &&
        deal.lesson == null &&
        random.nextInt(6) == 0) {
      choice = random.nextInt(options.length);
    }
    final move = options[choice];
    if (weak && gains[choice] < bestGain) recovered = true;
    if (!deal.play(move.path)) {
      throw StateError('Probe chose an illegal stroke for ${puzzle.id}');
    }
    route.add(move.path);
  }
  return (route: route, won: deal.won);
}
