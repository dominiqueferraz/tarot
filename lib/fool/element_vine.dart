part of 'element_deal.dart';

extension OrchardVine on ElementDeal {
  void _extendVine() {
    final choices = vines
        .expand(size.neighbours)
        .where((i) {
          final tile = board[i];
          return !covered(i) &&
              !occupied(i) &&
              !masked.contains(i) &&
              !rooted.contains(i) &&
              !presses.contains(i) &&
              !stains.contains(i) &&
              tile.canHoldVine &&
              (!legacyObstacleHits ||
                  !tile.coverElement ||
                  tile.traceableElement);
        })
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
      for (final cell in _coverOrder(choices)) {
        vines.add(cell);
        if (options(traceDepth: 2).isNotEmpty) return;
        vines.remove(cell);
      }
      return;
    }
    while (choices.isNotEmpty) {
      final index =
          choices.length > 1 && priority(choices[1]) > priority(choices.first)
          ? 1
          : 0;
      final cell = choices.removeAt(index);
      vines.add(cell);
      if (options(traceDepth: 2).isNotEmpty) return;
      vines.remove(cell);
    }
  }
}
