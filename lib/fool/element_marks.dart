part of 'element_deal.dart';

extension BoardMarks on ElementDeal {
  bool _marksBoard(ElementStroke action) =>
      !(action.clockwise != null ||
          action.kind == ElementMove.renew ||
          action.kind == ElementMove.transmute ||
          action.kind == ElementMove.grow ||
          action.kind == ElementMove.equalize);

  Set<int> gildingWave(ElementStroke action, int index) {
    if (!_marksBoard(action)) return const {};
    if (contactGilding) {
      final visible = {...gilded};
      for (var i = 0; i < index; i++) {
        visible.addAll(_contactWave(action, i, visible));
      }
      return _contactWave(action, index, visible);
    }
    final trace = _tracedGold(action);
    if (connectedGilding && !trace.any(gilded.contains)) {
      if (action.resolutions.isEmpty) return const {};
      final shot = action.resolutions[index];
      if (!shot.chainedGold &&
          !gilded.contains(shot.origin) &&
          !gilded.contains(shot.echoOrigin)) {
        return const {};
      }
    }
    final gold = index == 0 ? trace : <int>{};
    _addBlastGold(action, index, gold);
    return gold..removeAll(masked);
  }

  Set<int> _contactWave(ElementStroke action, int index, Set<int> visible) {
    final gold = index == 0 ? _tracedGold(action) : <int>{};
    _addBlastGold(action, index, gold);
    gold.removeAll(masked);
    bool starts(int cell) =>
        visible.contains(cell) || size.neighbours(cell).any(visible.contains);
    final shot = action.resolutions.isEmpty ? null : action.resolutions[index];
    final origin = shot?.origin ?? shot?.echoOrigin;
    final fromGesture =
        index == 0 && action.path.isNotEmpty && starts(action.path.first);
    final ordered =
        action.kind == ElementMove.order &&
        (gilded.contains(action.path.first) ||
            size.neighbours(action.path.first).any(gilded.contains));
    final connected =
        fromGesture ||
        ordered ||
        shot?.chainedGold == true ||
        origin != null && starts(origin) ||
        shot != null && shot.zincArcs.any((line) => starts(line.first)) ||
        shot != null && shot.spellPaths.any((ray) => starts(ray.$2.first)) ||
        gold.any(visible.contains);
    if (index != 0 || !action.isShape) return connected ? gold : const {};
    final remaining = _shapeRemovals(action).toSet();
    final reached = <int>{if (connected) ...gold};
    final pending = [...visible, ...reached];
    while (pending.isNotEmpty) {
      for (final cell in size.neighbours(pending.removeLast())) {
        if (!remaining.remove(cell) || !reached.add(cell)) continue;
        pending.add(cell);
        if (gold.contains(cell)) {
          for (final edge in gold) {
            if (reached.add(edge)) pending.add(edge);
          }
        }
      }
    }
    return reached;
  }

  Iterable<int> _shapeRemovals(ElementStroke action) sync* {
    final wave = action.resolutions.first;
    for (final cell in wave.disappearing) {
      if (!action.burnouts.contains(cell) && !masked.contains(cell)) yield cell;
    }
    for (final cell in wave.vineHits) {
      if (halfOpenScrolls.contains(cell) ||
          openShutters.contains(cell) ||
          flowers.contains(cell)) {
        yield cell;
      }
    }
  }

  Set<int> _tracedGold(ElementStroke action) {
    final path = action.path;
    final gold = <int>{};
    if (action.isShape) {
      gold.add(path.first);
      for (var i = 1; i < path.length; i++) {
        gold.addAll(size.alignedSteps(path[i - 1], path[i]));
      }
    } else if (action.kind == ElementMove.trace ||
        action.kind == ElementMove.spark ||
        action.kind == ElementMove.make ||
        action.kind == ElementMove.crackFire ||
        action.kind == ElementMove.elastic) {
      gold.addAll(path);
    }
    return gold;
  }

  void _addBlastGold(ElementStroke action, int index, Set<int> gold) {
    if (action.resolutions.isNotEmpty) {
      final wave = action.resolutions[index];
      if (index > 0 ||
          wave.origin != null ||
          wave.zincArcs.isNotEmpty ||
          wave.spellPaths.isNotEmpty ||
          contactGilding &&
              (action.kind == ElementMove.advance ||
                  action.kind == ElementMove.solitude)) {
        final hits = action.waveImpact(index);
        hits.removeWhere(
          (i) =>
              wave.absorbed[i] == ElementTile.nugget &&
              !wave.footprint.contains(i),
        );
        gold.addAll(hits);
      }
    }
  }

