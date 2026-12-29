part of 'element_deal.dart';

extension OrchardFence on ElementDeal {
  bool fenced(int a, int b) {
    if (vines.isNotEmpty && (vines.contains(a) || vines.contains(b))) {
      return true;
    }
    return _rules.replay?.blocks(this, a, b) ?? false;
  }

  bool _crossesFence(List<int> path, {bool closed = false}) {
    if (fences.isEmpty) return false;
    for (var i = 1; i < path.length; i++) {
      if (fenced(path[i - 1], path[i])) return true;
    }
    return closed && fenced(path.last, path.first);
  }

  bool enclosedByFence(int cell) =>
      _rules.replay?.enclosed(this, cell) ?? false;
}
