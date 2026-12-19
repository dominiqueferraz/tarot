import 'dart:math';

import 'package:tarot_squared/fool/element_level.dart' show ElementTile;
import 'package:tarot_squared/fool/stroke.dart' show BoardSize;

typedef Tile = ElementTile;
typedef View = ({
  BoardSize size,
  List<Tile> board,
  Map<Tile, int> goals,
  int moves,
  List<int>? hint,
  bool optional,
  int rank,
  bool diamonds,
  bool sparks,
  Set<int> anchored,
});

enum Persona {
  beginner(4, 1, .30, .25, 0),
  casual(5, 1, .52, .16, .2),
  average(7, 2, .70, .09, .45),
  experienced(8, 3, .87, .04, .75),
  expert(10, 8, .98, .01, 1);

  const Persona(
    this.depth,
    this.focus,
    this.attention,
    this.lapse,
    this.planning,
  );
  final int depth, focus;
  final double attention, lapse, planning;
}

typedef _Shape = ({
  List<int> corners,
  List<int> area,
  List<int> edge,
  bool diamond,
});

class _Grid {
  _Grid(this.size);
  final BoardSize size;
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
          final area = <int>[], edge = <int>[];
          for (var u = 0; u <= a; u++) {
            for (var v = 0; v <= b; v++) {
              final j = i + u + w * v;
              area.add(j);
              if (u == 0 || v == 0 || u == a || v == b) edge.add(j);
            }
          }
          yield (
            corners: [i, i + a, i + a + b * w, i + b * w],
            area: area,
            edge: edge,
            diamond: false,
          );
        }
        if (a > x || y + 2 * a >= h) continue;
        final center = i + a * w;
        final area = <int>[], edge = <int>[];
        for (var v = -a; v <= a; v++) {
          final reach = a - v.abs();
          for (var u = -reach; u <= reach; u++) {
            area.add(center + u + v * w);
            if (u.abs() == reach) edge.add(area.last);
          }
        }
        yield (
          corners: [i, center + a, center + a * w, center - a],
          area: area,
          edge: edge,
          diamond: true,
        );
      }
    }
  }
}

class BlindPlayer {
  BlindPlayer(this.persona, int seed, {int interest = 0})
    : assert(interest >= 0 && interest <= 100),
      _interest = interest,
      _attentionDraw = Random(seed ^ 0xace),
      random = Random(seed);
  final Persona persona;
  int _interest;
  Random _attentionDraw;
  Random random;
  double _rust = 0;

  BlindPlayer fork() =>
      BlindPlayer(persona, 0, interest: _interest).._practice.addAll(_practice);

