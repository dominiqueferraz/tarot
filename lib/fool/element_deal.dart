import 'dart:math' as math;

import 'element_level.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';

enum ElementMove { rectangle, diamond, trace, make, tap, renew }

typedef ElementRefill = ({
  List<ElementTile> board,
  Map<int, int> falls,
  List<int> armed,
  Map<ElementTile, int> progress,
});
typedef ElementResolution = ({
  int? origin,
  Set<int> targets,
  Set<int> footprint,
  Set<int> disappearing,
  ElementRefill? refillBefore,
});
typedef _CascadeTail = ({ElementDeal state, Set<int> cells, Set<int> ageing});

class ElementStroke {
  ElementStroke._(
    this.kind,
    this.path,
    this.cells, {
    this.resolutions = const [],
    this._tail,
  });
  final _CascadeTail? _tail;
  final List<ElementResolution> resolutions;
  bool get cascades => resolutions.length > 1;
  final ElementMove kind;
  final List<int> path;
  final Set<int> cells;
}

class ElementOutline {
  ElementOutline(this.path, this.area, this.inside, this.diamond);
  final List<int> path;
  final Set<int> area, inside;
  final bool diamond;
}

class ElementDeal {
  ElementDeal(this.puzzle)
    : level = puzzle.elements!,
      board = [...puzzle.elements!.opening],
      _seed = puzzle.elements!.seed;

  final PuzzleDefinition puzzle;
  final ElementLevel level;
  final List<ElementTile> board;
  final progress = <ElementTile, int>{};
  int moves = 0, arrivals = 0;
  final fallRows = <int, int>{};
  int? formedAt;
  late final blankLimit = math.min(
    4,
    (board.length - puzzle.masked.length + 13) ~/ 14,
  );
  int _seed;
  Set<int> _lastCorners = const {};
  late final _columnArrivals = List.filled(size.columns, 0);
  BoardSize get size => level.size;
  int get remaining => puzzle.limit - moves;
  bool get won =>
      level.goals.entries.every((e) => (progress[e.key] ?? 0) >= e.value);
  bool get finished => won || remaining == 0;
  int get stars => !won
      ? 0
      : moves <= puzzle.par
      ? 3
      : moves <= (puzzle.par + puzzle.limit + 1) ~/ 2
      ? 2
      : 1;
  List<int>? get lesson =>
      moves < level.guide.length ? level.guide[moves] : null;

  static final _layoutOutlines = Expando<List<ElementOutline>>();
  late final outlines = _layoutOutlines[puzzle] ??= _outlines().toList();
  Iterable<ElementOutline> _outlines() sync* {
    for (var y = 0; y < size.rows; y++) {
      for (var x = 0; x < size.columns; x++) {
        for (var right = x + 1; right < size.columns; right++) {
          for (var bottom = y + 1; bottom < size.rows; bottom++) {
            final shape = _outline([
              size.cellAt(x, y)!,
              size.cellAt(right, y)!,
              size.cellAt(right, bottom)!,
              size.cellAt(x, bottom)!,
            ], false);
            if (shape != null) yield shape;
          }
        }
        if (!puzzle.allowsDiamonds) continue;
        for (
          var r = 1;
          x - r >= 0 && x + r < size.columns && y + 2 * r < size.rows;
          r++
        ) {
          final c = [
            size.cellAt(x, y)!,
            size.cellAt(x + r, y + r)!,
            size.cellAt(x, y + 2 * r)!,
            size.cellAt(x - r, y + r)!,
          ];
          final shape = _outline(c, true);
          if (shape != null) yield shape;
        }
      }
    }
  }

  ElementOutline? _outline(List<int> corners, bool diamond) {
    final area = <int>{}, inside = <int>{};
    for (var cell = 0; cell < board.length; cell++) {
      final covered = diamond
          ? size.coversDiamond(corners, cell)
          : size.coversCell(corners, cell);
      if (!covered) continue;
      final edge = diamond
          ? size.onDiamondPerimeter(corners, cell)
          : size.onRectanglePerimeter(corners, cell);
      if (edge && puzzle.masked.contains(cell)) return null;
      if (!edge) inside.add(cell);
      area.add(cell);
    }
    return ElementOutline([...corners, corners.first], area, inside, diamond);
  }

