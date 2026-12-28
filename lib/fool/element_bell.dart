part of 'element_deal.dart';

extension _Bell on ElementDeal {
  Set<int> _echoSelection(Set<int> clear, List<int> pending, Set<int> trapped) {
    final candidates = <int>[];
    final ordinary = <int>[];
    for (final (i, tile) in board.indexed) {
      if (!legacyObstacleHits && covered(i) ||
          clear.contains(i) ||
          pending.contains(i) ||
          occupied(i) ||
          trapped.contains(i)) {
        continue;
      }
      if (tile.numbered ||
          tile == ElementTile.tin ||
          tile == ElementTile.silver ||
          tile == ElementTile.antimony) {
        candidates.add(i);
      } else if (tile.pip && !rooted.contains(i) && !stains.contains(i)) {
        ordinary.add(i);
      }
    }
    if (candidates.isEmpty) {
      ordinary.shuffle(math.Random(_seed ^ moves ^ _owed(ElementTile.bell)));
      return ordinary.take(3).toSet();
    }
    if (candidates.length <= 3) return candidates.toSet();

    final quotas = {for (final goal in level.goals.keys) goal: _owed(goal)};
    for (final i in {...clear, ...pending}) {
      final tile = board[i];
      if (tile.hits == 1 &&
          (tile != ElementTile.stone || wallStrengthAt(i) == 1)) {
        quotas.update(tile.goalKey, (n) => n - 1, ifAbsent: () => 0);
      }
    }
    Set<int> effects(int origin) {
      final paths = _hasMirror ? _RayFeedback(true) : null;
      final direct = board[origin].numbered
          ? _cardFootprint(origin, paths)
                .where(
                  (i) =>
                      _canHit(board[i]) &&
                      board[i] != ElementTile.mirror &&
                      (paths != null || _exposed(i, origin, paths)),
                )
                .toSet()
          : {origin};
      final hits = _react(direct, null, paths, (_, _) {})..add(origin);
      return {
        for (final i in hits)
          if (!trapped.contains(i) &&
              (!clear.contains(i) || board[i] == ElementTile.bell) &&
              !pending.contains(i) &&
              (quotas[board[i].goalKey] ?? 0) > 0 &&
              board[i].hits == 1 &&
              (board[i] != ElementTile.stone || wallStrengthAt(i) == 1))
            i,
      };
    }

    final impacts = candidates.map(effects).toList();
    var best = -1;
    var chosen = <int>{};
    for (var a = 0; a < candidates.length - 2; a++) {
      for (var b = a + 1; b < candidates.length - 1; b++) {
        for (var c = b + 1; c < candidates.length; c++) {
          final counts = <ElementTile, int>{};
          var score = 0;
          for (final i in {...impacts[a], ...impacts[b], ...impacts[c]}) {
            final key = board[i].goalKey;
            if (counts.update(key, (n) => n + 1, ifAbsent: () => 1) <=
                quotas[key]!) {
              score++;
            }
          }
          if (score > best) {
            best = score;
            chosen = {candidates[a], candidates[b], candidates[c]};
          }
        }
      }
    }
    return chosen;
  }
}
