part of 'element_deal.dart';

Set<int> _doubleSeeds(Map<int, List<int>>? flights) {
  if (flights == null || flights.isEmpty) return const {};
  final seen = <int>{};
  return {
    for (final target in flights.values.expand((v) => v))
      if (!seen.add(target)) target,
  };
}

extension _ElementGravity on ElementDeal {
  void _moveInscriptions(int Function(int) destination) {
    if (inscriptions.isEmpty) return;
    inscriptions = {
      for (final entry in inscriptions.entries)
        if (scrolls.contains(entry.key)) destination(entry.key): entry.value,
    };
  }

  void _turn(BoardTurn turn) {
    _moveInscriptions(turn.cell);
    _strandedTurns = turn.positions(_strandedTurns);
    for (final cells in [
      presses,
      for (final layer in _layers) ...layer.positions,
      if (level.hasMarks) ...[gilded, filledCanalCells],
    ]) {
      final moved = cells.map(turn.cell).toList();
      cells
        ..clear()
        ..addAll(moved);
    }

    if (fences.isNotEmpty) {
      final turned = [
        for (final (a, b) in fences) fenceBetween(turn.cell(a), turn.cell(b)),
      ];
      fences
        ..clear()
        ..addAll(turned);
    }
    final barriers = turn.directions(facing, board);
    facing
      ..clear()
      ..addAll(barriers);
    final bells = turn.positions(bellMarks);
    bellMarks
      ..clear()
      ..addEntries(
        bells.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );
    final incomingStuds = turn.positions(_arrivingStuds);
    _arrivingStuds
      ..clear()
      ..addAll(incomingStuds);
    final strengths = turn.positions(_wallStrength);
    _wallStrength
      ..clear()
      ..addAll(strengths);
    final stable = turn.positions(harnessed);
    harnessed
      ..clear()
      ..addAll(stable);
    animalCell = turn.position(animalCell);
    secondFoal = turn.position(secondFoal);
    _home = turn.position(_home);
    board.setAll(0, turn.board(board));
    _previousSalt = _previousSalt.map(turn.cell).toSet();
    _repeatedSalt = _repeatedSalt.map(turn.cell).toSet();
    _level = ElementLevel.turned(level, turn);
    _masked = masked.map(turn.cell).toSet();
    _quarterTurns = turn.side(quarterTurns);
    _outlinesForTurn = null;
  }

  Set<int> _settleStroke(
    ElementStroke stroke, {
    required bool showSpread,
    List<ElementResolution>? arcs,
  }) {
    stroke = stroke._beforeZinc ?? stroke;
    var rider = stroke.lionLanding;
    stroke = stroke.effect;
    var path = stroke.path;
    if (stroke.kind == ElementMove.revolution) {
      final turn = BoardTurn(
        size,
        clockwise: path.length == 2,
        legacyRotation: legacyRotation,
      );
      _turn(turn);
      rider = turn.position(rider);
      path = [turn.cell(path.first)];
    }
    final tail = stroke._tail;
    final traceForms =
        rider == null &&
            stroke.kind != ElementMove.elastic &&
            (tail == null ||
                stroke.kind == ElementMove.crackFire && !stroke.cascades)
        ? _wildForms(path)
        : const <int, ElementTile>{};
    if (tail != null) _copySupplyAndBoard(tail.state);
    final clear = stroke.kind == ElementMove.revolution
        ? {path.first}
        : stroke._finalClear;
    final survivors = (tail?.ageing ?? _ageingPieces).difference(clear);
    final destinations = level.archive ? <int, int>{} : null;
    final incoming = _clearAndDrop(
      stroke.kind,
      path,
      clear,
      escortEnd: rider != null && (tail == null || !stroke.cascades)
          ? rider
          : tail == null && leadsCompanion(stroke)
          ? path.last
          : null,
      gaps: tail?.gaps ?? const {},
      absorbed: stroke.resolutions.lastOrNull?.absorbed ?? const {},
      vineHits: stroke.resolutions.lastOrNull?.vineHits ?? const {},
      inkHits: stroke.resolutions.lastOrNull?.inkHits ?? const {},
      expired: level.archive ? const {} : _ageBeforeFall(survivors),
      destinations: destinations,
      stoneDamage: stroke.stoneDamage,
      doubleSeeds: _doubleSeeds(stroke.resolutions.lastOrNull?.seedFlights),
      ironHits: stroke.charge != null
          ? {stroke.charge!: 2}
          : tail == null
          ? _ironSparkHits(stroke.sparkHits)
          : const {},
      traceForms: traceForms,
    );
    final ages = {for (final i in survivors) ?destinations?[i]};
    if (stroke.kind == ElementMove.renew) {
      if (!_guidedSupply) _limitRefills(incoming);
      _shuffleBoard(ages, incoming);
    }
    if (level.hasZinc) _discharge(ages, incoming, arcs);
    if (level.archive) {
      _finishArchiveMove(
        ages,
        incoming,
        showSpread,
        shuffled: stroke.kind == ElementMove.renew,
      );
      if (level.hasZinc) _discharge(<int>{}, incoming, arcs);
    }
    return incoming;
  }

