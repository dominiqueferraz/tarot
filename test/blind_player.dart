import 'dart:math';

import 'blind_view.dart';

export 'blind_view.dart';

String gesture(View view, List<int> path) {
  final first = view.board[path.first];
  final last = view.board[path.last];
  if (path.length == 1) {
    return first.numbered
        ? 'tap'
        : first.popess
        ? 'book'
        : first.name;
  }
  if (first == Tile.elastic) return 'elastic';
  if (first == Tile.wheel) {
    return path.length == 2 ? 'clockwise' : 'counterclockwise';
  }
  if (path.first == path.last) {
    final w = view.size.columns;
    return path.first ~/ w == path[1] ~/ w || path.first % w == path[1] % w
        ? 'rectangle'
        : 'diamond';
  }
  if (first == Tile.lovers || last == Tile.lovers) return 'attraction';
  if (last.blankCard) {
    return last.stamped
        ? 'stamp'
        : last == Tile.blank
        ? 'fill'
        : last.name;
  }
  if (view.size.scrolls.contains(path.last)) return 'scroll';
  if (last == Tile.bell) return 'bell';
  if (first.traceableElement &&
      path.any(
        (i) =>
            view.board[i].traceableElement && view.board[i].base != first.base,
      )) {
    return 'spark';
  }
  return first.traceableElement ? first.base.name : 'trace';
}

Set<int> diamondHits(View view) => {
  for (final (i, t) in view.board.indexed)
    if (!view.size.vines.contains(i) &&
        !view.size.stains.contains(i) &&
        t.purifiable)
      i,
};

typedef Escort = ({int start, int home, bool flight, bool elements, bool pair});

enum Persona { beginner, casual, average, experienced, expert }

class _Skill {
  const _Skill(
    this.capacity,
    this.depth,
    this.focus,
    this.attention,
    this.lapse,
    this.planning,
  );
  final int capacity, depth, focus;
  final double attention, lapse, planning;

  static _Skill learned(int practice, Persona persona) {
    if (persona == Persona.expert) return const _Skill(60, 10, 8, .98, .01, 1);
    if (persona == Persona.experienced) {
      return const _Skill(20, 8, 3, .87, .04, .75);
    }
    final shared = min(15, practice) / 15;
    final advantage = switch (persona) {
      Persona.average => ((practice - 14) / 15).clamp(0.0, 1.0),
      Persona.casual => .4 * ((practice - 29) / 20).clamp(0.0, 1.0),
      _ => 0.0,
    };
    return _Skill(
      7 + shared.round() + advantage.round(),
      6 + shared.round(),
      2,
      .60 + .06 * shared + .04 * advantage,
      .13 - .02 * shared - .02 * advantage,
      .30 + .08 * shared + .07 * advantage,
    );
  }
}

typedef _Shape = ({List<int> corners, List<int> edge, bool diamond});

Set<int> shapeHits(
  View view,
  List<int> corners,
  Tile mark, {
  required bool diamond,
}) {
  final size = view.size;
  bool acceptsHit(int i, Tile tile) {
    if (tile == Tile.water) {
      return size.stains.contains(i) ||
          size.vines.contains(i) ||
          size.shutters.contains(i) ||
          size.scrolls.contains(i) ||
          size.flowers.contains(i);
    }
    if (tile.blankCard) {
      final suit = mark.pip ? mark : _nearestVisiblePip(view, i);
      return suit != null && tile.absorbs(suit);
    }
    return tile != Tile.elastic && !size.facing.containsKey(i) && !tile.trump;
  }

  return {
    if (diamond) ...diamondHits(view),
    for (final (i, tile) in view.board.indexed)
      if (_coversCell(corners, diamond, i, size.columns) && acceptsHit(i, tile) ||
          mark.tracesWith(tile) ||
          tile.numbered && tile.cardSuit == mark ||
          tile == Tile.wild && corners.contains(i))
        i,
  };
}

Tile? _nearestVisiblePip(View view, int cell) {
  final size = view.size;
  for (var r = 1; r < max(size.columns, size.rows); r++) {
    var x = size.columnOf(cell);
    var y = size.rowOf(cell) - r;
    for (final (dx, dy, steps) in [
      (1, 0, r),
      (0, 1, 2 * r),
      (-1, 0, 2 * r),
      (0, -1, 2 * r),
      (1, 0, r),
    ]) {
      for (var step = 0; step < steps; step++) {
        final i = size.cellAt(x, y);
        if (i != null && view.board[i].pip) return view.board[i];
        x += dx;
        y += dy;
      }
    }
  }
  return null;
}

bool _coversCell(List<int> c, bool diamond, int cell, int width) {
  final x = cell % width;
  final y = cell ~/ width;
  if (!diamond) {
    return x >= c.first % width &&
        x <= c[2] % width &&
        y >= c.first ~/ width &&
        y <= c[2] ~/ width;
  }
  final center = (c.first + c[2]) ~/ 2;
  final radius = c[1] - center;
  return (x - center % width).abs() + (y - center ~/ width).abs() <= radius;
}

Set<int> mercurySources(View view) => {
  if (view.moves > 1)
    for (final (i, tile) in view.board.indexed)
      if (tile == Tile.mercury &&
          view.size.neighbours(i).any((j) => view.board[j].pip))
        i,
};

class GrowthPressure {
  GrowthPressure(VisibleSize size) {
    final pending = size.stains.toSet();
    while (pending.isNotEmpty) {
      final pool = pending.first;
      final cells = [pool];
      pending.remove(pool);
      for (var i = 0; i < cells.length; i++) {
        final cell = cells[i];
        _group[cell] = pool;
        for (final next in size.neighbours(cell)) {
          if (pending.remove(next)) cells.add(next);
        }
      }
    }
    for (final cell in size.vines) {
      _group[cell] = -1;
    }
  }

  final _group = <int, int>{};

  double credit(View view) {
    if (view.moves <= 1) return 0;
    final alternatives = view.board.any((t) => t.numbered || t.blankCard);
    return (alternatives ? 4.0 : 8.0) *
        (1 + min(1.0, _group.length / view.moves));
  }

  int prevented(Set<int> affected) {
    int? first;
    Set<int>? extra;
    for (final cell in affected) {
      final group = _group[cell];
      if (group == null) continue;
      first ??= group;
      if (group != first) (extra ??= {}).add(group);
    }
    return first == null ? 0 : 1 + (extra?.length ?? 0);
  }
}

class RouteDistances {
  RouteDistances(this.grid, this.board, {this.diagonal = false});
  final VisibleSize grid;
  final List<Tile> board;
  final bool diagonal;
  final _distances = <int, List<int>>{};

  Iterable<int> neighbours(int cell) sync* {
    yield* grid.neighbours(cell);
    if (diagonal) {
      for (final dx in [-1, 1]) {
        for (final dy in [-1, 1]) {
          final next = grid.cellAt(
            grid.columnOf(cell) + dx,
            grid.rowOf(cell) + dy,
          );
          if (next != null) yield next;
        }
      }
    }
  }

  List<int>? matchingPath(int start, int home) {
    final parent = List.filled(grid.cellCount, -1);
    parent[start] = start;
    final queue = [start];
    for (var j = 0; j < queue.length; j++) {
      final cell = queue[j];
      for (final next in neighbours(cell)) {
        if (parent[next] != -1 || grid.blocked(cell, next)) continue;
        if (next == home) {
          final path = [home];
          for (var i = cell; i != start; i = parent[i]) {
            path.add(i);
          }
          return [start, ...path.reversed];
        }
        final tile = board[next];
        if (!tile.pip || (diagonal && tile != Tile.coin)) continue;
        if (cell != start && tile != board[cell]) continue;
        parent[next] = cell;
        queue.add(next);
      }
    }
    return null;
  }

  List<int> _from(int home) {
    final steps = List.filled(grid.cellCount, -1);
    steps[home] = 0;
    final queue = [home];
    for (var i = 0; i < queue.length; i++) {
      final cell = queue[i];
      for (final next in neighbours(cell)) {
        if (steps[next] != -1 || grid.blocked(cell, next)) continue;
        steps[next] = steps[cell] + 1;
        final tile = board[next];
        if (tile != Tile.water && tile != Tile.stone && !tile.isIron) {
          queue.add(next);
        }
      }
    }
    return steps;
  }

  int distance(int cell, int home, {bool direct = false}) {
    if (!direct) {
      final steps = (_distances[home] ??= _from(home))[cell];
      if (steps >= 0) return steps;
    }
    final dx = (grid.columnOf(cell) - grid.columnOf(home)).abs();
    final dy = (grid.rowOf(cell) - grid.rowOf(home)).abs();
    return diagonal ? max(dx, dy) : dx + dy;
  }
}

class _Grid {
  _Grid(this.size);
  final VisibleSize size;
  late final near = List.generate(
    size.cellCount,
    (i) => size.neighbours(i).toList(),
  );
  late final shapes = _shapes().toList();

  Iterable<_Shape> _shapes() sync* {
    final w = size.columns, h = size.rows;
    for (var i = 0; i < w * h; i++) {
      final x = i % w, y = i ~/ w;
      for (var a = 1; a < w - x; a++) {
        for (var b = 1; b < h - y; b++) {
          final edge = <int>[];
          for (var u = 0; u <= a; u++) {
            for (var v = 0; v <= b; v++) {
              final j = i + u + w * v;
              if (u == 0 || v == 0 || u == a || v == b) edge.add(j);
            }
          }
          yield (
            corners: [i, i + a, i + a + b * w, i + b * w],
            edge: edge,
            diamond: false,
          );
        }
        if (a > x || y + 2 * a >= h) continue;
        final center = i + a * w;
        final edge = <int>[];
        for (var v = -a; v <= a; v++) {
          final reach = a - v.abs();
          edge.add(center - reach + v * w);
          if (reach > 0) edge.add(center + reach + v * w);
        }
        yield (
          corners: [i, center + a, center + a * w, center - a],
          edge: edge,
          diamond: true,
        );
      }
    }
  }
}

Map<int, int> fallEstimate(
  View view,
  Set<int> holes, {
  bool changesOnly = false,
}) {
  final size = view.size;
  final destinations = <int, int>{};
  final lanes = size.lanes.isNotEmpty
      ? size.lanes
      : [
          for (var x = 0; x < size.columns; x++)
            [
              for (
                var i = size.cellCount - size.columns + x;
                i >= 0;
                i -= size.columns
              )
                if (view.board[i] != Tile.water || size.surface(i)) i,
            ],
        ];
  for (final lane in lanes) {
    if (changesOnly && !lane.any(holes.contains)) continue;
    final slots = <int>[];
    var filled = 0;
    for (final i in lane) {
      final t = view.board[i];
      if (!holes.contains(i) &&
          (view.anchored.contains(i) ||
              size.occupied.contains(i) ||
              size.enclosed(i) ||
              t == Tile.stone ||
              t.isIron ||
              size.stains.contains(i) ||
              size.vines.contains(i) ||
              size.shutters.contains(i))) {
        if (!changesOnly) destinations[i] = i;
      } else {
        slots.add(i);
        if (!holes.contains(i)) {
          final to = slots[filled++];
          if (!changesOnly || i != to) destinations[i] = to;
        }
      }
    }
  }
  return destinations;
}

