part of 'element_deal.dart';

extension ElementCascade on ElementDeal {
  bool _exposed(int cell, int? source) {
    final side = facing[cell];
    if (side == null) return true;
    if (source == null) return false;
    final dx = (size.columnOf(source) - size.columnOf(cell)).sign;
    final dy = (size.rowOf(source) - size.rowOf(cell)).sign;
    final opening = BoardDirection.values[side];
    return dx == opening.dx && dy == opening.dy;
  }

  Iterable<int> _upward(int origin) sync* {
    for (var i = origin - size.columns; i >= 0; i -= size.columns) {
      final tile = board[i];
      if (tile == ElementTile.water) break;
      yield i;
      if (tile == ElementTile.stone || tile.isIron || tile.directional) break;
    }
  }

  Set<int> _cardFootprint(int origin) {
    if (board[origin] == ElementTile.antimony) return _upward(origin).toSet();
    final cells = <int>{};
    final rank = board[origin].rank;
    final reach = rank == 10
        ? math.max(size.columns, size.rows)
        : rank >= 8
        ? 3
        : 2;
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

  Set<int> _nearbyPhosphorus(Iterable<int> cleared) => {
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
      tile == ElementTile.stone ||
      tile.directional ||
      tile == ElementTile.wild;

  Set<int> _react(
    Set<int> direct,
    int? origin,
    void Function(int, int) reflect,
  ) {
    if (!level.hasSilver && !level.hasTin && !level.hasAntimony) return direct;
    bool reacts(int i) =>
        board[i] == ElementTile.tin ||
        board[i] == ElementTile.silver ||
        board[i] == ElementTile.antimony;
    final queue = direct.where(reacts).toList();
    if (queue.isEmpty) return direct;
    final reached = {...direct};
    for (var index = 0; index < queue.length; index++) {
      final source = queue[index];
      if (board[source] == ElementTile.antimony) {
        for (final i in _upward(source)) {
          if (i == origin || !_canHit(board[i]) || !_exposed(i, source)) {
            continue;
          }
          if (reached.add(i) && reacts(i)) queue.add(i);
        }
        continue;
      }
      final mirror = board[source] == ElementTile.silver;
      for (final (i, tile) in board.indexed) {
        if (i == source || i == origin) continue;
        if (mirror) {
          if (i != reflectionOf(source)) continue;
        } else if (size.columnOf(i) != size.columnOf(source) &&
            size.rowOf(i) != size.rowOf(source)) {
          continue;
        }
        if (!_canHit(tile) || !_exposed(i, source)) continue;
        if (mirror) reflect(source, i);
        if (reached.add(i) && reacts(i)) queue.add(i);
      }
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
      .where((entry) => entry.$2.numbered)
      .map((entry) => entry.$1);

  ElementRefill _refillFrame(List<int> armed, Map<int, int> falls) => (
    board: List.of(board),
    falls: Map.of(falls),
    wallStrength: Map.of(_wallStrength),
    rooted: Set.of(rooted),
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
    final ingots = hits.where((i) => board[i] == ElementTile.gold).toList()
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
                  !stains.contains(i))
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
    bool prepared = false,
    bool finishing = false,
    List<List<int>> rays = const [],
    Map<int, int> sparkHits = const {},
  }) {
    final stages = <ElementResolution>[];
    final ironSparks = _ironSparkHits(sparkHits);
    var pending = cards.toList();
    ({int origin, ElementTile card, Set<int> cells})? echo;
    var active = this;
    var ageing = <int>{};
    ElementRefill? refill = finishing ? _refillFrame(pending, const {}) : null;
    var isShape =
        kind != ElementMove.tap &&
        kind != ElementMove.crackFire &&
        kind != ElementMove.attract &&
        kind != ElementMove.order;
    while (true) {
      final repeat = echo;
      echo = null;
      final origin = isShape || repeat != null ? null : pending.removeAt(0);
      final blast =
          repeat?.cells ??
          (origin == null
              ? {...shapeCells, ...cards}
              : active._cardFootprint(origin));
      final direct = isShape
          ? kind == ElementMove.sweep
                ? blast
                      .where(
                        (i) =>
                            active.board[i] != ElementTile.pope &&
                            active.board[i] != ElementTile.lovers &&
                            active.board[i] != ElementTile.justice &&
                            active.board[i] != ElementTile.wheel &&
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
        final source = isShape && kind == ElementMove.sweep
            ? path.first
            : repeat?.origin ?? origin;
        direct.removeWhere((i) => !active._exposed(i, source));
      }
      final firingCard =
          repeat?.card ?? (origin == null ? null : active.board[origin]);
      if (origin != null &&
          direct.any((i) => active.board[i] == ElementTile.pope)) {
        echo = (origin: origin, card: active.board[origin], cells: blast);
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
                  tile == ElementTile.stone ||
                  tile == ElementTile.wild)) {
            (reflections ??= {})[cell] = other;
          }
        }
        if (reflections != null) direct.addAll(reflections.values);
      }
      final resonant = legacyInteractions
          ? active._legacyResonance(direct)
          : active._react(direct, origin, (source, target) {
              (reflections ??= {})[source] = target;
            });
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
      if (prepared && stages.isEmpty) targets.addAll(shapeCells);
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
      final damage = moves < legacyStoneMoves
          ? firingCard?.rank ?? math.max(1, rays.length)
          : 1;
      final expire = !finishing && pending.isEmpty && echo == null
          ? active._expiring(clear, identical(active, this) ? null : ageing)
          : const <int>{};
      final disappearing = <int>{
        for (final cell in clear)
          if (active.board[cell] != ElementTile.lead &&
              (active.board[cell] == ElementTile.stone
                  ? active.wallStrengthAt(cell) <= damage
                  : active.board[cell].grain && _burnsThroughSalt(kind) ||
                        active.board[cell].hits <=
                                (isShape ? ironSparks[cell] ?? 1 : 1) &&
                            !active.board[cell].frozen))
            cell,
        ...expire,
      };
      if (level.hasPhosphorus) {
        final adjacent = active._nearbyPhosphorus(disappearing);
        targets.addAll(adjacent);
        clear.addAll(adjacent);
        disappearing.addAll(
          adjacent.where((i) => active.board[i] == ElementTile.phosphorusBlack),
        );
      }
      stages.add((
        echoOrigin: repeat?.origin,
        reflections: reflections ?? const {},
        origin: kind == ElementMove.sweep && isShape ? path.first : origin,
        targets: targets,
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
        ageing = _ageingPieces;
      }
      final destinations = <int, int>{};
      final drawn = active._clearAndDrop(
        kind,
        path,
        clear,
        escortEnd: isShape && isAnimal(path.first) ? path.last : null,
        absorbed: absorbed,
        ironHits: isShape ? ironSparks : const {},
        stoneDamage: damage,
        refill: !finishing || stages.length <= 3,
        score: !finishing,
        traceForms: isShape || prepared && stages.length == 1
            ? active._wildForms(path)
            : const {},
        destinations: destinations,
      );
      if (lesson == null) active._limitRefills(drawn);
      pending = [for (final cell in pending) destinations[cell]!];
      if (finishing) {
        pending = {...pending, ..._numberedCells}.toList();
        if (pending.isEmpty && echo == null) {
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

  ElementDeal _previewDeal() => ElementDeal(
    puzzle,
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
    legacyInteractions: legacyInteractions,
    legacySquirrel: legacySquirrel,
  );

  void _copySupplyAndBoard(ElementDeal other) {
    _level = other.level;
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
    secondFoal = other.secondFoal;
    harnessed
      ..clear()
      ..addAll(other.harnessed);
    _home = other._home;
    partnerMoved = other.partnerMoved;
    board.setAll(0, other.board);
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
