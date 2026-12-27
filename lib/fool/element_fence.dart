part of 'element_deal.dart';

extension OrchardFence on ElementDeal {
  bool fenced(int a, int b) {
    if (vines.isNotEmpty && (vines.contains(a) || vines.contains(b))) {
      return true;
    }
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

  bool _crossesFence(List<int> path, {bool closed = false}) {
    if (fences.isEmpty) return false;
    for (var i = 1; i < path.length; i++) {
      if (fenced(path[i - 1], path[i])) return true;
    }
    return closed && fenced(path.last, path.first);
  }

  bool enclosedByFence(int cell) {
    final width = size.columns;
    return fences.length >= 4 &&
        fences.contains((cell - width, cell)) &&
        fences.contains((cell, cell + width)) &&
        fences.contains((cell - 1, cell)) &&
        fences.contains((cell, cell + 1));
  }

  double _fencePriority(int cell) {
    final remaining = _owed(board[cell].goalKey);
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