bool _reactive(Tile t) =>
    t == Tile.tin || t == Tile.silver || t == Tile.antimony;

Set<int> reactionEstimate(View view, Iterable<int> direct) {
  final affected = direct.toSet();
  final pending = affected.toList();
  for (var n = 0; n < pending.length; n++) {
    final i = pending[n];
    if (!_reactive(view.board[i]) &&
        !view.size.scrollDirections.containsKey(i)) {
      continue;
    }
    final spell = view.size.scrollDirections.containsKey(i);
    for (final j in blastEstimate(
      view,
      i,
      i,
      estimate: true,
      onBlank: spell
          ? (cell, rank) {
              if (rank <= view.rank) affected.add(cell);
            }
          : null,
    )) {
      final target = view.board[j];
      if (target.trump || target.blankCard || target == Tile.elastic) continue;
      if (affected.add(j)) pending.add(j);
    }
  }
  return affected;
}

Set<int> gildingEstimate(
  View view,
  List<int> path,
  Set<int> affected, {
  List<int>? perimeter,
  bool inherited = false,
  Set<int>? removals,
}) {
  final board = view.board, size = view.size;
  final first = board[path.first];
  final trace =
      perimeter ??
      (first.pip || first.traceableElement || first == Tile.elastic
          ? path
          : const <int>[]);
  final reach = trace.toSet();
  if (perimeter == null &&
      (trace.isNotEmpty ||
          first.numbered ||
          first == Tile.lovers ||
          _reactive(first) ||
          first.popess ||
          first == Tile.strength ||
          first == Tile.chariot ||
          first == Tile.hermit)) {
    reach.add(path.first);
    reach.addAll(affected);
  } else if (size.scrollDirections.keys.any(affected.contains)) {
    reach.addAll(affected);
  }
  reach.removeWhere((i) => board[i] == Tile.water && !size.surface(i));
  var connected =
      inherited ||
      reach.any(
        (cell) =>
            size.gilded.contains(cell) ||
            size.neighbours(cell).any(size.gilded.contains),
      );
  if (!connected) reach.clear();
  if (perimeter != null) {
    final remaining = <int>{};
    for (final i in affected) {
      final tile = board[i];
      if (removals != null) {
        if (removals.contains(i)) remaining.add(i);
        continue;
      }
      if (tile.numbered ||
          tile.blankCard ||
          size.durability(i, tile) > 1 ||
          tile == Tile.lead ||
          size.scrolls.contains(i) && !size.halfOpenScrolls.contains(i) ||
          size.shutters.contains(i) && !size.openShutters.contains(i)) {
        continue;
      }
      remaining.add(i);
    }
    final pending = [...size.gilded, ...reach];
    while (pending.isNotEmpty) {
      for (final cell in size.neighbours(pending.removeLast())) {
        if (!remaining.remove(cell) || !reach.add(cell)) continue;
        pending.add(cell);
        if (!connected && perimeter.contains(cell)) {
          connected = true;
          for (final edge in perimeter) {
            if (reach.add(edge)) pending.add(edge);
          }
        }
      }
    }
  }
  return reach
      .where(
        (i) =>
            (board[i] != Tile.water || size.surface(i)) &&
            !size.gilded.contains(i),
      )
      .toSet();
}

Set<int> blastEstimate(
  View view,
  int origin,
  int i, {
  required bool estimate,
  Tile? projected,
  void Function(int, int)? onBlank,
}) {
  final size = view.size, t = projected ?? view.board[i];
  final hits = {i};
  if (!estimate) return hits;
  final spell = size.scrollDirections[i];
  final antimony = t == Tile.antimony;
  final opposite = size.columns - 1 - 2 * size.columnOf(origin);
  final long = max(size.columns, size.rows);
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      if (dx == 0 && dy == 0) continue;
      final straight = dx == 0 || dy == 0;
      final range = spell != null
          ? (dx * spell.$2 == dy * spell.$1 ? long : 0)
          : switch (t) {
              Tile.tin => straight ? long : 0,
              Tile.silver =>
                dy == 0 && dx == opposite.sign ? opposite.abs() : 0,
              Tile.antimony => dx == 0 && dy == -1 ? long : 0,
              Tile.popessRow => dy == 0 ? long : 0,
              Tile.popessColumn => dx == 0 ? long : 0,
              _ => switch (t.rank) {
                2 => straight ? 1 : 0,
                3 => straight ? 0 : 1,
                4 => straight ? 2 : 0,
                5 => 1,
                6 => straight ? 0 : 2,
                7 => straight ? 2 : 1,
                8 => straight ? 3 : 0,
                9 => straight ? 0 : 3,
                10 => straight ? long : 0,
                _ => 0,
              },
            };
      var cell = origin, x = dx, y = dy, distance = 1;
      Set<(int, int, int)>? seen;
      for (var left = range; left > 0; left--) {
        final next = size.cellAt(size.columnOf(cell) + x, size.rowOf(cell) + y);
        if (next == null || next == origin) break;
        cell = next;
        distance++;
        if (t == Tile.silver && seen == null && left > 1) continue;
        final tile = view.board[cell];
        final side = size.facing[cell];
        if (tile == Tile.mirror) {
          if (side == null) break;
          final nx = side == 0 || side == 3 ? -1 : 1;
          final ny = side < 2 ? -1 : 1;
          if (x * nx + y * ny >= 0 || !(seen ??= {}).add((cell, x, y))) break;
          (x, y) = side.isEven ? (-y, -x) : (y, x);
          left = range + 1;
          continue;
        }
        if (tile == Tile.water &&
            !size.stains.contains(cell) &&
            !size.vines.contains(cell) &&
            !size.flowers.contains(cell) &&
            !size.scrolls.contains(cell) &&
            !size.shutters.contains(cell)) {
          if (antimony) break;
          continue;
        }
        if (side == null ||
            const [(0, -1), (1, 0), (0, 1), (-1, 0)][side] == (-x, -y)) {
          hits.add(cell);
          if (tile.blankCard && !size.surface(cell)) {
            onBlank?.call(cell, distance);
          }
        }
        if (antimony &&
            (side != null ||
                tile.isIron ||
                tile == Tile.stone ||
                tile == Tile.bell)) {
          break;
        }
      }
    }
  }
  return hits;
}

enum SearchStyle { standard, patterns, intentions, personal }

typedef Candidate = ({List<int> path, List<double> features});

final class ChoiceProfile {
  static const gainIndex = 7;
  static const setupIndex = 11;
  static const completionIndex = 22;
  static const weights = <double>[
    4.7184,
    3.2718,
    -1.5305,
    1.4537,
    -0.5654,
    2.3903,
    -0.6363,
    0.8793,
    -0.8113,
    0.1513,
    1.6525,
    1.4011,
    0.353,
    0.322,
    -0.4405,
    -0.1903,
    0.8849,
    -0.5829,
    0.644,
    -0.8196,
    0.2495,
    -0.3525,
    1.6129,
    0.7866,
    0.3079,
    -0.5498,
  ];

  static bool supports(View v) {
    final s = v.size;
    return !v.diamonds &&
        !v.sparks &&
        v.rank <= 3 &&
        v.anchored.isEmpty &&
        s.fences.isEmpty &&
        !s.gilding &&
        s.scrolls.isEmpty &&
        s.flowers.isEmpty &&
        s.shutters.isEmpty &&
        s.stains.isEmpty &&
        s.vines.isEmpty &&
        s.canalGates.isEmpty &&
        v.goals.keys.every((g) => g.pip || g.grain) &&
        v.board.every(
          (t) =>
              t.pip ||
              t.grain ||
              t == Tile.water ||
              t == Tile.blank ||
              t.numbered && t.rank <= 3,
        );
  }

  static String key(View v, List<int> path) {
    final kind = gesture(v, path);
    if (kind == 'rectangle') {
      final xs = path.map(v.size.columnOf);
      final ys = path.map(v.size.rowOf);
      return 'box:${xs.reduce(min)},${ys.reduce(min)},${xs.reduce(max)},${ys.reduce(max)}';
    }
    if (kind == 'fill') {
      return 'fill:${path.last}:${(path.take(path.length - 1).toList()..sort()).join(",")}';
    }
    return '$kind:${(path.toList()..sort()).join(",")}';
  }

  static Map<String, double> probabilities(
    Map<String, Candidate> choices, [
    List<double> parameters = weights,
    double Function(Candidate)? adjustment,
  ]) {
    final scores = <String, double>{};
    for (final e in choices.entries) {
      var value = 0.0;
      for (final (i, x) in e.value.features.indexed) {
        value += parameters[i] * x;
      }
      scores[e.key] = value + (adjustment?.call(e.value) ?? 0);
    }
    if (scores.isEmpty) return {};
    final peak = scores.values.reduce(max);
    var total = 0.0;
    for (final key in scores.keys) {
      scores[key] = exp(scores[key]! - peak);
      total += scores[key]!;
    }
    return scores.map((k, v) => MapEntry(k, v / total));
  }

  static List<double> _features(
    View v,
    List<int> path,
    Iterable<int> hits,
    List<int>? edge,
    _Plan? plan,
  ) {
    final board = v.board, first = board[path.first], w = v.size.columns;
    final box = edge != null, small = edge?.length == 4;
    final tap = first.numbered, fill = board[path.last] == Tile.blank;
    final trace = !box && !fill && !tap;
    final setup = trace && first.pip ? _Plan.prepare(v, path) : null;
    final goal = v.goals.containsKey(first.goalKey);
    final gain = hits
        .where((i) => v.goals.containsKey(board[i].goalKey))
        .length;
    final chain = hits.any((i) => i != path.first && board[i].numbered);
    final planned =
        plan != null &&
        (tap &&
                plan.card ==
                    (
                      cell: path.first,
                      suit: first.cardSuit,
                      rank: first.rank,
                    ) ||
            small && plan.square == (corner: path.first, suit: first));
    final gains = <Tile, int>{};
    for (final i in hits) {
      final g = board[i].goalKey;
      if (v.goals.containsKey(g)) gains[g] = (gains[g] ?? 0) + 1;
    }
    final completes = gains.entries.any(
      (e) => e.value >= v.goals[e.key]! && e.key.pip,
    );
    final line =
        path.every((i) => i % w == path.first % w) ||
        path.every((i) => i ~/ w == path.first ~/ w);
    double yes(bool x) => x ? 1 : 0;
    return [
      yes(small),
      yes(box && !small),
      box ? (edge.length - 4) / 4 : 0,
      yes(tap),
      yes(fill),
      yes(first.grain),
      yes(goal),
      sqrt(gain),
      yes(goal && box),
      yes(chain),
      yes(planned),
      yes(setup != null),
      yes(setup != null && v.goals.containsKey(setup.suit)),
      yes(trace && path.length == 3),
      yes(trace && path.length >= 4),
      yes(trace && path.length >= 5),
      yes(plan?.goal == first.goalKey),
      path.map((i) => i ~/ w).reduce(max) / v.size.rows,
      yes(tap && first.rank == 3),
      yes(fill && path.length == 4),
      yes(trace && path.length >= 6),
      yes(trace && line),
      yes(completes),
      yes(gains.length > 1),
      yes(small && goal),
      yes(tap && gain > 0),
    ];
  }
}

