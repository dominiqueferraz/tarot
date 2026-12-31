part of 'element_deal.dart';

extension _ElementRecovery on ElementDeal {
  void _afterGrowth(Set<int> spread, Set<int> incoming) {
    if (_rules.replay?.legacySpreadRecovery == true || _offeredControl) {
      if (!_hasMove) _takeOver(spread);
      return;
    }
    if (_guidedSupply || _ranksInRefill.isEmpty) return;
    var exposed = 0;
    for (var i = 0; i < board.length; i++) {
      if (_canSpread(i) && ++exposed > spread.length) return;
    }
    _offeredControl = _offerControlCard(spread, incoming);
  }

  bool _offerControlCard(Set<int> spread, Set<int> incoming) {
    bool reachesSpread(int cell) {
      if (!_cardFootprint(cell).any(spread.contains)) return false;
      final action = inspect([cell]);
      return action != null &&
          !usesOptionalPower(action) &&
          action.resolutions.any(
            (wave) => wave.inkHits.isNotEmpty || wave.vineHits.isNotEmpty,
          );
    }

    for (final (cell, tile) in board.indexed) {
      if (tile.numbered && !covered(cell) && reachesSpread(cell)) return true;
    }
    bool offer(Iterable<int> slots) {
      final eligible = slots.toList();
      for (final rank in _ranksInRefill) {
        for (final cell in eligible) {
          final original = board[cell];
          final suit = original.pip
              ? original
              : ElementTile.values[(_seed + cell) % 4];
          board[cell] = suit.filledCard(rank);
          if (reachesSpread(cell)) {
            _returnStagedTile(original.goalKey);
            return true;
          }
          board[cell] = original;
        }
      }
      return false;
    }

    final slots = incoming.where(_repairSlot);
    if (offer(slots.where((i) => board[i].pip))) return true;
    final surplus = <ElementTile, int>{};
    return offer(
      slots.where(
        (i) => board[i].blankCard || _spareMaterial(board[i], surplus),
      ),
    );
  }

  bool _spareMaterial(ElementTile tile, Map<ElementTile, int> surplus) {
    if (!tile.coverElement || !level.refills(tile.goalKey)) return false;
    final goal = tile.goalKey;
    return surplus.putIfAbsent(
          goal,
          () => board.where((t) => t.goalKey == goal).length - _owed(goal),
        ) >
        0;
  }

  void _ensureMove(Set<int> incoming, {bool shuffle = false}) {
    if (finished || _guidedSupply || _hasRefillMove) return;
    if (!shuffle && _restoreLocalMove(incoming)) return;
    if (_restorePair(preservePieces: shuffle)) return;
    if (_rules.replay?.legacySpreadRecovery != true &&
        !shuffle &&
        _restoreFromSupply(incoming)) {
      return;
    }
    final growth =
        _propagator(Propagation.pool) ?? _propagator(Propagation.branch);
    if (growth != null) {
      if (!_offeredControl &&
          !shuffle &&
          _rules.replay?.legacySpreadRecovery != true &&
          _offerControlCard(growth.cells, incoming)) {
        _offeredControl = true;
        return;
      }
      _takeOver(growth.cells);
      return;
    }
    throw StateError('No connected pair of playable cells in ${puzzle.id}');
  }

  bool _tryRepair(Map<int, ElementTile> changes) {
    final previous = {for (final i in changes.keys) i: board[i]};
    changes.forEach((i, tile) => board[i] = tile);
    if (legacyRefillChoices || _hasRefillMove) return true;
    previous.forEach((i, tile) => board[i] = tile);
    return false;
  }

  bool _restoreLocalMove(Set<int> incoming) {
    final candidates = outlines
        .where(
          (o) =>
              !o.diamond &&
              !_blocked(o) &&
              o.path.take(4).every((i) => board[i].pip),
        )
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
    if (best != null && _tryRepair({for (final i in best.path) i: suit})) {
      return true;
    }
    for (var i = 0; i < board.length; i++) {
      if (!board[i].pip || covered(i)) continue;
      for (final j in size.neighbours(i)) {
        if (!fenced(i, j) &&
            !covered(j) &&
            (board[j].pip || board[j] == ElementTile.blank) &&
            _tryRepair({j: board[i]})) {
          return true;
        }
      }
    }
    return false;
  }

