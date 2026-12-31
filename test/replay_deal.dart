import 'dart:math' as math;

import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_deal.dart';

class _ReplayPolicy implements ReplayPolicy {
  @override
  bool blocks(ElementDeal deal, int a, int b) => deal.blocks(a, b);
  @override
  bool enclosed(ElementDeal deal, int cell) => deal.enclosed(cell);
  @override
  void extendFence(ElementDeal deal) => deal._extendFence();
  const _ReplayPolicy({
    required this.legacyRefills,
    required this.legacyPace,
    required this.legacyKennel,
    required this.persistentHome,
    required this.puppyOnlyEscape,
    required this.legacyPowerMoves,
    required this.legacyShapeMoves,
    required this.legacySaltMoves,
    required this.legacySquareMoves,
    required this.legacySparkMoves,
    required this.legacyStoneMoves,
    required this.legacyFireMoves,
    required this.legacyDiamondMoves,
    required this.legacyFollowUpMoves,
    required this.legacyMercury,
    required this.legacyConnectedSalt,
    required this.legacyOpeningRules,
    required this.legacyAdjacency,
    required this.legacyObstacleHits,
    required this.legacyGoalSupply,
    required this.legacyRotation,
    required this.legacyIntervals,
    required this.legacySupply,
    required this.legacyRefillChoices,
    required this.legacySpreadRecovery,
    required this.legacyLion,
    required this.legacyBands,
    required this.legacyShapeInterior,
    required this.legacyBell,
    required this.legacyCardSupply,
    required this.legacyShapeRefill,
    required this.legacyGilding,
    required this.connectedGilding,
    required this.contactGilding,
    required this.fixedScrolls,
    required this.plainScrolls,
    required this.legacyInteractions,
    required this.legacySquirrel,
  });
  @override
  final bool legacyRefills;
  @override
  final bool legacyPace;
  @override
  final bool legacyKennel;
  @override
  final bool persistentHome;
  @override
  final bool puppyOnlyEscape;
  @override
  final int legacyPowerMoves;
  @override
  final int legacyShapeMoves;
  @override
  final int legacySaltMoves;
  @override
  final int legacySquareMoves;
  @override
  final int legacySparkMoves;
  @override
  final int legacyStoneMoves;
  @override
  final int legacyFireMoves;
  @override
  final int legacyDiamondMoves;
  @override
  final int legacyFollowUpMoves;
  @override
  final bool legacyMercury;
  @override
  final bool legacyConnectedSalt;
  @override
  final bool legacyOpeningRules;
  @override
  final bool legacyAdjacency;
  @override
  final bool legacyObstacleHits;
  @override
  final bool legacyGoalSupply;
  @override
  final bool legacyRotation;
  @override
  final bool legacyIntervals;
  @override
  final bool legacySupply;
  @override
  final bool legacyRefillChoices;
  @override
  final bool legacySpreadRecovery;
  @override
  final bool legacyLion;
  @override
  final bool legacyBands;
  @override
  final bool legacyShapeInterior;
  @override
  final bool legacyBell;
  @override
  final bool legacyCardSupply;
  @override
  final bool legacyShapeRefill;
  @override
  final bool legacyGilding;
  @override
  final bool connectedGilding;
  @override
  final bool contactGilding;
  @override
  final bool fixedScrolls;
  @override
  final bool plainScrolls;
  @override
  final bool legacyInteractions;
  @override
  final bool legacySquirrel;
}

