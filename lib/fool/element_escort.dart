part of 'element_deal.dart';

extension ElementEscort on ElementDeal {
  bool _canReturnFrom(int landing) {
    final home = homeCell!;

    bool reaches(int start, int end) {
      final queue = <List<int>>[
        [start],
      ];
      final visited =
          <
            ({int cell, ElementTile? first, bool flew, bool wild, bool metal})
          >{};
      for (var i = 0; i < queue.length; i++) {
        final path = queue[i];
        for (final cell in flightSteps(path.last)) {
          if (fenced(path.last, cell)) continue;
          if (cell == end) {
            if (straightEscort &&
                path.length > 1 &&
                !_straightStep(path[path.length - 2], path.last, cell)) {
              continue;
            }
            if (path.skip(1).any((c) => !isFlight(c))) return true;
            continue;
          }
          final next = [...path, cell];
          if (!canExtendEscort(next)) continue;
          final cards = next
              .skip(1)
              .where((c) => !isFlight(c))
              .map((c) => board[c]);
          if (visited.add((
            cell: cell,
            first: cards.firstOrNull?.base,
            flew: next.skip(1).any(isFlight),
            wild: cards.contains(ElementTile.wild),
            metal: cards.any(
              (t) =>
                  t.isCopper ||
                  t == ElementTile.nugget ||
                  t == ElementTile.mercury,
            ),
          ))) {
            queue.add(next);
          }
        }
      }
      return false;
    }

    return reaches(landing, home) ||
        animal == Companion.serpents && reaches(home, landing);
  }

  Iterable<ElementStroke> _mothOpenings() sync* {
    for (final (i, tile) in board.indexed) {
      if (!tile.pip || vines.contains(i) || stains.contains(i)) continue;
      for (final j in size.neighbours(i)) {
        if (!fenced(i, j) &&
            board[j].pip &&
            board[j] != tile &&
            !vines.contains(j) &&
            !stains.contains(j)) {
          yield ElementStroke._(ElementMove.trace, [i, j], {i, j});
        }
      }
    }
  }

  void _escapeCompanion(int version) {
    if (version < 17) {
      _replayEscape(version);
      return;
    }
    final home = homeCell!;
    final routes = <int, List<int>>{
      home: [home],
    };
    final queue = [home];
    for (var i = 0; i < queue.length; i++) {
      final route = routes[queue[i]]!;
      if (route.length > 6) continue;
      for (final cell in size.neighbours(queue[i])) {
        if (masked.contains(cell) || routes.containsKey(cell)) continue;
        if (board[cell].isIron ||
            board[cell].directional ||
            board[cell] == ElementTile.elastic ||
            board[cell] == ElementTile.bell ||
            board[cell] == ElementTile.stone) {
          continue;
        }
        routes[cell] = [...route, cell];
        queue.add(cell);
      }
    }
    var best = -1;
    int? landing;
    if (animal == Companion.lion) {
      for (final cell in routes.keys) {
        final steps = distance(cell, home);
        if (steps < 4 ||
            !board[cell].pip ||
            stains.contains(cell) ||
            rooted.contains(cell) ||
            vines.contains(cell)) {
          continue;
        }
        final jumps = _lionPaths(cell).map((jump) => jump.last);
        if (jumps.contains(home) ||
            !jumps.any((i) => distance(i, home) < steps && _lionCanReturn(i))) {
          continue;
        }
        final score = (board[cell] == ElementTile.cup ? 0 : 4) + steps;
        if (score > best) {
          best = score;
          landing = cell;
        }
      }
    }
    final openings = animal == Companion.lion
        ? const <ElementStroke>[]
        : animal == Companion.moth
        ? _mothOpenings()
        : options(
            traceDepth: 2,
            includeShapes: false,
            includeElementEnds: false,
          );
    for (final trace in openings) {
      if (trace.kind != ElementMove.trace || !board[trace.path.first].pip) {
        continue;
      }
      if (animal == Companion.magpie &&
          trace.path.any((i) => board[i] != ElementTile.coin)) {
        continue;
      }
      for (final cell in flightSteps(trace.path.first)) {
        if (vines.contains(cell) ||
            stains.contains(cell) ||
            fenced(cell, trace.path.first)) {
          continue;
        }
        if (straightEscort &&
            !_straightStep(cell, trace.path.first, trace.path.last)) {
          continue;
        }
        final steps = distance(cell, home);
        if (!routes.containsKey(cell) ||
            steps < 4 ||
            !board[cell].pip ||
            trace.path.contains(cell) ||
            distance(trace.path.last, home) >= steps ||
            rooted.contains(cell) ||
            _canReturnFrom(cell)) {
          continue;
        }
        final score = (board[cell] == ElementTile.cup ? 0 : 4) + steps;
        if (score > best) {
          best = score;
          landing = cell;
        }
      }
    }
    if (landing == null) return;
    wander = routes[landing];
    escapeTile = board[landing];
    animalCell = landing;
    board[landing] = ElementTile.water;
    fallRows.remove(landing);
  }

