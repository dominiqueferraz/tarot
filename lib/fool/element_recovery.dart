part of 'element_deal.dart';

class _TargetTrace {
  _TargetTrace(Iterable<int> cells) : origins = {for (final i in cells) i: i};
  Map<int, int> origins;
  final hits = <int>{};

  _TargetTrace copy() => _TargetTrace(const [])
    ..origins = Map.of(origins)
    ..hits.addAll(hits);
}

extension _ElementRecovery on ElementDeal {
  bool _exitSlot(int i) =>
      _repairSlot(i) &&
      (board[i].pip ||
          board[i].blankCard ||
          board[i].numbered ||
          _canDefer(board[i]));

  bool _sameChoice(ElementStroke a, ElementStroke b) {
    bool same(Set<int> x, Set<int> y) =>
        x.length == y.length && x.containsAll(y);
    if (a.kind != b.kind ||
        a.charge != b.charge ||
        a.lionLanding != b.lionLanding ||
        a.resolutions.length != b.resolutions.length ||
        !same(a.cells, b.cells)) {
      return false;
    }
    if (leadsCompanion(a) || leadsCompanion(b)) {
      if (a.path.first != b.path.first || a.path.last != b.path.last) {
        return false;
      }
    }
    if (a.kind == ElementMove.make && a.path.last != b.path.last) return false;
    for (var i = 0; i < a.resolutions.length; i++) {
      final first = a.resolutions[i], second = b.resolutions[i];
      if (first.origin != second.origin ||
          first.echoOrigin != second.echoOrigin ||
          !same(a.waveImpact(i), b.waveImpact(i)) ||
          !same(first.disappearing, second.disappearing) ||
          first.absorbed.length != second.absorbed.length ||
          first.absorbed.entries.any(
            (e) => second.absorbed[e.key] != e.value,
          )) {
        return false;
      }
    }
    if (level.hasMarks) {
      final x = _markHits(a), y = _markHits(b);
      if (!same(x.gold, y.gold) || !same(x.hits, y.hits)) return false;
    }
    return true;
  }

  Iterable<ElementStroke> _independentChoices({
    bool beforeSpread = false,
  }) sync* {
    ElementStroke? first;
    final actions = beforeSpread
        ? _options(board.length, false, true, true)
        : options(traceDepth: board.length, followOptionalGuide: false);
    for (final action in actions) {
      if (usesOptionalPower(action)) continue;
      if (first == null) {
        first = action;
        yield action;
      } else if (!_sameChoice(first, action)) {
        yield action;
        return;
      }
    }
  }

  void _offerSecondChoice(Set<int> incoming, _SupplyEdit edit) {
    if (lesson != null && !level.optionalGuide ||
        !incoming.any(
          (i) => board[i].pip && _owed(board[i]) <= 0 && _repairSlot(i),
        )) {
      return;
    }
    final sole = _independentChoices().singleOrNull;
    if (sole == null) return;
    for (final slot in incoming) {
      final old = board[slot];
      if (!old.pip ||
          _owed(old) > 0 ||
          !_repairSlot(slot) ||
          sole.path.contains(slot)) {
        continue;
      }
      for (final near in size.neighbours(slot)) {
        final suit = board[near];
        if (!suit.pip ||
            suit == old ||
            !_repairSlot(near) ||
            fenced(slot, near) ||
            !_connectedToGold([slot, near])) {
          continue;
        }
        if (edit({slot: suit}, () {
          if (_crowded(slot) ||
              outlines.any((o) => o.path.contains(slot) && _matching(o))) {
            return false;
          }
          final original = inspect(sole.path);
          final pair = inspect([slot, near]);
          return original != null &&
              pair != null &&
              !usesOptionalPower(original) &&
              !usesOptionalPower(pair) &&
              _sameChoice(sole, original) &&
              !_sameChoice(original, pair);
        })) {
          return;
        }
      }
    }
  }

