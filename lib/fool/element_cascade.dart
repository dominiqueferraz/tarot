part of 'element_deal.dart';

class _RayFeedback {
  _RayFeedback(this.mirrors, [_RayFeedback? previous])
    : reflections = [...?previous?.reflections],
      blocked = previous?.blocked ?? false;

  final bool mirrors;
  final List<List<int>> reflections;
  bool blocked;
}

extension ElementCascade on ElementDeal {
  bool _exposed(int cell, int? source, _RayFeedback? paths) {
    final side = facing[cell];
    if (side == null) return true;
    if (source == null) return false;
    final dx = (size.columnOf(source) - size.columnOf(cell)).sign;
    final dy = (size.rowOf(source) - size.rowOf(cell)).sign;
    final opening = BoardDirection.values[side];
    final exposed = dx == opening.dx && dy == opening.dy;
    if (!exposed) paths?.blocked = true;
    return exposed;
  }

  bool get _hasMirror => facing.keys.any((i) => board[i] == ElementTile.mirror);

  Iterable<int> _beam(
    int origin,
    int dx,
    int dy, {
    int? reach,
    bool antimony = false,
    _RayFeedback? paths,
    int? jump,
  }) sync* {
    var cell = origin;
    var left = reach;
    final seen = <(int, int, int)>{};
    final path = <int>[origin];
    while (left == null || left > 0) {
      final previous = cell;
      final next =
          jump ?? size.cellAt(size.columnOf(cell) + dx, size.rowOf(cell) + dy);
      if (next == null || next == origin) return;
      jump = null;
      cell = next;
      final tile = board[cell];
      if (tile == ElementTile.mirror) {
        final side = facing[cell]!;
        final nx = side == 0 || side == 3 ? -1 : 1;
        final ny = side < 2 ? -1 : 1;
        if (dx * nx + dy * ny >= 0) {
          paths?.blocked = true;
          return;
        }
        if (!seen.add((cell, dx, dy))) return;
        if (seen.length == 1) paths?.reflections.add(path);
        path.add(cell);
        yield cell;
        (dx, dy) = side.isEven ? (-dy, -dx) : (dy, dx);
        left = reach;
        continue;
      }
      if (left != null) left--;
      if (tile == ElementTile.water) {
        if (antimony) return;
        continue;
      }
      path.add(cell);
      if (!tile.directional || _exposed(cell, previous, paths)) yield cell;
      if (antimony &&
          (tile == ElementTile.stone ||
              tile.isIron ||
              tile == ElementTile.bell ||
              tile.directional)) {
        return;
      }
    }
  }

  Iterable<int> _upward(int origin, _RayFeedback? paths) sync* {
    if (_hasMirror) {
      yield* _beam(origin, 0, -1, antimony: true, paths: paths);
      return;
    }
    for (var i = origin - size.columns; i >= 0; i -= size.columns) {
      final tile = board[i];
      if (tile == ElementTile.water) break;
      yield i;
      if (tile == ElementTile.stone ||
          tile.isIron ||
          tile == ElementTile.bell ||
          tile.directional) {
        break;
      }
    }
  }