  void _followCard(int target) {
    final from = animalCell!;
    for (final cell in size.neighbours(from)) {
      if (!board[cell].pip ||
          rooted.contains(cell) ||
          vines.contains(cell) ||
          enclosedByFence(cell) ||
          distance(cell, target) >= distance(from, target)) {
        continue;
      }
      board[from] = board[cell];
      board[cell] = ElementTile.water;
      animalCell = cell;
      if (_escorts([cell], 2).any((move) => move.cells.length >= 2)) {
        wander = [from, cell];
        fallRows.remove(cell);
        return;
      }
      animalCell = from;
      board[cell] = board[from];
      board[from] = ElementTile.water;
    }
  }

  void _replayEscape(int version) {
    final home = homeCell!;
    int? landing;
    var best = -1;
    for (final trace in options(
      traceDepth: 2,
      includeShapes: false,
      includeElementEnds: false,
    )) {
      if (trace.kind != ElementMove.trace) continue;
      final returnsHome = size.neighbours(home).contains(trace.path.last);
      for (final cell in size.neighbours(trace.path.first)) {
        if (trace.path.contains(cell) || !board[cell].pip) continue;
        final distance =
            (size.columnOf(home) - size.columnOf(cell)).abs() +
            (size.rowOf(home) - size.rowOf(cell)).abs();
        if (distance > 3 || (version == 16 && distance < 2)) continue;
        final score =
            (returnsHome ? 10 : 0) +
            (board[cell] != ElementTile.cup ? 4 : 0) +
            distance;
        if (score > best) {
          best = score;
          landing = cell;
        }
      }
    }
    if (landing == null) return;
    escapeTile = board[landing];
    animalCell = landing;
    board[landing] = ElementTile.water;
    fallRows.remove(landing);
  }

  bool releaseLegacyKennel() {
    if (!_legacyKennel) return false;
    _legacyKennel = false;
    if (!companionHome) return false;
    _clearAndDrop(
      ElementMove.trace,
      const [],
      const {},
      expired: {level.homeCell!},
      stoneDamage: 1,
      traceForms: const {},
    );
    return true;
  }

  bool leadsCompanion(ElementStroke? stroke) =>
      stroke != null && isAnimal(stroke.path.first);

  bool canReachHome(ElementStroke? stroke) =>
      leadsCompanion(stroke) &&
      (animal != Companion.lion || canEnterHome(stroke!.path)) &&
      flightSteps(stroke!.path.last).contains(destination(stroke.path.first)) &&
      !fenced(stroke.path.last, destination(stroke.path.first)!);

  bool canEnterHome(List<int> path) =>
      path.isNotEmpty &&
      isAnimal(path.first) &&
      flightSteps(path.last).contains(destination(path.first)) &&
      canExtendEscort([...path, destination(path.first)!]);

