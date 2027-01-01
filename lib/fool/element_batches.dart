part of 'element_deal.dart';

extension _Batches on ElementDeal {
  void _prepareBatches() {
    for (final entry in level.tuning.reserve.entries) {
      final goal = entry.key;
      if (!goal.type.supply.queued) {
        throw FormatException('Cannot batch $goal');
      }
      final cells = <int>[];
      final layer = _layerByTile[goal];
      for (final piece in entry.value.entries) {
        final i = size.parseCell(piece.key);
        if (layer != null) {
          if (!layer.cells.remove(i)) {
            throw FormatException('Missing $goal at ${piece.key}');
          }
          if (goal == ElementTile.scroll) inscriptions.remove(i);
        }
        if (layer == null || goal == ElementTile.flower) {
          final tile = board[i];
          final pip = ElementTile.read(piece.value);
          if (!pip.pip ||
              tile.goalKey != goal ||
              !tile.fixedObstacle &&
                  goal != ElementTile.flower &&
                  goal.type.supply != SupplyKind.parcel) {
            throw FormatException('Invalid reserve at ${piece.key}');
          }
          board[i] = pip;
          if (tile.hasStuds) _wallStrength.remove(i);
          if (tile.rings) bellMarks.remove(i);
          if (tile.directional) facing.remove(i);
        }
        cells.add(i);
      }
      if (cells.isEmpty || goal.paired && cells.length.isOdd) {
        throw FormatException('Invalid $goal batch');
      }
      _pending[goal] = cells;
    }
  }

  ({Set<int> slots, bool Function(int) canConvert})? _dueArrivals(
    Set<int> incoming, {
    bool beforeSpread = false,
  }) {
    if ((_pending.isEmpty && _deferred.isEmpty) ||
        incoming.isEmpty ||
        finished ||
        _guidedSupply ||
        moves + (beforeSpread ? 1 : 0) < puzzle.compulsoryMoves) {
      return null;
    }
    final pips = incoming.where((i) => board[i].pip && _repairSlot(i)).toSet();
    if (pips.isEmpty ||
        pips.length > 2 &&
            _deferred.isEmpty &&
            !_pending.keys.any(
              (goal) => goal.delivery || goal.needsEntrySide || goal.converts,
            )) {
      return null;
    }
    final preview = _previewDeal().._copySupplyAndBoard(this);
    if (beforeSpread) preview.moves++;
    if (preview.finished) return null;
    if (level.hasMarks) preview.inscriptions = Map.of(inscriptions);
    final due = <int>{};
    if (_deferred.isNotEmpty) {
      final slots = pips.where((i) => _owed(board[i]) <= 0).toList();
      if (slots.length == 1) {
        final cell = slots.single;
        final avoid =
            !_mixedWave &&
                _uniformMoves.count >= 2 &&
                (_waveTile == null || _waveTile == _uniformMoves.tile) &&
                cell == incoming.last
            ? _uniformMoves.tile
            : null;
        if (preview._deliverDeferred(
          cell,
          avoid,
          _columnRuns[size.columnOf(cell)],
        )) {
          due.add(cell);
        }
      }
    }
    preview._deliverBatches(incoming.difference(due), boundary: due);
    if (due.isEmpty) return null;
    final beforeZinc = beforeSpread && level.hasZinc;
    if (!preview._hasBatchMove(beforeZinc)) return null;
    final original = _independentChoices(beforeSpread: beforeZinc).singleOrNull;
    ElementStroke? check(List<int> path) =>
        beforeZinc ? preview._inspect(path) : preview.inspect(path);
    if (original != null) {
      final kept = check(original.path);
      if (kept == null || preview.usesOptionalPower(kept)) return null;
    }
    bool canConvert(int cell) {
      if (due.contains(cell) ||
          !preview.board[cell].pip ||
          preview.heldByCover(cell)) {
        return false;
      }
      final pip = preview.board[cell];
      preview.board[cell] = ElementTile.mercury;
      final kept = original == null ? null : check(original.path);
      final valid = original == null
          ? preview._hasBatchMove(beforeZinc)
          : kept != null && !preview.usesOptionalPower(kept);
      preview.board[cell] = pip;
      return valid;
    }

    return (slots: due, canConvert: canConvert);
  }