  void _growSafely(
    Set<int> cells,
    Set<int> incoming,
    void Function(Set<int>) grow,
  ) {
    final exits = incoming.where(_exitSlot).toSet();
    final before = Set.of(cells);
    grow(const {});
    if (_offeredControl || cells.length == before.length || _hasRefillMove) {
      return;
    }
    final ordinary = Set.of(cells);
    cells
      ..clear()
      ..addAll(before);
    final paths =
        (exits.isEmpty
                ? options(
                    traceDepth: 2,
                    followOptionalGuide: false,
                  ).where((a) => !usesOptionalPower(a))
                : _independentChoices())
            .map((a) => a.path.toSet())
            .toList();
    Set<int>? alternative;
    if (exits.isEmpty || paths.length == 1) {
      for (final path in paths) {
        cells
          ..clear()
          ..addAll(before);
        grow(path);
        if (!_hasRefillMove) continue;
        if (cells.length >= ordinary.length) return;
        if (exits.isEmpty &&
            (alternative == null || cells.length > alternative.length)) {
          alternative = Set.of(cells);
        }
      }
    }
    if (exits.isNotEmpty && ordinary.containsAll(exits)) {
      for (final slot in ordinary.where(exits.contains).toList().reversed) {
        cells
          ..clear()
          ..addAll(before);
        grow({slot});
        if (cells.length >= ordinary.length) return;
        if (alternative == null || cells.length > alternative.length) {
          alternative = Set.of(cells);
        }
      }
    }
    cells
      ..clear()
      ..addAll(alternative ?? ordinary);
  }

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