  bool _straightStep(int previous, int current, int next) =>
      next - current == current - previous;

  bool _validEscort(List<int> path) {
    if (path.any(vines.contains) || _crossesFence(path)) return false;
    if (animal == Companion.lion) return canExtendLion(path);
    final cards = <int>[];
    var flown = false;
    for (var i = 1; i < path.length; i++) {
      final cell = path[i];
      if (straightEscort &&
          i > 1 &&
          !_straightStep(path[i - 2], path[i - 1], cell)) {
        return false;
      }
      if (!flightSteps(path[i - 1]).contains(cell) ||
          stains.contains(cell) ||
          path.indexOf(cell) != i) {
        return false;
      }
      if (isDestination(path.first, cell)) {
        return i == path.length - 1 && (i == 1 || cards.isNotEmpty);
      }
      if (animal == Companion.magpie && board[cell] != ElementTile.coin) {
        return false;
      }
      if (isFlight(cell) && !flown) {
        flown = true;
        continue;
      }
      if (cards.isEmpty) {
        if (!board[cell].pip &&
            !(animal == Companion.eaglet && board[cell].traceableElement)) {
          return false;
        }
      } else if (animal == Companion.moth
          ? !board[cell].pip || board[cell] == board[cards.last]
          : !_extends(cards, cell)) {
        return false;
      }
      cards.add(cell);
    }
    return true;
  }

  ElementStroke? _escort(List<int> path) {
    if (path.length < 2 || !canExtendEscort(path) || isFlight(path.last)) {
      return null;
    }
    final home = destination(path.first);
    final cards = path
        .skip(1)
        .where((i) => !isDestination(path.first, i) && !isFlight(i))
        .toList();
    if (cards.isNotEmpty && board[cards.first].traceableElement) {
      final result = _trace(cards);
      if (board[path.last].hits > 1 && !_burnsThroughSalt(result.kind)) {
        return null;
      }
      return ElementStroke._(
        result.kind,
        path,
        result.cells,
        resolutions: result.resolutions,
        burnouts: result.burnouts,
        tail: result._tail,
      );
    }
    final cells = cards.toSet();
    if (animal == Companion.elephant) {
      final numbers = {
        for (final cell in size.neighbours(path.last))
          if (board[cell].numbered) cell,
      };
      if (numbers.isNotEmpty) {
        return _resolve(ElementMove.trace, path, cells, numbers);
      }
    }
    if (animal == Companion.ram && path.last != home) {
      final step = path[1] - path.first;
      final wall = path.last + step;
      if (path.indexed.every((p) => p.$2 == path.first + p.$1 * step) &&
          size.neighbours(path.last).contains(wall) &&
          (board[wall].isIron || board[wall] == ElementTile.stone)) {
        return ElementStroke._(
          ElementMove.trace,
          path,
          {...cells, wall},
          stoneDamage: moves < legacyStoneMoves ? wallStrengthAt(wall) : 1,
          charge: wall,
        );
      }
    }
    if (level.hasPhosphorus) {
      return _resolve(ElementMove.trace, path, cells, {});
    }
    return ElementStroke._(ElementMove.trace, path, cells);
  }

  Iterable<ElementStroke> _escorts(List<int> path, int remaining) sync* {
    if (animal == Companion.lion) {
      for (final jump in _lionJumps) {
        final choices = lionChoices(jump);
        for (final choice in choices.isEmpty ? [jump] : choices) {
          yield _jump(choice)!;
        }
      }
      return;
    }
    for (final cell in flightSteps(path.last)) {
      final next = [...path, cell];
      if (!canExtendEscort(next)) continue;
      if (isDestination(path.first, cell)) {
        yield _escort(next)!;
      } else if (remaining > 0 || isFlight(cell)) {
        final action = _escort(next);
        if (action != null) yield action;
        yield* _escorts(next, remaining - (isFlight(cell) ? 0 : 1));
      }
    }
  }
}