typedef _Square = ({int corner, Tile suit});
typedef _Card = ({int cell, Tile suit, int rank});

final class _Plan {
  _Square? square;
  _Card? card;
  Tile? goal;

  void record(View view, List<int> path, Map<Tile, int> left) {
    square = null;
    card = null;
    final first = view.board[path.first];
    if (first.pip && path.length >= 3 && view.board[path.last] == Tile.blank) {
      final end = landing(view, path);
      if (end != null) card = (cell: end, suit: first, rank: path.length - 1);
    } else if (first.pip &&
        path.length > 1 &&
        path.first != path.last &&
        path.every((i) => view.board[i] == first)) {
      square = prepare(view, path);
    }
    final gains = view.goals.keys.where(
      (g) => left.containsKey(g) && left[g]! < view.goals[g]!,
    );
    goal = gains.contains(first.goalKey) ? first.goalKey : gains.firstOrNull;
  }

  static int? landing(View view, List<int> path) {
    final end = path.last;
    if (view.anchored.contains(end)) return end;
    return fallEstimate(
          view,
          path.take(path.length - 1).toSet(),
          changesOnly: true,
        )[end] ??
        end;
  }

  static _Square? prepare(View view, List<int> path) {
    if (view.moves <= 1 || view.size.fences.isNotEmpty) return null;
    final w = view.size.columns, board = view.board;
    final falling = <int, Tile?>{for (final i in path) i: null};
    final destinations = fallEstimate(view, path.toSet(), changesOnly: true);
    for (final e in destinations.entries) {
      falling[e.key] = null;
    }
    for (final e in destinations.entries) {
      falling[e.value] = board[e.key];
    }
    _Square? found;
    for (final i in falling.keys) {
      final suit = falling[i];
      if (suit == null || !suit.pip || suit == board[i]) continue;
      for (final j in [i, i - 1, i - w, i - w - 1]) {
        if (j < 0 || j + w + 1 >= board.length || j % w == w - 1) continue;
        if ([j, j + 1, j + w, j + w + 1].every(
          (k) => (falling.containsKey(k) ? falling[k] : board[k]) == suit,
        )) {
          found = (corner: j, suit: suit);
          if (view.goals.containsKey(suit)) return found;
        }
      }
    }
    return found;
  }
}

typedef _Sample = ({List<int> path, double score, int goals, int openings});
typedef _Priority = ({double timing, double combination});

final class _AttemptGoal {
  int postponed = 0, missed = 0;
  bool early = false, late = false, combined = false;
}

Tile _family(Tile goal) => switch (goal) {
  Tile.wand || Tile.cup || Tile.sword || Tile.coin => Tile.wand,
  Tile.salt || Tile.sulfur || Tile.copperOre || Tile.phosphorus => Tile.salt,
  Tile.ink || Tile.vine => Tile.ink,
  Tile.shutter || Tile.scroll => Tile.scroll,
  Tile.stone || Tile.iron || Tile.shield || Tile.cogwheel => Tile.stone,
  Tile.tin || Tile.silver || Tile.bell || Tile.flower => Tile.bell,
  _ => goal,
};

bool _multiple(int mask) => mask & (mask - 1) != 0;

final class _Decision {
  _Decision(this.goals, this.early, BlindPlayer player, double planning) {
    for (final (i, goal) in goals.indexed) {
      bits[goal] = 1 << i;
      timing.add(player.timingPriority(goal) * (early ? 1 : .5) * planning);
      combination.add(player.combinationPriority(goal) * planning);
    }
  }

  final List<Tile> goals;
  final bool early;
  final bits = <Tile, int>{};
  final timing = <double>[], combination = <double>[];
  int offered = 0, joint = 0, chosen = 0, preparing = 0;

  void notice(int mask) {
    offered |= mask;
    if (_multiple(mask)) joint |= mask;
  }

  double bonus(int mask, [int openings = 0]) {
    final joint = _multiple(mask) ? mask : 0;
    mask |= openings;
    var urgency = 0.0, efficiency = 0.0;
    while (mask != 0) {
      final i = (mask & -mask).bitLength - 1;
      urgency = max(urgency, timing[i]);
      if (joint & (1 << i) != 0) efficiency = max(efficiency, combination[i]);
      mask &= mask - 1;
    }
    return urgency + efficiency;
  }
}

final class BlindPlayer {
  BlindPlayer(
    this.persona,
    int seed, {
    int interest = 0,
    this.delayedLearning = false,
    this.immediateTrumps = false,
    this.style = SearchStyle.standard,
  }) : assert(interest >= 0 && interest <= 100),
       _interest = interest,
       _attentionDraw = Random(seed ^ 0xace),
       _random = Random(seed);
  final Persona persona;
  final SearchStyle style;
  _Plan? _plan;
  final bool delayedLearning;
  final bool immediateTrumps;
  int _coordinated = 0;
  int get focusBonus => delayedLearning && _coordinated >= 3 ? 1 : 0;
  bool recalls(String kind) => _lessons.contains(kind);
  double recognition(Tile goal) =>
      delayedLearning ? .5 + min(3, _practice[goal] ?? 0) / 6 : 1.0;

  final _priorities = <Tile, _Priority>{};
  final _families = <Tile, _Priority>{};
  final _attempt = <Tile, _AttemptGoal>{};
  _Decision? _decision;
  int? _initialMoves;

  double timingPriority(Tile goal) =>
      .8 * (_priorities[goal]?.timing ?? 0) +
      .2 * (_families[_family(goal)]?.timing ?? 0);

  double combinationPriority(Tile goal) =>
      .8 * (_priorities[goal]?.combination ?? 0) +
      .2 * (_families[_family(goal)]?.combination ?? 0);

  void finishAttempt({required bool won, required Map<Tile, int> remaining}) {
    void update(Map<Tile, _Priority> memory, Tile key, _Priority evidence) {
      final previous = memory[key];
      double revise(double? prior, double evidence) {
        final retained = (prior ?? 0) * .9;
        return retained + (1 - retained) * evidence;
      }

      memory[key] = (
        timing: revise(previous?.timing, evidence.timing),
        combination: revise(previous?.combination, evidence.combination),
      );
    }

    final shared = <Tile, _Priority>{};
    for (final entry in _attempt.entries) {
      final goal = entry.key, a = entry.value;
      final failed = !won && (remaining[goal] ?? 0) > 0;
      final evidence = (
        timing: failed && a.postponed > 0
            ? min(.6, .12 * a.postponed + (a.late ? .2 : .1))
            : won && a.early
            ? .12
            : 0.0,
        combination: failed && a.missed > 0
            ? min(.6, .15 * a.missed + .1)
            : won && a.combined
            ? .2
            : 0.0,
      );
      update(_priorities, goal, evidence);
      final family = _family(goal);
      final prior = shared[family];
      shared[family] = (
        timing: max(prior?.timing ?? 0.0, evidence.timing),
        combination: max(prior?.combination ?? 0.0, evidence.combination),
      );
    }
    shared.forEach((family, evidence) => update(_families, family, evidence));
    _attempt.clear();
    _decision = null;
    _initialMoves = null;
    _before = null;
  }

  void _review(_Decision turn, Map<Tile, int> before, Map<Tile, int> left) {
    var gained = 0;
    for (final goal in turn.goals) {
      if ((left[goal] ?? 0) < before[goal]!) gained |= turn.bits[goal]!;
    }
    for (final goal in turn.goals) {
      final bit = turn.bits[goal]!;
      if ((turn.offered | gained) & bit == 0) continue;
      final a = _attempt.putIfAbsent(goal, _AttemptGoal.new);
      if (gained & bit != 0) {
        if (turn.early) {
          a.early = true;
        } else if (!a.early) {
          a.late = true;
        }
        if (_multiple(gained)) a.combined = true;
      } else if (turn.early && (turn.chosen | turn.preparing) & bit == 0) {
        a.postponed = min(4, a.postponed + 1);
      }
      if (turn.joint & bit != 0 &&
          (gained | turn.chosen) & bit == 0 &&
          !_multiple(gained) &&
          !_multiple(turn.chosen)) {
        a.missed = min(4, a.missed + 1);
      }
    }
  }

  void accepted(
    View view,
    List<int> path,
    Map<Tile, int> left, {
    required bool followed,
  }) {
    if (followed) _decision = null;
    if (style == SearchStyle.intentions || style == SearchStyle.personal) {
      (_plan ??= _Plan()).record(view, path, left);
    }
    if (!delayedLearning) return;
    if (followed) {
      _learn(view, path);
    } else {
      _lessons.add(gesture(view, path));
      if (view.goals.entries
              .where((e) => (left[e.key] ?? 0) < e.value)
              .length >=
          2) {
        _coordinated++;
      }
    }
  }

  int _interest;
  Random _attentionDraw;
  Random _random;
  double _rust = 0;
  Set<Tile> _unfinished = const {};
  int _practisedDeals = 0;
  bool _madeProgress = false;
  late _Skill _skill = _Skill.learned(_practisedDeals, persona);

  final _lessons = <String>{};
  final _blastTargets = <Tile>{};
  String? _recent;
  int _dealsSinceLesson = 0;

  BlindPlayer fork() =>
      BlindPlayer(
          persona,
          0,
          interest: _interest,
          delayedLearning: delayedLearning,
          immediateTrumps: immediateTrumps,
          style: style,
        )
        .._coordinated = _coordinated
        .._practisedDeals = _practisedDeals
        .._madeProgress = _madeProgress
        .._priorities.addAll(_priorities)
        .._families.addAll(_families)
        .._practice.addAll(_practice)
        .._lessons.addAll(_lessons)
        .._blastTargets.addAll(_blastTargets)
        .._recent = _recent
        .._dealsSinceLesson = _dealsSinceLesson;

  void beginDeal(
    int seed, {
    int? interest,
    double rust = 0,
    bool retry = false,
    Iterable<Tile> unfinished = const [],
  }) {
    if (!(rust >= 0 && rust <= 1)) {
      throw RangeError('Rust must be between zero and one');
    }
    _decision = null;
    _initialMoves = null;
    _attempt.clear();
    _plan = null;
    _rust = rust;
    _unfinished = retry ? unfinished.toSet() : const {};
    if (!retry) {
      if (_madeProgress) _practisedDeals++;
      _madeProgress = false;
      _skill = _Skill.learned(_practisedDeals, persona);
      if (++_dealsSinceLesson > 2) _recent = null;
    }
    if (interest != null) {
      _interest = RangeError.checkValueInInterval(interest, 0, 100);
    }
    _random = Random(seed);
    _attentionDraw = Random(seed ^ 0xace);
    _before = null;
  }

