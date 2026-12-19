import 'blind_player.dart';

bool canBuildRank(View view, int rank) {
  if (rank < 2 || rank > view.rank) return false;
  final path = <int>[];
  bool extend(Tile? suit) {
    for (final next in view.size.neighbours(path.last)) {
      final tile = view.board[next];
      if (path.contains(next)) continue;
      if (tile == Tile.wild) {
        if (path.length == rank) continue;
      } else if (!tile.pip || suit != null && suit != tile) {
        continue;
      }
      path.add(next);
      if (path.length == rank + 1 || extend(tile.pip ? tile : suit)) {
        return true;
      }
      path.removeLast();
    }
    return false;
  }

  for (final (cell, tile) in view.board.indexed) {
    if (!tile.blankCard || view.moves == 1 && tile != Tile.cracked) continue;
    path.add(cell);
    if (extend(tile.stamped ? tile.cardSuit : null)) return true;
    path.clear();
  }
  return false;
}

typedef Opportunity = ({Tile goal, bool buildable, bool ready});

List<Opportunity> opportunities(View view) {
  if (view.hint != null) return [];
  final result = <Opportunity>[];
  for (final g in view.goals.entries) {
    if (!g.key.numbered || g.value <= 0) continue;
    final count = view.board.where((tile) => tile.rank == g.key.rank).length;
    result.add((
      goal: g.key,
      buildable: count < g.value && canBuildRank(view, g.key.rank),
      ready: count > 0,
    ));
  }
  return result;
}

class RankEvidence {
  int drought = 0, used = 0, missed = 0;
  void record({
    required bool possible,
    required bool advanced,
    required bool otherProgress,
  }) {
    if (advanced) {
      if (possible) used++;
      drought = 0;
    } else if (!possible) {
      drought++;
    } else {
      drought = 0;
      if (!otherProgress) missed++;
    }
  }

  double? get difficulty =>
      used + missed == 0 ? null : (missed - .5 * used) / (missed + used);
}
