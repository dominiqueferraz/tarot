part of 'element_deal.dart';

extension BellHits on ElementResolution {
  int bellHits(int cell) {
    if (!echoes.containsKey(cell)) return 0;
    return seedFlights.values.any(
          (flight) => flight.where((i) => i == cell).length > 1,
        )
        ? 2
        : 1;
  }

  int get bellCredit =>
      echoes.keys.fold(0, (sum, cell) => sum + bellHits(cell));
}

extension _Bell on ElementDeal {
  Set<int> _echoSelection(
    Set<int> clear,
    List<int> pending,
    Set<int> trapped,
    int limit,
    Set<int> doubleSeeds,
  ) {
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
      if (tile.numbered || tile.reactsOnHit) {
        candidates.add(i);
      } else if (tile.pip && !stains.contains(i)) {
        ordinary.add(i);
      }
    }
    if (candidates.isEmpty) {
      ordinary.shuffle(math.Random(_seed ^ moves ^ _owed(ElementTile.bell)));
      return ordinary.take(limit).toSet();
    }
    if (candidates.length <= limit) return candidates.toSet();

    final quotas = {for (final goal in level.goals.keys) goal: _owed(goal)};
    for (final i in {...clear, ...pending}) {
      final tile = board[i];
      if (tile.hits == 1 && (!tile.hasStuds || wallStrengthAt(i) == 1)) {
        final hits = tile.rings && doubleSeeds.contains(i) ? 2 : 1;
        quotas.update(tile.goalKey, (n) => n - hits, ifAbsent: () => 0);
      }
    }
    Set<int> effects(int origin) {
      final paths = _hasMirror ? _RayFeedback(true) : null;
      final direct = board[origin].numbered
          ? _cardFootprint(origin, paths)
                .where(
                  (i) =>
                      _canHit(board[i]) &&
                      !board[i].reflects &&
                      (paths != null || _exposed(i, origin, paths)),
                )
                .toSet()
          : {origin};
      final hits = _react(direct, null, paths, (_, _) {})..add(origin);
      return {
        for (final i in hits)
          if (!trapped.contains(i) &&
              (!clear.contains(i) || board[i].rings) &&
              !pending.contains(i) &&
              (quotas[board[i].goalKey] ?? 0) > 0 &&
              board[i].hits == 1 &&
              (!board[i].hasStuds || wallStrengthAt(i) == 1))
            i,
      };
    }

    final impacts = candidates.map(effects).toList();
    final attainable = <ElementTile, int>{};
    var ceiling = 0;
    for (final cell in impacts.expand((cells) => cells).toSet()) {
      final key = board[cell].goalKey;
      if (attainable.update(key, (n) => n + 1, ifAbsent: () => 1) <=
          quotas[key]!) {
        ceiling++;
      }
    }
    final maxGain = List.filled(candidates.length + 1, 0);
    for (var j = candidates.length - 1; j >= 0; j--) {
      maxGain[j] = math.max(maxGain[j + 1], impacts[j].length);
    }
    final impactCounts = List.filled(board.length, 0);
    final group = <int>[];
    var best = -1;
    var chosen = <int>{};
    void choose(int first, int score) {
      final needed = limit - group.length;
      if (needed == 0) {
        if (score > best) {
          best = score;
          chosen = group.toSet();
        }
        return;
      }
      for (var j = first; j <= candidates.length - needed; j++) {
        if (best == ceiling || score + needed * maxGain[j] <= best) break;
        var next = score;
        for (final cell in impacts[j]) {
          if (impactCounts[cell]++ != 0) continue;
          final key = board[cell].goalKey;
          if (quotas[key]! > 0) next++;
          quotas[key] = quotas[key]! - 1;
        }
        group.add(candidates[j]);
        choose(j + 1, next);
        group.removeLast();
        for (final cell in impacts[j]) {
          if (--impactCounts[cell] == 0) {
            final key = board[cell].goalKey;
            quotas[key] = quotas[key]! + 1;
          }
        }
      }
    }

    choose(0, 0);
    return chosen;
  }
}