  void _deliverBatches(Set<int> incoming, {Set<int>? boundary}) {
    if (_pending.isEmpty || incoming.isEmpty) return;
    if (boundary == null && board.contains(ElementTile.pope)) {
      bool playable(Set<int> available) {
        final placed = _previewDeal().._copySupplyAndBoard(this);
        if (level.hasMarks) placed.inscriptions = Map.of(inscriptions);
        placed._placeBatches(available);
        if (placed._hasRefillMove) return true;
        placed._previousSalt = Set.of(_previousSalt);
        placed._repeatedSalt = Set.of(_repeatedSalt);
        placed._ensureMove(incoming);
        return placed._hasRefillMove ||
            placed._emergencyNumber(incoming) ||
            placed._independentChoices().isNotEmpty;
      }

      if (!playable(incoming)) {
        for (final exit in incoming.where(_exitSlot).toList().reversed) {
          final available = incoming.difference({exit});
          if (playable(available)) {
            _placeBatches(available);
            return;
          }
        }
        return;
      }
    }
    _placeBatches(incoming, boundary: boundary);
  }

  bool _hasBatchMove(bool beforeZinc) => beforeZinc
      ? _options(2, false, true, true).any((move) => !usesOptionalPower(move))
      : _hasRefillMove;

  bool _allowsStone(int cell) {
    for (final broken in _brokenWalls) {
      final dx = (size.columnOf(cell) - size.columnOf(broken)).abs();
      final dy = (size.rowOf(cell) - size.rowOf(broken)).abs();
      if (dx == 0 || dy == 0 || dx == 1 && dy == 1) return false;
    }
    return true;
  }