  void beginDeal(int seed, {int? interest, double rust = 0}) {
    if (!(rust >= 0 && rust <= 1)) {
      throw RangeError('Rust must be between zero and one');
    }
    _rust = rust;
    if (interest != null) {
      _interest = RangeError.checkValueInInterval(interest, 0, 100);
    }
    random = Random(seed);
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
        _practice[goal] = min(20, (_practice[goal] ?? 0) + 1);
      }
    }
    _before = null;
  }

  List<int>? choose(View view, {List<List<int>> rejected = const []}) {
    final p = persona, board = view.board, size = view.size;
    _before = view.goals;
    if (view.hint != null &&
        rejected.isEmpty &&
        (!view.optional || random.nextDouble() < .85 - .4 * p.planning)) {
      return view.hint;
    }
    final grid = _grids.putIfAbsent((
      size.columns,
      size.rows,
    ), () => _Grid(size));
    final goals = view.goals.keys.toList()..shuffle(random);
    final planning = p.planning * (1 - .8 * _rust);
    final focus = goals
        .take(
          goals.length <= 2 && p != Persona.beginner
              ? 2
              : max(1, (p.focus * (1 - .85 * _rust)).round()),
        )
        .toSet();
    final attention = min(
      1.0,
      p.attention + (_practice[goals.first] ?? 0) * .003,
    );
    final depth = max(p.depth, goals.map((g) => g.rank).reduce(max));
    final seeDiamond = random.nextDouble() < attention * attention;
    final capacity = [3, 5, 9, 20, 60][p.index];
    final limit = min(
      capacity,
      (5 + (capacity - 5) * pow(1 - _rust, 2)).round(),
    );
    final samples = <({List<int> path, double score})>[];
    ({List<int> path, double score})? retained;
    final interested =
        _interest > 0 && _attentionDraw.nextDouble() < _interest / 100;
    var priority = 0;
    var seen = 0;
    final lapse = random.nextDouble() < p.lapse + .14 * _rust;
    double best = -1;
    List<int>? choice;
    final counts = List.filled(Tile.values.length, 0);
    void consider(
      List<int> path,
      Iterable<int> hits, {
      double setup = 0,
      bool shape = false,
      bool diamond = false,
      int challenge = 0,
    }) {
      if (rejected.any(
        (r) =>
            r.length == path.length &&
            path.indexed.every((pair) => r[pair.$1] == pair.$2),
      )) {
        return;
      }
      final advanced =
          challenge > 0 ||
          board[path.first].numbered ||
          board[path.last].blankCard ||
          path.length == 1 ||
          path.length > 5 && !shape;
      final noticed =
          (!diamond || seeDiamond) &&
          random.nextDouble() <
              attention * (1 - _rust * (advanced ? .70 : .20));
      final slot = noticed
          ? (++seen <= limit ? seen - 1 : random.nextInt(seen))
          : 0;
      final retain = interested && noticed && !lapse && challenge > priority;
      if (slot >= limit && !retain) return;
      if (!noticed && samples.isNotEmpty) return;
      var value = 0.0;
      var volume = 0;
      for (final i in hits) {
        final t = board[i];
        if (t == Tile.water) continue;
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
                    ? random.nextDouble()
                    : sqrt(value) +
                          volume * .035 +
                          setup * (view.moves > 1 ? planning : 0) +
                          (shape ? .2 : 0) +
                          random.nextDouble() * (1.25 - attention))
          : random.nextDouble();
      if (noticed) {
        final entry = (path: List<int>.of(path), score: score);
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
        if (!t.tracesWith(board[j]) &&
            !(board[j] == Tile.wild && (t.pip || t.element))) {
          match = false;
          break;
        }
      }
      if (!match ||
          shape.edge.any(
            (j) =>
                board[j] == Tile.water ||
                board[j] == Tile.stone ||
                board[j].isIron,
          )) {
        continue;
      }
      final path = [...c.skip(start), ...c.take(start), c[start]];
      final hits = shape.diamond
          ? <int>{
              for (var j = 0; j < board.length; j++)
                if (t.tracesWith(board[j])) j,
              for (final j in shape.area)
                if (!board[j].pip) j,
            }
          : shape.area;
      consider(path, hits, shape: true, diamond: shape.diamond);
    }
    final w = size.columns;
    void considerCard(int origin, int i) {
      final t = board[i];
      final radius = t.rank == 8 ? 3 : 2;
      final hits = [i];
      if (planning > 0) {
        for (var dy = -radius; dy <= radius; dy++) {
          for (var dx = -radius; dx <= radius; dx++) {
            final a = dx.abs(), b = dy.abs();
            final cross = (a == 0) != (b == 0);
            final reaches = switch (t.rank) {
              2 => a + b == 1,
              3 => a == 1 && b == 1,
              4 || 8 => cross,
              5 => max(a, b) == 1,
              6 => a == b && a > 0,
              _ => cross || a == 1 && b == 1,
            };
            if (reaches) {
              final cell = size.cellAt(origin % w + dx, origin ~/ w + dy);
              if (cell != null && cell != i) hits.add(cell);
            }
          }
        }
      }
      final chained = hits.where((j) => j != i && board[j].numbered).length;
      consider(
        origin == i ? [i] : [origin, i],
        hits,
        setup: chained * .3,
        challenge: origin != i || chained > 0 ? 1 : 0,
      );
    }

    for (var i = 0; i < board.length; i++) {
      final t = board[i];
      if (t.numbered) {
        considerCard(i, i);
      } else if (t == Tile.lovers) {
        for (var j = 0; j < board.length; j++) {
          if (board[j].numbered) considerCard(i, j);
        }
      } else if (t.popess || t == Tile.emperor) {
        consider(
          [i],
          [
            for (var j = 0; j < board.length; j++)
              if (t == Tile.emperor
                  ? board[j].numbered
                  : t == Tile.popessRow
                  ? i ~/ w == j ~/ w
                  : i % w == j % w)
                j,
          ],
        );
      } else if (t == Tile.fool || t == Tile.empress || t == Tile.magician) {
        consider([i], [], setup: t == Tile.fool ? .25 : .8);
      }
      if (!t.pip && !t.traceableElement) continue;
      final path = [i];
      var scans = 0;
      void trace() {
        if (++scans > p.depth * 3) return;
        for (final j in grid.near[path.last]) {
          if (path.contains(j)) continue;
          final next = board[j];
          if (t.pip &&
              next.acceptsTrace(t) &&
              path.length >= 2 &&
              path.length <= view.rank) {
            final needed = focus.any((g) => g.rank == path.length);
            consider(
              [...path, j],
              path,
              setup: needed ? 2.8 : .25,
              challenge: needed && path.length >= 4 ? 2 : 0,
            );
          } else if (next.frozen && next.cardSuit == t) {
            consider([...path, j], path, setup: .4);
          } else if (path.length < depth &&
              (t.tracesWith(next) ||
                  next == Tile.wild && (t.pip || t.element) ||
                  view.sparks && t.element && next.element)) {
            path.add(j);
            var setup = 0.0;
            if (planning >= .75 && view.moves > 1) {
              for (final k in path) {
                if (k >= w &&
                    k + w < board.length &&
                    !view.anchored.contains(k - w) &&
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
                t.element &&
                path.any(
                  (cell) => board[cell].base != t.base && board[cell].element,
                );
            consider(path, path, setup: setup, challenge: spark ? 1 : 0);
            trace();
            path.removeLast();
          }
        }
      }

      trace();
    }
    if (retained != null && !samples.contains(retained)) {
      samples[0] = retained!;
    }
    for (final sample in samples) {
      if (sample.score > best) {
        best = sample.score;
        choice = sample.path;
      }
    }
    return choice;
  }
}