  static final _grids = <(int, int), _Grid>{};
  final _practice = <Tile, int>{};
  Map<Tile, int>? _before;

  void observe(Map<Tile, int> left) {
    final before = _before;
    if (before == null) return;
    final decision = _decision;
    if (decision != null) _review(decision, before, left);
    _decision = null;
    for (final goal in before.keys) {
      if ((left[goal] ?? 0) < before[goal]!) {
        _madeProgress = true;
        _practice[goal] = min(20, (_practice[goal] ?? 0) + 1);
      }
    }
    _before = null;
  }

  void _learn(View view, List<int> hint) {
    final kind = gesture(view, hint);
    _recent = kind;
    _dealsSinceLesson = 0;
    _lessons.add(kind);
    if (kind != 'tap') return;
    const targets = {
      Tile.gold,
      Tile.tin,
      Tile.silver,
      Tile.pope,
      Tile.iron,
      Tile.stone,
    };
    for (final cell in blastEstimate(
      view,
      hint.first,
      hint.first,
      estimate: true,
    )) {
      final target = view.board[cell].goalKey;
      if (targets.contains(target)) _blastTargets.add(target);
    }
  }

  List<int>? _jump(View view, int start, int home, bool onlyMove) {
    final grid = view.size;
    final queue = [(start, <int>[])];
    final seen = {start};
    for (var i = 0; i < queue.length; i++) {
      final (from, first) = queue[i];
      for (final (dx, dy) in [(0, 1), (0, -1), (1, 0), (-1, 0)]) {
        final path = [from];
        for (var n = 1; n <= 4; n++) {
          final to = grid.cellAt(
            grid.columnOf(from) + n * dx,
            grid.rowOf(from) + n * dy,
          );
          if (to == null || grid.blocked(path.last, to)) break;
          path.add(to);
          final tile = view.board[to];
          if (to == home) {
            if (n >= 3) return first.isEmpty ? path : first;
            break;
          }
          if (to == start) continue;
          if (tile == Tile.water ||
              tile == Tile.elastic ||
              tile.isIron ||
              tile == Tile.stone ||
              tile == Tile.shield ||
              tile == Tile.mirror ||
              tile == Tile.cogwheel ||
              tile == Tile.bell ||
              grid.shutters.contains(to) ||
              grid.stains.contains(to) ||
              grid.vines.contains(to) ||
              grid.flowers.contains(to) ||
              grid.scrolls.contains(to)) {
            break;
          }
          if (n >= 3 && !grid.stains.contains(to) && seen.add(to)) {
            queue.add((to, first.isEmpty ? List.of(path) : first));
          }
          if (!(tile.pip ||
              tile.numbered ||
              tile.blankCard ||
              tile == Tile.wild)) {
            break;
          }
        }
      }
    }
    return onlyMove && queue.length > 1 ? queue[1].$2 : null;
  }

  Iterable<List<int>> _bands(View view, int start) sync* {
    for (final (end, tile) in view.board.indexed) {
      if (tile == Tile.elastic && end != start) {
        yield* _bandRoutes(view, start, end);
      }
    }
  }

  Iterable<List<int>> _bandRoutes(View view, int start, int end) sync* {
    final grid = view.size;

    bool covered(int cell) =>
        grid.stains.contains(cell) ||
        grid.vines.contains(cell) ||
        grid.flowers.contains(cell) ||
        grid.scrolls.contains(cell) ||
        grid.shutters.contains(cell);
    if (covered(start)) return;
    final dx = grid.columnOf(end) - grid.columnOf(start);
    final dy = grid.rowOf(end) - grid.rowOf(start);
    final across = List.filled(dx.abs(), dx.sign);
    final down = List.filled(dy.abs(), dy.sign * grid.columns);
    for (final steps in [
      [...across, ...down],
      if (dx != 0 && dy != 0) [...down, ...across],
    ]) {
      final path = [start];
      for (final step in steps) {
        path.add(path.last + step);
      }
      if (path.skip(1).indexed.every((entry) {
        final (i, cell) = entry;
        final t = view.board[cell];
        return !grid.blocked(path[i], cell) &&
            !covered(cell) &&
            (cell == end ||
                t.pip ||
                t.numbered ||
                t.blankCard ||
                t == Tile.wild ||
                t.trump);
      })) {
        yield path;
      }
    }
  }

  List<int>? _escort(
    View view,
    RouteDistances distances,
    int start,
    int home,
    bool flight,
    bool elements,
    bool pair, {
    bool magpie = false,
    bool moth = false,
    bool squirrel = false,
    bool lion = false,
    bool onlyMove = false,
  }) {
    final grid = view.size;
    final board = view.board;
    int distance(int a, int b) =>
        distances.distance(a, b, direct: flight || lion);
    final urgent =
        onlyMove || view.goals.isEmpty || view.moves <= distance(start, home);
    if (!urgent && _random.nextDouble() > _skill.attention) return null;
    if (lion) return _jump(view, start, home, onlyMove);
    List<int>? best;
    var score = urgent ? double.negativeInfinity : 0.0;
    void search(List<int> path, int target, Tile? first, bool flew) {
      final last = path.last;
      for (final next in distances.neighbours(last)) {
        if (path.contains(next) ||
            grid.blocked(last, next) ||
            grid.scrolls.contains(next) ||
            grid.shutters.contains(next) ||
            grid.flowers.contains(next) ||
            grid.vines.contains(next) ||
            grid.stains.contains(next)) {
          continue;
        }
        if (squirrel &&
            path.length > 1 &&
            next - last != path[1] - path.first) {
          continue;
        }
        if (next == target) {
          if (first != null || path.length == 1) {
            best = [...path, next];
            score = double.infinity;
            return;
          }
          continue;
        }
        if (path.length > _skill.depth) continue;
        final tile = board[next];
        if (magpie && tile != Tile.coin) continue;
        if (flight &&
            !flew &&
            (tile == Tile.water || tile.isIron || tile == Tile.stone)) {
          search([...path, next], target, first, true);
          continue;
        }
        if (moth
            ? !tile.pip || tile == board[last]
            : first == null
            ? !(tile.pip || elements && tile.traceableElement)
            : !(first.tracesWith(tile) ||
                  (first.pip || first.traceableElement) && tile == Tile.wild ||
                  first.traceableElement &&
                      tile.traceableElement &&
                      view.sparks)) {
          continue;
        }
        final route = [...path, next];
        final gain = distance(path.first, target) - distance(next, target);
        final value =
            gain +
            (grid.gilding &&
                    route.any(
                      (i) =>
                          grid.gilded.contains(i) ||
                          grid.neighbours(i).any(grid.gilded.contains),
                    )
                ? route.where((i) => !grid.gilded.contains(i)).length
                : 0) +
            (view.goals.containsKey(tile.goalKey) ? .6 : 0) +
            _random.nextDouble();
        if (value > score && tile.hits <= 1) {
          score = value;
          best = route;
        }
        search(route, target, first ?? tile, flew);
        if (score.isInfinite && best != null) return;
      }
    }

    search([start], home, null, false);
    if (pair && score != double.infinity) search([home], start, null, false);
    if (!score.isInfinite && !squirrel && !moth) {
      return distances.matchingPath(start, home) ?? best;
    }
    return best;
  }

  Iterable<List<int>> _trumpActions(View view) sync* {
    final board = view.board;
    for (final (i, tile) in board.indexed) {
      if (!tile.trump) continue;
      if (tile == Tile.pope) {
        for (final (j, card) in board.indexed) {
          if (card.numbered &&
              blastEstimate(view, j, j, estimate: true).contains(i)) {
            yield [j];
          }
        }
      } else if (tile == Tile.lovers) {
        if (view.size.enclosed(i)) continue;
        for (final (j, card) in board.indexed) {
          if (card.numbered && !view.size.enclosed(j)) yield [i, j];
        }
      } else if (tile == Tile.wheel) {
        yield [i, i];
        yield [i, i, i];
      } else {
        yield [i];
      }
    }
  }