  void _finishArchiveMove(
    Set<int> ageing,
    Set<int> incoming,
    bool showSpread, {
    required bool shuffled,
  }) {
    final converted = <int>{};
    int? firstPip;
    final arrivals = _modernSupply ? _landed : incoming;
    bool Function(int)? canConvert;
    int? source;
    ElementTile? converter;
    final burning = <int>{};
    var touchesSalt = false;
    final ironHits = <int, int>{};
    for (var i = 0; i < board.length; i++) {
      if (!board[i].converts || heldByCover(i)) continue;
      converter ??= board[i];
      int? pip;
      for (final j in size.neighbours(i)) {
        if (heldByCover(j)) continue;
        if (board[j].pip) {
          if (firstPip == null && pip == null && !shuffled && !legacyMercury) {
            if (canConvert == null && arrivals.contains(j)) {
              final due = _dueArrivals(arrivals, beforeSpread: true);
              if (due != null && due.slots.contains(j)) {
                canConvert = due.canConvert;
              }
            }
            if (canConvert != null && !canConvert(j)) continue;
          }
          pip ??= j;
        }
        if (legacyInteractions &&
            board[j].grain &&
            (legacyMercury || !touchesSalt)) {
          touchesSalt = true;
          converted.add(j);
        }
        if (board[j] == ElementTile.burning) burning.add(j);
      }
      if (firstPip == null && pip != null) {
        firstPip = pip;
        source = i;
      }
      if (legacyMercury && pip != null) converted.add(pip);
    }
    if (!touchesSalt && firstPip != null) converted.add(firstPip);
    if (touchesSalt) {
      for (final center in burning) {
        for (var dx = -1; dx <= 1; dx++) {
          for (var dy = -1; dy <= 1; dy++) {
            final i = size.cellAt(
              size.columnOf(center) + dx,
              size.rowOf(center) + dy,
            );
            if (i != null && board[i].isIron) {
              ironHits.update(i, (n) => n + 1, ifAbsent: () => 1);
            }
            if (legacyMercury && i != null && board[i].pip) {
              converted.add(i);
            }
          }
        }
      }
    }
    if (!shuffled && !_guidedSupply && incoming.any(converted.contains)) {
      final columns = incoming
          .where(converted.contains)
          .map(size.columnOf)
          .toSet();
      final exposed = incoming
          .where((cell) => columns.contains(size.columnOf(cell)))
          .toSet();
      _limitRefills(exposed);
      incoming.removeAll(exposed);
      return _finishArchiveMove(ageing, incoming, showSpread, shuffled: false);
    }
    final teachingMercury =
        level.tuning.hint == LessonHint.mercury &&
        moves < puzzle.compulsoryMoves;
    int? evaporated;
    if (source != null && !touchesSalt && !teachingMercury) {
      final seed = (refillSeed ?? level.seed) ^ ((moves + 1) * 0x9e3779b9);
      if (math.Random(seed).nextInt(4) < 3) evaporated = source;
    }
    final flames = {
      if (touchesSalt) ...burning,
      for (final i in ageing)
        if (board[i] == ElementTile.burning) i,
    };
    final expire = {...flames, ?evaporated};
    lastSpread = showSpread && (converted.isNotEmpty || expire.isNotEmpty)
        ? (
            board: List.of(board),
            falls: Map.of(fallRows),
            converted: converted,
            scrolls: scrolls.difference(
              halfOpenScrolls.intersection(_struckScrolls),
            ),
            halfOpenScrolls: halfOpenScrolls.difference(_struckScrolls),
            inscriptions: inscriptions,
            evaporated: evaporated,
            flames: flames,
            explosions: touchesSalt ? burning : const <int>{},
            ironHits: ironHits.keys.toSet(),
          )
        : null;
    _landed.removeAll(converted);
    for (final i in converted) {
      board[i] = converter!;
    }
    for (final i in ageing) {
      _age(i);
    }
    if (expire.isEmpty) {
      if (lastSpread != null) fallRows.clear();
      return;
    }
    final destinations = <int, int>{};
    final priorFalls = Map.of(fallRows);
    final formed = formedAt;
    final drawn = _clearAndDrop(
      ElementMove.trace,
      const [],
      {
        ...expire,
        ...ironHits.keys,
        if (legacyAdjacency && level.hasPhosphorus)
          ..._legacyPhosphorus(flames),
      },
      ironHits: ironHits,
      stoneDamage: 0,
      traceForms: const {},
      destinations: destinations,
      collect: false,
    );
    if (shuffled && !_guidedSupply) _limitRefills(drawn);
    formedAt = destinations[formed];
    if (lastSpread == null) {
      for (final entry in destinations.entries) {
        if (entry.value == animalCell || entry.value == homeCell) continue;
        fallRows[entry.value] =
            (fallRows[entry.value] ?? 0) + (priorFalls[entry.key] ?? 0);
      }
    }
    final moved = {for (final i in incoming) ?destinations[i]};
    incoming
      ..clear()
      ..addAll(moved)
      ..addAll(drawn);
  }