  Set<int> _cardFootprint(int origin, [_RayFeedback? paths]) {
    if (board[origin] == ElementTile.antimony) {
      return _upward(origin, paths).toSet();
    }
    final cells = <int>{};
    final rank = board[origin].rank;
    final reach = rank == 10
        ? math.max(size.columns, size.rows)
        : rank >= 8
        ? 3
        : 2;
    if (_hasMirror) {
      for (var dx = -1; dx <= 1; dx++) {
        for (var dy = -1; dy <= 1; dy++) {
          if (dx == 0 && dy == 0) continue;
          final diagonal = dx != 0 && dy != 0;
          final length = diagonal
              ? switch (rank) {
                  3 || 5 || 7 => 1,
                  6 => 2,
                  9 => 3,
                  _ => 0,
                }
              : switch (rank) {
                  2 || 5 => 1,
                  4 || 7 => 2,
                  8 => 3,
                  10 => null,
                  _ => 0,
                };
          if (length != 0) {
            cells.addAll(_beam(origin, dx, dy, reach: length, paths: paths));
          }
        }
      }
      return cells;
    }
    for (var dy = -reach; dy <= reach; dy++) {
      for (var dx = -reach; dx <= reach; dx++) {
        final reaches = switch (rank) {
          2 => dx.abs() + dy.abs() == 1,
          3 => dx.abs() == 1 && dy.abs() == 1,
          5 => math.max(dx.abs(), dy.abs()) == 1,
          6 || 9 => dx != 0 && dx.abs() == dy.abs(),
          7 => ((dx == 0) != (dy == 0)) || dx.abs() == 1 && dy.abs() == 1,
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

  Map<int, int> _ironSparkHits(Map<int, int> sparks) {
    if (sparks.isEmpty || level.ironCells.isEmpty) return const {};
    final hits = <int, int>{};
    for (final cell in sparks.values) {
      if (board[cell].isIron) {
        hits.update(cell, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return hits;
  }

  int reflectionOf(int cell) =>
      cell + size.columns - 1 - 2 * size.columnOf(cell);

  Set<int> _legacyPhosphorus(Iterable<int> cleared) => {
    for (final cell in cleared)
      for (final next in size.neighbours(cell))
        if (board[next].isPhosphorus) next,
  };

  Set<int> _connectedSalt(Set<int> hits) {
    final pending = [
      for (final i in hits)
        if (board[i].grain) i,
    ];
    if (pending.isEmpty) return hits;
    final result = {...hits};
    while (pending.isNotEmpty) {
      for (final cell in size.neighbours(pending.removeLast())) {
        if (board[cell].grain && result.add(cell)) pending.add(cell);
      }
    }
    return result;
  }

  bool _canHit(ElementTile tile) =>
      _elementTarget(tile) ||
      tile.numbered ||
      tile.frozen ||
      tile.pip ||
      tile == ElementTile.bell ||
      tile == ElementTile.stone ||
      tile.directional ||
      tile == ElementTile.wild;

  Iterable<int> _reactionTargets(int source, _RayFeedback? paths) sync* {
    final tile = board[source];
    if (tile == ElementTile.antimony) {
      yield* _upward(source, paths);
    } else if (tile == ElementTile.silver) {
      final other = reflectionOf(source);
      if (other == source) return;
      if (board[other] == ElementTile.mirror) {
        final distance = other - source;
        yield* _beam(
          source,
          distance.sign,
          0,
          reach: distance.abs(),
          paths: paths,
          jump: other,
        );
      } else if (_exposed(other, source, paths)) {
        yield other;
      }
    } else if (paths?.mirrors == true) {
      for (final dir in BoardDirection.values) {
        yield* _beam(source, dir.dx, dir.dy, paths: paths);
      }
    } else {
      for (var i = 0; i < board.length; i++) {
        if (i != source &&
            (size.columnOf(i) == size.columnOf(source) ||
                size.rowOf(i) == size.rowOf(source))) {
          yield i;
        }
      }
    }
  }

  Set<int> _react(
    Set<int> direct,
    int? origin,
    _RayFeedback? paths,
    void Function(int, int) reflect, {
    List<Set<int>>? reactions,
  }) {
    if (!level.hasSilver && !level.hasTin && !level.hasAntimony) return direct;
    bool reacts(int i) =>
        !covered(i) &&
        (board[i] == ElementTile.tin ||
            board[i] == ElementTile.silver ||
            board[i] == ElementTile.antimony);
    final queue = direct.where(reacts).toList();
    if (queue.isEmpty) return direct;
    final reached = {...direct};
    for (var index = 0; index < queue.length; index++) {
      final source = queue[index];
      final reaction = reactions == null ? null : <int>{};
      for (final i in _reactionTargets(source, paths)) {
        if (i == origin ||
            board[i] == ElementTile.mirror ||
            paths?.mirrors != true && !_exposed(i, source, paths)) {
          continue;
        }
        if (!_canHit(board[i])) {
          if (covered(i)) reaction?.add(i);
          continue;
        }
        if (board[source] == ElementTile.silver) {
          reflect(source, reflectionOf(source));
        }
        reaction?.add(i);
        if (reached.add(i) && reacts(i)) queue.add(i);
      }
      if (reaction != null) reactions!.add(reaction);
    }
    return reached;
  }

  Set<int> _legacyResonance(Set<int> hits) {
    if (!level.hasTin) return hits;
    final tin = hits.where((i) => board[i] == ElementTile.tin).toList();
    if (tin.isEmpty) return hits;
    return {
      ...hits,
      for (var i = 0; i < board.length; i++)
        if ((board[i].isCopper || board[i] == ElementTile.tin) &&
            tin.any(
              (source) =>
                  size.rowOf(source) == size.rowOf(i) ||
                  size.columnOf(source) == size.columnOf(i),
            ))
          i,
    };
  }

  ElementStroke? finishCascade() {
    if (!won) return null;
    final cards = _numberedCells.toSet();
    if (cards.isEmpty) return null;
    return _resolve(ElementMove.tap, [cards.first], {}, cards, finishing: true);
  }

  Iterable<int> get _numberedCells => board.indexed
      .where((entry) => entry.$2.numbered && !covered(entry.$1))
      .map((entry) => entry.$1);

  ElementRefill _refillFrame(List<int> armed, Map<int, int> falls) => (
    board: List.of(board),
    falls: Map.of(falls),
    wallStrength: Map.of(_wallStrength),
    rooted: Set.of(rooted),
    fences: Set.of(fences),
    vines: Set.of(vines),
    stains: Set.of(stains),
    scrolls: scrolls.difference(halfOpenScrolls.intersection(_struckScrolls)),
    halfOpenScrolls: halfOpenScrolls.difference(_struckScrolls),
    presses: Set.of(presses),
    armed: List.of(armed),
    progress: Map.of(progress),
  );

  void _scatterGold(Set<int> hits, int rank, Map<int, ElementTile> changes) {
    final extra = rank >= 8
        ? 3
        : rank >= 5
        ? 2
        : 1;
    final ingots =
        hits.where((i) => !covered(i) && board[i] == ElementTile.gold).toList()
          ..sort();
    for (final cell in ingots) {
      hits.remove(cell);
      int distance(int i) =>
          (size.columnOf(cell) - size.columnOf(i)).abs() +
          (size.rowOf(cell) - size.rowOf(i)).abs();
      final space =
          [
            for (final (i, tile) in board.indexed)
              if (tile.pip &&
                  !hits.contains(i) &&
                  !changes.containsKey(i) &&
                  !occupied(i) &&
                  !rooted.contains(i) &&
                  !covered(i))
                i,
          ]..sort((a, b) {
            final delta = distance(a) - distance(b);
            return delta == 0 ? a.compareTo(b) : delta;
          });
      if (space.length < extra) continue;
      changes[cell] = ElementTile.nugget;
      for (final i in space.take(extra)) {
        changes[i] = ElementTile.nugget;
      }
    }
  }

  ElementStroke _resolve(
    ElementMove kind,
    List<int> path,
    Set<int> shapeCells,
    Set<int> cards, {
    Map<int, ElementTile> shapeAbsorption = const {},
    _RayFeedback? sweepPaths,
    bool prepared = false,
    bool finishing = false,
    List<List<int>> arcs = const [],
    Set<int>? initialAgeing,
    List<List<int>> rays = const [],
    Map<int, int> sparkHits = const {},
  }) {
    final stages = <ElementResolution>[];
    final ironSparks = _ironSparkHits(sparkHits);
    var pending = cards.toList();
    var goldCards = const <int>{};
    ({int origin, ElementTile card, Set<int> cells, _RayFeedback? paths})? echo;
    var active = this;
    var ageing = initialAgeing ?? <int>{};
    ElementRefill? refill = arcs.isNotEmpty
        ? _refillFrame(pending, fallRows)
        : finishing
        ? _refillFrame(pending, const {})
        : null;
    var isShape =
        kind != ElementMove.tap &&
        kind != ElementMove.crackFire &&
        kind != ElementMove.attract &&
        kind != ElementMove.order;
    while (true) {
      final landing = stages.isEmpty ? _lionTarget : null;
      final repeat = arcs.isEmpty ? echo : null;
      if (repeat != null) echo = null;
      final origin = isShape || repeat != null || arcs.isNotEmpty
          ? null
          : pending.removeAt(0);
      final paths = active.facing.isEmpty
          ? null
          : _RayFeedback(
              active._hasMirror,
              isShape ? sweepPaths : repeat?.paths,
            );
      final blast = arcs.isNotEmpty
          ? {for (final line in arcs) ...line}
          : repeat?.cells ??
                (origin == null
                    ? {...shapeCells, ...cards}
                    : active.board[origin].numbered ||
                          active.board[origin] == ElementTile.antimony
                    ? active._cardFootprint(origin, paths)
                    : {origin});
      final direct = arcs.isNotEmpty
          ? blast.where((i) => _canHit(active.board[i])).toSet()
          : isShape
          ? kind == ElementMove.sweep
                ? blast
                      .where(
                        (i) =>
                            active.board[i] != ElementTile.pope &&
                            active.board[i] != ElementTile.lovers &&
                            active.board[i] != ElementTile.justice &&
                            active.board[i] != ElementTile.wheel &&
                            active.board[i] != ElementTile.elastic &&
                            active.board[i] != ElementTile.strength &&
                            active.board[i] != ElementTile.hermit &&
                            active.board[i] != ElementTile.chariot &&
                            (!legacyInteractions ||
                                active.board[i] != ElementTile.gold &&
                                    active.board[i] != ElementTile.lead),
                      )
                      .toSet()
                : blast
          : blast.where((cell) {
              final tile = active.board[cell];
              return (tile == ElementTile.pope &&
                      repeat == null &&
                      active.board[origin!].numbered) ||
                  tile == ElementTile.gold ||
                  _canHit(tile);
            }).toSet();
      if (active.facing.isNotEmpty) {
        final source =
            isShape &&
                (kind == ElementMove.sweep || kind == ElementMove.whirlwind)
            ? path.first
            : repeat?.origin ?? origin;
        if (paths?.mirrors == true &&
            source != null &&
            !(isShape && kind == ElementMove.whirlwind)) {
          direct.removeWhere(
            (i) => !active.covered(i) && active.board[i] == ElementTile.mirror,
          );
        } else {
          final breaksMirror =
              isShape &&
              (kind == ElementMove.trace || kind == ElementMove.spark) &&
              path.isNotEmpty &&
              active.board[path.last] == ElementTile.mirror;
          direct.removeWhere((i) {
            if (active.covered(i)) return false;
            if (active.board[i] == ElementTile.mirror) {
              return !breaksMirror || i != path.last;
            }
            if (arcs.any(
              (arc) =>
                  arc.contains(i) &&
                  (active._exposed(i, arc.first, null) ||
                      active._exposed(i, arc.last, null)),
            )) {
              return false;
            }
            if (kind == ElementMove.trace &&
                isShape &&
                path.length >= 3 &&
                i == path.last &&
                active._obstacleEnd(path[path.length - 2], i)) {
              return false;
            }
            return !active._exposed(i, source, paths);
          });
        }
      }
      if (landing != null && landing != homeCell) direct.add(landing);
      final firingCard =
          repeat?.card ?? (origin == null ? null : active.board[origin]);
      if (origin != null &&
          direct.any(
            (i) => !active.covered(i) && active.board[i] == ElementTile.pope,
          )) {
        echo = (
          origin: origin,
          card: active.board[origin],
          cells: blast,
          paths: paths == null ? null : _RayFeedback(paths.mirrors, paths),
        );
      }
      Map<int, int>? reflections;
      if (legacyInteractions && level.hasSilver) {
        for (final cell in direct) {
          if (active.board[cell] != ElementTile.silver) continue;
          final other = reflectionOf(cell);
          final tile = active.board[other];
          if (other != cell &&
              other != origin &&
              (tile.traceableElement ||
                  tile.isIron ||
                  tile.numbered ||
                  tile.frozen ||
                  tile.pip ||
                  tile == ElementTile.silver ||
                  tile == ElementTile.tin ||
                  tile == ElementTile.bell ||
                  tile == ElementTile.stone ||
                  tile == ElementTile.wild)) {
            (reflections ??= {})[cell] = other;
          }
        }
        if (reflections != null) direct.addAll(reflections.values);
      }
      final reactions =
          !legacyOpeningRules &&
              (active.vines.isNotEmpty || active.stains.isNotEmpty)
          ? <Set<int>>[]
          : null;
      final resonant = legacyInteractions
          ? active._legacyResonance(direct)
          : active._react(direct, origin, paths, (source, target) {
              (reflections ??= {})[source] = target;
            }, reactions: reactions);
      final targets = legacyConnectedSalt
          ? active._connectedSalt(resonant)
          : resonant;
      final footprint = reflections == null && identical(resonant, direct)
          ? blast
          : {...blast, ...resonant};
      final absorbed = <int, ElementTile>{
        if (isShape) ...shapeAbsorption,
        if (firingCard?.cardSuit case final suit?)
          for (final cell in footprint)
            if (active.board[cell].absorbs(suit))
              cell: firingCard!.rank == 2
                  ? suit
                  : suit.filledCard(firingCard.rank - 1),
      };
      if (level.hasGold && (firingCard != null || !legacyInteractions)) {
        active._scatterGold(targets, firingCard?.rank ?? 2, absorbed);
      }
      if (landing != null && landing != homeCell) targets.add(landing);
      if (prepared && stages.isEmpty) targets.addAll(shapeCells);
      final damage = moves < legacyStoneMoves
          ? firingCard?.rank ?? math.max(1, rays.length)
          : 1;
      bool disappears(int cell) =>
          (active.board[cell] != ElementTile.bell ||
              active._owed(ElementTile.bell) == 1) &&
          active.board[cell] != ElementTile.lead &&
          (active.board[cell] == ElementTile.stone
              ? active.wallStrengthAt(cell) <= damage
              : active.board[cell].grain && _burnsThroughSalt(kind) ||
                    active.board[cell].hits <=
                            (isShape ? ironSparks[cell] ?? 1 : 1) &&
                        !active.board[cell].frozen);
      bool hit(int i) =>
          targets.contains(i) ||
          absorbed.containsKey(i) ||
          footprint.contains(i) ||
          reactions?.any((hit) => hit.contains(i)) == true;
      final inkHits = legacyAdjacency || active.stains.isEmpty
          ? const <int>{}
          : active.stains.where(hit).toSet();
      final vineHits =
          active.vines.isEmpty &&
              active.flowers.isEmpty &&
              active.scrolls.isEmpty &&
              active.shutters.isEmpty
          ? const <int>{}
          : {
              ...active.vines,
              ...active.flowers,
              ...active.scrolls,
              ...active.shutters,
            }.where((i) => !inkHits.contains(i) && hit(i)).toSet();
      if (vineHits.isNotEmpty || inkHits.isNotEmpty) {
        final blocked = {...vineHits, ...inkHits};
        if (legacyObstacleHits && reactions != null && reactions.isNotEmpty) {
          final released = blocked.intersection(blast);
          for (final reaction in reactions) {
            blocked.removeAll(
              reaction
                  .intersection(released)
                  .where(
                    (i) => !inkHits.contains(i) || !active.vines.contains(i),
                  ),
            );
            released.addAll(reaction.where(active.covered));
          }
        }
        targets.removeAll(blocked);
        absorbed.removeWhere((i, _) => blocked.contains(i));
        pending.removeWhere(blocked.contains);
      }
      final clear = <int>{
        ?origin,
        if (kind == ElementMove.order && stages.isEmpty) path.first,
      };
      for (final cell in targets) {
        if (active.board[cell].numbered) {
          if (!pending.contains(cell)) pending.add(cell);
        } else {
          clear.add(cell);
        }
      }
      pending.removeWhere(clear.contains);
      final rings = active.hasBell && clear.contains(active.level.bellCell);
      final pulse = rings
          ? active._echoSelection(clear, pending, {
              if (!legacyOpeningRules)
                for (final cell in active.vines)
                  if (!vineHits.contains(cell) &&
                      !(legacyAdjacency &&
                          active.size
                              .neighbours(cell)
                              .any((i) => clear.contains(i) && disappears(i))))
                    cell,
              if (!legacyAdjacency) ...active.stains.difference(inkHits),
            })
          : const <int>{};
      for (final cell in pulse) {
        if (active.board[cell].pip) {
          clear.add(cell);
          targets.add(cell);
        } else {
          pending.add(cell);
        }
      }
      final expire = !finishing && pending.isEmpty && echo == null
          ? active._expiring(clear, identical(active, this) ? null : ageing)
          : const <int>{};
      final disappearing = <int>{
        for (final cell in clear)
          if (disappears(cell)) cell,
        if (landing != null && landing != homeCell) landing,
        ...expire,
      };
      if (legacyAdjacency && level.hasPhosphorus) {
        final adjacent = active._legacyPhosphorus(disappearing);
        targets.addAll(adjacent);
        clear.addAll(adjacent);
        disappearing.addAll(
          adjacent.where((i) => active.board[i] == ElementTile.phosphorusBlack),
        );
      }
      stages.add((
        chainedGold: repeat == null
            ? goldCards.contains(origin)
            : stages.last.chainedGold,
        echoOrigin: repeat?.origin,
        zincArcs: arcs,
        pulse: pulse,
        reflections: reflections ?? const {},
        reflectedPaths: paths?.reflections ?? const [],
        blocked: paths?.blocked ?? false,
        origin:
            (kind == ElementMove.sweep || kind == ElementMove.whirlwind) &&
                isShape
            ? path.first
            : origin,
        targets: targets,
        vineHits: vineHits,
        inkHits: inkHits,
        footprint: footprint,
        absorbed: absorbed,
        disappearing: disappearing,
        refillBefore: refill,
      ));
      if (!finishing && pending.isEmpty && echo == null) {
        return ElementStroke._(
          kind,
          path,
          stages.first.targets,
          resolutions: stages,
          burnouts: expire,
          sparkLines: rays,
          sparkHits: sparkHits,
          stoneDamage: damage,
          tail: identical(active, this) && !prepared
              ? null
              : (
                  state: active,
                  cells: clear,
                  ageing: prepared && identical(active, this)
                      ? _ageingPieces
                      : ageing,
                ),
        );
      }
      if (!finishing && identical(active, this)) {
        active = _previewDeal().._copySupplyAndBoard(this);
        ageing = initialAgeing ?? _ageingPieces;
      }
      final destinations = <int, int>{};
      final drawn = active._clearAndDrop(
        kind,
        path,
        clear,
        escortEnd:
            landing ??
            (isShape && path.isNotEmpty && isAnimal(path.first)
                ? path.last
                : null),
        absorbed: absorbed,
        vineHits: vineHits,
        inkHits: inkHits,
        ironHits: isShape ? ironSparks : const {},
        stoneDamage: damage,
        refill: !finishing || stages.length <= 3,
        score: !finishing,
        traceForms:
            landing == null &&
                kind != ElementMove.elastic &&
                (isShape || prepared && stages.length == 1)
            ? active._wildForms(path)
            : const {},
        destinations: destinations,
      );
      if (!_guidedSupply) active._limitRefills(drawn);
      if (level.gilding && connectedGilding) {
        final shot = stages.last;
        final spreads =
            shot.chainedGold ||
            gilded.contains(shot.origin) ||
            gilded.contains(shot.echoOrigin);
        goldCards = {
          for (final cell in pending)
            if (goldCards.contains(cell) ||
                spreads && (targets.contains(cell) || pulse.contains(cell)))
              destinations[cell]!,
        };
      }
      pending = [for (final cell in pending) destinations[cell]!];
      arcs = level.hasZinc ? active._zincArcs() : const [];
      if (finishing) {
        pending = {...pending, ..._numberedCells}.toList();
        if (pending.isEmpty && echo == null && arcs.isEmpty) {
          return ElementStroke._(
            kind,
            path,
            stages.first.targets,
            resolutions: stages,
          );
        }
      }
      ageing = {
        for (final cell in ageing)
          if (!clear.contains(cell)) destinations[cell]!,
      };
      refill = active._refillFrame(pending, active.fallRows);
      isShape = false;
    }
  }

  ElementDeal _previewDeal({bool forGains = false}) => ElementDeal(
    puzzle,
    settleOpening: false,
    pace: forGains ? pace : RefillPace.standard,
    adaptiveRecovery: !forGains || adaptiveRecovery,
    practicedShapes: forGains && practicedShapes,
    refillSeed: forGains || !legacyIntervals ? refillSeed : null,
    refillBudget: _refillBudget,
    elementCooldown: elementCooldown,
    persistentHome: persistentHome,
    legacyPowerMoves: legacyPowerMoves,
    legacyShapeMoves: legacyShapeMoves,
    legacySaltMoves: legacySaltMoves,
    legacySparkMoves: legacySparkMoves,
    legacyStoneMoves: legacyStoneMoves,
    legacyFireMoves: legacyFireMoves,
    legacyDiamondMoves: legacyDiamondMoves,
    legacyFollowUpMoves: legacyFollowUpMoves,
    legacyMercury: legacyMercury,
    legacyConnectedSalt: legacyConnectedSalt,
    legacyOpeningRules: legacyOpeningRules,
    legacyAdjacency: legacyAdjacency,
    legacyObstacleHits: legacyObstacleHits,
    legacyGoalSupply: legacyGoalSupply,
    legacyRotation: legacyRotation,
    legacyIntervals: legacyIntervals,
    legacySupply: legacySupply,
    legacyCardSupply: legacyCardSupply,
    legacyShapeRefill: legacyShapeRefill,
    legacyGilding: legacyGilding,
    connectedGilding: connectedGilding,
    fixedScrolls: fixedScrolls,
    legacyInteractions: legacyInteractions,
    legacySquirrel: legacySquirrel,
  );

  void _copySupplyAndBoard(ElementDeal other) {
    _legacyClears = other._legacyClears?.toSet();
    _level = other.level;
    if (level.hasMarks) {
      scrolls
        ..clear()
        ..addAll(other.scrolls);
      _struckScrolls
        ..clear()
        ..addAll(other._struckScrolls);
      halfOpenScrolls
        ..clear()
        ..addAll(other.halfOpenScrolls);
      shutters
        ..clear()
        ..addAll(other.shutters);
      openShutters
        ..clear()
        ..addAll(other.openShutters);
      flowers
        ..clear()
        ..addAll(other.flowers);
      filledCanalCells
        ..clear()
        ..addAll(other.filledCanalCells);
      gilded
        ..clear()
        ..addAll(other.gilded);
    }
    _masked = other.masked;
    _quarterTurns = other.quarterTurns;
    _missedTurn = other._missedTurn;
    _outlinesForTurn = other._outlinesForTurn;
    facing
      ..clear()
      ..addAll(other.facing);
    stains
      ..clear()
      ..addAll(other.stains);
    animalCell = other.animalCell;
    _escaped = other._escaped;
    secondFoal = other.secondFoal;
    harnessed
      ..clear()
      ..addAll(other.harnessed);
    _home = other._home;
    partnerMoved = other.partnerMoved;
    board.setAll(0, other.board);
    vines
      ..clear()
      ..addAll(other.vines);
    fences
      ..clear()
      ..addAll(other.fences);
    rooted
      ..clear()
      ..addAll(other.rooted);
    presses
      ..clear()
      ..addAll(other.presses);
    _wallStrength
      ..clear()
      ..addAll(other._wallStrength);
    _seed = other._seed;
    arrivals = other.arrivals;
    _zincDraws = other._zincDraws;
    _saltArrivals = other._saltArrivals;
    if (level.stagedRefills) _elementSupply.addAll(other._elementSupply);
    _columnArrivals.setAll(0, other._columnArrivals);
    _columnRuns.setAll(0, other._columnRuns);
    _previousSalt = other._previousSalt;
    _repeatedSalt = other._repeatedSalt;
    _saltThisMove
      ..clear()
      ..addAll(other._saltThisMove);
    _uniformMoves = other._uniformMoves;
    _waveTile = other._waveTile;
    _mixedWave = other._mixedWave;
    _pairCooldown = other._pairCooldown;
    _pairThisMove = other._pairThisMove;
    moves = other.moves;
    progress
      ..clear()
      ..addAll(other.progress);
  }
}
