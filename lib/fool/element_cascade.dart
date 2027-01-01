part of 'element_deal.dart';

class _RayFeedback {
  _RayFeedback(this.mirrors, [_RayFeedback? previous])
    : reflections = [...?previous?.reflections],
      blocked = previous?.blocked ?? false;

  final bool mirrors;
  final List<List<int>> reflections;
  final spells = <(ScrollSpell, List<int>)>[];
  final charges = <int, ElementTile>{};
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

  bool get _hasMirror => facing.keys.any((i) => board[i].reflects);

  Iterable<int> _beam(
    int origin,
    int dx,
    int dy, {
    int? reach,
    bool antimony = false,
    ScrollSpell? spell,
    _RayFeedback? paths,
    int? jump,
  }) sync* {
    var cell = origin;
    var left = reach;
    var rank = 1;
    final seen = <(int, int, int)>{};
    final path = <int>[origin];
    if (spell != null) paths?.spells.add((spell, path));
    while (left == null || left > 0) {
      final previous = cell;
      final next =
          jump ?? size.cellAt(size.columnOf(cell) + dx, size.rowOf(cell) + dy);
      if (next == null || next == origin) return;
      jump = null;
      cell = next;
      rank++;
      final tile = board[cell];
      if (tile.reflects) {
        final side = facing[cell]!;
        final nx = side == 0 || side == 3 ? -1 : 1;
        final ny = side < 2 ? -1 : 1;
        if (dx * nx + dy * ny >= 0) {
          paths?.blocked = true;
          return;
        }
        if (!seen.add((cell, dx, dy))) return;
        if (seen.length == 1 && spell == null) paths?.reflections.add(path);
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
      if (spell != null &&
          paths != null &&
          tile.blankCard &&
          rank <= dropRank &&
          !covered(cell)) {
        paths.charges.putIfAbsent(cell, () {
          final random = math.Random(
            _seed ^ (moves << 16) ^ (origin << 8) ^ cell,
          );
          final suit = tile.cardSuit ?? ElementTile.values[random.nextInt(4)];
          return suit.filledCard(rank);
        });
      }
      if (!tile.directional || _exposed(cell, previous, paths)) yield cell;
      if (antimony && tile.stopsAntimony) {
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
      if (tile.stopsAntimony) {
        break;
      }
    }
  }

  Set<int> _cardFootprint(int origin, [_RayFeedback? paths]) {
    if (board[origin].reaction == Reaction.upward) {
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
      tile.directional ||
      (tile.card || tile.fixedObstacle) && tile.removal.acceptsEffect;

  Iterable<int> _reactionTargets(int source, _RayFeedback? paths) sync* {
    if (inscriptions[source] case final spell?) {
      for (final sign in [-1, 1]) {
        yield* _beam(
          source,
          sign * spell.dx,
          sign * spell.dy,
          spell: spell,
          paths: paths,
        );
      }
      return;
    }
    final tile = board[source];
    if (tile.reaction == Reaction.upward) {
      yield* _upward(source, paths);
    } else if (tile.reaction == Reaction.opposite) {
      final other = reflectionOf(source);
      if (other == source) return;
      if (board[other].reflects) {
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
    } else if (tile.reaction != Reaction.cross) {
      throw StateError('No chained reaction for ${tile.type.name}');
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
    Set<int> footprint = const {},
    List<Set<int>>? reactions,
  }) {
    if (!level.hasReactions && halfOpenScrolls.isEmpty) return direct;
    bool casts(int i) =>
        halfOpenScrolls.contains(i) &&
        surfaceAt(i).reaction == Reaction.spell &&
        inscriptions.containsKey(i) &&
        !_struckScrolls.contains(i) &&
        !stains.contains(i);
    bool reacts(int i) => casts(i) || !covered(i) && board[i].reactsOnHit;
    final queue = direct.where(reacts).toList();
    for (final i in halfOpenScrolls) {
      if (!direct.contains(i) && footprint.contains(i) && casts(i)) {
        queue.add(i);
      }
    }
    if (queue.isEmpty) return direct;
    final reached = {...direct, ...queue};
    for (var index = 0; index < queue.length; index++) {
      final source = queue[index];
      final reaction = reactions == null ? null : <int>{};
      for (final i in _reactionTargets(source, paths)) {
        if (i == origin ||
            board[i].reflects ||
            paths?.mirrors != true && !_exposed(i, source, paths)) {
          continue;
        }
        if (!_canHit(board[i]) && !casts(i)) {
          if (covered(i)) reaction?.add(i);
          continue;
        }
        if (!covered(source) && board[source].reaction == Reaction.opposite) {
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
    final tin = hits.where((i) => board[i].reaction == Reaction.cross).toList();
    if (tin.isEmpty) return hits;
    return {
      ...hits,
      for (var i = 0; i < board.length; i++)
        if ((board[i].isCopper || board[i].reaction == Reaction.cross) &&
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
    bellMarks: Map.of(bellMarks),
    fences: Set.of(fences),
    vines: Set.of(vines),
    stains: Set.of(stains),
    scrolls: scrolls.difference(halfOpenScrolls.intersection(_struckScrolls)),
    halfOpenScrolls: halfOpenScrolls.difference(_struckScrolls),
    inscriptions: inscriptions,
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
        hits
            .where((i) => !covered(i) && board[i].reaction == Reaction.scatter)
            .toList()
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

  List<int> _seedTargets(int source, int wave, Set<int> used) {
    final obstacles = <int>[], elements = <int>[], cards = <int>[];
    for (final (i, tile) in board.indexed) {
      if (used.contains(i) || occupied(i) || _seedSources.contains(i)) continue;
      if (covered(i)) {
        if (!_struckScrolls.contains(i)) obstacles.add(i);
      } else if (tile.fixedObstacle) {
        if (tile.acceptsSeed && _exposed(i, source, null)) {
          obstacles.add(i);
        }
      } else if (tile.coverElement) {
        final key = tile.objective;
        if ((progress[key] ?? 0) < (level.goals[key] ?? 0)) elements.add(i);
      } else if (tile.card && _canHit(tile)) {
        cards.add(i);
      }
    }
    final random = math.Random(
      (refillSeed ?? level.seed) + 31 * moves + 137 * wave + 997 * source,
    );
    final selected = <int>[];
    bool multiple(int i) => !covered(i) && hitsRemaining(i) > 1;
    for (final group in [obstacles, elements, cards]) {
      while (group.isNotEmpty && selected.length < 3) {
        final weight = group.fold<int>(0, (n, i) => n + (multiple(i) ? 5 : 4));
        var roll = random.nextInt(weight);
        final target = group.firstWhere(
          (i) => (roll -= multiple(i) ? 5 : 4) < 0,
        );
        if (!multiple(target) || selected.contains(target)) {
          group.remove(target);
        }
        selected.add(target);
      }
    }
    return selected;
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
    final immediate = <int>{};
    var gaps = const <int>{};
    var goldCards = const <int>{};
    var goldEcho = false;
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
      final repeat = arcs.isEmpty && immediate.isEmpty ? echo : null;
      if (repeat != null) echo = null;
      final origin = isShape || repeat != null || arcs.isNotEmpty
          ? null
          : pending.removeAt(0);
      immediate.remove(origin);
      final paths = active.facing.isEmpty && active.halfOpenScrolls.isEmpty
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
                          active.board[origin].reaction == Reaction.upward
                    ? active._cardFootprint(origin, paths)
                    : {origin});
      final direct = arcs.isNotEmpty
          ? blast.where((i) => _canHit(active.board[i])).toSet()
          : isShape
          ? kind == ElementMove.sweep
                ? blast
                      .where((i) => i == path.first || _canHit(active.board[i]))
                      .toSet()
                : blast
          : blast.where((cell) {
              final tile = active.board[cell];
              return (tile == ElementTile.pope &&
                      repeat == null &&
                      active.board[origin!].numbered) ||
                  tile.reaction == Reaction.scatter ||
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
            (i) => !active.covered(i) && active.board[i].reflects,
          );
        } else {
          final breaksMirror =
              isShape &&
              (kind == ElementMove.trace || kind == ElementMove.spark) &&
              path.isNotEmpty &&
              active.board[path.last].reflects;
          direct.removeWhere((i) {
            if (active.covered(i)) return false;
            if (active.board[i].reflects) {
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
          if (active.board[cell].reaction != Reaction.opposite) continue;
          final other = reflectionOf(cell);
          final tile = active.board[other];
          if (other != cell &&
              other != origin &&
              (tile.traceableElement ||
                  tile.isIron ||
                  tile.numbered ||
                  tile.pip ||
                  tile.reaction == Reaction.opposite ||
                  tile.reaction == Reaction.cross ||
                  tile.rings ||
                  tile.hasStuds ||
                  tile.isWildcard)) {
            (reflections ??= {})[cell] = other;
          }
        }
        if (reflections != null) direct.addAll(reflections.values);
      }
      final reactions = !legacyOpeningRules && active.hasCovers
          ? <Set<int>>[]
          : null;
      var resonant = legacyInteractions
          ? active._legacyResonance(direct)
          : active._react(
              direct,
              origin,
              paths,
              (source, target) {
                (reflections ??= {})[source] = target;
              },
              footprint: blast,
              reactions: reactions,
            );
      Map<int, List<int>>? flights;
      final seedSources = active._seedSources;
      if (seedSources.isNotEmpty) {
        final used = {
          ...blast,
          ...resonant,
          ...pending,
          ?origin,
          ...?reactions?.expand((r) => r),
        };
        while (true) {
          final source = seedSources
              .where((i) => used.contains(i) && flights?.containsKey(i) != true)
              .firstOrNull;
          if (source == null) break;
          final seeds = active._seedTargets(source, stages.length, used);
          (flights ??= {})[source] = seeds;
          final impacts = active._react(seeds.toSet(), null, paths, (
            source,
            target,
          ) {
            (reflections ??= {})[source] = target;
          }, reactions: reactions);
          resonant = {...resonant, ...impacts};
          used.addAll(impacts);
          if (reactions != null) used.addAll(reactions.expand((r) => r));
        }
      }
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
            if (!active.covered(cell) && active.board[cell].acceptsTrace(suit))
              cell: firingCard!.rank == 2
                  ? suit
                  : suit.filledCard(firingCard.rank - 1),
        ...?paths?.charges,
      };
      if (level.hasGold && (firingCard != null || !legacyInteractions)) {
        active._scatterGold(targets, firingCard?.rank ?? 2, absorbed);
      }
      if (landing != null && landing != homeCell) targets.add(landing);
      if (prepared && stages.isEmpty) targets.addAll(shapeCells);
      final damage = moves < legacyStoneMoves
          ? firingCard?.rank ?? math.max(1, rays.length)
          : 1;
      final doubles = _doubleSeeds(flights);
      bool disappears(int cell) {
        final tile = active.board[cell];
        if (tile.removal == Removal.deliver) return false;
        if (tile.type.stages == Stages.harden && _burnsThroughSalt(kind)) {
          return true;
        }
        final extra = doubles.contains(cell) ? 1 : 0;
        final strength = switch (tile.type.stages) {
          Stages.studs => damage,
          Stages.damage when isShape => ironSparks[cell] ?? 1,
          _ => 1,
        };
        return active.hitsRemaining(cell) <= strength + extra;
      }

      bool hit(int i) =>
          targets.contains(i) ||
          absorbed.containsKey(i) ||
          footprint.contains(i) ||
          reactions?.any((hit) => hit.contains(i)) == true;
      final inkHits = <int>{}, vineHits = <int>{};
      for (final layer in active._layers) {
        if (layer.cells.isEmpty) continue;
        final pool = layer.type.propagation == Propagation.pool;
        if (pool && legacyAdjacency) continue;
        for (final i in layer.cells) {
          if (!inkHits.contains(i) && hit(i)) {
            (pool ? inkHits : vineHits).add(i);
          }
        }
      }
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
      final echoes = <int, Set<int>>{};
      final pulse = <int>{};
      for (final cell in active.bellMarks.keys.where(clear.contains)) {
        if (active.board[cell].reaction != Reaction.echo) continue;
        final marks = active.bellMarks[cell]!;
        final chosen = active._echoSelection(
          {...clear, ...pulse},
          pending,
          {
            if (!legacyOpeningRules)
              for (final cell in active.vines)
                if (!vineHits.contains(cell) &&
                    !(legacyAdjacency &&
                        active.size
                            .neighbours(cell)
                            .any((i) => clear.contains(i) && disappears(i))))
                  cell,
            if (!legacyAdjacency) ...active.stains.difference(inkHits),
          },
          legacyBell
              ? 3
              : doubles.contains(cell)
              ? marks + (marks - 1)
              : marks,
          doubles,
        );
        echoes[cell] = chosen;
        pulse.addAll(chosen);
      }
      for (final cell in pulse) {
        if (active.board[cell].pip) {
          clear.add(cell);
          targets.add(cell);
        } else {
          pending.add(cell);
        }
      }
      for (final entry in absorbed.entries) {
        if (entry.value.numbered &&
            active.board[entry.key].removal == Removal.fillAndFire) {
          immediate.add(entry.key);
        }
      }
      if (immediate.isNotEmpty) {
        pending = [
          ...immediate,
          ...pending.where((i) => !immediate.contains(i)),
        ];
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
        chainedGold: repeat == null ? goldCards.contains(origin) : goldEcho,
        echoOrigin: repeat?.origin,
        zincArcs: arcs,
        pulse: pulse,
        echoes: echoes,
        reflections: reflections ?? const {},
        reflectedPaths: paths?.reflections ?? const [],
        seedFlights: flights ?? const {},
        spellPaths: paths?.spells ?? const [],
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
                  gaps: gaps,
                  ageing: prepared && identical(active, this)
                      ? _ageingPieces
                      : ageing,
                ),
        );
      }
      if (!finishing && identical(active, this)) {
        active = _previewDeal().._copySupplyAndBoard(this);
        if (arcs.isEmpty) active._landed.clear();
        ageing = initialAgeing ?? _ageingPieces;
      }
      final destinations = <int, int>{};
      final deferred = immediate.isEmpty ? null : <int>{};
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
        doubleSeeds: doubles,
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
        gaps: gaps,
        deferred: deferred,
      );
      gaps = deferred ?? const {};
      if (deferred == null && !_guidedSupply) active._limitRefills(drawn);

      if (level.gilding) {
        final coverage = gildingWave(
          ElementStroke._(
            kind,
            path,
            stages.first.targets,
            resolutions: stages,
          ),
          stages.length - 1,
        );
        final spreads =
            isShape &&
                (kind == ElementMove.rectangle || kind == ElementMove.diamond)
            ? coverage.contains(path.first)
            : coverage.isNotEmpty;
        if (echo != null && origin != null) goldEcho = spreads;
        goldCards = {
          for (final cell in pending)
            if (goldCards.contains(cell) ||
                spreads && (targets.contains(cell) || pulse.contains(cell)))
              destinations[cell]!,
        };
      }
      pending = [for (final cell in pending) destinations[cell]!];
      arcs = deferred == null && level.hasZinc ? active._zincArcs() : const [];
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

  ElementDeal _previewDeal() => ElementDeal._configured(
    puzzle,
    _rules,
    legacyKennel: _legacyKennel,
    settleOpening: false,
  );

  void _copySupplyAndBoard(ElementDeal other) {
    _brokenWalls
      ..clear()
      ..addAll(other._brokenWalls);
    _targetTrace = other._targetTrace?.copy();
    _strandedTurns = other._strandedTurns;
    _shapeChances = other._shapeChances;
    _deferred
      ..clear()
      ..addAll(other._deferred);
    _legacyClears = other._legacyClears?.toSet();
    _level = other.level;
    _pending
      ..clear()
      ..addEntries(
        other._pending.entries.map((e) => MapEntry(e.key, List.of(e.value))),
      );
    _landed
      ..clear()
      ..addAll(other._landed);
    for (final layer in _layers) {
      layer.copyFrom(other._layerByTile[layer.tile]!);
    }
    if (level.hasMarks) {
      inscriptions = other.inscriptions;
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
    _offeredControl = other._offeredControl;
    _outlinesForTurn = other._outlinesForTurn;
    facing
      ..clear()
      ..addAll(other.facing);
    animalCell = other.animalCell;
    _escaped = other._escaped;
    secondFoal = other.secondFoal;
    harnessed
      ..clear()
      ..addAll(other.harnessed);
    _home = other._home;
    partnerMoved = other.partnerMoved;
    board.setAll(0, other.board);
    fences
      ..clear()
      ..addAll(other.fences);
    presses
      ..clear()
      ..addAll(other.presses);
    bellMarks
      ..clear()
      ..addAll(other.bellMarks);
    _arrivingStuds
      ..clear()
      ..addAll(other._arrivingStuds);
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