  List<int>? choose(
    View view, {
    bool allowOptionalPowers = false,
    bool magpie = false,
    bool moth = false,
    bool squirrel = false,
    bool lion = false,
    List<Escort> escorts = const [],
    List<List<int>> rejected = const [],
    List<List<int>>? considered,
    Map<String, Candidate>? candidates,
  }) {
    candidates?.clear();
    final p = _skill, board = view.board, size = view.size;
    _before = view.goals;
    _decision = null;
    bool usesPower(List<int> path) =>
        !immediateTrumps &&
        !allowOptionalPowers &&
        (board[path.first].trump ||
            board[path.last].trump &&
                (lion && path.first == escorts.firstOrNull?.start ||
                    board[path.last] == Tile.lovers));
    final suggested = view.hint;
    final eligible =
        suggested != null &&
        rejected.isEmpty &&
        (!view.optional || !usesPower(suggested));
    if (eligible && !delayedLearning) {
      _learn(view, suggested);
    }
    if (immediateTrumps && (suggested == null || view.optional)) {
      for (final path in _trumpActions(view)) {
        if (rejected.any(
          (r) =>
              r.length == path.length &&
              path.indexed.every((pair) => r[pair.$1] == pair.$2),
        )) {
          continue;
        }
        considered?.add(path);
        return path;
      }
    }
    if (eligible &&
        (!view.optional || _random.nextDouble() < .85 - .4 * p.planning)) {
      return view.hint;
    }
    final personal =
        style == SearchStyle.personal &&
            escorts.isEmpty &&
            ChoiceProfile.supports(view)
        ? (candidates ?? <String, Candidate>{})
        : null;
    final grid = _grids.putIfAbsent((
      size.columns,
      size.rows,
    ), () => _Grid(size));
    final growth =
        view.moves > 1 && (size.stains.isNotEmpty || size.vines.isNotEmpty)
        ? GrowthPressure(size)
        : null;
    final beads = mercurySources(view);
    final prevention = growth == null ? 0.0 : growth.credit(view);
    final belowLead = <int>{};
    if (view.goals.containsKey(Tile.lead)) {
      for (final (cell, tile) in board.indexed) {
        if (tile != Tile.lead) continue;
        for (var i = cell + size.columns; i < board.length; i += size.columns) {
          belowLead.add(i);
        }
      }
    }
    late final distances = RouteDistances(size, board, diagonal: magpie);
    final access =
        magpie && view.goals.isEmpty && escorts.isNotEmpty && view.moves > 1
        ? [
            for (final cell in [escorts.first.start, escorts.first.home])
              distances
                  .neighbours(cell)
                  .where(
                    (i) => !size.blocked(cell, i) && board[i] != Tile.water,
                  )
                  .toSet(),
          ]
        : const <Set<int>>[];
    final goals = view.goals.keys.toList()..shuffle(_random);
    if (_unfinished.isNotEmpty) {
      goals.sort(
        (a, b) =>
            (_unfinished.contains(b) ? 1 : 0) -
            (_unfinished.contains(a) ? 1 : 0),
      );
    }
    final planning = p.planning * (1 - .8 * _rust);
    final target = _plan?.goal;
    if (target != null && goals.remove(target)) goals.insert(0, target);
    final noticed = delayedLearning
        ? goals
              .where((goal) => _attentionDraw.nextDouble() <= recognition(goal))
              .toList()
        : goals;
    final focus = noticed
        .take(
          goals.length <= 2
              ? 2
              : max(1, ((p.focus + focusBonus) * (1 - .85 * _rust)).round()),
        )
        .toSet();
    final attention = min(
      1.0,
      p.attention + (_practice[goals.firstOrNull] ?? 0) * .003,
    );
    final depth = personal == null ? p.depth : 10;
    final recall = attention * (1 - .7 * _rust);
    final seeDiamond =
        _random.nextDouble() <
        (_lessons.contains('diamond')
            ? max(attention * attention, recall)
            : attention * attention);
    final capacity = p.capacity;
    final limit = min(
      capacity,
      (5 + (capacity - 5) * pow(1 - _rust, 2)).round(),
    );
    final samples = <_Sample>[];
    _Sample? retained, urgent;
    final interested =
        _interest > 0 && _attentionDraw.nextDouble() < _interest / 100;
    _Sample? remembered;
    final recallLesson = _lessons.isNotEmpty && _random.nextDouble() < recall;
    var rememberedPriority = 0, matches = 0;
    var priority = 0;
    var seen = 0;
    final lapse = _random.nextDouble() < p.lapse + .14 * _rust;
    _initialMoves ??= view.moves;
    final decision = _Decision(
      noticed,
      view.moves * 2 > _initialMoves!,
      this,
      planning,
    );
    final personalGoals = personal == null ? null : <List<int>, int>{};
    double best = -1;
    List<int>? choice;
    final counts = List.filled(Tile.values.length, 0);
    bool markedSide(int from, int to) {
      final side = size.facing[to];
      if (side == null || board[to] == Tile.mirror) return false;
      return const [(0, -1), (1, 0), (0, 1), (-1, 0)][side] ==
          (
            size.columnOf(from) - size.columnOf(to),
            size.rowOf(from) - size.rowOf(to),
          );
    }

    final rejectedEnds = <int>{};
    for (final path in rejected) {
      if (path.length >= 3 &&
          board[path.first].pip &&
          !board[path.last].pip &&
          !board[path.last].blankCard &&
          !board[path.last].trump) {
        rejectedEnds.add(path.last);
      }
    }

    void consider(
      List<int> path,
      Iterable<int> hits, {
      double setup = 0,
      List<int>? perimeter,
      bool diamond = false,
      bool demonstrated = false,
      int challenge = 0,
      double travel = 0,
    }) {
      if (usesPower(path)) return;
      if (perimeter == null &&
          path.length >= 3 &&
          board[path.first].pip &&
          rejectedEnds.contains(path.last)) {
        return;
      }
      if (rejected.any(
        (r) =>
            r.length == path.length &&
            path.indexed.every((pair) => r[pair.$1] == pair.$2),
      )) {
        return;
      }
      if (personal != null) {
        personal.putIfAbsent(ChoiceProfile.key(view, path), () {
          final copy = path.toList();
          var mask = 0;
          for (final i in hits) {
            mask |= decision.bits[board[i].goalKey] ?? 0;
          }
          personalGoals![copy] = mask;
          decision.notice(mask);
          return (
            path: copy,
            features: ChoiceProfile._features(
              view,
              path,
              hits,
              perimeter,
              _plan,
            ),
          );
        });
        return;
      }
      final shape = perimeter != null;
      final advanced =
          challenge > 0 ||
          board[path.first].numbered ||
          board[path.last].blankCard ||
          path.length == 1 ||
          path.length > 5 && !shape;
      final revisit =
          _unfinished.isNotEmpty &&
          !lapse &&
          hits.any(
            (i) =>
                _unfinished.contains(board[i].goalKey) ||
                _unfinished.contains(Tile.scroll) && size.scrolls.contains(i) ||
                _unfinished.contains(Tile.shutter) &&
                    size.shutters.contains(i) ||
                _unfinished.contains(Tile.flower) && size.flowers.contains(i) ||
                _unfinished.contains(Tile.vine) && size.vines.contains(i) ||
                _unfinished.contains(Tile.ink) && size.stains.contains(i),
          );
      final expires =
          size.halfOpenScrolls.isNotEmpty &&
          size.halfOpenScrolls.any(hits.contains);
      var preference = 0.0;
      if (style != SearchStyle.standard && !lapse) {
        final piece = board[path.first];
        final planned = _plan?.card;
        if (shape && !diamond) {
          if (perimeter.length == 4) {
            preference = 1.65;
            if (_plan?.square == (corner: path.first, suit: piece)) {
              preference += 1.6;
            }
          } else {
            preference = -min(1.6, (perimeter.length - 4) * .18);
          }
        } else if (path.length == 1 && piece.numbered) {
          if (planned ==
              (cell: path.first, suit: piece.cardSuit, rank: piece.rank)) {
            preference += 2.4;
          }
          for (final i in hits) {
            if (i == path.first || !board[i].numbered) continue;
            preference += .45 + .09 * board[i].rank;
          }
        } else if (piece.pip && view.moves > 1 && path.length >= 2) {
          if (board[path.last] == Tile.blank && path.length >= 3) {
            final cell = _Plan.landing(view, path);
            if (cell != null) {
              final rank = path.length - 1;
              final card = Tile.values
                  .where(
                    (t) => t.numbered && t.cardSuit == piece && t.rank == rank,
                  )
                  .firstOrNull;
              if (card != null) {
                final shot = blastEstimate(
                  view,
                  cell,
                  cell,
                  estimate: true,
                  projected: card,
                );
                if (shot.any(
                  (i) =>
                      i != cell &&
                      !path.contains(i) &&
                      (board[i].numbered ||
                          focus.contains(board[i].goalKey) ||
                          size.scrolls.contains(i) ||
                          size.shutters.contains(i)),
                )) {
                  preference += 1;
                }
              }
            }
          } else if (path.length <= 4 && path.every((i) => board[i] == piece)) {
            final square = _Plan.prepare(view, path);
            if (square != null) {
              preference += focus.contains(square.suit) ? 2.3 : 1.55;
            }
          }
        }
        if (target != null && hits.any((i) => board[i].goalKey == target)) {
          preference += .5;
        }
      }
      final noticed =
          preference >= 1.5 ||
          travel > 0 ||
          (!diamond || seeDiamond) &&
              _random.nextDouble() <
                  (revisit || expires ? 1 - pow(1 - attention, 2) : attention) *
                      (1 - _rust * (advanced ? .70 : .20));
      final slot = noticed
          ? (++seen <= limit ? seen - 1 : _random.nextInt(seen))
          : 0;
      final retain = interested && noticed && !lapse && challenge > priority;
      final kind = recallLesson && noticed && !lapse
          ? gesture(view, path)
          : null;
      final familiar = kind != null && _lessons.contains(kind);
      var remember = false;
      if (familiar) {
        final target = board[path.first];
        final relevant =
            target.traceableElement && focus.contains(target.goalKey);
        final weight = kind == _recent || demonstrated
            ? 3
            : relevant
            ? 2
            : 1;
        if (weight > rememberedPriority) {
          rememberedPriority = weight;
          matches = 0;
        }
        if (weight == rememberedPriority) {
          remember = ++matches == 1 || _random.nextInt(matches) == 0;
        }
      }
      if (!noticed && samples.isNotEmpty) return;
      final cascade = hits.any(
        (i) =>
            _reactive(board[i]) ||
            size.scrollDirections.containsKey(i) ||
            size.flowers.contains(i) ||
            size.bellMarks.containsKey(i) ||
            board[i].numbered && i != path.first,
      );
      final affected = cascade ? reactionEstimate(view, hits) : hits.toSet();
      final freshGold = size.gilding && view.goals.containsKey(Tile.gilding)
          ? gildingEstimate(view, path, affected, perimeter: perimeter).length
          : 0;
      final pressing =
          noticed &&
          !lapse &&
          (preference > 0 ||
              travel > 0 ||
              freshGold > 0 ||
              size.canalGates.any(affected.contains) ||
              size.flowers.any(affected.contains) ||
              size.shutters.any(affected.contains) ||
              size.scrolls.any(affected.contains) ||
              size.vines.any(affected.contains) ||
              size.stains.any(affected.contains) ||
              affected.any(
                (i) =>
                    size.facing.containsKey(i) ||
                    focus.contains(Tile.lead) &&
                        (board[i] == Tile.lead || belowLead.contains(i)) ||
                    board[i] == Tile.stone ||
                    board[i].isIron,
              ));
      if (slot >= limit && !retain && !remember && !pressing) return;
      var value = travel;
      if (travel == 0 && access.isNotEmpty) {
        for (final cells in access) {
          if (cells.any(affected.contains)) value += 4;
        }
      }
      final forecast =
          cascade &&
              noticed &&
              !lapse &&
              affected.any(
                (i) =>
                    size.flowers.contains(i) ||
                    size.bellMarks.containsKey(i) ||
                    board[i].numbered && i != path.first,
              )
          ? _project(view, path, affected, perimeter, _waveLimit)
          : null;
      double volume = forecast?.volume ?? 0;
      if (forecast != null) value += forecast.value(focus);
      if (size.scrolls.isNotEmpty) {
        if (forecast == null) {
          value +=
              size.scrolls.where(affected.contains).length * 4 +
              size.halfOpenScrolls.where(affected.contains).length * 8;
        }
        for (final piece in size.underScrolls.entries) {
          if (affected.contains(piece.key) &&
              focus.contains(piece.value.goalKey)) {
            value += 1;
          }
        }
      }
      if (forecast == null && size.shutters.isNotEmpty) {
        for (final cell in size.shutters.where(affected.contains)) {
          value += size.openShutters.contains(cell)
              ? 8
              : focus.contains(Tile.shutter)
              ? 4
              : 3;
        }
      }
      if (size.canalGates.isNotEmpty && focus.contains(Tile.canal)) {
        value += 4 * size.canalGates.where(affected.contains).length;
      }
      if (forecast == null && freshGold > 0) {
        value += freshGold * (focus.contains(Tile.gilding) ? 1.7 : .8);
      }
      if (forecast == null) {
        for (final i in affected) {
          if (size.facing.containsKey(i) ||
              board[i] == Tile.stone ||
              board[i].isIron) {
            value += 3;
          }
          if (size.vines.contains(i) || size.stains.contains(i)) value += 4;
        }
      }
      if (beads.isNotEmpty && affected.containsAll(beads)) {
        value += 4 * .25;
      }
      if (growth != null) {
        value += growth.prevented(affected) * prevention;
      }
      if (focus.contains(Tile.fence) ||
          focus.contains(Tile.vine) ||
          focus.contains(Tile.ink)) {
        bool clears(int i) =>
            affected.contains(i) && size.durability(i, board[i]) == 1;
        if (focus.contains(Tile.fence)) {
          value += size.fences
              .where((e) => clears(e.$1) || clears(e.$2))
              .length;
        }
        if (forecast == null && focus.contains(Tile.vine)) {
          value += size.vines
              .where((i) => affected.contains(i) && !size.stains.contains(i))
              .length;
        }
        if (forecast == null && focus.contains(Tile.ink)) {
          value += size.stains.where(affected.contains).length;
        }
      }
      var mask = 0, openings = 0;
      final compare = noticed && !lapse;
      if (compare) {
        if (forecast != null) {
          for (final e in forecast.gains.entries) {
            if (e.value >= .5) mask |= decision.bits[e.key] ?? 0;
          }
          if (view.moves > 1) {
            for (final e in forecast.partial.entries) {
              if ((e.key == Tile.scroll || e.key == Tile.shutter) &&
                  e.value >= .5) {
                openings |= decision.bits[e.key] ?? 0;
              }
            }
          }
        } else if (freshGold > 0) {
          mask |= decision.bits[Tile.gilding] ?? 0;
        }
        if (size.canalGates.any(affected.contains)) {
          mask |= decision.bits[Tile.canal] ?? 0;
        }
        if (decision.bits.containsKey(Tile.fence)) {
          bool clears(int i) =>
              affected.contains(i) && size.durability(i, board[i]) == 1;
          if (size.fences.any((e) => clears(e.$1) || clears(e.$2))) {
            mask |= decision.bits[Tile.fence]!;
          }
        }
      }
      for (final i in affected) {
        final t = board[i];
        if (t == Tile.water) {
          if (!compare || forecast != null) continue;
          final goal = size.stains.contains(i)
              ? Tile.ink
              : size.vines.contains(i)
              ? Tile.vine
              : size.flowers.contains(i)
              ? Tile.flower
              : size.scrolls.contains(i)
              ? Tile.scroll
              : size.shutters.contains(i)
              ? Tile.shutter
              : null;
          if (goal == null) continue;
          final bit = decision.bits[goal] ?? 0;
          if (goal == Tile.scroll && !size.halfOpenScrolls.contains(i) ||
              goal == Tile.shutter && !size.openShutters.contains(i)) {
            if (view.moves > 1) openings |= bit;
          } else {
            mask |= bit;
          }
          continue;
        }
        if (t == Tile.gold && focus.contains(Tile.nugget)) {
          value += board[path.first].rank >= 8
              ? 2
              : board[path.first].rank >= 5
              ? 1.5
              : 1;
        }
        if (belowLead.contains(i)) value += .5;
        if (forecast != null) continue;
        volume++;
        final key = t == Tile.wild ? board[path.first].base : t.goalKey;
        if (compare) mask |= decision.bits[key] ?? 0;
        if (!focus.contains(key) || counts[key.index]++ >= view.goals[key]!) {
          continue;
        }
        value += 1 / size.durability(i, t);
      }
      for (final g in focus) {
        counts[g.index] = 0;
      }
      var personalBias = 0.0;
      if (style == SearchStyle.personal && noticed && !lapse) {
        if (shape) {
          if (view.goals.containsKey(Tile.gilding)) personalBias = -.85;
        } else if (path.length == 1 && board[path.first].numbered) {
          personalBias = .55;
        } else if (path.length == 3 &&
            !board[path.last].blankCard &&
            (board[path.first].pip || board[path.first].grain) &&
            gesture(view, path) != 'spark') {
          personalBias = view.goals.containsKey(Tile.scroll) ? .55 : .3;
        }
      }
      final score = noticed
          ? 1 +
                (lapse
                    ? _random.nextDouble()
                    : preference +
                          personalBias +
                          decision.bonus(mask, openings) +
                          sqrt(value) +
                          volume * .035 +
                          setup * (view.moves > 1 ? planning : 0) +
                          (shape ? .2 : 0) +
                          (demonstrated && familiar ? .35 : 0) +
                          _random.nextDouble() * (1.25 - attention))
          : _random.nextDouble();
      if (noticed) {
        final entry = (
          path: List<int>.of(path),
          score: score,
          goals: mask,
          openings: openings,
        );
        if (pressing && (urgent == null || urgent!.score < score)) {
          urgent = entry;
        }
        if (remember) remembered = entry;
        if (retain) {
          retained = entry;
          priority = challenge;
        }
        if (slot >= limit) return;
        if (slot < samples.length) {
          samples[slot] = entry;
        } else {
          samples.add(entry);
        }
      } else if (score > best) {
        best = score;
        choice = List.of(path);
      }
    }

    for (final shape in grid.shapes) {
      if (shape.diamond && !view.diamonds) continue;
      final c = shape.corners;
      var start = 0;
      while (start < 4 && board[c[start]] == Tile.wild) {
        start++;
      }
      if (start == 4) continue;
      final t = board[c[start]];
      if (!t.pip && !t.traceableElement) continue;
      var match = true;
      for (final j in c) {
        if (!t.tracesWith(board[j]) && board[j] != Tile.wild) {
          match = false;
          break;
        }
      }
      if (!match ||
          size.crossesFence(c) ||
          shape.edge.any(
            (j) =>
                board[j] == Tile.water ||
                board[j] == Tile.bell ||
                board[j] == Tile.elastic ||
                board[j] == Tile.stone ||
                board[j] == Tile.mirror ||
                board[j] == Tile.shield ||
                board[j] == Tile.cogwheel ||
                board[j].isIron,
          )) {
        continue;
      }
      final path = [...c.skip(start), ...c.take(start), c[start]];
      final hits = shapeHits(view, c, t, diamond: shape.diamond);
      consider(path, hits, perimeter: shape.edge, diamond: shape.diamond);
    }
    final w = size.columns;
    void considerCard(int origin, int i) {
      final hits = blastEstimate(
        view,
        origin,
        i,
        estimate: planning > 0 || recallLesson && _lessons.contains('tap'),
      );
      final demonstrated =
          _blastTargets.isNotEmpty &&
          hits.any((j) => _blastTargets.contains(board[j].goalKey));
      final chained = hits.where((j) => j != i && board[j].numbered).length;
      consider(
        origin == i ? [i] : [origin, i],
        hits,
        demonstrated: demonstrated,
        setup: chained * .3,
        challenge: origin != i || chained > 0 ? 1 : 0,
      );
    }

    for (var i = 0; i < board.length; i++) {
      final t = board[i];
      if (t.numbered) {
        considerCard(i, i);
      } else if (t == Tile.antimony || t.popess) {
        consider([i], blastEstimate(view, i, i, estimate: true));
      } else if (t == Tile.elastic) {
        for (final path in _bands(view, i)) {
          consider(path, path.skip(1), challenge: 1);
        }
      } else if (t == Tile.strength) {
        consider(
          [i],
          [
            for (var x = -2; x <= 2; x++)
              for (var y = -2; y <= 2; y++)
                if (x.abs() + y.abs() < 4) ?size.cellAt(i % w + x, i ~/ w + y),
          ],
        );
      } else if (t == Tile.wheel) {
        consider([i, i], const [], setup: 1, challenge: 1);
        consider([i, i, i], const [], setup: 1, challenge: 1);
      } else if (t == Tile.hermit) {
        final isolated = [
          for (final (j, piece) in board.indexed)
            if (piece.pip &&
                !view.anchored.contains(j) &&
                !grid.near[j].any((k) => board[k] == piece))
              j,
        ];
        if (isolated.isNotEmpty) consider([i], isolated);
      } else if (t == Tile.justice) {
        final targets = board
            .where((card) => card.numbered && card.rank < view.rank)
            .length;
        if (targets > 0) consider([i], const [], setup: targets * .6);
      } else if (t == Tile.chariot) {
        final exposed = [
          for (final (j, piece) in board.indexed)
            if (piece.purifiable) j,
        ];
        consider([i], exposed);
      } else if (t == Tile.lovers && !view.size.enclosed(i)) {
        for (var j = 0; j < board.length; j++) {
          if (board[j].numbered && !view.size.enclosed(j)) considerCard(i, j);
        }
      } else if (t == Tile.emperor) {
        final cards = [
          for (final (j, tile) in board.indexed)
            if (tile.numbered) j,
        ];
        if (cards.isNotEmpty) {
          consider([i], cards, setup: 2 + cards.length.toDouble());
        }
      } else if (t == Tile.fool || t == Tile.empress || t == Tile.magician) {
        consider([i], [], setup: t == Tile.fool ? .25 : .8);
      }
      if (!t.pip && !t.traceableElement) continue;
      final path = [i];
      var scans = 0;
      void trace() {
        if (++scans > depth * 3) return;
        for (final j in grid.near[path.last]) {
          if (path.contains(j) || size.blocked(path.last, j)) continue;
          if (size.stains.contains(j) ||
              size.vines.contains(j) ||
              size.flowers.contains(j) ||
              size.scrolls.contains(j) ||
              size.shutters.contains(j)) {
            if (t.pip && path.length >= 2) consider([...path, j], [...path, j]);
            continue;
          }
          final next = board[j];
          if (t.pip &&
              next.acceptsTrace(t) &&
              path.length >= 2 &&
              path.length <= view.rank) {
            consider([...path, j], path, setup: .25);
          } else if (path.length >= 2 &&
              t.pip &&
              (next == Tile.bell ||
                  next.pipTarget ||
                  markedSide(path.last, j))) {
            consider([...path, j], [...path, j]);
          } else if (t.pip && next == Tile.mirror && path.length >= 2) {
            consider([...path, j], [...path, j], setup: .4);
          } else if (path.length < depth &&
              (t.tracesWith(next) ||
                  next == Tile.wild ||
                  view.sparks && t.traceableElement && next.traceableElement)) {
            path.add(j);
            var setup = 0.0;
            if (planning >= .75 && view.moves > 1) {
              for (final k in path) {
                if (k >= w &&
                    k + w < board.length &&
                    !view.anchored.contains(k - w) &&
                    !view.size.enclosed(k - w) &&
                    !path.contains(k - w) &&
                    !path.contains(k + w) &&
                    board[k - w].pip &&
                    board[k - w] == board[k + w] &&
                    focus.contains(board[k - w])) {
                  setup += .45;
                }
              }
            }
            final spark =
                interested &&
                view.sparks &&
                t.traceableElement &&
                path.any(
                  (cell) =>
                      board[cell].base != t.base &&
                      board[cell].traceableElement,
                );
            consider(path, path, setup: setup, challenge: spark ? 1 : 0);
            trace();
            path.removeLast();
          }
        }
      }

      trace();
    }
    List<int>? findRoute(Escort escort, {bool onlyMove = false}) => _escort(
      view,
      distances,
      escort.start,
      escort.home,
      escort.flight,
      escort.elements,
      escort.pair,
      magpie: magpie,
      moth: moth,
      squirrel: squirrel,
      lion: lion,
      onlyMove: onlyMove,
    );

    final routes = escorts.length > 1 ? <String>{} : null;
    for (final escort in escorts) {
      final route = findRoute(escort);
      if (route != null && routes != null && !routes.add(route.join(','))) {
        continue;
      }
      if (route != null && !usesPower(route)) {
        final home = route.first == escort.start ? escort.home : escort.start;
        final direct = escort.flight || lion;
        final distance = distances.distance(route.first, home, direct: direct);
        final gain =
            distance - distances.distance(route.last, home, direct: direct);
        final urgent = view.goals.isEmpty || view.moves <= distance;
        final arrived = route.last == home;
        consider(
          route,
          route.skip(1).where((i) => i != home && board[i] != Tile.water),
          travel:
              (arrived
                  ? 4.0
                  : lion
                  ? 2.0
                  : (1.0 + gain).clamp(.5, 3.5)) *
              (urgent ? 2 : 1),
        );
      }
    }
    if (personal != null && personal.isNotEmpty) {
      considered?.addAll(personal.values.map((c) => c.path));
      var draw = _random.nextDouble();
      final skillGap =
          p.planning -
          _Skill.learned(_practisedDeals, Persona.average).planning;
      double adjust(Candidate option) {
        final path = option.path;
        final first = board[path.first];
        final gain = option.features[ChoiceProfile.gainIndex];
        final setup = option.features[ChoiceProfile.setupIndex];
        final familiar = recalls(gesture(view, path));
        final relevant =
            _unfinished.isNotEmpty &&
            path.any((i) => _unfinished.contains(board[i].goalKey));
        return decision.bonus(personalGoals![path]!) +
            skillGap *
                (gain +
                    setup +
                    option.features[ChoiceProfile.completionIndex]) +
            (relevant ? .5 : 0) +
            (interested &&
                    (first.numbered ||
                        board[path.last].blankCard ||
                        path.first == path.last)
                ? .5
                : 0) -
            (delayedLearning && !familiar
                ? 1 - recognition(first.goalKey)
                : 0) -
            _rust *
                (gain + setup + (first.numbered || path.length > 3 ? 1 : 0));
      }

      final modify =
          _priorities.isNotEmpty ||
          skillGap != 0 ||
          _rust != 0 ||
          _unfinished.isNotEmpty ||
          delayedLearning ||
          interested;
      final chances = ChoiceProfile.probabilities(
        personal,
        ChoiceProfile.weights,
        modify ? adjust : null,
      );
      var selected = personal.values.last.path;
      for (final e in chances.entries) {
        draw -= e.value;
        if (draw <= 0) {
          selected = personal[e.key]!.path;
          break;
        }
      }
      decision.chosen = personalGoals![selected]!;
      _decision = decision;
      return selected;
    }
    if (remembered != null && !samples.contains(remembered)) {
      samples.last = remembered!;
    }
    if (retained != null && !samples.contains(retained)) {
      samples[0] = retained!;
    }
    if (urgent != null && samples.isNotEmpty && !samples.contains(urgent)) {
      var weakest = 0;
      for (var i = 1; i < samples.length; i++) {
        if (samples[i].score < samples[weakest].score) weakest = i;
      }
      if (urgent!.score > samples[weakest].score) samples[weakest] = urgent!;
    }
    considered?.addAll(samples.map((sample) => sample.path));
    if (rejected.isNotEmpty) {
      final tried = {for (final path in rejected) path.last};
      if (samples.any((sample) => !tried.contains(sample.path.last))) {
        samples.removeWhere((sample) => tried.contains(sample.path.last));
        choice = null;
        best = double.negativeInfinity;
      }
    }
    var openings = 0, chosenOpenings = 0;
    for (final sample in samples) {
      decision.notice(sample.goals);
      openings |= sample.openings;
      if (sample.score > best) {
        decision.chosen = sample.goals;
        chosenOpenings = sample.openings;
        best = sample.score;
        choice = sample.path;
      }
    }
    if (!lapse && samples.isNotEmpty) {
      decision.preparing = chosenOpenings & ~decision.offered;
      decision.offered |= openings;
      _decision = decision;
    }
    if (choice == null) {
      for (final escort in escorts) {
        final fallback = findRoute(escort, onlyMove: true);
        if (fallback == null ||
            usesPower(fallback) ||
            rejected.any(
              (r) =>
                  r.length == fallback.length &&
                  r.indexed.every((e) => fallback[e.$1] == e.$2),
            )) {
          continue;
        }
        considered?.add(fallback);
        return fallback;
      }
    }
    return choice;
  }
}