  bool _repairSlot(int i) =>
      !covered(i) &&
      !masked.contains(i) &&
      !occupied(i) &&
      !board[i].fixedObstacle &&
      !presses.contains(i) &&
      !enclosedByFence(i);

  bool _restorePair({required bool preservePieces}) {
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (!tile.pip && !(preservePieces && tile.traceableElement)) continue;
      if (!_repairSlot(i)) continue;
      for (final next in size.neighbours(i)) {
        if (fenced(i, next) || !_repairSlot(next)) continue;
        for (final (donor, other) in board.indexed) {
          if (donor == i || donor == next || !_repairSlot(donor)) continue;
          if (preservePieces ? !tile.tracesWith(other) : !other.pip) continue;
          if (_tryRepair({
            donor: board[next],
            next: preservePieces ? other : tile,
          })) {
            return true;
          }
        }
      }
    }
    return false;
  }

  bool _restoreFromSupply(Set<int> incoming) {
    final surplus = <ElementTile, int>{};
    final donors = <int>[];
    final pips = <int>[];
    for (final (i, tile) in board.indexed) {
      if (!_repairSlot(i)) continue;
      if (tile.pip) {
        pips.add(i);
      } else if (tile == ElementTile.blank ||
          incoming.contains(i) && tile.blankCard) {
        donors.add(i);
      } else if (incoming.contains(i) && _spareMaterial(tile, surplus)) {
        donors.add(i);
      }
    }
    final starts = [...pips, ...donors];
    for (final swap in [false, true]) {
      for (final i in starts) {
        final suit = board[i].pip
            ? board[i]
            : ElementTile.values[(_seed + i) % 4];
        for (final next in size.neighbours(i)) {
          if (fenced(i, next) || !_repairSlot(next)) continue;
          if (!swap && !donors.contains(next)) continue;
          for (final donor in swap ? donors : [next]) {
            if (donor == i || swap && donor == next) continue;
            final first = board[i].goalKey;
            final second = board[donor].goalKey;
            if (first == second && surplus[first] == 1) continue;
            if (_tryRepair({
              i: suit,
              next: suit,
              if (swap) donor: board[next],
            })) {
              _returnStagedTile(first);
              _returnStagedTile(second);
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  void _balanceGoalStock(Set<int> incoming) {
    if (incoming.isEmpty) return;
    final help = pace.index >= RefillPace.supported.index;
    final early =
        _substantialRefills < 3 && remaining >= 8 && !help && !_behindPace;
    if (!early && remaining > (help ? 8 : 6)) return;
    final suits = ElementTile.values
        .take(4)
        .where((t) => _owed(t) <= 0)
        .toList();
    if (suits.isEmpty) return;
    final donors = incoming
        .where((i) => !covered(i) && !occupied(i) && !presses.contains(i))
        .toList();
    for (final goal in level.goals.keys) {
      final left = _owed(goal);
      if (left <= 0 || !level.refills(goal)) continue;
      final stock = board.where((t) => t.goalKey == goal).length;
      if (early) {
        final limit = legacyIntervals
            ? math.max(goal.pip ? 3 : 1, left - 1)
            : left - 1;
        var excess = stock - limit;
        if (excess <= 0) continue;
        for (final i in donors) {
          final tile = legacyIntervals ? board[i] : board[i].goalKey;
          if (tile != goal) continue;
          board[i] = suits[(_seed + i) % suits.length];
          if (--excess == 0) break;
        }
      } else if (stock < left && remaining > 0) {
        final capacity = switch (goal) {
          ElementTile.salt => _saltStock,
          ElementTile.sulfur => _sulfurStock ?? left,
          _ => left,
        };
        var needed = math.min(
          capacity - stock,
          ((left - stock) / remaining).ceil(),
        );
        for (final i in donors) {
          if (needed <= 0) break;
          if (!suits.contains(board[i]) ||
              goal.grain && !_saltLane(size.columnOf(i))) {
            continue;
          }
          board[i] = goal;
          needed--;
        }
      }
    }
  }

  void _paceGoalSupply(Set<int> incoming, Map<ElementTile, int> before) {
    if (incoming.isEmpty ||
        remaining < 6 ||
        _behindPace ||
        pace.index >= RefillPace.supported.index ||
        level.stagedRefills) {
      return;
    }
    final alternatives = ElementTile.values
        .take(4)
        .where((t) => _owed(t) <= 0)
        .toList();
    if (alternatives.isEmpty) return;
    for (final entry in before.entries) {
      final goal = entry.key;
      final left = entry.value;
      if (left <= 0 ||
          _owed(goal) != left ||
          !goal.pip && level.refillInterval(goal) == null) {
        continue;
      }
      final quota = level.goals[goal]!;
      final existing = board.indexed
          .where(
            (e) =>
                !incoming.contains(e.$1) &&
                !covered(e.$1) &&
                !occupied(e.$1) &&
                e.$2.goalKey == goal,
          )
          .length;
      final ahead = (quota - left) / quota >= moves / _refillBudget;
      final stock = goal.pip ? 4 : 2;
      if (existing < stock || !ahead && existing < left) continue;
      for (final cell in incoming) {
        if (board[cell].goalKey != goal ||
            covered(cell) ||
            occupied(cell) ||
            presses.contains(cell)) {
          continue;
        }
        board[cell] = alternatives[(_seed + cell) % alternatives.length];
      }
    }
  }

  void _supportLessonFinish(Set<int> incoming) {
    if (!puzzle.tutorial) return;
    final blocked =
        level.flowers.isNotEmpty ||
        level.gilding &&
            level.scrolls.isNotEmpty &&
            level.saltEvery > 0 &&
            !puzzle.allowsDiamonds;
    if (blocked ? remaining > 26 : remaining > 14 || _scorelessMoves < 2) {
      return;
    }
    final targets = <int>{
      ...halfOpenScrolls,
      ...scrolls,
      ...shutters,
      ...vines,
      ...flowers,
      ..._wallStrength.keys,
      ...canalGates,
      if (level.gilding)
        for (var i = 0; i < board.length; i++)
          if (!masked.contains(i) && !gilded.contains(i)) i,
      if (_owed(ElementTile.salt) > 0)
        for (var i = 0; i < board.length; i++)
          if (board[i].grain) i,
    };
    if (targets.isEmpty) return;
    final slots = incoming
        .where(
          (i) =>
              board[i].pip &&
              !covered(i) &&
              !occupied(i) &&
              !presses.contains(i),
        )
        .toSet();
    if (blocked) {
      for (final urgent in [halfOpenScrolls, flowers, scrolls, shutters]) {
        if (urgent.isNotEmpty && _dropBreaker(slots, urgent)) return;
      }
    }
    _dropBreaker(slots, targets);
  }

  void _supportHalfOpenScroll(Set<int> incoming) {
    bool playable(int cell) =>
        board[cell].pip && !occupied(cell) && !covered(cell);
    for (final scroll in halfOpenScrolls) {
      int? slot;
      ElementTile? match;
      var ready = false;
      for (final near in size.neighbours(scroll)) {
        if (!playable(near) || fenced(scroll, near)) continue;
        for (final far in size.neighbours(near)) {
          if (!playable(far) || fenced(near, far)) continue;
          if (board[near] == board[far]) ready = true;
          if (slot != null) continue;
          for (final cell in [near, far]) {
            if (!incoming.contains(cell) || presses.contains(cell)) {
              continue;
            }
            slot = cell;
            match = board[cell == near ? far : near];
            break;
          }
        }
      }
      if (!ready && slot != null && match != null) {
        board[slot] = match;
        return;
      }
    }
  }

  void _supportNextMove(Set<int> incoming) {
    final refillMoves = math.max(1, _refillBudget - moves);
    final needed = <ElementTile, int>{
      for (final goal in level.goals.keys)
        if (_owed(goal) > 0 &&
            (_breakable(goal) || !goal.pip && level.refills(goal)))
          goal: _breakable(goal)
              ? 1
              : _mixedRefill && goal == ElementTile.salt
              ? math.min(2, _owed(goal))
              : math.min(3, (_owed(goal) / refillMoves).ceil()),
    };
    if (needed.isEmpty) return;
    final slots = incoming.where((i) => board[i].pip).toSet();
    if (slots.isEmpty) return;

    final strongest = <ElementTile, int>{};
    for (final stroke in options(
      traceDepth: 3,
      includeShapes: false,
      includeElementEnds: false,
    )) {
      if (stroke.kind == ElementMove.equalize ||
          stroke.kind == ElementMove.grow ||
          stroke.kind == ElementMove.renew ||
          stroke.kind == ElementMove.transmute) {
        continue;
      }
      final advances = <ElementTile, int>{};
      void credit(ElementTile tile) {
        final goal = tile.goalKey;
        if (needed.containsKey(goal) &&
            tile != ElementTile.burning &&
            (!tile.grain || tile.hits == 1 || _mixedRefill)) {
          advances.update(goal, (n) => n + 1, ifAbsent: () => 1);
        }
      }

      for (final cell in {...stroke.cells, ...stroke.sparkHits.values}) {
        credit(board[cell]);
      }
      if (stroke.kind == ElementMove.tap) credit(board[stroke.path.first]);
      for (final entry in advances.entries) {
        strongest.update(
          entry.key,
          (n) => math.max(n, entry.value),
          ifAbsent: () => entry.value,
        );
      }
      if (needed.entries.every((e) => (strongest[e.key] ?? 0) >= e.value)) {
        return;
      }
    }
    final dry =
        needed.keys
            .where((goal) => (strongest[goal] ?? 0) < needed[goal]!)
            .toList()
          ..sort((a, b) {
            final score = (strongest[a] ?? 0).compareTo(strongest[b] ?? 0);
            if (score != 0) return score;
            final load = (_owed(b) * level.goals[a]!).compareTo(
              _owed(a) * level.goals[b]!,
            );
            return load != 0 ? load : a.index.compareTo(b.index);
          });

    for (final goal in dry) {
      if (_breakable(goal)) {
        final targets = goal.hasStuds
            ? _wallStrength.keys.toSet()
            : level.ironCells.where((i) => board[i].isIron).toSet();
        if (_dropBreaker(slots, targets)) return;
        continue;
      }
      final supply = _remainingElementSupply(goal);
      if (supply < 1) continue;
      final stock = switch (goal) {
        ElementTile.sulfur => _sulfurStock,
        ElementTile.salt => _saltStock,
        ElementTile.copperOre when _mixedRefill => 3,
        _ => null,
      };
      final limit = stock ?? (board.length - masked.length) ~/ 2;
      final available = board
          .where(
            (tile) =>
                tile.goalKey == goal &&
                (stock == null || tile != ElementTile.burning),
          )
          .length;
      if (available >= limit) continue;
      final candidates = _mixedRefill && goal == ElementTile.salt
          ? slots.where((i) => _saltLane(size.columnOf(i))).toSet()
          : slots;
      for (final cell in candidates) {
        if (size.neighbours(cell).any((i) {
          final tile = board[i];
          return !fenced(cell, i) &&
              tile != ElementTile.burning &&
              tile.goalKey == goal;
        })) {
          board[cell] = _refillTile(goal, cell);
          return;
        }
      }
      if (available + 2 > limit) continue;
      if (_mixedRefill && goal == ElementTile.salt && _saltArrivals.isOdd) {
        if (candidates.firstOrNull case final cell?) {
          board[cell] = _refillTile(goal, cell);
          return;
        }
      }
      if (supply < 2) continue;
      for (final cell in candidates) {
        final neighbour = size
            .neighbours(cell)
            .where((i) => candidates.contains(i) && !fenced(cell, i))
            .firstOrNull;
        if (neighbour != null) {
          board[cell] = _refillTile(goal, cell);
          board[neighbour] = _refillTile(goal, neighbour);
          return;
        }
      }
    }
  }

  bool _breakable(ElementTile goal) =>
      _ranksInRefill.isNotEmpty && (goal.hasStuds || goal == ElementTile.iron);

  bool _connectedToGold(Iterable<int> cells) =>
      !level.gilding || !connectedGilding || cells.any(gilded.contains);

  bool _offerBlank(Set<int> slots, {Set<int>? targets}) {
    if (level.maxRank < 2 ||
        board.where((tile) => tile.blankCard).length >= blankLimit) {
      return false;
    }
    for (final end in slots) {
      if (!board[end].pip ||
          covered(end) ||
          occupied(end) ||
          presses.contains(end)) {
        continue;
      }
      for (final middle in size.neighbours(end)) {
        if (!board[middle].pip ||
            fenced(middle, end) ||
            covered(middle) ||
            occupied(middle)) {
          continue;
        }
        for (final start in size.neighbours(middle)) {
          if (start == end ||
              board[start] != board[middle] ||
              fenced(start, middle) ||
              covered(start) ||
              occupied(start)) {
            continue;
          }
          if (targets != null && !size.neighbours(end).any(targets.contains)) {
            continue;
          }
          if (!_connectedToGold([start, middle, end])) continue;
          board[end] = ElementTile.blank;
          return true;
        }
      }
    }
    return false;
  }

  bool _dropBreaker(Set<int> slots, Set<int> targets) {
    if (!legacyCardSupply) return _offerBlank(slots, targets: targets);
    for (final cell in slots) {
      final pip = board[cell];
      for (final rank in _ranksInRefill) {
        board[cell] = pip.filledCard(rank);
        if (_cardFootprint(cell).any(targets.contains)) return true;
      }
      board[cell] = pip;
    }
    return false;
  }

  ({double margin, int scoreless, int cooldown, double value})
  get _standardRefillPace => switch (puzzle.difficulty) {
    PuzzleDifficulty.normal => (
      margin: .05,
      scoreless: 2,
      cooldown: 1,
      value: 2,
    ),
    PuzzleDifficulty.hard => (
      margin: pace == RefillPace.supported ? level.tuning.supportedMargin : .15,
      scoreless: pace == RefillPace.supported ? 2 : 3,
      cooldown: pace == RefillPace.supported ? 1 : 2,
      value: pace == RefillPace.supported ? 2 : 3,
    ),
    PuzzleDifficulty.superHard => (
      margin: .25,
      scoreless: 3,
      cooldown: 3,
      value: 3,
    ),
  };

  bool get _behindPace {
    if (_scorelessMoves >= refillPace.scoreless) return true;
    return _goalCompletion + refillPace.margin < moves / _refillBudget;
  }

  double _completion(ElementTile goal, int quota) {
    final partial = switch (goal) {
      ElementTile.scroll => halfOpenScrolls.length * .5,
      ElementTile.shutter => openShutters.length * .5,
      _ => 0.0,
    };
    return (((progress[goal] ?? 0) + partial) / quota).clamp(0.0, 1.0);
  }

  double get _goalCompletion =>
      level.goals.entries.fold(
        0.0,
        (sum, goal) => sum + _completion(goal.key, goal.value),
      ) /
      level.goals.length;

  bool get _allGoalsOnPace => level.goals.entries.every(
    (goal) => _completion(goal.key, goal.value) >= moves / _refillBudget,
  );

  RefillPace get _activePace {
    if (pace == RefillPace.standard ||
        pace == RefillPace.supported ||
        finished ||
        moves >= _refillBudget - 2) {
      return RefillPace.standard;
    }
    final challenge =
        puzzle.compulsoryMoves > 0 &&
            (!_randomSupply || moves > puzzle.compulsoryMoves)
        ? RefillPace.confident
        : pace.refillPressure(freeMoves, puzzle.difficulty);
    if (challenge.usesBlazingRefills) return challenge;
    final lead = legacyPace || puzzle.tutorial
        ? (challenge == RefillPace.confident ? .15 : .05)
        : (challenge == RefillPace.confident
              ? (practicedShapes ? .10 : .15)
              : 0.0);
    return _allGoalsOnPace && _goalCompletion >= moves / _refillBudget + lead
        ? challenge
        : RefillPace.standard;
  }

  bool get _easeOffRefillHelp =>
      !legacyRefills &&
      !_diamondPractice &&
      !level.stagedRefills &&
      freeMoves >= 4 &&
      (level.reduceSetup || freeMoves % 4 == 0) &&
      _scorelessMoves == 0 &&
      _goalCompletion - moves / _refillBudget > .25 &&
      _allGoalsOnPace;

  double _refillNeed(ElementTile tile, int cell, {bool gilds = true}) {
    if (level.hasMarks) {
      if (flowers.contains(cell)) return 2;
      if (scrolls.contains(cell)) {
        return halfOpenScrolls.contains(cell) ? 1 : .5;
      }
      if (shutters.contains(cell)) return openShutters.contains(cell) ? 1 : .5;
      if (level.canals.isNotEmpty && canalGates.contains(cell)) return 1;
      if (gilds &&
          level.gilding &&
          !masked.contains(cell) &&
          !gilded.contains(cell)) {
        return 1;
      }
    }
    if (tile == ElementTile.burning || tile.blankCard) return 0;
    final key = tile.goalKey;
    if (_owed(key) <= 0) return 0;
    if (tile.hasStuds) return 1 / math.max(1, wallStrengthAt(cell));
    return 1 / tile.hits;
  }

  bool get _oneInTwenty => (_seed >>> 8) % 20 == 0;

  bool get _longStall =>
      _openingSalt && _scorelessMoves >= 2 * refillPace.scoreless;

  bool get _saltStall =>
      _longStall &&
      puzzle.compulsoryMoves == 0 &&
      _owed(ElementTile.salt) > 0 &&
      board.where((tile) => tile.grain).length >= _saltStock &&
      board.indexed.any((e) => _isolatedCrystal(e.$1));

  bool _isolatedCrystal(int i) =>
      board[i] == ElementTile.crystal &&
      !size.neighbours(i).any((j) => board[j].grain);

  bool _canDealDiamond(ElementStroke previous) =>
      _diamondPractice ||
      !previous.isShape &&
          (moves <= legacyDiamondMoves
              ? moves % 3 == 0
              : _oneInTwenty || _saltStall);

  bool get _openingSalt =>
      adaptiveRecovery &&
      level.goals.containsKey(ElementTile.salt) &&
      !level.goals.containsKey(ElementTile.sulfur);

  bool _rescueRefill(Set<int> incoming, ElementStroke previous) {
    final slots = incoming.where((i) => board[i].pip).toSet();
    if (slots.isEmpty) return false;
    if (!legacyObstacleHits && !legacyAdjacency) {
      for (final end in [
        ...halfOpenScrolls,
        ...flowers,
        ...openShutters,
        ...scrolls,
        ...shutters,
        ...vines,
        ...stains,
        ...facing.keys,
        ..._wallStrength.keys,
        ...canalGates,
        if (level.gilding)
          for (int i = 0; i < board.length; i++)
            if (!gilded.contains(i) && !masked.contains(i)) i,
      ]) {
        for (final near in size.neighbours(end)) {
          if (fenced(end, near) ||
              !board[near].pip ||
              covered(near) ||
              occupied(near)) {
            continue;
          }
          if (facing.containsKey(end) &&
              !board[end].reflects &&
              !_obstacleEnd(near, end)) {
            continue;
          }
          for (final slot in size.neighbours(near)) {
            if (slot == end ||
                !slots.contains(slot) ||
                covered(slot) ||
                occupied(slot) ||
                fenced(slot, near)) {
              continue;
            }
            if (!covered(end) &&
                !facing.containsKey(end) &&
                !board[end].hasStuds) {
              if (board[end] != board[near]) continue;
            }
            if (board[slot] == board[near] ||
                !_connectedToGold([slot, near, end])) {
              continue;
            }
            board[slot] = board[near];
            return true;
          }
        }
      }
    }
    final previousCorners = switch (previous.kind) {
      ElementMove.rectangle => size.rectangleCorners(previous.path),
      ElementMove.diamond => size.diamondCorners(previous.path),
      _ => null,
    };
    final saltReady =
        level.saltEvery > 0 &&
        _owed(ElementTile.salt) > 0 &&
        _remainingElementSupply(ElementTile.salt) > 0;
    final grains = [
      for (var i = 0; i < board.length; i++)
        if (board[i].grain) i,
    ];
    if (!puzzle.allowsDiamonds && _saltStall) {
      final isolated = grains.where(_isolatedCrystal).toSet();
      final reachable = board.indexed.any(
        (e) => e.$2.numbered && _cardFootprint(e.$1).any(isolated.contains),
      );
      if (!reachable && _dropBreaker(slots, isolated)) return true;
    }
    final saltRoom = math.min(
      _remainingElementSupply(ElementTile.salt),
      _saltStock - grains.length,
    );
    final purified = _purificationTargets.toSet();
    ElementOutline? best;
    ElementTile? bestMark;
    var bestValue = refillPace.value;
    final allowDiamond = _canDealDiamond(previous);
    for (final o in outlines) {
      if (o.diamond && !allowDiamond) continue;
      final corners = o.path.take(4).toList();
      if (_blocked(o) ||
          level.gilding && connectedGilding && !gilded.any(o.onEdge) ||
          !corners.any(slots.contains) ||
          previousCorners != null && corners.every(previousCorners.contains)) {
        continue;
      }
      final fixed = {
        for (final i in corners)
          if (!slots.contains(i)) board[i].grain ? ElementTile.salt : board[i],
      };
      if (fixed.length > 1) continue;
      final marks = fixed.isEmpty
          ? [..._unfinishedSuits, if (saltReady) ElementTile.salt]
          : [fixed.single];
      for (final mark in marks) {
        if (!mark.pip && (mark != ElementTile.salt || !saltReady)) continue;
        final changes = corners
            .where((i) => slots.contains(i) && board[i] != mark)
            .length;
        if (changes == 0 || mark == ElementTile.salt && changes > saltRoom) {
          continue;
        }
        double value = -.25 * changes;
        double add(int cell) {
          final tile = corners.contains(cell) && slots.contains(cell)
              ? mark
              : board[cell];
          if (level.gilding &&
              !legacyGilding &&
              o.onEdge(cell) &&
              !masked.contains(cell) &&
              !gilded.contains(cell)) {
            return 1;
          }
          final hit =
              !legacyShapeInterior &&
                  o.inside.contains(cell) &&
                  _interiorHit(cell) ||
              o.diamond &&
                  (purified.contains(cell) || tile.grain && !covered(cell)) ||
              (!o.diamond || moves > legacyShapeMoves) &&
                  _canMatchAt(cell) &&
                  (mark.tracesWith(tile) ||
                      tile.numbered && tile.cardSuit == mark);
          return hit ? _refillNeed(tile, cell, gilds: legacyGilding) : 0;
        }

        for (var cell = 0; cell < board.length; cell++) {
          value += add(cell);
        }
        if (value > bestValue) {
          bestValue = value;
          best = o;
          bestMark = mark;
        }
      }
    }
    if (best != null) {
      for (final cell in best.path.take(4).where(slots.contains)) {
        if (board[cell] == bestMark ||
            bestMark == ElementTile.salt && board[cell].grain) {
          continue;
        }
        board[cell] = bestMark == ElementTile.salt
            ? _refillTile(ElementTile.salt, cell)
            : bestMark!;
      }
      return true;
    }
    if (_ranksInRefill.isEmpty || board.any((tile) => tile.numbered)) {
      return false;
    }
    if (!legacyCardSupply) return _offerBlank(slots);
    int? cardCell;
    var cardRank = 0;
    var cardValue = refillPace.value;
    for (final cell in slots) {
      final pip = board[cell];
      for (final rank in _ranksInRefill) {
        board[cell] = pip.filledCard(rank);
        var value = refillNeed(board[cell], cell);
        for (final i in _cardFootprint(cell)) {
          value += refillNeed(board[i], i);
        }
        if (value > cardValue) {
          cardValue = value;
          cardCell = cell;
          cardRank = rank;
        }
      }
      board[cell] = pip;
    }
    if (cardCell == null) return false;
    board[cardCell] = board[cardCell].filledCard(cardRank);
    return true;
  }
}