class ReplayDeal extends ElementDeal {
  ReplayDeal(
    super.puzzle, {
    super.refillBudget,
    super.pace,
    bool legacyRefills = false,
    super.elementCooldown,
    super.adaptiveRecovery,
    super.practicedShapes,
    bool legacyPace = false,
    bool legacyKennel = false,
    bool persistentHome = true,
    bool puppyOnlyEscape = false,
    int legacyPowerMoves = 0,
    int legacyShapeMoves = 0,
    int legacySaltMoves = 0,
    int legacySquareMoves = 0,
    int legacySparkMoves = 0,
    int legacyStoneMoves = 0,
    int legacyFireMoves = 0,
    int legacyDiamondMoves = 0,
    int legacyFollowUpMoves = 0,
    bool legacyMercury = false,
    bool legacyConnectedSalt = false,
    bool legacyOpeningRules = false,
    bool legacyAdjacency = false,
    bool legacyObstacleHits = false,
    bool legacyGoalSupply = false,
    bool legacyRotation = false,
    bool legacyIntervals = false,
    bool legacySupply = false,
    bool legacyRefillChoices = false,
    bool legacySpreadRecovery = false,
    bool legacyLion = false,
    bool legacyBands = false,
    bool legacyShapeInterior = false,
    bool legacyBell = false,
    bool legacyCardSupply = false,
    bool legacyShapeRefill = false,
    bool legacyGilding = false,
    bool connectedGilding = true,
    bool contactGilding = true,
    bool fixedScrolls = false,
    bool plainScrolls = false,
    bool legacyInteractions = false,
    bool legacySquirrel = false,
    super.refillSeed,
    super.settleOpening,
  }) : super(
         replay: _ReplayPolicy(
           legacyRefills: legacyRefills,
           legacyPace: legacyPace,
           legacyKennel: legacyKennel,
           persistentHome: persistentHome,
           puppyOnlyEscape: puppyOnlyEscape,
           legacyPowerMoves: legacyPowerMoves,
           legacyShapeMoves: legacyShapeMoves,
           legacySaltMoves: legacySaltMoves,
           legacySquareMoves: legacySquareMoves,
           legacySparkMoves: legacySparkMoves,
           legacyStoneMoves: legacyStoneMoves,
           legacyFireMoves: legacyFireMoves,
           legacyDiamondMoves: legacyDiamondMoves,
           legacyFollowUpMoves: legacyFollowUpMoves,
           legacyMercury: legacyMercury,
           legacyConnectedSalt: legacyConnectedSalt,
           legacyOpeningRules: legacyOpeningRules,
           legacyAdjacency: legacyAdjacency,
           legacyObstacleHits: legacyObstacleHits,
           legacyGoalSupply: legacyGoalSupply,
           legacyRotation: legacyRotation,
           legacyIntervals: legacyIntervals,
           legacySupply: legacySupply,
           legacyRefillChoices: legacyRefillChoices,
           legacySpreadRecovery: legacySpreadRecovery,
           legacyLion: legacyLion,
           legacyBands: legacyBands,
           legacyShapeInterior: legacyShapeInterior,
           legacyBell: legacyBell,
           legacyCardSupply: legacyCardSupply,
           legacyShapeRefill: legacyShapeRefill,
           legacyGilding: legacyGilding,
           connectedGilding: connectedGilding,
           contactGilding: contactGilding,
           fixedScrolls: fixedScrolls,
           plainScrolls: plainScrolls || fixedScrolls,
           legacyInteractions: legacyInteractions,
           legacySquirrel: legacySquirrel,
         ),
       );
}

extension _Rails on ElementDeal {
  bool blocks(int a, int b) {
    if (fences.isEmpty) return false;
    if (fences.contains(fenceBetween(a, b))) return true;
    if ((size.columnOf(a) - size.columnOf(b)).abs() != 1 ||
        (size.rowOf(a) - size.rowOf(b)).abs() != 1) {
      return false;
    }
    final x = size.cellAt(size.columnOf(a), size.rowOf(b))!;
    final y = size.cellAt(size.columnOf(b), size.rowOf(a))!;
    bool blocked(int via) =>
        fences.contains(fenceBetween(a, via)) ||
        fences.contains(fenceBetween(via, b));
    return blocked(x) && blocked(y);
  }

  bool enclosed(int cell) {
    final width = size.columns;
    return fences.length >= 4 &&
        fences.contains((cell - width, cell)) &&
        fences.contains((cell, cell + width)) &&
        fences.contains((cell - 1, cell)) &&
        fences.contains((cell, cell + 1));
  }

  double _fencePriority(int cell) {
    final goal = board[cell].goalKey;
    final remaining = (level.goals[goal] ?? 0) - (progress[goal] ?? 0);
    if (remaining <= 0) return 0;
    final sides = size.neighbours(cell).where((n) => fenced(cell, n)).length;
    return (1 << sides) / remaining;
  }

  void _extendFence() {
    final posts = <int>{};
    final stride = size.columns + 1;
    (int, int) endpoints(int a, int b) {
      final start = size.rowOf(b) * stride + size.columnOf(b);
      return (start, start + (size.rowOf(a) == size.rowOf(b) ? stride : 1));
    }

    for (final (a, b) in fences) {
      final (u, v) = endpoints(a, b);
      posts
        ..add(u)
        ..add(v);
    }
    final choices = <Fence>[];
    for (var a = 0; a < board.length; a++) {
      if (masked.contains(a) || occupied(a)) continue;
      for (final b in size.neighbours(a)) {
        if (b < a ||
            masked.contains(b) ||
            occupied(b) ||
            fences.contains((a, b))) {
          continue;
        }
        final (u, v) = endpoints(a, b);
        if (posts.contains(u) || posts.contains(v)) choices.add((a, b));
      }
    }
    if (choices.isEmpty) return;
    final random = math.Random(
      (refillSeed ?? level.seed) ^ (moves * 0x9e3779b9),
    );
    double priority(Fence edge) =>
        _fencePriority(edge.$1) + _fencePriority(edge.$2);
    final first = choices[random.nextInt(choices.length)];
    final second = choices[random.nextInt(choices.length)];
    fences.add(priority(second) > priority(first) ? second : first);
  }
}