int echoAllowance(int marks, {bool doubled = false}) =>
    marks + (doubled && marks > 1 ? marks - 1 : 0);

const _waveLimit = 8;
const _outcomeLimit = 8;

final class _Outcomes {
  _Outcomes(this.index) : sample = index;
  final int sample;
  int index;
  int width = _outcomeLimit;
  double weight = 1;
  int draw = 0;
  bool bounded = false;

  double fraction() {
    final phase = width == 1
        ? (sample + .5) / _outcomeLimit
        : (index + .5) / width;
    weight /= width;
    width = 1;
    return (phase + draw++ * .61803398875) % 1;
  }

  int pick(int count) => count == 1 ? 0 : (fraction() * count).floor();

  bool branch(double chance) {
    if (chance == 1) return true;
    if (chance == 0) return false;
    if (width == 1) return fraction() < chance;
    final left = width ~/ 2;
    if (index < left) {
      width = left;
      weight *= chance;
      return true;
    }
    index -= left;
    width -= left;
    weight *= 1 - chance;
    return false;
  }
}

List<int> _seeds(
  View v,
  int source,
  Set<int> used,
  Set<int> struck,
  _Outcomes rolls,
) {
  final s = v.size;
  final obstacles = <int>[], elements = <int>[], cards = <int>[];
  for (final (i, t) in v.board.indexed) {
    if (used.contains(i) || s.occupied.contains(i) || s.flowers.contains(i)) {
      continue;
    }
    if (s.surface(i)) {
      if (!s.scrolls.contains(i) || !struck.contains(i)) obstacles.add(i);
    } else if (t == Tile.mirror) {
      continue;
    } else if (s.facing[i] case final side?) {
      final dx = (s.columnOf(source) - s.columnOf(i)).sign;
      final dy = (s.rowOf(source) - s.rowOf(i)).sign;
      if (const [(0, -1), (1, 0), (0, 1), (-1, 0)][side] == (dx, dy)) {
        obstacles.add(i);
      }
    } else if (t.isIron || t == Tile.stone || t == Tile.bell) {
      obstacles.add(i);
    } else if (t.purifiable) {
      if (v.goals.containsKey(t == Tile.gold ? Tile.nugget : t.goalKey)) {
        elements.add(i);
      }
    } else if (t.pip || t.numbered || t == Tile.wild) {
      cards.add(i);
    }
  }
  final selected = <int>[];
  for (final group in [obstacles, elements, cards]) {
    final multi = <int>[];
    final single = <int>[];
    for (final i in group) {
      (s.durability(i, v.board[i]) > 1 ? multi : single).add(i);
    }
    if (selected.length + 2 * multi.length + single.length <= 3) {
      selected.addAll([...multi, ...multi, ...single]);
      if (selected.length == 3) break;
      continue;
    }
    while (selected.length < 3 && (multi.isNotEmpty || single.isNotEmpty)) {
      final weighted = 5 * multi.length;
      final repeatable = rolls.branch(
        weighted / (weighted + 4 * single.length),
      );
      final pool = repeatable ? multi : single;
      final equivalent =
          pool.every((i) => s.vines.contains(i)) ||
          pool.every((i) => s.stains.contains(i));
      final pos = equivalent
          ? rolls.index % pool.length
          : rolls.pick(pool.length);
      final i = pool[pos];
      if (!repeatable || selected.contains(i)) pool.removeAt(pos);
      selected.add(i);
    }
  }
  return selected;
}