  ({Set<int> hits, Set<int> gold}) _markHits(ElementStroke action) {
    final gold = <int>{};
    final path = action.path;
    if (!_marksBoard(action)) {
      return (hits: <int>{}, gold: gold);
    }
    final hits = <int>{
      ...action.firstImpact,
      for (var i = 1; i < action.resolutions.length; i++)
        ...action.waveImpact(i),
    };
    if (action.kind == ElementMove.diamond) {
      final match = inheritedTile(path, path.first);
      hits.removeWhere(
        (i) =>
            !match.tracesWith(board[i]) &&
            !action.resolutions
                .skip(1)
                .any((wave) => wave.targets.contains(i)) &&
            _elementTarget(board[i]),
      );
    }
    if (level.gilding && !legacyGilding) {
      return (
        hits: hits,
        gold: {
          ...gildingWave(action, 0),
          for (var i = 1; i < action.resolutions.length; i++)
            ...gildingWave(action, i),
        },
      );
    }
    if (level.gilding &&
        (action.kind == ElementMove.trace ||
            action.kind == ElementMove.make ||
            action.kind == ElementMove.crackFire ||
            action.kind == ElementMove.spark)) {
      for (var i = 1; i < path.length; i++) {
        final a = path[i - 1], b = path[i];
        for (var j = 0; j < board.length; j++) {
          if (!masked.contains(j) &&
              (size.rowOf(a) == size.rowOf(b) &&
                      size.rowOf(a) == size.rowOf(j) ||
                  size.columnOf(a) == size.columnOf(b) &&
                      size.columnOf(a) == size.columnOf(j))) {
            gold.add(j);
          }
        }
      }
    }
    if (level.gilding && action.isShape) {
      final corners = action.kind == ElementMove.diamond
          ? size.diamondCorners(path)
          : size.rectangleCorners(path);
      if (corners != null) {
        gold.addAll(
          _outline(
            corners,
            action.kind == ElementMove.diamond,
          )!.area.where((i) => !masked.contains(i)),
        );
      }
    }
    return (hits: hits, gold: gold);
  }

  void _revealScrolls() {
    for (final cell in halfOpenScrolls) {
      if (!inscriptions.containsKey(cell) || !_revealedScrolls.add(cell)) {
        continue;
      }
      final random = math.Random(_seed ^ (moves << 12) ^ cell);
      final choices = <ElementTile>{};
      var nearest = math.max(size.columns, size.rows);
      for (final (i, tile) in board.indexed) {
        if (!tile.traceable || covered(i) || occupied(i)) continue;
        final distance = math.max(
          (size.columnOf(cell) - size.columnOf(i)).abs(),
          (size.rowOf(cell) - size.rowOf(i)).abs(),
        );
        if (distance > nearest || distance == 1 && fenced(cell, i)) continue;
        if (distance < nearest) {
          choices.clear();
          nearest = distance;
        }
        choices.add(tile.base);
      }
      board[cell] = choices.isEmpty
          ? ElementTile.values[random.nextInt(4)]
          : choices.elementAt(random.nextInt(choices.length));
    }
  }

  void _applyMarks(
    ElementStroke action,
    ({Set<int> hits, Set<int> gold}) marks,
    int initialFlowers,
  ) {
    final hits = marks.hits;

    if (level.canals.isNotEmpty) {
      filledCanalCells.addAll(canalGates.where(hits.contains).toList());
    }
    gilded.addAll(marks.gold);
    if (level.gilding && legacyGilding) {
      gilded.addAll(hits.where((i) => !masked.contains(i)));
    }
    final touched = {for (final wave in action.resolutions) ...wave.vineHits};
    if (scrolls.isNotEmpty) {
      final struck = fixedScrolls ? touched : _struckScrolls;
      reclosedScroll = halfOpenScrolls
          .where((i) => !struck.contains(i))
          .firstOrNull;
      scrolls.removeWhere(
        (i) => struck.contains(i) && halfOpenScrolls.contains(i),
      );
      _revealedScrolls.retainAll(scrolls);
      inscriptions = {for (final i in scrolls) i: ?inscriptions[i]};
      halfOpenScrolls
        ..clear()
        ..addAll(scrolls.where(struck.contains));
      _struckScrolls.clear();
    }
    if (shutters.isNotEmpty) {
      shutters.removeWhere(
        (i) => touched.contains(i) && openShutters.contains(i),
      );
      openShutters
        ..retainAll(shutters)
        ..addAll(shutters.where(touched.contains));
    }
    if (flowers.isNotEmpty && initialFlowers == flowers.length) {
      final eligible = [
        for (final (i, tile) in board.indexed)
          if (tile.canBloom &&
              !occupied(i) &&
              !covered(i) &&
              flowers.every(
                (j) =>
                    (size.rowOf(i) - size.rowOf(j)).abs() > 1 ||
                    (size.columnOf(i) - size.columnOf(j)).abs() > 1,
              ))
            i,
      ]..shuffle(math.Random((refillSeed ?? level.seed) + 31 * moves));
      flowers.addAll(_coverOrder(eligible).take(2));
    }
    for (final goal in level.goals.keys) {
      if (!goal.boardMark) continue;
      progress[goal] = switch (goal) {
        ElementTile.canal => filledCanalCells.length,
        ElementTile.scroll => level.scrolls.length - scrolls.length,
        ElementTile.shutter => level.shutters.length - shutters.length,
        ElementTile.flower => level.flowers.length - flowers.length,
        _ => gilded.length,
      };
    }
  }
}