  Iterable<int> get _recoveryRanks =>
      _rankSupply.recoveryOrder(refillSeed ?? level.seed, moves);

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
      for (final rank in _recoveryRanks) {
        for (final cell in eligible) {
          final original = board[cell];
          final suit = original.pip
              ? original
              : ElementTile.values[(_seed + cell) % 4];
          board[cell] = suit.filledCard(rank);
          if (reachesSpread(cell)) {
            growthResponse = cell;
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

  bool _canDefer(ElementTile tile) =>
      tile.type.supply == SupplyKind.collectible && level.refills(tile.goalKey);

  bool _stockFull(ElementTile goal) {
    final cap = switch (goal) {
      ElementTile.salt => _saltStock,
      ElementTile.sulfur => _sulfurStock,
      ElementTile.copperOre when _mixedRefill => 3,
      _ => null,
    };
    return cap != null &&
        board
                .where((t) => t.goalKey == goal && t != ElementTile.burning)
                .length >=
            cap;
  }

  bool _deliverDeferred(int i, ElementTile? avoid, _RefillRun run) {
    if (!board[i].pip || !_repairSlot(i) || _owed(board[i]) > 0) return false;
    for (final tile in _deferred) {
      final goal = tile.goalKey;
      if (!_canDrop(tile) ||
          _stockFull(goal) ||
          tile.base == avoid ||
          run.tile == tile.base && run.count >= 4 ||
          tile.grain &&
              (!_saltLane(size.columnOf(i)) || _repeatedSalt.contains(i))) {
        continue;
      }
      final old = board[i];
      board[i] = tile;
      if (_pairCooldown && _joinsElement(i) ||
          !_hasRefillMove ||
          outlines.any((o) => o.path.contains(i) && _matching(o))) {
        board[i] = old;
        continue;
      }
      _deferred.remove(tile);
      return true;
    }
    return false;
  }

  bool _emergencyNumber(Set<int> incoming) {
    if (_ranksInRefill.isEmpty) return false;
    final surplus = <ElementTile, int>{};
    final candidates = [
      for (final i in incoming)
        if (board[i].pip) i,
      for (final i in incoming)
        if (board[i].blankCard || _spareMaterial(board[i], surplus)) i,
      for (final i in incoming)
        if (_canDefer(board[i]) && !_spareMaterial(board[i], surplus)) i,
    ];
    for (final i in candidates) {
      if (!_repairSlot(i)) continue;
      final old = board[i];
      final suit = old.pip ? old : ElementTile.values[(_seed + i) % 4];
      for (final rank in _recoveryRanks) {
        board[i] = suit.filledCard(rank);
        final tap = inspect([i]);
        if (tap != null &&
            tap.kind == ElementMove.tap &&
            followsLesson(tap) &&
            !usesOptionalPower(tap)) {
          if (_canDefer(old) && (surplus[old.goalKey] ?? 0) <= 0) {
            _deferred.add(old);
          } else {
            _returnStagedTile(old.goalKey);
          }
          if (old.grain) {
            _previousSalt.remove(i);
            _repeatedSalt.remove(i);
          }
          emergencyCard = i;
          repairedMove = true;
          return true;
        }
        board[i] = old;
      }
    }
    return false;
  }

  bool _restoreElement(Set<int> incoming) {
    if (_pairCooldown || incoming.isEmpty) return false;
    for (final slot in incoming) {
      if (!board[slot].pip || !_repairSlot(slot)) continue;
      for (final near in size.neighbours(slot)) {
        final tile = board[near].base;
        if (!_repairSlot(near) ||
            fenced(slot, near) ||
            !tile.traceableElement ||
            !_canDrop(tile) ||
            !level.refills(tile) ||
            _remainingElementSupply(tile) < 1) {
          continue;
        }
        if (_stockFull(tile) ||
            tile.grain &&
                (!_saltLane(size.columnOf(slot)) ||
                    _repeatedSalt.contains(slot))) {
          continue;
        }
        final replacement = _refillTile(tile, slot);
        if (_tryRepair({slot: replacement})) return true;
        _returnStagedTile(tile);
      }
    }
    return false;
  }

  void _ensureMove(
    Set<int> incoming, {
    bool shuffle = false,
    bool finalCheck = false,
    bool beforeLimits = false,
    _SupplyEdit? edit,
  }) {
    if (finished || _guidedSupply || _hasRefillMove) return;
    if (!shuffle && _targetPair(incoming, _stagedTargets, followUp: true)) {
      repairedMove = true;
      return;
    }
    if (!shuffle && _restoreLocalMove(incoming)) return;
    if (_swapIncoming(incoming)) return;
    if (_rules.replay?.legacySpreadRecovery != true &&
        !shuffle &&
        _restoreFromSupply(incoming)) {
      return;
    }
    if (beforeLimits && !shuffle && _restoreElement(incoming)) return;
    if (!finalCheck) return;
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
      if (_offeredControl && !_hasMove) {
        _takeOver(growth.cells);
        return;
      }
    }
    if (!shuffle && _emergencyNumber(incoming)) {
      if (growth != null && !_offeredControl) {
        _offeredControl = _offerControlCard(growth.cells, incoming);
        if (_offeredControl) growthResponse = emergencyCard;
      }
      return;
    }
    if (_independentChoices().isNotEmpty) return;
    if (!shuffle && edit != null && _restoreFromSupply(incoming, edit: edit)) {
      return;
    }
    if (!shuffle && edit != null) {
      for (final cell in incoming) {
        final card = board[cell];
        if (!card.numbered || !_repairSlot(cell)) continue;
        final tap = inspect([cell]);
        if (tap == null || !usesOptionalPower(tap)) continue;
        for (final near in size.neighbours(cell)) {
          if (!_repairSlot(near) || fenced(cell, near)) continue;
          final suit = card.cardSuit!;
          final changes = {cell: suit};
          if (board[near] != suit) {
            if (!incoming.contains(near) ||
                !board[near].pip ||
                _owed(board[near]) > 0) {
              continue;
            }
            changes[near] = suit;
          }
          if (edit(changes, () => _validRepair(changes.keys))) {
            _shapeSupport.remove(cell);
            _forcedCards.remove(cell);
            return;
          }
        }
      }
    }
    throw StateError(
      'No eligible incoming repair in ${puzzle.id} seed $refillSeed after move $moves, '
      'incoming ${incoming.map((i) => (i, board[i], surfaceAt(i), _owed(board[i].goalKey)))}, drop rank $dropRank, shuffle $shuffle',
    );
  }

  bool _tryRepair(Map<int, ElementTile> changes) {
    final previous = {for (final i in changes.keys) i: board[i]};
    changes.forEach((i, tile) => board[i] = tile);
    if (_validRepair(changes.keys)) return true;
    previous.forEach((i, tile) => board[i] = tile);
    return false;
  }

  bool _validRepair(Iterable<int> changed) {
    if (_modernSupply && moves >= puzzle.compulsoryMoves) {
      final roll = shapeRoll;
      if (changed.any(_crowded) ||
          outlines.any(
            (o) =>
                !(o.diamond ? roll.diamond : roll.square) &&
                o.path.any(changed.contains) &&
                _matching(o),
          )) {
        return false;
      }
    }
    if (legacyRefillChoices || _hasRefillMove) {
      repairedMove = true;
      return true;
    }
    return false;
  }

  bool _restoreLocalMove(Set<int> incoming) {
    if (!_modernSupply) {
      for (final o in outlines) {
        if (o.diamond || _blocked(o)) continue;
        final corners = o.path.take(4).toSet();
        if (!corners.every((i) => board[i].pip)) continue;
        for (final suit in ElementTile.values.take(4)) {
          final changes = {
            for (final i in corners)
              if (board[i] != suit) i: suit,
          };
          if (changes.isNotEmpty &&
              changes.keys.every(
                (i) => incoming.contains(i) && _repairSlot(i),
              ) &&
              _tryRepair(changes)) {
            return true;
          }
        }
      }
    }
    for (final j in incoming) {
      if (!_repairSlot(j) || !(board[j].pip || board[j] == ElementTile.blank)) {
        continue;
      }
      for (final i in size.neighbours(j)) {
        if (!fenced(i, j) &&
            _repairSlot(i) &&
            board[i].pip &&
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

  bool _swapIncoming(Set<int> incoming) {
    for (final slot in incoming) {
      if (!_repairSlot(slot) || !board[slot].pip) continue;
      for (final donor in incoming) {
        if (!_repairSlot(donor) ||
            !board[donor].pip ||
            board[slot] == board[donor]) {
          continue;
        }
        if (size
                .neighbours(slot)
                .any(
                  (i) =>
                      i != donor &&
                      _repairSlot(i) &&
                      !fenced(i, slot) &&
                      board[i] == board[donor],
                ) &&
            _tryRepair({slot: board[donor], donor: board[slot]})) {
          return true;
        }
      }
    }
    return false;
  }

  bool _restoreFromSupply(Set<int> incoming, {_SupplyEdit? edit}) {
    final surplus = <ElementTile, int>{};
    final slots = {
      for (final i in incoming)
        if (_repairSlot(i) &&
            (board[i].pip ||
                board[i].blankCard ||
                _spareMaterial(board[i], surplus) ||
                edit != null && _canDefer(board[i])))
          i,
    };
    for (final i in slots) {
      for (final next in size.neighbours(i)) {
        if (fenced(i, next) || !_repairSlot(next)) continue;
        final first = board[i].goalKey;
        final second = board[next].goalKey;
        if (edit == null && first == second && surplus[first] == 1) continue;
        if (!board[next].pip && !slots.contains(next)) continue;
        final suits = board[next].pip
            ? [board[next]]
            : ElementTile.values.take(4);
        for (final suit in suits) {
          final changes = {
            if (board[i] != suit) i: suit,
            if (board[next] != suit) next: suit,
          };
          if (changes.isEmpty) continue;
          final originals = {
            for (final cell in changes.keys) cell: board[cell],
          };
          final valid = edit == null
              ? _tryRepair(changes)
              : edit(changes, () => _validRepair(changes.keys));
          if (!valid) continue;
          for (final cell in originals.keys) {
            final tile = originals[cell]!;
            final key = tile.goalKey;
            final extra = surplus[key] ?? 0;
            if (tile.grain && edit != null) {
              _previousSalt.remove(cell);
              _repeatedSalt.remove(cell);
            }
            if (edit != null && _canDefer(tile) && extra <= 0) {
              _deferred.add(tile);
            } else {
              _returnStagedTile(key);
              if (extra > 0) surplus[key] = extra - 1;
            }
          }
          return true;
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
      final existing = _availableStock(goal, incoming);
      final ahead = (quota - left) / quota >= moves / _refillBudget;
      final stock = refillTarget(goal, quota);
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

  Set<int> get _stagedTargets => {
    ...halfOpenScrolls,
    ...openShutters,
    for (var i = 0; i < board.length; i++)
      if (switch (surfaceAt(i).stages) {
        Stages.consecutive || Stages.separate => true,
        Stages.damage ||
        Stages.harden ||
        Stages.studs ||
        Stages.rings => _owed(board[i].goalKey) > 0,
        Stages.none || Stages.age || Stages.alternate => false,
      })
        i,
  };

  Iterable<int> get _localTargets sync* {
    for (final (i, tile) in board.indexed) {
      if (masked.contains(i) || occupied(i)) continue;
      final target = _surfaceLayer(i)?.tile ?? tile;
      if (!target.pip &&
          target.type.scoring != Scoring.delivery &&
          _owed(target.objective) > 0) {
        yield i;
      }
    }
    yield* canalGates;
  }

  void _supportLocalTargets(Set<int> incoming) {
    final slots = incoming.where((i) => board[i].pip && _repairSlot(i)).toSet();
    if (slots.isEmpty) return;
    final targets = _stranded(_localTargets.where(_strandedTurns.containsKey));
    if (targets.isEmpty) return;
    for (final o in outlines.where(_matching)) {
      slots.removeAll(o.path);
    }
    final sole = _independentChoices().singleOrNull;
    if (sole != null) slots.removeAll(sole.path);
    if (slots.isEmpty) return;
    final before = {for (final i in slots) i: board[i]};
    if (_targetPair(slots, targets, safe: true) ||
        _buildAttack(slots, targets)) {
      localRescue = slots.firstWhere((i) => before[i] != board[i]);
      return;
    }
    final random = math.Random(refillSeed! ^ moves * 0x9e3779b9 ^ 0x756a);
    final candidates = slots.toList()..shuffle(random);
    for (final rank in _rankSupply.recoveryOrder(refillSeed!, moves)) {
      for (final i in candidates) {
        if (!_connectedToGold([i])) continue;
        final pip = board[i];
        board[i] = pip.filledCard(rank);
        final shot = inspect([i]);
        if (shot != null &&
            !usesOptionalPower(shot) &&
            (shot.firstImpact.any(targets.contains) ||
                shot.resolutions.length > 1 &&
                    _chainHits(shot, targets).isNotEmpty)) {
          localRescue = i;
          return;
        }
        board[i] = pip;
      }
    }
  }

  Set<int> _chainHits(ElementStroke action, Set<int> targets) {
    final preview = _previewDeal()
      .._copySupplyAndBoard(this)
      .._targetTrace = _TargetTrace(targets);
    final candidate = preview.inspect(action.path);
    if (candidate == null) return {};
    preview._settleStroke(candidate, showSpread: false);
    return preview._targetTrace!.hits;
  }

  Set<int> _stranded(Iterable<int> cells) {
    final targets = cells.toSet();
    if (targets.isEmpty) return targets;
    for (final action in options(traceDepth: 2, followOptionalGuide: false)) {
      if (usesOptionalPower(action)) continue;
      targets.removeAll(action.firstImpact);
      if (targets.isEmpty) break;
      if (action.resolutions.length > 1) {
        targets.removeAll(_chainHits(action, targets));
        if (targets.isEmpty) break;
      }
    }
    return targets;
  }

  bool _targetPair(
    Set<int> incoming,
    Iterable<int> targets, {
    bool followUp = false,
    bool safe = false,
  }) {
    for (final target in targets) {
      for (final near in size.neighbours(target)) {
        if (!board[near].pip || !_repairSlot(near) || fenced(near, target)) {
          continue;
        }
        for (final far in size.neighbours(near)) {
          if (far == target ||
              !board[far].pip ||
              !_repairSlot(far) ||
              fenced(far, near) ||
              board[far] == board[near]) {
            continue;
          }
          final path = [far, near, target];
          if (!followUp && !_connectedToGold(path)) continue;
          for (final slot in [far, near]) {
            if (!incoming.contains(slot)) continue;
            final original = board[slot];
            board[slot] = board[slot == far ? near : far];
            final action = inspect(path);
            if (action != null &&
                !usesOptionalPower(action) &&
                action.firstImpact.contains(target) &&
                (!(followUp || safe) || _safeFollowUp(slot))) {
              return true;
            }
            board[slot] = original;
          }
        }
      }
    }
    return false;
  }

  bool _safeFollowUp(int slot) {
    if (!_modernSupply) return true;
    if (_crowded(slot)) return false;
    final roll = shapeRoll;
    return !outlines.any(
      (o) =>
          o.path.contains(slot) &&
          !(o.diamond ? roll.diamond : roll.square) &&
          _matching(o),
    );
  }

  void _supportHalfOpenScroll(Set<int> incoming) {
    final missing = halfOpenScrolls.where((target) {
      for (final near in size.neighbours(target)) {
        if (!board[near].pip || !_repairSlot(near)) continue;
        for (final far in size.neighbours(near)) {
          if (far == target || board[far] != board[near] || !_repairSlot(far)) {
            continue;
          }
          final action = inspect([far, near, target]);
          if (action != null && action.firstImpact.contains(target)) {
            return false;
          }
        }
      }
      return true;
    });
    _targetPair(incoming, missing, followUp: true);
  }

  bool _buildAttack(Set<int> slots, Set<int> targets) {
    if (targets.isEmpty ||
        remaining < 2 ||
        level.maxRank < 2 ||
        board.where((t) => t.blankCard).length >= blankLimit) {
      return false;
    }
    bool canHit(List<int> path) {
      if (path.length >= 3 && _connectedToGold(path)) {
        final preview = _previewDeal()
          .._copySupplyAndBoard(this)
          .._targetTrace = _TargetTrace(targets);
        final make = preview.inspect(path);
        if (make != null &&
            make.kind == ElementMove.make &&
            preview.followsLesson(make)) {
          final marks = level.hasMarks ? preview._markHits(make) : null;
          preview._settleStroke(make, showSpread: false);
          if (marks != null) preview._applyMarks(make, marks);
          preview.moves++;
          final origin = preview.formedAt;
          if (origin != null && preview.board[origin].numbered) {
            preview._targetTrace!.hits.clear();
            final shot = preview.inspect([origin]);
            if (shot != null &&
                !preview.usesOptionalPower(shot) &&
                preview.followsLesson(shot)) {
              preview._settleStroke(shot, showSpread: false);
              if (preview._targetTrace!.hits.isNotEmpty) return true;
            }
          }
        }
      }
      if (path.length > level.maxRank) return false;
      for (final i in size.neighbours(path.first)) {
        if (!board[i].pip ||
            !_repairSlot(i) ||
            path.contains(i) ||
            fenced(i, path.first) ||
            path.length > 1 && board[i] != board[path.first]) {
          continue;
        }
        if (canHit([i, ...path])) return true;
      }
      return false;
    }

    for (final slot in slots) {
      if (!board[slot].pip || !_repairSlot(slot)) continue;
      final old = board[slot];
      board[slot] = ElementTile.blank;
      if (canHit([slot])) return true;
      board[slot] = old;
    }
    return false;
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
            : {
                for (final (i, tile) in board.indexed)
                  if (tile.isIron) i,
              };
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
      !level.gilding || cells.any((i) => _touchesGold(i, gilded));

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
    if (!legacyCardSupply) {
      final staged = targets.intersection(_stagedTargets);
      if (staged.isNotEmpty && _buildAttack(slots, _stranded(staged))) {
        return true;
      }
      final other = targets.difference(staged);
      return other.isNotEmpty && _offerBlank(slots, targets: other);
    }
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
    final staged = _stagedTargets;
    final stranded = _stranded(staged);
    if (_modernSupply &&
        _behindSince != null &&
        moves - _behindSince! >= 2 &&
        _ranksInRefill.isNotEmpty &&
        (stranded.isNotEmpty || !board.any((t) => t.numbered)) &&
        !outlines.any(_matching)) {
      final roll = shapeRoll;
      if (!roll.square && !roll.diamond) {
        stalledRescue = _offerShapeSupport(slots, const {}, roll._random);
        if (stalledRescue != null) {
          _behindSince = moves;
          return true;
        }
      }
    }
    if (!legacyObstacleHits && !legacyAdjacency) {
      if (_targetPair(slots, stranded) || _buildAttack(slots, stranded)) {
        return true;
      }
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
        if (staged.contains(end)) continue;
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
      if (_dropBreaker(slots, isolated)) return true;
    }
    final saltRoom = math.min(
      _remainingElementSupply(ElementTile.salt),
      _saltStock - grains.length,
    );
    final purified = _purificationTargets.toSet();
    ElementOutline? best;
    ElementTile? bestMark;
    var bestValue = refillPace.value;
    final roll = _modernSupply ? shapeRoll : null;
    final allowDiamond = roll?.diamond ?? _canDealDiamond(previous);
    for (final o in outlines) {
      if (o.diamond ? !allowDiamond : roll?.square == false) continue;
      final corners = o.path.take(4).toList();
      if (_blocked(o) ||
          !_connectedToGold(o._perimeter) ||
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
              o.onEdge(cell) &&
              !masked.contains(cell) &&
              !gilded.contains(cell)) {
            return 1;
          }
          final hit =
              !legacyShapeInterior &&
                  o.area.contains(cell) &&
                  _interiorHit(cell) ||
              o.diamond &&
                  (purified.contains(cell) || tile.grain && !covered(cell)) ||
              (!o.diamond || moves > legacyShapeMoves) &&
                  _canMatchAt(cell) &&
                  (mark.tracesWith(tile) ||
                      tile.numbered && tile.cardSuit == mark);
          return hit ? _refillNeed(tile, cell, gilds: false) : 0;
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