  void _placeBatches(Set<int> incoming, {Set<int>? boundary}) {
    final lateWindow = pace.index >= RefillPace.supported.index ? 8 : 6;
    final waiting = level.goals.keys
        .where((g) => g.type.supply == SupplyKind.batch)
        .fold<int>(
          0,
          (total, goal) =>
              total +
              (goal.rings ? _owed(goal) : _owed(goal) * math.max(2, goal.hits)),
        );
    final urgent = remaining <= lateWindow;
    final short = remaining <= lateWindow + waiting;
    final available = <int>{
      for (final i in incoming)
        if (!covered(i) &&
            !occupied(i) &&
            !presses.contains(i) &&
            !masked.contains(i))
          i,
    };
    final entries = _pending.entries.toList();
    final firstLead = entries.indexWhere(
      (e) =>
          e.key.delivery && remaining <= size.rows * _owed(e.key) + lateWindow,
    );
    final start = firstLead < 0 ? moves % entries.length : firstLead;
    for (int n = 0; n < entries.length; n++) {
      final entry = entries[(start + n) % entries.length];
      final goal = entry.key;
      final queue = entry.value;
      final layer = _layerByTile[goal];
      final parcel = goal.type.supply == SupplyKind.parcel;
      if (queue.isEmpty || available.isEmpty) continue;
      final cover = layer != null && !goal.type.occupiesPiece;
      final lanes = goal.delivery
          ? {
              for (final lane in level.refillLanes)
                if (lane.length == size.rows &&
                    size.rowOf(lane.last) == 0 &&
                    !lane.any(occupied))
                  lane.last,
            }
          : const <int>{};
      final candidates = [
        for (final i in available)
          if ((goal != ElementTile.stone || _allowsStone(i)) &&
              (!goal.delivery || lanes.contains(i)) &&
              (board[i].pip ||
                  short &&
                      cover &&
                      board[i].canHoldScroll &&
                      !board[i].numbered ||
                  (urgent || goal.delivery && firstLead >= 0) &&
                      !cover &&
                      board[i].type.supply == SupplyKind.collectible &&
                      (!board[i].grain || goal.delivery) &&
                      !board[i].clamped &&
                      !board[i].numbered &&
                      !board[i].blankCard))
            i,
      ];
      final live =
          layer?.cells ??
          {
            for (final (i, tile) in board.indexed)
              if (tile.goalKey == goal) i,
          };
      final owed = _owed(goal.objective);
      if (parcel && owed <= 0) {
        if (boundary == null) queue.clear();
        continue;
      }
      final needed = goal.delivery
          ? size.rows * owed + lateWindow
          : goal.rings
          ? _owed(goal)
          : _owed(goal) * math.max(2, goal.hits);
      if (live.isNotEmpty && !short && remaining > needed) continue;
      final step = goal.paired ? 2 : 1;
      final target = goal == ElementTile.gold
          ? puzzle.elements.opening.where((t) => t == goal).length
          : level.goals[goal] ?? queue.length;
      final count = urgent
          ? queue.length
          : math.min(
              queue.length,
              step * (((goal.rings ? target ~/ 3 : target) + 2) ~/ 3),
            );
      if (candidates.length < step) continue;
      final rolls = goal.converts && _modernSupply
          ? ShapeRefillRoll(puzzle, refillSeed!, moves)
          : null;
      int priority(int cell) {
        if (rolls != null) {
          final original = board[cell];
          board[cell] = goal;
          final denied = outlines.any(
            (o) =>
                !(o.diamond ? rolls.diamond : rolls.square) &&
                o.path.contains(cell) &&
                _matching(o),
          );
          board[cell] = original;
          if (denied) return -1000;
        }
        final row = size.rowOf(cell);
        var rank =
            (board[cell].pip ? 0 : -200) + row * 8 + ((_seed + cell * 17) % 7);
        if (goal.delivery) {
          final lane = level.refillLanes.firstWhere(
            (lane) => lane.last == cell,
          );
          rank -=
              lane
                  .where(
                    (j) =>
                        board[j].delivery ||
                        board[j].fixedObstacle ||
                        presses.contains(j),
                  )
                  .length *
              120;
        }
        for (final other in size.neighbours(cell)) {
          if (live.contains(other)) rank -= 80;
          if (board[other].fixedObstacle || covered(other)) rank -= 16;
          if (board[other].pip &&
              !covered(other) &&
              !fenced(cell, other) &&
              size
                  .neighbours(other)
                  .any(
                    (j) =>
                        j != cell &&
                        !covered(j) &&
                        !fenced(other, j) &&
                        board[j] == board[other],
                  )) {
            rank += 12;
          }
        }
        if (goal.needsEntrySide) {
          final side =
              BoardDirection.values[puzzle.elements.facing[queue.last]!];
          final near = size.cellAt(
            size.columnOf(cell) + side.dx,
            row + side.dy,
          );
          if (near == null || masked.contains(near) || fenced(cell, near)) {
            return goal == ElementTile.cogwheel ? rank - 100 : -1000;
          }
          if (!board[near].pip || covered(near)) rank -= 50;
        }
        return rank;
      }

      if (boundary != null) {
        candidates.removeWhere((i) => priority(i) == -1000);
        if (candidates.length != step) continue;
      }
      var limit = math.min(count, candidates.length) ~/ step * step;
      if (limit == candidates.length &&
          candidates.any(_exitSlot) &&
          (candidates.length == step ||
              !incoming.any((i) => !candidates.contains(i) && _exitSlot(i)))) {
        final preview = _previewDeal().._copySupplyAndBoard(this);
        for (final i in candidates) {
          preview.board[i] = ElementTile.water;
        }
        if (!preview._hasBatchMove(boundary != null && level.hasZinc)) {
          final exit = candidates.lastWhere(_exitSlot);
          candidates.remove(exit);
          available.remove(exit);
          limit -= step;
        }
      }
      for (var j = 0; j < limit; j++) {
        final i = candidates.reduce(
          (a, b) => priority(a) >= priority(b) ? a : b,
        );
        if (priority(i) == -1000) break;
        available.remove(i);
        candidates.remove(i);
        boundary?.add(i);
        final original = queue.removeLast();
        live.add(i);
        if (goal == ElementTile.scroll) {
          final index = puzzle.elements.scrolls.toList().indexOf(original);
          inscriptions[i] =
              ScrollSpell.values[(int.parse(puzzle.id) + index) %
                  ScrollSpell.values.length];
        }
        if (layer == null || goal == ElementTile.flower) {
          if (!board[i].pip) {
            final transfer = goal.delivery
                ? available
                      .where((j) => board[j].pip && !lanes.contains(j))
                      .firstOrNull
                : null;
            if (transfer != null) {
              board[transfer] = board[i];
              available.remove(transfer);
            } else {
              _returnStagedTile(board[i].goalKey);
            }
          }
          board[i] = puzzle.elements.opening[original];
          if (goal.hasStuds) {
            final studs = puzzle.elements.stones[original]!;
            _arrivingStuds[i] = studs;
            _wallStrength[i] = studs;
          }
          if (goal.rings) bellMarks[i] = 3;
          if (goal.directional) facing[i] = puzzle.elements.facing[original]!;
        }
      }
    }
    _pending.removeWhere((_, q) => q.isEmpty);
    if (level.hasObstacleCounter) _countObstacles();
  }
}