List<int> _echoes(
  View v,
  Set<int> excluded,
  Set<int> doubleSeeds,
  int limit,
  _Outcomes rolls,
) {
  final candidates = <int>[], pips = <int>[];
  final board = v.board, s = v.size;
  for (final (i, t) in board.indexed) {
    if (excluded.contains(i) || s.surface(i) || s.occupied.contains(i)) {
      continue;
    }
    if (t.numbered || _reactive(t)) candidates.add(i);
    if (t.pip) pips.add(i);
  }
  if (candidates.isEmpty) {
    if (!s.gilding &&
        !v.goals.keys.any((t) => t.pip) &&
        !excluded.any((i) => board[i].numbered || _reactive(board[i]))) {
      return pips.take(limit).toList();
    }
    return [
      for (var n = 0; n < limit && pips.isNotEmpty; n++)
        pips.removeAt(rolls.pick(pips.length)),
    ];
  }
  if (candidates.length <= limit) return candidates;
  final quotas = Map.of(v.goals);
  for (final i in excluded) {
    final key = board[i].goalKey;
    if (quotas.containsKey(key) &&
        board[i].hits == 1 &&
        (s.wallStrength[i] ?? 1) == 1) {
      final hits = board[i] == Tile.bell && doubleSeeds.contains(i) ? 2 : 1;
      quotas[key] = quotas[key]! - hits;
    }
  }
  final effects = [
    for (final i in candidates)
      reactionEstimate(
            v,
            board[i].numbered ? blastEstimate(v, i, i, estimate: true) : [i],
          )
          .where(
            (j) =>
                (!excluded.contains(j) || board[j] == Tile.bell) &&
                (quotas[board[j].goalKey] ?? 0) > 0 &&
                board[j].hits == 1 &&
                (s.wallStrength[j] ?? 1) == 1,
          )
          .toList(),
  ];
  final used = List.filled(board.length, 0);
  final group = <int>[];
  var best = <int>[], score = -1, visits = 0;
  void search(int start, int gain) {
    if (group.length == limit) {
      if (gain > score) {
        best = group.toList();
        score = gain;
      }
      return;
    }
    for (var n = start; n <= candidates.length - limit + group.length; n++) {
      if (++visits > 4096) {
        rolls.bounded = true;
        return;
      }
      var next = gain;
      for (final i in effects[n]) {
        if (used[i]++ == 0) {
          final key = board[i].goalKey;
          if (quotas[key]! > 0) next++;
          quotas[key] = quotas[key]! - 1;
        }
      }
      group.add(candidates[n]);
      search(n + 1, next);
      group.removeLast();
      for (final i in effects[n]) {
        if (--used[i] == 0) {
          final key = board[i].goalKey;
          quotas[key] = quotas[key]! + 1;
        }
      }
    }
  }

  search(0, 0);
  return best;
}

final class CascadeEstimate {
  final gains = <Tile, double>{};
  final partial = <Tile, double>{};
  final echoes = <int, double>{};
  final firstImpact = <int>{};
  double volume = 0;
  double truncated = 0;
  int waves = 0;

