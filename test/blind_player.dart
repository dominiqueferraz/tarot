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
    return tile != Tile.elastic &&
        !size.facing.containsKey(i) &&
        !tile.trump &&
        !tile.blankCard;
  }

  return {
    if (diamond) ...diamondHits(view),
    for (final (i, tile) in view.board.indexed)
      if (_encloses(corners, diamond, i, size.columns) && acceptsHit(i, tile) ||
          mark.tracesWith(tile) ||
          tile.numbered && tile.cardSuit == mark ||
          tile == Tile.wild && corners.contains(i))
        i,
  };
}

bool _encloses(List<int> c, bool diamond, int cell, int width) {
  final x = cell % width;
  final y = cell ~/ width;
  if (!diamond) {
    return x > c.first % width &&
        x < c[2] % width &&
        y > c.first ~/ width &&
        y < c[2] ~/ width;
  }
  final center = (c.first + c[2]) ~/ 2;
  final radius = c[1] - center;
  return (x - center % width).abs() + (y - center ~/ width).abs() < radius;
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

void _includeSpells(View view, Set<int> affected) {
  final size = view.size;
  final pending = size.scrollDirections.keys.where(affected.contains).toList();
  for (var n = 0; n < pending.length; n++) {
    final origin = pending[n];
    for (final cell in blastEstimate(view, origin, origin, estimate: true)) {
      if (affected.add(cell) && size.scrollDirections.containsKey(cell)) {
        pending.add(cell);
      }
    }
  }
}

Set<int> gildingEstimate(
  View view,
  List<int> path,
  Set<int> affected, {
  List<int>? perimeter,
}) {
  final board = view.board, size = view.size;
  final first = board[path.first];
  final trace =
      perimeter ??
      (first.pip || first.traceableElement || first == Tile.elastic
          ? path
          : const <int>[]);
  final reach = <int>{
    if (trace.isNotEmpty)
      ...trace
    else if (first.numbered ||
        first == Tile.lovers ||
        first == Tile.antimony ||
        first.popess ||
        first == Tile.strength ||
        first == Tile.chariot ||
        first == Tile.hermit) ...{
      path.first,
      ...affected,
    },
  };
  bool starts(int cell) =>
      size.gilded.contains(cell) ||
      size.neighbours(cell).any(size.gilded.contains);
  final spells = size.scrollDirections.keys.where(affected.contains);
  if (spells.isNotEmpty) reach.addAll(affected);
  var connected =
      starts(path.first) ||
      trace.any((i) => board[i] != Tile.water && starts(i)) ||
      spells.any(starts) ||
      reach.any(size.gilded.contains);
  if (!connected) reach.clear();
  if (perimeter != null) {
    final remaining = <int>{};
    for (final i in affected) {
      final tile = board[i];
      if (tile.numbered ||
          tile.hits > 1 ||
          tile == Tile.lead ||
          tile == Tile.bell && (view.goals[Tile.bell] ?? 0) != 1 ||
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
  for (final cell in affected) {
    if (board[cell].numbered && !path.contains(cell)) {
      final blast = blastEstimate(view, cell, cell, estimate: true);
      if (connected || starts(cell) || blast.any(size.gilded.contains)) {
        reach.addAll(blast);
      }
    }
  }
  return reach
      .where((i) => board[i] != Tile.water && !size.gilded.contains(i))
      .toSet();
}

Set<int> blastEstimate(
  View view,
  int origin,
  int i, {
  required bool estimate,
  Tile? projected,
}) {
  final size = view.size, t = projected ?? view.board[i];
  final hits = {i};
  if (!estimate) return hits;
  final spell = size.scrollDirections[i];
  final antimony = t == Tile.antimony;
  final long = max(size.columns, size.rows);
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      if (dx == 0 && dy == 0) continue;
      final straight = dx == 0 || dy == 0;
      final range = spell != null
          ? (dx * spell.$2 == dy * spell.$1 ? long : 0)
          : switch (t) {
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
      var cell = origin, x = dx, y = dy;
      Set<(int, int, int)>? seen;
      for (var left = range; left > 0; left--) {
        final next = size.cellAt(size.columnOf(cell) + x, size.rowOf(cell) + y);
        if (next == null || next == origin) break;
        cell = next;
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
    3.7184,
    2.2718,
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
    -0.278,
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
    final w = view.size.columns;
    final end = path.last;
    var cell = end;
    for (final i in path.take(path.length - 1)) {
      if (i > end && (i - end) % w == 0) cell += w;
    }
    if (cell >= view.board.length) return null;
    for (var i = end; i <= cell; i += w) {
      if (view.anchored.contains(i) ||
          view.board[i] == Tile.water ||
          view.size.enclosed(i)) {
        return null;
      }
    }
    return cell;
  }

  static _Square? prepare(View view, List<int> path) {
    if (view.moves <= 1 || view.size.fences.isNotEmpty) return null;
    final w = view.size.columns, board = view.board;
    final falling = <int, Tile?>{};
    for (final col in path.map((i) => i % w).toSet()) {
      var drop = 0;
      for (var i = board.length - w + col; i >= 0; i -= w) {
        if (view.anchored.contains(i) ||
            board[i] == Tile.water ||
            board[i] == Tile.stone) {
          break;
        }
        if (path.contains(i)) {
          drop++;
        } else if (drop > 0) {
          falling[i + drop * w] = board[i];
        }
        if (drop > 0) falling[i] = null;
      }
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

final class BlindPlayer {
  BlindPlayer(
    this.persona,
    int seed, {
    int interest = 0,
    this.delayedLearning = false,
    this.style = SearchStyle.standard,
  }) : assert(interest >= 0 && interest <= 100),
       _interest = interest,
       _attentionDraw = Random(seed ^ 0xace),
       _random = Random(seed);
  final Persona persona;
  final SearchStyle style;
  _Plan? _plan;
  final bool delayedLearning;
  int _coordinated = 0;
  int get focusBonus => delayedLearning && _coordinated >= 3 ? 1 : 0;
  bool recalls(String kind) => _lessons.contains(kind);
  double recognition(Tile goal) =>
      delayedLearning ? .5 + min(3, _practice[goal] ?? 0) / 6 : 1.0;

  void accepted(
    View view,
    List<int> path,
    Map<Tile, int> left, {
    required bool followed,
  }) {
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
          style: style,
        )
        .._coordinated = _coordinated
        .._practisedDeals = _practisedDeals
        .._madeProgress = _madeProgress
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
            (grid.gilding && route.any(grid.gilded.contains)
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
    bool usesPower(List<int> path) =>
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
    final samples = <({List<int> path, double score})>[];
    ({List<int> path, double score})? retained, urgent;
    final interested =
        _interest > 0 && _attentionDraw.nextDouble() < _interest / 100;
    ({List<int> path, double score})? remembered;
    final recallLesson = _lessons.isNotEmpty && _random.nextDouble() < recall;
    var rememberedPriority = 0, matches = 0;
    var priority = 0;
    var seen = 0;
    final lapse = _random.nextDouble() < p.lapse + .14 * _rust;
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
        personal.putIfAbsent(
          ChoiceProfile.key(view, path),
          () => (
            path: path.toList(),
            features: ChoiceProfile._features(
              view,
              path,
              hits,
              perimeter,
              _plan,
            ),
          ),
        );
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
      final affected = hits.toSet();
      if (size.scrolls.isNotEmpty && size.gilding) {
        _includeSpells(view, affected);
      }
      final freshGold = size.gilding && view.goals.containsKey(Tile.gilding)
          ? gildingEstimate(view, path, affected, perimeter: perimeter).length
          : 0;
      final pressing =
          noticed &&
          !lapse &&
          (preference > 0 ||
              travel > 0 ||
              freshGold > 0 ||
              size.canalGates.any(hits.contains) ||
              size.flowers.any(hits.contains) ||
              size.shutters.any(hits.contains) ||
              size.scrolls.any(hits.contains) ||
              size.vines.any(hits.contains) ||
              size.stains.any(hits.contains) ||
              hits.any(
                (i) =>
                    size.facing.containsKey(i) ||
                    focus.contains(Tile.lead) &&
                        (board[i] == Tile.lead || belowLead.contains(i)) ||
                    board[i] == Tile.stone ||
                    board[i].isIron,
              ));
      if (slot >= limit && !retain && !remember && !pressing) return;
      if (!noticed && samples.isNotEmpty) return;
      var value = travel;
      if (travel == 0 && access.isNotEmpty) {
        for (final cells in access) {
          if (cells.any(affected.contains)) value += 4;
        }
      }
      var volume = 0;
      if (size.scrolls.isNotEmpty) {
        if (!size.gilding) _includeSpells(view, affected);
        value +=
            size.scrolls.where(affected.contains).length * 4 +
            size.halfOpenScrolls.where(affected.contains).length * 8;
        for (final piece in size.underScrolls.entries) {
          if (affected.contains(piece.key) &&
              focus.contains(piece.value.goalKey)) {
            value += 1;
          }
        }
      }
      if (size.flowers.isNotEmpty) {
        final blossoms = size.flowers.where(affected.contains).length;
        if (blossoms > 0) {
          final useful =
              board
                  .where(
                    (tile) =>
                        tile.isIron ||
                        tile == Tile.stone ||
                        tile.purifiable && focus.contains(tile.goalKey),
                  )
                  .length +
              size.scrolls.length +
              size.shutters.length;
          value +=
              blossoms * (view.goals.containsKey(Tile.flower) ? 4 : 1) +
              min(3 * blossoms, useful);
        }
      }
      if (size.shutters.isNotEmpty) {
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
      if (freshGold > 0) {
        value += freshGold * (focus.contains(Tile.gilding) ? 1.7 : .8);
      }
      for (final i in affected) {
        if (size.bellMarks[i] case final marks?) value += marks;
        if (size.facing.containsKey(i) ||
            board[i] == Tile.stone ||
            board[i].isIron) {
          value += 3;
        }
        if (size.vines.contains(i) || size.stains.contains(i)) value += 4;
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
        bool clears(int i) => affected.contains(i) && board[i].hits == 1;
        if (focus.contains(Tile.fence)) {
          value += size.fences
              .where((e) => clears(e.$1) || clears(e.$2))
              .length;
        }
        if (focus.contains(Tile.vine)) {
          value += size.vines
              .where((i) => affected.contains(i) && !size.stains.contains(i))
              .length;
        }
        if (focus.contains(Tile.ink)) {
          value += size.stains.where(affected.contains).length;
        }
      }
      for (final i in affected) {
        final t = board[i];
        if (t == Tile.water) continue;
        if (t == Tile.gold && focus.contains(Tile.nugget)) {
          value += board[path.first].rank >= 8
              ? 2
              : board[path.first].rank >= 5
              ? 1.5
              : 1;
        }
        if (belowLead.contains(i)) value += .5;
        volume++;
        final key = t == Tile.wild ? board[path.first].base : t.goalKey;
        if (!focus.contains(key) || counts[key.index]++ >= view.goals[key]!) {
          continue;
        }
        value += 1 / t.hits;
      }
      for (final g in focus) {
        counts[g.index] = 0;
      }
      final score = noticed
          ? 1 +
                (lapse
                    ? _random.nextDouble()
                    : preference +
                          sqrt(value) +
                          volume * .035 +
                          setup * (view.moves > 1 ? planning : 0) +
                          (shape ? .2 : 0) +
                          (demonstrated && familiar ? .35 : 0) +
                          _random.nextDouble() * (1.25 - attention))
          : _random.nextDouble();
      if (noticed) {
        final entry = (path: List<int>.of(path), score: score);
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
        return skillGap *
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
      for (final e in chances.entries) {
        draw -= e.value;
        if (draw <= 0) return personal[e.key]!.path;
      }
      return personal.values.last.path;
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
    for (final sample in samples) {
      if (sample.score > best) {
        best = sample.score;
        choice = sample.path;
      }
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
