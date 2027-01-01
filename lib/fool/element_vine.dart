part of 'element_deal.dart';

extension OrchardVine on ElementDeal {
  bool _canGrowVine(int i) {
    final tile = board[i];
    return _canSpread(i) &&
        (!legacyObstacleHits || !tile.coverElement || tile.traceableElement);
  }

  void _extendBranch(Set<int> cells, Set<int> exits) {
    final choices = cells
        .expand(size.neighbours)
        .where(_canGrowVine)
        .toSet()
        .toList();
    if (choices.isEmpty) return;
    final random = math.Random(
      (refillSeed ?? level.seed) ^ (moves * 0x9e3779b9),
    );
    double priority(int i) {
      final remaining = _owed(board[i].goalKey);
      return remaining > 0 ? 1 / remaining : 0;
    }

    choices.shuffle(random);
    if (!legacyObstacleHits) {
      final next = _coverOrder(choices)
          .where((i) => !exits.contains(i))
          .firstOrNull;
      if (next != null) cells.add(next);
      return;
    }
    while (choices.isNotEmpty) {
      final index =
          choices.length > 1 && priority(choices[1]) > priority(choices.first)
          ? 1
          : 0;
      final cell = choices.removeAt(index);
      cells.add(cell);
      if (options(traceDepth: 2).isNotEmpty) return;
      cells.remove(cell);
    }
  }
}
