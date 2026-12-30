part of 'element_deal.dart';

extension StrengthMoves on ElementDeal {
  bool _isEnd(int cell) =>
      cell >= 0 && cell < board.length && board[cell] == ElementTile.elastic;

  Iterable<int> get _liveEnds sync* {
    if (!level.hasElastic) return;
    for (final (cell, tile) in board.indexed) {
      if (tile == ElementTile.elastic) yield cell;
    }
  }

  bool get hasElastic =>
      level.hasElastic && board.any((tile) => tile == ElementTile.elastic);

  bool _bandStep(int from, int cell) =>
      size.neighbours(from).contains(cell) &&
      board[cell] != ElementTile.water &&
      !covered(cell) &&
      !fenced(from, cell);

  bool canExtendElastic(List<int> path) {
    if (path.isEmpty || !_isEnd(path.first) || covered(path.first)) {
      return false;
    }
    if (!legacyBands) {
      if (path.length > 1 &&
          !size.neighbours(path[path.length - 2]).contains(path.last)) {
        return false;
      }
      return _routesFrom(path.first).any(
        (route) =>
            route.length >= path.length &&
            path.indexed.every((step) => route[step.$1] == step.$2),
      );
    }
    final seen = {path.first};
    for (var i = 1; i < path.length; i++) {
      final cell = path[i];
      if (!seen.add(cell) ||
          !_bandStep(path[i - 1], cell) ||
          i < path.length - 1 && _isEnd(cell)) {
        return false;
      }
    }
    return true;
  }

  Iterable<List<int>> _routesFrom(int start) sync* {
    for (final end in _liveEnds) {
      if (end == start) continue;
      final corners = {
        size.cellAt(size.columnOf(start), size.rowOf(end))!,
        size.cellAt(size.columnOf(end), size.rowOf(start))!,
      };
      for (final corner in corners) {
        if (corner == start) continue;
        final path = [
          start,
          ...size.alignedSteps(start, corner),
          ...size.alignedSteps(corner, end),
        ];
        if (path.skip(1).indexed.every((step) {
          final (i, cell) = step;
          final tile = board[cell];
          return _bandStep(path[i], cell) &&
              (cell == end || tile.card || tile.trump);
        })) {
          yield path;
        }
      }
    }
  }

  Iterable<List<int>> get elasticPaths sync* {
    if (!hasElastic) return;
    for (final start in _liveEnds) {
      if (covered(start)) continue;
      if (!legacyBands) {
        yield* _routesFrom(start);
        continue;
      }
      final routes = <String>{};
      for (final first in size.neighbours(start)) {
        if (!_bandStep(start, first)) continue;
        final queue = [
          [start, first],
        ];
        final seen = {start, first};
        for (var i = 0; i < queue.length; i++) {
          final path = queue[i];
          if (_isEnd(path.last)) {
            final route = path.toList()..sort();
            if (routes.add(route.join(','))) yield path;
            continue;
          }
          for (final next in size.neighbours(path.last)) {
            if (_bandStep(path.last, next) && seen.add(next)) {
              queue.add([...path, next]);
            }
          }
        }
      }
    }
  }

  ElementStroke? _contract(List<int> path) {
    if (path.length < 2 || !_isEnd(path.last) || !canExtendElastic(path)) {
      return null;
    }
    return _resolve(ElementMove.elastic, path, {
      for (final cell in path)
        if (_isEnd(cell) || _canHit(board[cell])) cell,
    }, {});
  }

  ElementStroke _whirlwind(List<int> path) {
    final origin = path.first;
    final x = size.columnOf(origin), y = size.rowOf(origin);
    final targets = {origin};
    for (var dx = -2; dx <= 2; dx++) {
      for (var dy = -2; dy <= 2; dy++) {
        if (dx.abs() + dy.abs() == 4) continue;
        final cell = size.cellAt(x + dx, y + dy);
        if (cell != null && (covered(cell) || _canHit(board[cell]))) {
          targets.add(cell);
        }
      }
    }
    return _resolve(ElementMove.whirlwind, path, targets, {});
  }

  bool _jumpCard(int i) {
    final tile = board[i];
    return tile.pip ||
        tile.numbered ||
        tile.blankCard ||
        tile == ElementTile.wild ||
        !_canHit(tile) &&
            tile != ElementTile.water &&
            tile != ElementTile.elastic;
  }

  Iterable<List<int>> _lionPaths(int start) sync* {
    for (final dir in BoardDirection.values) {
      final path = [start];
      for (var n = 1; n <= 4; n++) {
        final cell = size.cellAt(
          size.columnOf(start) + dir.dx * n,
          size.rowOf(start) + dir.dy * n,
        );
        if (cell == null ||
            covered(cell) ||
            fenced(path.last, cell) ||
            cell != homeCell && board[cell] == ElementTile.water ||
            (legacyLion
                ? board[cell] == ElementTile.elastic
                : board[cell].fixedObstacle)) {
          break;
        }
        path.add(cell);
        if (n >= 3) yield List.of(path);
        if (!_jumpCard(cell)) break;
      }
    }
  }

  bool _lionCanReturn(int start) {
    final visited = {start};
    final queue = [start];
    for (var i = 0; i < queue.length; i++) {
      for (final path in _lionPaths(queue[i])) {
        if (path.last == homeCell) return true;
        if (visited.add(path.last)) queue.add(path.last);
      }
    }
    return false;
  }