  Map<int, ElementTile> _wildForms(List<int> path) => {
    for (final i in path)
      if (board[i].isWildcard) i: inheritedTile(path, i),
  };

  Set<int> _clearAndDrop(
    ElementMove kind,
    List<int> path,
    Set<int> clear, {
    required int stoneDamage,
    required Map<int, ElementTile> traceForms,
    int? escortEnd,
    bool collect = true,
    bool refill = true,
    bool score = true,
    Map<int, ElementTile> absorbed = const {},
    Set<int> doubleSeeds = const {},
    Map<int, int> ironHits = const {},
    Set<int> expired = const {},
    Set<int> gaps = const {},
    Set<int>? deferred,
    Set<int> vineHits = const {},
    Set<int> inkHits = const {},
    Map<int, int>? destinations,
  }) {
    final trace = _targetTrace;
    if (trace != null) {
      destinations ??= <int, int>{};
      for (final entry in trace.origins.entries) {
        final i = entry.key;
        if (covered(i) ? vineHits.contains(i) : clear.contains(i)) {
          trace.hits.add(entry.value);
        }
      }
    }
    final holes = {
          ...gaps,
          ...expired,
          if (!refill)
            for (final (cell, tile) in board.indexed)
              if (tile == ElementTile.water) cell,
        },
        held = <int>{};
    final pushesLead =
        kind == ElementMove.advance &&
        board[path.first] == ElementTile.chariot &&
        clear.contains(path.first);
    final transmute = kind == ElementMove.transmute;
    for (final entry in absorbed.entries) {
      if (legacyObstacleHits || !covered(entry.key)) {
        if (entry.value == ElementTile.nugget) _landed.remove(entry.key);
        board[entry.key] = entry.value;
      }
    }
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (!clear.contains(i) || !legacyObstacleHits && covered(i)) continue;
      if (i == escortEnd && animal == Companion.lion) {
        holes.add(i);
        if (_wallStrength.remove(i) != null) _brokenWalls.add(i);
        final key = tile.goalKey;
        if (level.goals.containsKey(key)) {
          if (tile.type.scoring == Scoring.hit) {
            progress[key] = level.goals[key]!;
          } else {
            progress.update(key, (n) => n + 1, ifAbsent: () => 1);
          }
        }
        continue;
      }
      if (kind == ElementMove.equalize || tile.removal == Removal.deliver) {
        continue;
      }
      if (kind == ElementMove.grow) {
        board[i] = tile.grown!;
        continue;
      }
      if (transmute) {
        board[i] = ElementTile.wild;
        held.add(i);
        continue;
      }
      final extra = doubleSeeds.contains(i) ? 1 : 0;
      if (tile.type.stages == Stages.rings) {
        final left = bellMarks[i]! - 1 - extra;
        if (extra > 0) progress.update(tile, (n) => n + 1, ifAbsent: () => 1);
        if (left == 0) {
          bellMarks.remove(i);
        } else {
          bellMarks[i] = left;
          progress.update(tile, (n) => n + 1, ifAbsent: () => 1);
          continue;
        }
      }
      if (tile.type.stages == Stages.studs) {
        final remaining = _wallStrength[i]! - stoneDamage - extra;
        if (remaining > 0) {
          _wallStrength[i] = remaining;
          continue;
        }
        _wallStrength.remove(i);
        _brokenWalls.add(i);
      }
      final damage =
          tile.type.stages == Stages.harden && _burnsThroughSalt(kind)
          ? tile.hits
          : (ironHits[i] ?? 1) + extra;
      if (tile.afterDamage(damage, legacySalt: moves < legacySaltMoves)
          case final next?) {
        board[i] = next;
      } else {
        holes.add(i);
        final key = traceForms[i] ?? tile.goalKey;
        if (score &&
            (collect || tile.type.scoring == Scoring.breakage) &&
            (tile.type.scoring != Scoring.pair ||
                level.legacyElastic ||
                i == path.first) &&
            level.goals.containsKey(key)) {
          progress.update(key, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    if (kind == ElementMove.renew ||
        kind == ElementMove.equalize ||
        kind == ElementMove.grow ||
        transmute && !held.contains(path.first)) {
      holes.add(path.first);
    }
    if (legacyAdjacency && stains.isNotEmpty && !legacyOpeningRules) {
      (_legacyClears ??= <int>{}).addAll(
        holes.where(
          (i) =>
              board[i] != ElementTile.water &&
              (kind != ElementMove.make || i != path.last),
        ),
      );
    }
    if (escortEnd != null && animal == Companion.foals) {
      final second = path.first == secondFoal;
      holes.add(path.first);
      if (level.harnesses.contains(escortEnd)) {
        harnessed[escortEnd] = second || partnerMoved;
        if (!second) {
          animalCell = secondFoal;
          partnerMoved = true;
        }
        secondFoal = null;
      } else {
        if (second) {
          secondFoal = escortEnd;
        } else {
          animalCell = escortEnd;
        }
        board[escortEnd] = ElementTile.water;
      }
    } else if (escortEnd != null) {
      if (path.first == homeCell) {
        partnerMoved = !partnerMoved;
        _home = animalCell;
        animalCell = path.first;
      }
      holes.add(animalCell!);
      if (escortEnd == homeCell) {
        if (!persistentHome && !_legacyKennel) holes.add(escortEnd);
        animalCell = null;
      } else {
        animalCell = escortEnd;
        board[escortEnd] = ElementTile.water;
      }
    }
    if (animalCell case final dog?) held.add(dog);
    if (homeCell case final home?) held.add(home);
    held.addAll(level.harnesses);
    if (secondFoal case final second?) held.add(second);
    facing.removeWhere((cell, _) => holes.contains(cell));
    void holdFixed(Iterable<int> cells) {
      for (final i in cells) {
        if (board[i].type.heldInFall && !holes.contains(i)) {
          held.add(i);
        }
      }
    }

    if (_strandedTurns.isNotEmpty ||
        _landed.isNotEmpty ||
        bellMarks.isNotEmpty ||
        facing.isNotEmpty) {
      destinations ??= <int, int>{};
    }
    holdFixed(bellMarks.keys);
    if (legacyBands && hasElastic) {
      held.addAll(_liveEnds.where((i) => !holes.contains(i)));
    }
    holdFixed(_wallStrength.keys);
    holdFixed(facing.keys);
    holdFixed(level.fixedCells);
    if (level.ironCells.isNotEmpty) {
      for (final (cell, tile) in board.indexed) {
        if (tile.isIron && !holes.contains(cell)) held.add(cell);
      }
    }
    formedAt = null;
    if (kind == ElementMove.make) {
      final end = path.last;
      holes.remove(end);
      board[end] = board[path.first].filledCard(path.length - 1);
      if (presses.contains(end)) formedAt = end;
    }
    for (final layer in _fallLayers) {
      final cells = layer.cells;
      if (cells.isEmpty) continue;
      final type = layer.type;
      final pool = type.propagation == Propagation.pool;
      final hits = pool ? inkHits : vineHits;
      if (layer.open == null) {
        if (type.occupiesPiece) holes.addAll(cells.intersection(hits));
        cells.removeAll(hits);
        if (legacyAdjacency && type.propagation == Propagation.branch) {
          cells.removeWhere(
            (cell) => size.neighbours(cell).any(holes.contains),
          );
        }
        if (type.propagation == Propagation.branch &&
            level.hasObstacleCounter) {
          _countObstacles();
        }
      }
      if (type.mobility == Mobility.withHost && !fixedScrolls) {
        layer.struck!.addAll(cells.where(hits.contains));
        destinations ??= <int, int>{};
      } else if (type.mobility == Mobility.fall) {
        destinations ??= <int, int>{};
      } else if (!pool || !legacyObstacleHits) {
        held.addAll(cells);
      }
    }
    if (fences.isNotEmpty) {
      fences.removeWhere((e) => holes.contains(e.$1) || holes.contains(e.$2));
      if (level.hasObstacleCounter) _countObstacles();
      if (fences.length >= 4) {
        for (final (a, b) in fences) {
          if (b == a + 1 && enclosedByFence(a)) held.add(a);
        }
      }
    }
    presses.removeAll(holes);
    held.addAll(presses);
    fallRows.clear();
    if (deferred != null) {
      deferred.addAll(holes);
      for (var i = 0; i < board.length; i++) {
        if (holes.contains(i)) {
          board[i] = ElementTile.water;
        } else {
          destinations?[i] = i;
        }
      }
      return {};
    }
    for (final cell in held) {
      destinations?[cell] = cell;
      if (presses.contains(cell)) fallRows[cell] = 0;
    }
    final incoming = <int>{};
    var grains = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2.grain)
        .length;
    var blanks = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2.blankCard)
        .length;
    var sulfur = _sulfurStock == null
        ? 0
        : board.indexed
              .where(
                (p) =>
                    !holes.contains(p.$1) &&
                    p.$2.isSulfur &&
                    p.$2 != ElementTile.burning,
              )
              .length;
    var copper = _mixedRefill
        ? board.indexed
              .where((p) => !holes.contains(p.$1) && p.$2.isCopper)
              .length
        : 0;
    for (final lane in level.refillLanes) {
      final cells = lane.where((i) => !held.contains(i)).toList();
      final sources = cells.where((i) => !holes.contains(i)).toList();
      if (level.hasLead && sources.isNotEmpty) {
        for (var index = 1; index < sources.length; index++) {
          final lead = sources[index], below = sources[index - 1];
          if (board[lead].delivery &&
              !_movesWithHost(lead) &&
              !_movesWithHost(below) &&
              (pushesLead || !legacyInteractions && clear.contains(lead)) &&
              below - lead == size.columns) {
            sources[index] = below;
            sources[index - 1] = lead;
          }
        }
        while (sources.isNotEmpty &&
            board[sources.first].delivery &&
            !_movesWithHost(sources.first) &&
            size.rowOf(cells.first) == size.rows - 1) {
          final delivered = board[sources.removeAt(0)];
          if (score && delivered.type.scoring == Scoring.delivery) {
            progress.update(delivered.goalKey, (n) => n + 1, ifAbsent: () => 1);
          }
        }
      }
      if (kind == ElementMove.renew) {
        cells.setAll(0, [...sources, ...cells.where(holes.contains)]);
      }
      final pieces = [for (final i in sources) board[i]];
      for (var j = 0; j < cells.length; j++) {
        if (j < pieces.length) {
          board[cells[j]] = pieces[j];
          destinations?[sources[j]] = cells[j];
          if (kind == ElementMove.make && sources[j] == path.last) {
            formedAt = cells[j];
          }
          fallRows[cells[j]] = size.rowOf(cells[j]) - size.rowOf(sources[j]);
        } else if (refill) {
          final tile = _arrival(
            size.columnOf(cells[j]),
            grains,
            blanks,
            sulfur,
            copper,
          );
          board[cells[j]] = tile;
          fallRows[cells[j]] = size.rowOf(cells[j]) + 1 + j - pieces.length;
          if (tile.grain) grains++;
          if (tile.isSulfur) sulfur++;
          if (tile.isCopper) copper++;
          if (tile.blankCard) blanks++;
          if (tile.clamped) presses.add(cells[j]);
          incoming.add(cells[j]);
        } else {
          board[cells[j]] = ElementTile.water;
        }
      }
    }
    if (_strandedTurns.isNotEmpty) {
      _strandedTurns = {
        for (final e in _strandedTurns.entries)
          if (!clear.contains(e.key) && !holes.contains(e.key))
            ?destinations![e.key]: e.value,
      };
    }
    if (trace != null) {
      trace.origins = {
        for (final entry in trace.origins.entries)
          ?destinations![entry.key]: entry.value,
      };
    }
    if (_modernSupply) {
      final moved = {
        for (final i in _landed)
          if (!holes.contains(i)) ?destinations![i],
      };
      _landed
        ..clear()
        ..addAll(moved)
        ..addAll(incoming);
    }
    for (final state in [facing, bellMarks]) {
      if (state.isEmpty) continue;
      final moved = {
        for (final e in state.entries) (destinations?[e.key] ?? e.key): e.value,
      };
      state
        ..clear()
        ..addAll(moved);
    }
    for (final layer in _layers) {
      if (layer.cells.isEmpty ||
          !(layer.type.mobility == Mobility.fall ||
              layer.type.mobility == Mobility.withHost && !fixedScrolls)) {
        continue;
      }
      if (layer.type.reaction == Reaction.spell) {
        _moveInscriptions((cell) => destinations![cell]!);
      }
      for (final group in layer.positions) {
        final landed = {for (final i in group) destinations![i]!};
        group
          ..clear()
          ..addAll(landed);
      }
    }
    if (!_guidedSupply && !level.stagedRefills && _repeatedSalt.isNotEmpty) {
      final blocked = incoming.where(
        (i) => _repeatedSalt.contains(i) && board[i].grain,
      );
      for (final cell in blocked) {
        final targets = [
          for (final i in incoming)
            if (board[i].pip && !_previousSalt.contains(i)) i,
        ];
        if (targets.isEmpty) break;
        final target =
            targets[math.Random(_seed ^ cell).nextInt(targets.length)];
        board[cell] = board[target];
        board[target] = ElementTile.salt;
      }
    }
    return incoming;
  }
}