extension _FreeSupply on ElementDeal {
  void _parcelCollectibles(Set<int> incoming) {
    if (remaining <= (pace.index >= RefillPace.supported.index ? 8 : 6)) return;
    for (final entry in level.goals.entries) {
      final goal = entry.key;
      if (goal.type.supply != SupplyKind.collectible || !level.refills(goal)) {
        continue;
      }
      final slots = incoming.where((i) => board[i].goalKey == goal).toList();
      if (slots.isEmpty) continue;
      final left = _owed(goal);
      if (left <= 0) continue;
      final stock = board.indexed
          .where(
            (e) =>
                e.$2.goalKey == goal &&
                !slots.contains(e.$1) &&
                !covered(e.$1) &&
                !occupied(e.$1),
          )
          .length;
      final needed = math.max(1, goal.hits) * left;
      if (remaining <= needed) continue;
      final batch = math.max(0, math.min(left, (entry.value + 2) ~/ 3) - stock);
      for (final i in slots.skip(batch)) {
        _returnStagedTile(goal);
        board[i] = ElementTile.values[(_seed + i) % 4];
      }
    }
  }

  bool _crowded(int i) {
    final suit = board[i];
    if (!suit.pip || heldByCover(i)) return false;
    final group = <int>[i];
    for (var n = 0; n < group.length; n++) {
      for (final j in size.neighbours(group[n])) {
        if (heldByCover(j) ||
            board[j] != suit ||
            group.contains(j) ||
            fenced(group[n], j)) {
          continue;
        }
        group.add(j);
        if (group.length >= 6) return true;
      }
    }
    return false;
  }