  Iterable<List<int>> get _lionJumps =>
      animal == Companion.lion && animalCell != null
      ? _lionPaths(animalCell!)
      : const [];

  Set<int> get lionLandings => {for (final path in _lionJumps) path.last};

  bool _startsWithJump(List<int> path, List<int> jump) =>
      path.length >= jump.length &&
      jump.indexed.every((step) => step.$2 == path[step.$1]);

  bool canExtendLion(List<int> path) =>
      path.isNotEmpty && _lionJumps.any((jump) => _startsWithJump(jump, path));

  List<List<int>> lionChoices(List<int> path) {
    if (path.length < 4 || !canExtendLion(path)) return const [];
    final cell = path.last;
    if (board[cell] == ElementTile.wheel) {
      return [
        [...path, cell],
        [...path, cell, cell],
      ];
    }
    if (board[cell] == ElementTile.lovers && !enclosedByFence(cell)) {
      return [
        for (final i in _numberedCells)
          if (!enclosedByFence(i)) [...path, cell, i],
      ];
    }
    return const [];
  }

  ElementStroke? _jump(List<int> path) {
    for (final jump in _lionJumps) {
      if (!_startsWithJump(path, jump)) continue;
      final choices = lionChoices(jump);
      if (choices.isEmpty
          ? path.length != jump.length
          : !choices.any(
              (choice) =>
                  choice.length == path.length && _startsWithJump(path, choice),
            )) {
        continue;
      }
      final end = jump.last;
      final ready = _previewDeal()
        .._copySupplyAndBoard(this)
        .._lionTarget = end;
      final action = board[end] == ElementTile.lovers && choices.isNotEmpty
          ? [end, path.last]
          : path.sublist(jump.length - 1);
      final power =
          ready._inspect(action) ??
          ready._resolve(ElementMove.trace, jump, {
            if (end != homeCell) end,
          }, {});
      return ElementStroke._(
        ElementMove.trace,
        path,
        power.cells,
        lionLanding: end,
        power: power,
        resolutions: power.resolutions,
        burnouts: power.burnouts,
      );
    }
    return null;
  }
}

extension _ZincDischarge on ElementDeal {
  List<List<int>> _zincArcs() {
    final rows = <int, List<int>>{};
    final columns = <int, List<int>>{};
    for (final (cell, tile) in board.indexed) {
      if (tile != ElementTile.zinc || heldByCover(cell)) continue;
      (rows[size.rowOf(cell)] ??= []).add(cell);
      (columns[size.columnOf(cell)] ??= []).add(cell);
    }
    return [
      for (final line in [...rows.values, ...columns.values])
        if (line.length > 1)
          [line.first, ...size.alignedSteps(line.first, line.last)],
    ];
  }

  ElementStroke _withZinc(ElementStroke action) {
    final waves = <ElementResolution>[];
    final copy = _previewDeal().._copySupplyAndBoard(this);
    copy._settleStroke(action, showSpread: false, arcs: waves);
    if (waves.isEmpty) return action;
    return _appendArcs(action, waves);
  }

  ElementStroke _appendArcs(
    ElementStroke action,
    List<ElementResolution> waves,
  ) {
    return ElementStroke._(
      action.kind,
      action.path,
      action.cells,
      beforeZinc: action,
      power: action._power == null ? null : _appendArcs(action._power, waves),
      lionLanding: action.lionLanding,
      charge: action.charge,
      stoneDamage: action.stoneDamage,
      sparkLines: action.sparkLines,
      sparkHits: action.sparkHits,
      resolutions: [
        if (action.resolutions.isEmpty)
          (
            origin: null,
            echoOrigin: null,
            chainedGold: false,
            zincArcs: const [],
            pulse: const {},
            echoes: const {},
            reflections: const {},
            reflectedPaths: const [],
            seedFlights: const {},
            spellPaths: const [],
            blocked: false,
            targets: action.cells,
            vineHits: const {},
            inkHits: const {},
            footprint: action.cells,
            absorbed: const {},
            disappearing: action.cells,
            refillBefore: null,
          )
        else
          ...action.resolutions,
        ...waves,
      ],
    );
  }

  void _discharge(
    Set<int> ageing,
    Set<int> incoming,
    List<ElementResolution>? waves,
  ) {
    while (true) {
      final arcs = _zincArcs();
      if (arcs.isEmpty) return;
      final discharge = _resolve(
        ElementMove.trace,
        const [],
        {},
        {},
        arcs: arcs,
        initialAgeing: ageing,
      );
      waves?.addAll(discharge.resolutions);
      final tail = discharge._tail;
      if (tail != null) _copySupplyAndBoard(tail.state);
      final clear = discharge._finalClear;
      final wave = discharge.resolutions.last;
      final survivors = (tail?.ageing ?? ageing).difference(clear);
      final destinations = <int, int>{};
      final drawn = _clearAndDrop(
        ElementMove.trace,
        const [],
        clear,
        absorbed: wave.absorbed,
        vineHits: wave.vineHits,
        inkHits: wave.inkHits,
        destinations: destinations,
        stoneDamage: discharge.stoneDamage,
        traceForms: const {},
      );
      ageing
        ..clear()
        ..addAll(survivors.map((i) => destinations[i]).nonNulls);
      incoming
        ..clear()
        ..addAll(drawn);
      if (waves == openingWaves && lesson == null) _limitRefills(drawn);
    }
  }
}
