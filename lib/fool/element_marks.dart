part of 'element_deal.dart';

extension BoardMarks on ElementDeal {
  bool _marksBoard(ElementStroke action) =>
      !(action.clockwise != null ||
          action.kind == ElementMove.renew ||
          action.kind == ElementMove.transmute ||
          action.kind == ElementMove.grow ||
          action.kind == ElementMove.equalize);

  Set<int> gildingWave(ElementStroke action, int index) =>
      _goldThrough(action, index, cumulative: false);

  Set<int> _goldThrough(
    ElementStroke action,
    int index, {
    required bool cumulative,
  }) {
    final start = _marksBoard(action) ? 0 : 1;
    if (index < start) return const {};
    var state = this;
    if (action.clockwise case final clockwise?) {
      state = _previewDeal().._copySupplyAndBoard(this);
      state._turn(
        BoardTurn(size, clockwise: clockwise, legacyRotation: legacyRotation),
      );
    }
    final visible = {...state.gilded};
    final result = <int>{};
    for (var i = start; i <= index; i++) {
      final wave = state._contactWave(action, i, visible);
      if (cumulative || i == index) result.addAll(wave);
      if (i < index) visible.addAll(wave);
    }
    return result;
  }

  bool _touchesGold(int cell, Set<int> visible) =>
      !masked.contains(cell) &&
      (visible.contains(cell) || size.neighbours(cell).any(visible.contains));

  Set<int> _contactWave(ElementStroke action, int index, Set<int> visible) {
    final gold = index == 0 ? _tracedGold(action) : <int>{};
    _addBlastGold(action, index, gold);
    gold.removeAll(masked);
    final shot = action.resolutions.isEmpty ? null : action.resolutions[index];
    final origin = shot?.origin ?? shot?.echoOrigin;
    bool touches(int cell) => _touchesGold(cell, visible);
    final connected =
        shot?.chainedGold == true ||
        action.kind == ElementMove.order &&
            _touchesGold(action.path.first, gilded) ||
        index == 0 && action.path.isNotEmpty && touches(action.path.first) ||
        origin != null && touches(origin) ||
        shot != null && shot.zincArcs.any((line) => touches(line.first)) ||
        shot != null && shot.spellPaths.any((ray) => touches(ray.$2.first)) ||
        gold.any(touches);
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
      final layer = _surfaceLayer(cell);
      if (layer != null &&
          layer.type.scoring == Scoring.release &&
          (layer.open == null || layer.open!.contains(cell))) {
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
          !action.isShape ||
          wave.zincArcs.isNotEmpty ||
          wave.spellPaths.isNotEmpty) {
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
    final path = action.path;
    final gold = level.spreadsByContact ? _strokeGold(action) : <int>{};
    if (!_marksBoard(action)) return (hits: <int>{}, gold: gold);
    final hits = <int>{
      ...action.firstImpact,
      for (var i = 1; i < action.resolutions.length; i++)
        ...action.waveImpact(i),
    };
    if (action.kind == ElementMove.diamond) {
      final match = inheritedTile(path, path.first);
      final interior = !legacyShapeInterior && level.canals.isNotEmpty
          ? _outline(size.diamondCorners(path)!, true)!.inside
          : const <int>{};
      hits.removeWhere(
        (i) =>
            !interior.contains(i) &&
            !match.tracesWith(board[i]) &&
            !action.resolutions
                .skip(1)
                .any((wave) => wave.targets.contains(i)) &&
            _elementTarget(board[i]),
      );
    }
    return (hits: hits, gold: gold);
  }

  Set<int> _strokeGold(ElementStroke action) => _goldThrough(
    action,
    math.max(0, action.resolutions.length - 1),
    cumulative: true,
  );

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
        if (board[cell].goalKey != tile.goalKey && _stockFull(tile.goalKey)) {
          continue;
        }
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
  ) {
    final hits = marks.hits;

    if (level.canals.isNotEmpty &&
        ObjectType.canal.propagation == Propagation.route) {
      filledCanalCells.addAll(canalGates.where(hits.contains).toList());
    }
    gilded.addAll(marks.gold);
    final touched = {for (final wave in action.resolutions) ...wave.vineHits};
    _finishLayers(touched);
    for (final goal in level.goals.keys) {
      if (!goal.boardMark) continue;
      progress[goal] = switch (goal.type.scoring) {
        Scoring.route => filledCanalCells.length,
        Scoring.release => level.layers[goal]!.length - _stock(goal),
        Scoring.area => gilded.length,
        _ => throw StateError('Missing progress rule for ${goal.name}'),
      };
    }
  }
}