  bool _matching(ElementOutline o) {
    final corner = board[o.path.first];
    return o.path.take(4).every((i) => corner.tracesWith(board[i]));
  }

  ElementStroke _shape(ElementOutline o, List<int> path) {
    final corner = board[o.path.first];
    final cells = <int>{
      if (o.diamond)
        for (var i = 0; i < board.length; i++)
          if (corner.tracesWith(board[i])) i,
      if (!o.diamond)
        for (final i in o.area)
          if (board[i].pip ||
              board[i] == ElementTile.blank ||
              (corner.grain && board[i].grain))
            i,
      for (final i in o.inside)
        if (board[i].grain) i,
    };
    final kind = o.diamond ? ElementMove.diamond : ElementMove.rectangle;
    final cards = {
      for (final i in o.area)
        if (board[i].numbered) i,
    };
    return _resolve(kind, path, cells, cards);
  }

  ElementStroke? inspect(List<int> path) {
    if (path.isEmpty || path.any((i) => i < 0 || i >= board.length)) {
      return null;
    }
    final start = path.first, tile = board[start];
    if (path.length == 1) {
      if (tile == ElementTile.fool) {
        final grains = {
          for (var i = 0; i < board.length; i++)
            if (board[i].grain) i,
        };
        return ElementStroke._(
          ElementMove.renew,
          path,
          grains,
          resolutions: [
            (
              origin: start,
              targets: grains,
              footprint: grains,
              disappearing: {start},
              refillBefore: null,
            ),
          ],
        );
      }
      if (!tile.numbered) return null;
      return _resolve(ElementMove.tap, path, <int>{}, {start});
    }
    if (path.last == start) {
      final corners = size.rectangleCorners(path) ?? size.diamondCorners(path);
      if (corners == null) return null;
      for (final shape in outlines) {
        if (shape.path.take(4).every(corners.contains) && _matching(shape)) {
          return _shape(shape, path);
        }
      }
      return null;
    }
    if ((!tile.pip && !tile.grain) || path.toSet().length != path.length) {
      return null;
    }
    final fillsCard = board[path.last] == ElementTile.blank;
    final pipCount = path.length - (fillsCard ? 1 : 0);
    if (fillsCard && (!tile.pip || pipCount < 2 || pipCount > level.maxRank)) {
      return null;
    }
    for (var i = 1; i < path.length; i++) {
      if ((i < pipCount && !tile.tracesWith(board[path[i]])) ||
          !size.neighbours(path[i - 1]).contains(path[i])) {
        return null;
      }
    }
    return fillsCard
        ? ElementStroke._(ElementMove.make, path, path.toSet())
        : _trace(path);
  }

  ElementStroke _trace(List<int> path) {
    final cells = path.toSet();
    return board[path.first].grain
        ? _resolve(ElementMove.trace, path, cells, {})
        : ElementStroke._(ElementMove.trace, path, cells);
  }