  double value(Set<Tile> focus) {
    var total = 0.0;
    for (final e in gains.entries) {
      final focused = focus.contains(e.key);
      total +=
          e.value *
          switch (e.key) {
            Tile.flower => 4,
            Tile.scroll => 12,
            Tile.shutter => 8,
            Tile.gilding => focused ? 1.7 : .8,
            Tile.vine || Tile.ink => focused ? 5 : 4,
            Tile.bell => focused ? 2 : 1,
            Tile.iron ||
            Tile.stone ||
            Tile.shield ||
            Tile.cogwheel => focused ? 4 : 3,
            _ => focused ? 1 : 0,
          };
    }
    for (final e in partial.entries) {
      total +=
          e.value *
          switch (e.key) {
            Tile.scroll => 4,
            Tile.shutter => focus.contains(Tile.shutter) ? 4 : 3,
            Tile.stone || Tile.iron => 3,
            _ => focus.contains(e.key) ? 1 : 0,
          };
    }
    return total;
  }
}

CascadeEstimate cascadeEstimate(
  View view,
  List<int> path,
  Iterable<int> direct, {
  List<int>? perimeter,
  int maxWaves = _waveLimit,
}) {
  return _project(
    view,
    path,
    reactionEstimate(view, direct),
    perimeter,
    maxWaves,
  );
}

CascadeEstimate _project(
  View view,
  List<int> path,
  Set<int> first,
  List<int>? perimeter,
  int maxWaves,
) {
  final result = CascadeEstimate();
  result.firstImpact.addAll(first);
  for (var sample = 0; sample < _outcomeLimit;) {
    final rolls = _Outcomes(sample);
    final gains = <Tile, int>{};
    final partial = <Tile, double>{};
    var damaged = <int, double>{};
    final echoes = <int, int>{};
    var volume = 0;
    var current = view;
    var pending = <int>[];
    final immediate = <int>{};
    var gaps = const <int>{};
    var struck = <int>{};
    var linked = <int>{};
    void credit(Tile key, [int n = 1]) {
      final quota = view.goals[key] ?? 0;
      if (quota > 0) gains[key] = min(quota, (gains[key] ?? 0) + n);
    }

    void damage(Tile key, double n) {
      if (view.goals.containsKey(key)) partial[key] = (partial[key] ?? 0) + n;
    }

    for (var wave = 0; wave < maxWaves; wave++) {
      result.waves = max(result.waves, wave + 1);
      final s = current.size, b = current.board;
      final origin = wave == 0 ? path.first : pending.removeAt(0);
      immediate.remove(origin);
      final hits = wave == 0
          ? {...first}
          : reactionEstimate(
              current,
              b[origin].numbered
                  ? blastEstimate(current, origin, origin, estimate: true)
                  : [origin],
            );
      final doubles = <int>{};
      if (s.flowers.isNotEmpty) {
        final blossomed = <int>{};
        while (true) {
          final source = s.flowers
              .where((i) => hits.contains(i) && !blossomed.contains(i))
              .firstOrNull;
          if (source == null) break;
          blossomed.add(source);
          final seeds = _seeds(
            current,
            source,
            {...hits, ...pending},
            struck,
            rolls,
          );
          final seen = <int>{};
          for (final i in seeds) {
            if (!seen.add(i)) doubles.add(i);
          }
          hits.addAll(reactionEstimate(current, seeds));
        }
      }
      final activated = <int>{};
      for (final i in hits) {
        if (b[i].numbered && i != origin && !pending.contains(i)) {
          pending.add(i);
          activated.add(i);
        }
      }
      if (s.bellMarks.isNotEmpty) {
        final bells = s.bellMarks.keys.where(hits.contains).toList()..sort();
        for (final i in bells) {
          final limit = echoAllowance(
            s.bellMarks[i]!,
            doubled: doubles.contains(i),
          );
          final chosen = _echoes(
            current,
            {...hits, ...pending},
            doubles,
            limit,
            rolls,
          );
          echoes[i] = (echoes[i] ?? 0) + chosen.length;
          for (final j in chosen) {
            if (b[j].pip) {
              hits.add(j);
            } else {
              pending.add(j);
              activated.add(j);
            }
          }
        }
      }
      final holes = <int>{}, released = <int>{};
      final stages = <int, Tile>{};
      void charge(int i, int rank, Tile suit) {
        stages[i] = rank == 1
            ? suit
            : Tile.values.firstWhere(
                (t) => t.rank == rank && t.cardSuit == suit,
              );
        if (rank > 1 && b[i] == Tile.cracked) immediate.add(i);
      }

      if (b[origin].numbered) {
        final suit = b[origin].cardSuit!;
        for (final i in hits) {
          if ((b[i] == Tile.cracked || b[i] == Tile.press) && !s.surface(i)) {
            charge(i, b[origin].rank - 1, suit);
          }
        }
      }
      if (s.scrollDirections.isNotEmpty) {
        final charged = <int>{};
        for (final source in hits.where(s.scrollDirections.containsKey)) {
          if (struck.contains(source)) continue;
          blastEstimate(
            current,
            source,
            source,
            estimate: true,
            onBlank: (i, rank) {
              if (rank <= current.rank && charged.add(i)) {
                charge(i, rank, b[i].cardSuit ?? Tile.values[rolls.pick(4)]);
              }
            },
          );
        }
      }
      final marks = Map.of(s.bellMarks), walls = Map.of(s.wallStrength);
      final scrolls = s.scrolls, shutters = s.shutters;
      final stains = Set.of(s.stains), vines = Set.of(s.vines);
      for (final i in hits) {
        final t = b[i];
        if (stains.remove(i)) {
          credit(Tile.ink);
        } else if (vines.remove(i)) {
          credit(Tile.vine);
        } else if (scrolls.contains(i)) {
          if (!struck.add(i)) continue;
          if (s.halfOpenScrolls.contains(i)) {
            credit(Tile.scroll);
            released.add(i);
          } else {
            damage(Tile.scroll, 1);
          }
        } else if (shutters.contains(i)) {
          if (!struck.add(i)) continue;
          if (s.openShutters.contains(i)) {
            credit(Tile.shutter);
            released.add(i);
          } else {
            damage(Tile.shutter, 1);
          }
        } else if (s.flowers.contains(i)) {
          holes.add(i);
          credit(Tile.flower);
        } else if (t != Tile.water &&
            !t.trump &&
            !t.blankCard &&
            t != Tile.lead &&
            t != Tile.elastic &&
            !(t.numbered && i != origin)) {
          volume++;
          final strength = s.durability(i, t);
          final amount = doubles.contains(i) ? 2 : 1;
          final remaining = strength - amount;
          if (t == Tile.bell) {
            credit(t, min(amount, strength));
            if (remaining > 0) marks[i] = remaining;
          }
          if (remaining <= 0) {
            if (damaged.remove(i) case final earlier?) {
              damage(t.goalKey, -earlier);
            }
            holes.add(i);
            walls.remove(i);
            marks.remove(i);
            if (t != Tile.bell) {
              credit(t == Tile.wild ? b[origin].base : t.goalKey);
            }
          } else if (t != Tile.bell) {
            final earlier = damaged[i] ?? 0;
            final fraction = (1 - earlier) * amount / strength;
            damaged[i] = earlier + fraction;
            damage(t.goalKey, fraction);
            if (t == Tile.stone) walls[i] = remaining;
            if (t.isIron) stages[i] = Tile.warpedIron;
            if (t.grain) stages[i] = remaining == 2 ? Tile.semi : Tile.salt;
            if (t.isPhosphorus) {
              stages[i] =
                  Tile.values[Tile.phosphorusBlack.index - remaining + 1];
            }
          }
        }
      }
      if (immediate.isNotEmpty) {
        pending = [
          ...immediate,
          ...pending.where((i) => !immediate.contains(i)),
        ];
      }
      pending.removeWhere(holes.contains);
      final gold = s.gilding
          ? gildingEstimate(
              current,
              wave == 0 ? path : [origin],
              hits,
              perimeter: wave == 0 ? perimeter : null,
              inherited: linked.contains(origin),
              removals: {...holes, ...released},
            )
          : const <int>{};
      credit(Tile.gilding, gold.length);
      if (pending.isEmpty || wave + 1 == maxWaves) break;
      holes.addAll(gaps);
      final dest = immediate.isEmpty
          ? fallEstimate(current, holes)
          : {
              for (var i = 0; i < b.length; i++)
                if (!holes.contains(i)) i: i,
            };
      gaps = immediate.isEmpty ? const {} : holes;
      final board = List.filled(b.length, Tile.water);
      for (final e in dest.entries) {
        board[e.value] = stages[e.key] ?? b[e.key];
      }
      Set<int> moved(Iterable<int> cells) => {for (final i in cells) ?dest[i]};
      Map<int, T> movedMap<T>(Map<int, T> map) => {
        for (final e in map.entries) ?dest[e.key]: e.value,
      };
      final connected =
          gold.isNotEmpty ||
          linked.contains(origin) ||
          s.gilded.contains(origin);
      linked = moved(
        pending.where(
          (i) =>
              linked.contains(i) ||
              connected && (hits.contains(i) || activated.contains(i)),
        ),
      );
      pending = [for (final i in pending) ?dest[i]];
      if (pending.isEmpty) break;
      final half = moved(s.halfOpenScrolls);
      final spells = movedMap({
        for (final e in s.scrollDirections.entries)
          if (!struck.contains(e.key)) e.key: e.value,
      });
      struck = moved(struck);
      damaged = movedMap(damaged);
      current = (
        size: VisibleSize(
          s.columns,
          s.rows,
          s.fences,
          stains,
          vines,
          movedMap(s.facing),
          moved(scrolls),
          shutters,
          s.openShutters,
          moved(s.flowers),
          {...s.gilded, ...gold},
          s.gilding,
          half,
          s.canalGates,
          movedMap(s.underScrolls),
          spells,
          movedMap(marks),
          walls,
          s.lanes,
          s.occupied,
        ),
        board: board,
        goals: {
          for (final e in view.goals.entries)
            if (e.value > (gains[e.key] ?? 0))
              e.key: e.value - (gains[e.key] ?? 0),
        },
        moves: view.moves,
        hint: null,
        optional: false,
        rank: view.rank,
        diamonds: view.diamonds,
        sparks: view.sparks,
        anchored: view.anchored,
      );
    }
    final weight = rolls.weight;
    void add<T>(Map<T, double> target, Map<T, num> values) {
      for (final e in values.entries) {
        target[e.key] = (target[e.key] ?? 0) + weight * e.value;
      }
    }

    add(result.gains, gains);
    partial.removeWhere(
      (key, value) => value <= 0 || gains[key] == view.goals[key],
    );
    add(result.partial, partial);
    add(result.echoes, echoes);
    result.volume += volume * weight;
    if (pending.isNotEmpty || rolls.bounded) result.truncated += weight;
    sample += rolls.width;
  }
  return result;
}