  void _checkSuppliedShapes(Set<int> incoming, Set<int> priorSalt) {
    final roll = ShapeRefillRoll(puzzle, refillSeed!, moves);
    final random = math.Random(refillSeed! ^ (moves * 0x9e3779b9) ^ 0x241ef);
    bool denied(ElementOutline o) => o.diamond ? !roll.diamond : !roll.square;
    bool illegal(int i) =>
        _crowded(i) ||
        outlines.any((o) => o.path.contains(i) && denied(o) && _matching(o));
    final locked = <int>{};

    void repair(int i) {
      if (heldByCover(i)) return;
      if (!board[i].pip &&
          !(board[i].traceableElement &&
              board[i].type.supply == SupplyKind.collectible)) {
        return;
      }
      final old = board[i];
      final suits = ElementTile.values.take(4).toList()..shuffle(random);
      for (final suit in suits) {
        if (suit == old) continue;
        board[i] = suit;
        if (illegal(i)) continue;
        if (!old.pip) _returnStagedTile(old.goalKey);
        return;
      }
      board[i] = old;
      if (old.pip || old.isSulfur || old.isCopper || old.isPhosphorus) {
        for (final j in incoming) {
          final other = board[j];
          if (!other.pip || i == j || locked.contains(j) || !_repairSlot(j)) {
            continue;
          }
          for (final t in suits) {
            if (t == old) continue;
            board[i] = t;
            board[j] = old;
            if (!illegal(i) && !illegal(j) && !_joinsElement(j)) {
              return;
            }
          }
          board[i] = old;
          board[j] = other;
        }
        for (final j in incoming) {
          final other = board[j];
          if (i == j ||
              j == stalledRescue ||
              locked.contains(j) ||
              !_repairSlot(j) ||
              other.pip ||
              other.grain &&
                  (!old.pip ||
                      priorSalt.contains(i) ||
                      _previousSalt.contains(i) ||
                      !_previousSalt.contains(j) ||
                      size.columnOf(i) != size.columnOf(j)) ||
              other.clamped ||
              other.trump ||
              !(other.grain ||
                  other.numbered ||
                  other.blankCard ||
                  other.isSulfur ||
                  other.isCopper ||
                  other.isPhosphorus)) {
            continue;
          }
          board[i] = other;
          for (final replacement in [
            old,
            if (old.pip) ...suits.where((t) => t != old),
          ]) {
            board[j] = replacement;
            if (illegal(i) ||
                illegal(j) ||
                _joinsElement(i) ||
                _joinsElement(j)) {
              continue;
            }
            if (other.grain) {
              _previousSalt = {..._previousSalt}
                ..remove(j)
                ..add(i);
              _repeatedSalt = {..._repeatedSalt}..remove(j);
            }
            return;
          }
          board[i] = old;
          board[j] = other;
        }
        if (old.pip) {
          final slots = [
            for (final j in incoming)
              if (board[j].pip &&
                  i != j &&
                  !locked.contains(j) &&
                  _repairSlot(j))
                j,
          ];
          final changed = <int>[i];
          bool rearrange(int start, int budget) {
            final slot = changed.last;
            final previous = board[slot];
            for (final suit in suits) {
              if (suit == previous) continue;
              board[slot] = suit;
              if (!changed.any(illegal)) {
                return true;
              }
              if (budget == 0) continue;
              for (int k = start; k < slots.length; k++) {
                changed.add(slots[k]);
                if (rearrange(k + 1, budget - 1)) {
                  return true;
                }
                changed.removeLast();
              }
            }
            board[slot] = previous;
            return false;
          }

          if (!rearrange(0, 1) && slots.length >= 2) rearrange(0, 2);
        }
      }
    }

    if (roll.square || roll.diamond) {
      for (final o in outlines) {
        if (!denied(o) && _matching(o)) locked.addAll(o.path);
      }
    }
    for (final i in incoming) {
      if (!locked.contains(i) && _crowded(i)) repair(i);
    }
    for (final o in outlines) {
      if (!denied(o) || !_matching(o)) continue;
      for (final i in o.path.take(4)) {
        if (!incoming.contains(i) ||
            !board[i].pip ||
            locked.contains(i) ||
            heldByCover(i)) {
          continue;
        }
        final prev = board[i];
        repair(i);
        if (board[i] != prev) break;
      }
      if (!_matching(o)) continue;
      for (final i in o.path.take(4).where(incoming.contains)) {
        repair(i);
        if (!_matching(o)) break;
      }
    }
    for (final o in outlines) {
      if (!denied(o) || !_matching(o)) continue;
      final i = o.path
          .take(4)
          .where((j) => incoming.contains(j) && board[j].pip && !heldByCover(j))
          .firstOrNull;
      if (i == null || _ranksInRefill.isEmpty) continue;
      final rank = _rankSupply.draw(roll._random.nextInt(_rankSupply.total));
      board[i] = board[i].filledCard(rank);
      _forcedCards.add(i);
    }

    if ((roll.square || roll.diamond) && _ranksInRefill.isNotEmpty) {
      final offered = <bool>{};
      final protect = <int>{};
      for (final o in outlines) {
        if (!_matching(o)) continue;
        protect.addAll(o.path);
        if (o.path.any(incoming.contains)) offered.add(o.diamond);
      }
      for (final diamond in [false, true]) {
        if (offered.contains(diamond) ||
            !(diamond ? roll.diamond : roll.square)) {
          continue;
        }
        final card = _offerShapeSupport(incoming, protect, roll._random);
        if (card != null) {
          _shapeSupport.add(card);
        }
      }
    }
  }

  int? _offerShapeSupport(
    Set<int> incoming,
    Set<int> protect,
    math.Random random,
  ) {
    final rank = _rankSupply.draw(random.nextInt(_rankSupply.total));
    int? best;
    double highest = 0;
    for (final i in incoming) {
      final pip = board[i];
      if (!pip.pip || protect.contains(i) || !_repairSlot(i)) continue;
      board[i] = pip.filledCard(rank);
      double score = 0;
      for (final j in _cardFootprint(i)) {
        if (masked.contains(j) || occupied(j)) continue;
        score += 1 + refillNeed(board[j], j);
      }
      if (score > highest) {
        final tap = inspect([i]);
        if (tap != null && !usesOptionalPower(tap)) {
          best = i;
          highest = score;
        }
      }
      board[i] = pip;
    }
    if (best != null) {
      board[best] = board[best].filledCard(rank);
    }
    return best;
  }
}