  Set<int> _cardFootprint(int origin) {
    final cells = <int>{};
    final rank = board[origin].rank;
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final reaches = switch (rank) {
          2 => dx.abs() + dy.abs() == 1,
          3 => dx.abs() == 1 && dy.abs() == 1,
          _ => (dx == 0) != (dy == 0),
        };
        if (!reaches) continue;
        final i = size.cellAt(
          size.columnOf(origin) + dx,
          size.rowOf(origin) + dy,
        );
        if (i != null && board[i] != ElementTile.water) cells.add(i);
      }
    }
    return cells;
  }

  ElementStroke _resolve(
    ElementMove kind,
    List<int> path,
    Set<int> shapeCells,
    Set<int> cards,
  ) {
    final stages = <ElementResolution>[];
    var pending = cards.toList();
    var active = this;
    var ageing = <int>{};
    ElementRefill? refill;
    var isShape = kind != ElementMove.tap;
    while (true) {
      final origin = isShape ? null : pending.removeAt(0);
      final footprint = origin == null
          ? {...shapeCells, ...cards}
          : active._cardFootprint(origin);
      final targets = origin == null
          ? footprint
          : footprint.where((cell) {
              final tile = active.board[cell];
              return tile.numbered || tile.pip || tile.grain;
            }).toSet();
      final clear = <int>{?origin};
      for (final cell in targets) {
        if (active.board[cell].numbered) {
          if (!pending.contains(cell)) pending.add(cell);
        } else {
          clear.add(cell);
        }
      }
      stages.add((
        origin: origin,
        targets: targets,
        footprint: footprint,
        disappearing: {
          for (final cell in clear)
            if (active.board[cell].hits == 1) cell,
        },
        refillBefore: refill,
      ));
      if (pending.isEmpty) {
        return ElementStroke._(
          kind,
          path,
          stages.first.targets,
          resolutions: stages,
          tail: identical(active, this)
              ? null
              : (state: active, cells: clear, ageing: ageing),
        );
      }
      if (identical(active, this)) {
        active = ElementDeal(puzzle).._copySupplyAndBoard(this);
        ageing = {
          for (var i = 0; i < board.length; i++)
            if (board[i].grain) i,
        };
      }
      final destinations = <int, int>{};
      active._clearAndDrop(
        kind,
        path,
        clear,
        ageOnly: const {},
        destinations: destinations,
      );
      pending = [for (final cell in pending) destinations[cell]!];
      ageing = {
        for (final cell in ageing)
          if (!clear.contains(cell)) destinations[cell]!,
      };
      refill = (
        board: List.of(active.board),
        falls: Map.of(active.fallRows),
        armed: List.of(pending),
        progress: Map.of(active.progress),
      );
      isShape = false;
    }
  }

  void _copySupplyAndBoard(ElementDeal other) {
    board.setAll(0, other.board);
    _seed = other._seed;
    arrivals = other.arrivals;
    _columnArrivals.setAll(0, other._columnArrivals);
    moves = other.moves;
    progress
      ..clear()
      ..addAll(other.progress);
  }

  Iterable<int> cardDestinations(List<int> pips) sync* {
    if (pips.length < 2 ||
        !board[pips.first].pip ||
        pips.length > level.maxRank) {
      return;
    }
    for (final i in size.neighbours(pips.last)) {
      if (board[i] == ElementTile.blank) yield i;
    }
  }

  bool followsLesson(ElementStroke stroke) {
    final expected = lesson;
    if (expected == null) return true;
    if (expected.length > 1 && expected.first == expected.last) {
      final corners =
          size.rectangleCorners(stroke.path) ??
          size.diamondCorners(stroke.path);
      return corners != null && expected.take(4).every(corners.contains);
    }
    if (stroke.kind == ElementMove.trace &&
        expected.length == stroke.path.length &&
        expected.indexed.every(
          (p) => p.$2 == stroke.path[expected.length - 1 - p.$1],
        )) {
      return true;
    }
    return expected.length == stroke.path.length &&
        expected.indexed.every((p) => p.$2 == stroke.path[p.$1]);
  }

  Iterable<ElementStroke> options({int traceDepth = 4}) sync* {
    if (finished) return;
    if (lesson case final route?) {
      final action = inspect(route);
      if (action != null) yield action;
      return;
    }
    for (final shape in outlines) {
      if (_matching(shape)) yield _shape(shape, shape.path);
    }
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (tile.numbered || tile == ElementTile.fool) yield inspect([i])!;
      if (tile.pip || tile.grain) yield* _traces([i], traceDepth);
    }
  }

  Iterable<ElementStroke> _traces(List<int> path, int depth) sync* {
    for (final end in cardDestinations(path)) {
      final next = [...path, end];
      yield ElementStroke._(ElementMove.make, next, next.toSet());
    }
    if (path.length >= depth) return;
    for (final i in size.neighbours(path.last)) {
      if (!board[path.first].tracesWith(board[i]) || path.contains(i)) continue;
      final next = [...path, i];
      yield _trace(next);
      yield* _traces(next, depth);
    }
  }

  ElementTile _arrival(int x, int grains, int blanks) {
    arrivals++;
    final columnDraw = _columnArrivals[x]++;

    _seed = (1664525 * _seed + 1013904223) & 0xffffffff;
    if (arrivals == level.foolArrival) return ElementTile.fool;
    final lane = x % 4;
    final innerLane = lane == 1 || lane == 2;
    if (level.saltEvery > 0 &&
        innerLane &&
        grains < (board.length - puzzle.masked.length) ~/ 3 &&
        (columnDraw + x) % level.saltEvery < 2) {
      return ElementTile.salt;
    }
    final suit = ElementTile.values[(_seed >> 16) % 4];
    if (level.maxRank > 0) {
      if (arrivals % 23 == 17) {
        return suit.filledCard(2 + (_seed >> 20) % (level.maxRank - 1));
      }
      if ((level.saltEvery == 0 || innerLane) &&
          blanks < blankLimit &&
          arrivals % 11 == 5) {
        return ElementTile.blank;
      }
    }
    if (level.saltEvery > 0 && !innerLane && columnDraw % 6 != 5) {
      return ElementTile.values[(level.seed + x ~/ 4) % 4];
    }
    return suit;
  }

  bool play(List<int> path) {
    if (finished) return false;
    final stroke = inspect(path);
    if (stroke == null || !followsLesson(stroke)) return false;
    final tail = stroke._tail;
    if (tail != null) _copySupplyAndBoard(tail.state);
    final incoming = _clearAndDrop(
      stroke.kind,
      path,
      tail?.cells ??
          (stroke.kind == ElementMove.tap
              ? {...stroke.cells, path.first}
              : stroke.cells),
      ageOnly: tail?.ageing,
    );
    moves++;
    if (!finished && lesson == null) {
      if (moves % 3 != 0) _guideRefill(incoming, stroke);
      if (level.saltEvery > 0 && stroke.kind == ElementMove.rectangle) {
        final corners = size.rectangleCorners(stroke.path)!;
        if (corners.every(_lastCorners.contains) &&
            corners.every(
              (i) => board[i].pip && board[i] == board[corners.first],
            )) {
          final change = corners.where(incoming.contains).firstOrNull;
          if (change != null) {
            board[change] =
                ElementTile.values[(board[change].index + 1 + _seed % 3) % 4];
          }
        }
      }
      _lastCorners = stroke.kind == ElementMove.rectangle
          ? size.rectangleCorners(stroke.path)!.toSet()
          : const {};
      if (options(traceDepth: 2).isEmpty) _restoreMove(incoming);
    }
    return true;
  }

  Set<int> _clearAndDrop(
    ElementMove kind,
    List<int> path,
    Set<int> clear, {
    Set<int>? ageOnly,
    Map<int, int>? destinations,
  }) {
    final holes = <int>{}, held = <int>{};
    final reset = kind == ElementMove.renew;
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (!clear.contains(i)) {
        if (tile.grain && !reset && (ageOnly == null || ageOnly.contains(i))) {
          board[i] = tile.aged;
        }
        continue;
      }
      if (reset) {
        board[i] = ElementTile.salt;
        held.add(i);
        continue;
      }
      if (tile.grain && tile.hits > 1) {
        board[i] = tile.hits == 3 ? ElementTile.chipped : ElementTile.fractured;
      } else {
        holes.add(i);
        final key = tile.grain ? ElementTile.salt : tile;
        if (kind != ElementMove.make && level.goals.containsKey(key)) {
          progress.update(key, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    if (reset) holes.add(path.first);
    formedAt = null;
    if (kind == ElementMove.make) {
      final end = path.last;
      holes.remove(end);
      board[end] = board[path.first].filledCard(path.length - 1);
    }
    fallRows.clear();
    final incoming = <int>{};
    var grains = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2.grain)
        .length;
    var blanks = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2 == ElementTile.blank)
        .length;
    for (var x = 0; x < size.columns; x++) {
      final cells = <int>[
        for (var y = size.rows - 1; y >= 0; y--)
          if (!puzzle.masked.contains(y * size.columns + x) &&
              !held.contains(y * size.columns + x))
            y * size.columns + x,
      ];
      final sources = cells.where((i) => !holes.contains(i)).toList();
      final pieces = [for (final i in sources) board[i]];
      for (var j = 0; j < cells.length; j++) {
        if (j < pieces.length) {
          board[cells[j]] = pieces[j];
          destinations?[sources[j]] = cells[j];
          if (kind == ElementMove.make && sources[j] == path.last) {
            formedAt = cells[j];
          }
          fallRows[cells[j]] = size.rowOf(cells[j]) - size.rowOf(sources[j]);
        } else {
          final tile = _arrival(x, grains, blanks);
          board[cells[j]] = tile;
          fallRows[cells[j]] = size.rowOf(cells[j]) + 1 + j - pieces.length;
          if (tile.grain) grains++;
          if (tile == ElementTile.blank) blanks++;
          incoming.add(cells[j]);
        }
      }
    }
    return incoming;
  }

  void _guideRefill(Set<int> incoming, ElementStroke previous) {
    ElementOutline? best;
    ElementTile? mark;
    var bestScore = -100;
    final previousCorners = switch (previous.kind) {
      ElementMove.rectangle => size.rectangleCorners(previous.path),
      ElementMove.diamond => size.diamondCorners(previous.path),
      _ => null,
    };
    for (final o in outlines) {
      final corners = o.path.take(4);
      if (!corners.any(incoming.contains) ||
          corners.any((i) => !board[i].pip)) {
        continue;
      }
      final fixed = corners
          .where((i) => !incoming.contains(i))
          .map((i) => board[i])
          .toSet();
      if (fixed.length > 1) continue;
      final suit = fixed.firstOrNull ?? board[o.path.first];
      final salt = o.inside.where((i) => board[i].grain).length;
      final repeated =
          level.saltEvery > 0 &&
          previousCorners != null &&
          o.path.take(4).every(previousCorners.contains);
      if (repeated) continue;
      final score =
          salt * 8 -
          o.area.length ~/ 5 +
          ((_seed ^ o.path.first ^ o.path[2]) % 9);
      if (score > bestScore) {
        bestScore = score;
        best = o;
        mark = suit;
      }
    }
    if (best != null) {
      for (final cell in best.path.where(incoming.contains)) {
        board[cell] = mark!;
      }
    }
  }

  void _restoreMove(Set<int> incoming) {
    final candidates = outlines
        .where((o) => !o.diamond && o.path.take(4).every((i) => board[i].pip))
        .toList();
    int cost(ElementOutline o, ElementTile suit) => o.path
        .take(4)
        .fold(
          0,
          (n, i) =>
              n +
              (board[i] == suit
                  ? 0
                  : incoming.contains(i)
                  ? 1
                  : 10),
        );
    ElementOutline? best;
    var suit = ElementTile.wand, score = 100;
    for (final o in candidates) {
      for (final t in ElementTile.values.take(4)) {
        final n = cost(o, t);
        if (n < score) {
          score = n;
          best = o;
          suit = t;
        }
      }
    }
    if (best != null) {
      for (final i in best.path) {
        board[i] = suit;
      }
      return;
    }
    for (var i = 0; i < board.length; i++) {
      if (!board[i].pip) continue;
      for (final j in size.neighbours(i)) {
        if (board[j].pip || board[j] == ElementTile.blank) {
          board[j] = board[i];
          return;
        }
      }
    }
    for (var i = 0; i < board.length; i++) {
      if (!board[i].pip) continue;
      final adjacent = size
          .neighbours(i)
          .where((j) => !puzzle.masked.contains(j))
          .firstOrNull;
      final donor = board.indexed
          .where((p) => p.$1 != i && p.$2.pip)
          .firstOrNull;
      if (adjacent != null && donor != null) {
        board[donor.$1] = board[adjacent];
        board[adjacent] = board[i];
        return;
      }
    }
    throw StateError('No connected pair of playable cells in ${puzzle.id}');
  }

  int gains(ElementStroke action) {
    if (action.kind == ElementMove.renew || action.kind == ElementMove.make) {
      return 0;
    }
    final counts = <ElementTile, int>{};
    final tail = action._tail;
    if (tail != null) {
      for (final goal in level.goals.keys) {
        counts[goal] = (tail.state.progress[goal] ?? 0) - (progress[goal] ?? 0);
      }
    }
    for (final cell in tail?.cells ?? action.cells) {
      final t = (tail?.state.board ?? board)[cell];
      if (t.grain && t.hits > 1) continue;
      final key = t.grain ? ElementTile.salt : t;
      counts.update(key, (v) => v + 1, ifAbsent: () => 1);
    }
    return level.goals.entries.fold(
      0,
      (n, e) =>
          n +
          math.min(
            counts[e.key] ?? 0,
            math.max(0, e.value - (progress[e.key] ?? 0)),
          ),
    );
  }
}
