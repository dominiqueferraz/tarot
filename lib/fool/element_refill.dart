part of 'element_deal.dart';

typedef _SupplyEdit = bool Function(
  Map<int, ElementTile> changes,
  bool Function() valid,
);

class ShapeRefillRoll {
  ShapeRefillRoll(
    PuzzleDefinition puzzle,
    int seed,
    int move, {
    this.chances = 3,
  }) : _random = math.Random(seed ^ (move * 0x9e3779b9) ^ 0x73915) {
    square = puzzle.id.compareTo('011') >= 0 && _random.nextInt(40) < chances;
    diamond = puzzle.allowsDiamonds && _random.nextInt(40) < chances;
  }

  final int chances;
  final math.Random _random;
  late final bool square, diamond;
}

class RankSupply {
  RankSupply(this.ranks)
    : total = ranks.fold<int>(0, (sum, rank) => sum + weights[rank - 2]);

  static ElementTile blank(int phase, int slot, ElementTile suit) {
    if (slot == 28 && phase >= 82) return ElementTile.press;
    if (slot >= 26 && slot < 28 && phase >= 62) return ElementTile.cracked;
    if (slot >= 22 && slot < 26 && phase >= 39) {
      return ElementTile.values[ElementTile.stampedWand.index + suit.index];
    }
    return ElementTile.blank;
  }

  static const weights = [55, 34, 21, 13, 8, 5, 3, 2, 1];
  final List<int> ranks;
  final int total;

  Iterable<int> recoveryOrder(int seed, int move) sync* {
    final random = math.Random(seed ^ (move * 0x9e3779b9) ^ 0x47a61);
    final remaining = List.of(ranks);
    while (remaining.isNotEmpty) {
      final supply = RankSupply(remaining);
      final rank = supply.draw(random.nextInt(supply.total));
      yield rank;
      remaining.remove(rank);
    }
  }

  int draw(int roll) {
    var slot = roll % total;
    for (final rank in ranks) {
      slot -= weights[rank - 2];
      if (slot < 0) return rank;
    }
    throw StateError('No eligible rank');
  }
}

extension _ElementRefillSupply on ElementDeal {
  bool _canDrop(ElementTile tile) {
    final goal = tile.objective;
    return tile.pip ||
        tile.type.role == ObjectRole.aid ||
        !level.goals.containsKey(goal) ||
        _owed(goal) > 0;
  }

  void _prepareLesson(Set<int> incoming) {
    final pieces = level.tuning.lessonSupply[moves];
    if (pieces == null) return;
    for (final entry in pieces.entries) {
      final i = size.parseCell(entry.key);
      if (incoming.contains(i) && _canDrop(entry.value)) {
        board[i] = entry.value;
      }
    }
  }

  bool _saltLane(int column) {
    if (_mixedRefill) {
      final leftBank = column * 2 < size.columns;
      return leftBank == (level.seed + _saltArrivals ~/ 2).isEven;
    }
    final lane = column % 4;
    return lane == 1 || lane == 2;
  }

  ElementTile _refillTile(ElementTile element, int slot) {
    if (level.stagedRefills && _elementSupply.containsKey(element)) {
      _elementSupply.update(element, (count) => count + 1);
    }
    if (!_mixedRefill) return element;
    if (element == ElementTile.salt) _saltArrivals++;
    final draw = ((_seed >>> 24) + slot * 3) % 8;
    return switch (element) {
      ElementTile.salt when draw == 0 => ElementTile.crystal,
      ElementTile.salt when draw <= 3 => ElementTile.semi,
      ElementTile.sulfur when draw == 0 => ElementTile.kindled,
      ElementTile.sulfur when draw <= 2 => ElementTile.kindling,
      ElementTile.copperOre when draw == 0 => ElementTile.copperIngot,
      ElementTile.copperOre when draw <= 2 => ElementTile.moltenCopper,
      _ => element,
    };
  }

  bool _due(ElementTile goal, int draw, int interval, {int width = 1}) {
    if (!_canDrop(goal)) return false;
    if (_randomSupply && !legacyIntervals) {
      interval = level.randomIntervals[goal] ?? interval;
    }
    final slot = draw % interval;
    if (legacyIntervals ||
        refillSeed == null ||
        _guidedSupply ||
        interval <= width ||
        !level.goals.containsKey(goal)) {
      return slot < width;
    }
    final block = draw ~/ interval;
    final stream = switch (goal) {
      ElementTile.salt => 10,
      ElementTile.sulfur => 29,
      ElementTile.copperOre => 49,
      ElementTile.tin => 66,
      ElementTile.silver => 73,
      ElementTile.phosphorus => 99,
      ElementTile.antimony => 104,
      ElementTile.zinc => 113,
      _ => throw StateError('No refill stream for $goal'),
    };
    final seed = refillSeed! ^ (stream * 0x9e3779b9) ^ (block * 0x85ebca6b);
    final offset =
        ((seed ^ (seed >>> 16)) * 0x45d9f3b >>> 16) %
        math.min(3, interval - width + 1);
    return slot >= offset && slot < offset + width;
  }

  ElementTile _arrival(int x, int grains, int blanks, int sulfur, int copper) {
    arrivals++;
    final columnDraw = _columnArrivals[x]++;

    _seed = (1664525 * _seed + 1013904223) & 0xffffffff;
    final lessonCard = level.tuning.lessonCard;
    if ((_randomSupply || !legacyCardSupply) &&
        lessonCard != null &&
        arrivals == lessonCard.arrival &&
        moves == lessonCard.move) {
      return lessonCard.piece;
    }
    if (puzzle.awardsFool &&
        level.practiceFool &&
        arrivals == level.foolArrival) {
      return ElementTile.fool;
    }
    final sulfurEvery = level.sulfurEvery;
    final sulfurStock = _sulfurStock;
    if (sulfurEvery > 0 &&
        _remainingElementSupply(ElementTile.sulfur) > 0 &&
        (sulfurStock == null || sulfur < sulfurStock) &&
        _due(ElementTile.sulfur, columnDraw + x * 2, sulfurEvery)) {
      return _refillTile(ElementTile.sulfur, x);
    }
    final saltLane = _saltLane(x);
    final saltEvery = level.saltEvery;
    if (saltEvery > 0 &&
        _remainingElementSupply(ElementTile.salt) > 0 &&
        saltLane &&
        grains < _saltStock &&
        _due(
          ElementTile.salt,
          columnDraw + x,
          saltEvery,
          width: _mixedRefill ? 1 : 2,
        )) {
      return _refillTile(ElementTile.salt, x);
    }
    final phosphorusEvery = level.phosphorusEvery;
    if (phosphorusEvery > 0 &&
        _due(ElementTile.phosphorus, columnDraw + 3 * x + 2, phosphorusEvery)) {
      return ElementTile.phosphorus;
    }
    final zincEvery = level.zincEvery;
    if (zincEvery > 0 &&
        _due(ElementTile.zinc, columnDraw + x + 1, zincEvery) &&
        _zincDraws < board.length) {
      _zincDraws++;
      return ElementTile.zinc;
    }
    final antimonyEvery = level.antimonyEvery;
    if (antimonyEvery > 0 &&
        _due(ElementTile.antimony, columnDraw + x + 1, antimonyEvery)) {
      return ElementTile.antimony;
    }
    if (level.silverEvery > 0 &&
        _due(ElementTile.silver, columnDraw + 2 * x + 2, level.silverEvery)) {
      return ElementTile.silver;
    }
    if (level.tinEvery > 0 &&
        _due(ElementTile.tin, columnDraw + 3 * x + 1, level.tinEvery)) {
      return ElementTile.tin;
    }
    if (level.copperEvery > 0 &&
        _remainingElementSupply(ElementTile.copperOre) > 0 &&
        (!_mixedRefill || copper < 3) &&
        _due(ElementTile.copperOre, columnDraw + x, level.copperEvery)) {
      return _refillTile(ElementTile.copperOre, x);
    }
    final suit = ElementTile.values[(_seed >> 16) % 4];
    if (_ranksInRefill.isNotEmpty) {
      final slot = ((_seed >>> 18) * 200) >>> 14;
      if (!legacyCardSupply && slot < 2) {
        return suit.filledCard(_rankSupply.draw(_seed & 0xffff));
      }
      if (legacyCardSupply && arrivals % 23 == 17) {
        final draw = _seed >> 20;
        return suit.filledCard(_ranksInRefill[draw % _ranksInRefill.length]);
      }
      if (level.maxRank > 0 && blanks < blankLimit) {
        if (level.saltEvery == 0 || saltLane) {
          if (legacyCardSupply) {
            if (arrivals % 11 == 5) return ElementTile.blank;
          } else if (slot >= 2 && slot < 29) {
            return RankSupply.blank(_cardPhase, slot, suit);
          }
        }
      }
    }
    if (!_randomSupply &&
        level.saltEvery > 0 &&
        !saltLane &&
        columnDraw % 6 != 5) {
      return ElementTile.values[(level.seed + x ~/ 4) % 4];
    }
    return suit;
  }

  _SupplyEdit _supplyEdit(Set<int> incoming) {
    final runs = List.of(_columnRuns);
    final uniform = _uniformMoves;
    final wave = _waveTile;
    final mixed = _mixedWave;
    return (changes, valid) {
      final columns = List.of(runs);
      var first = wave, varied = mixed;
      for (final cell in incoming) {
        final tile = changes[cell] ?? board[cell].base;
        final x = size.columnOf(cell);
        final run = columns[x];
        if (run.tile == tile && run.count >= 4) return false;
        columns[x] = (tile: tile, count: run.tile == tile ? run.count + 1 : 1);
        first ??= tile;
        if (first != tile) varied = true;
      }
      if (!varied && uniform.tile == first && uniform.count >= 2) {
        return false;
      }
      final originals = {for (final cell in changes.keys) cell: board[cell]};
      changes.forEach((cell, tile) => board[cell] = tile);
      if (!valid()) {
        originals.forEach((i, t) => board[i] = t);
        return false;
      }
      _columnRuns.setAll(0, columns);
      _uniformMoves = (
        tile: varied ? null : first,
        count: varied
            ? 0
            : uniform.tile == first
            ? uniform.count + 1
            : 1,
      );
      return true;
    };
  }

  void Function()? _shapeRefill(Set<int> incoming, _SupplyEdit edit) {
    if (!_randomSupply ||
        legacyShapeRefill ||
        puzzle.id.compareTo('011') < 0 ||
        finished ||
        moves < puzzle.compulsoryMoves ||
        incoming.isEmpty) {
      return null;
    }
    final roll = shapeRoll;
    final square = roll.square, diamond = roll.diamond;
    if (!square && !diamond) return null;
    return () {
      final slots = incoming
          .where((i) => board[i].pip && !heldByCover(i))
          .toSet();
      if (slots.isEmpty || finished) return;
      final candidates = <({ElementOutline shape, ElementTile suit})>[];
      for (final shape in outlines) {
        final path = shape.path;
        if (shape.diamond ? !diamond : !square) continue;
        if (!path.any(slots.contains) || _blocked(shape) || _matching(shape)) {
          continue;
        }
        final fixed = {
          for (final cell in path.take(4))
            if (!slots.contains(cell) && !board[cell].isWildcard) board[cell],
        };
        if (fixed.length > 1 || fixed.isNotEmpty && !fixed.single.pip) continue;
        for (final suit in fixed.isEmpty ? ElementTile.values.take(4) : fixed) {
          candidates.add((shape: shape, suit: suit));
        }
      }
      if (candidates.length > 1) {
        final blocked = _stranded(_localTargets);
        final approach = {for (final i in blocked) ...size.neighbours(i)};
        final purified = diamond ? _purificationTargets.toSet() : const <int>{};
        double priority(ElementOutline shape, ElementTile suit) {
          var score = 0.0;
          for (final (i, tile) in board.indexed) {
            if (masked.contains(i) || occupied(i)) continue;
            final enclosed = shape.area.contains(i);
            final fires =
                tile.numbered &&
                _canMatchAt(i) &&
                (enclosed || tile.cardSuit == suit);
            final hit =
                enclosed && _interiorHit(i) ||
                shape.diamond && purified.contains(i) ||
                _canMatchAt(i) && (tile == suit || shape.path.contains(i));
            if (!hit && !fires) continue;
            if (blocked.contains(i)) score += board.length * 8;
            if (approach.contains(i)) score += 2;
            if (fires) score += 2;
            score += refillNeed(shape.path.contains(i) ? suit : tile, i);
          }
          return score;
        }

        final weights = {
          for (final c in candidates)
            c: priority(c.shape, c.suit) + roll._random.nextDouble() * .01,
        };
        candidates.sort((a, b) => weights[b]!.compareTo(weights[a]!));
      }
      bool apply(
        ElementOutline shape,
        ElementTile suit, [
        ElementOutline? other,
        ElementTile? second,
      ]) {
        final changes = <int, ElementTile>{};
        for (final cell in shape.path.take(4)) {
          if (slots.contains(cell)) changes[cell] = suit;
        }
        if (other != null) {
          for (final cell in other.path.take(4)) {
            if (!slots.contains(cell)) continue;
            if (changes.containsKey(cell) && suit != second) return false;
            changes[cell] = second!;
          }
        }
        return edit(
          changes,
          () =>
              !_modernSupply ||
              !outlines.any(
                (o) =>
                    o.path.every(changes.containsKey) &&
                    (o.diamond ? !diamond : !square) &&
                    _matching(o),
              ),
        );
      }

      if (square && diamond) {
        for (final a in candidates.where((a) => a.shape.diamond)) {
          for (final b in candidates.where((b) => !b.shape.diamond)) {
            if (apply(a.shape, a.suit, b.shape, b.suit)) return;
          }
        }
      }
      for (final c in candidates) {
        if (apply(c.shape, c.suit)) return;
      }
    };
  }

  void _reduceReadyShapes(
    Set<int> incoming,
    ElementStroke previous,
    bool strict,
  ) {
    if (incoming.isEmpty) return;
    for (final shape in outlines) {
      if (!strict && !shape.diamond && !previous.isShape && moves % 3 == 0) {
        continue;
      }
      final first = board[shape.path.first];
      if (!first.pip ||
          !shape.path.every((i) => board[i] == first) ||
          _blocked(shape)) {
        continue;
      }
      for (final cell in shape.path.take(4)) {
        if (!incoming.contains(cell)) continue;
        board[cell] =
            ElementTile.values[(first.index + 1 + (_seed + cell) % 3) % 4];
        break;
      }
    }
  }

  void _reduceFollowUpSquares(List<ElementTile> before, Set<int> incoming) {
    final exceptions = moves <= legacyFollowUpMoves
        ? 1
        : level.tuning.followUpChances;
    if ((_seed >>> 8) % 20 < exceptions) return;
    for (final shape in outlines) {
      if (shape.diamond || !_matching(shape)) continue;
      for (final cell in shape.path.take(4)) {
        final pip = board[cell];
        if (_randomSupply &&
            moves < puzzle.compulsoryMoves &&
            level.guide[moves].contains(cell)) {
          continue;
        }
        if (!incoming.contains(cell) ||
            !pip.pip ||
            pip == before[cell] ||
            heldByCover(cell)) {
          continue;
        }
        for (var step = 1; step <= 3; step++) {
          board[cell] = ElementTile.values[(pip.index + step) % 4];
          if (!outlines.any((o) => o.path.contains(cell) && _matching(o))) {
            break;
          }
          board[cell] = pip;
        }
        if (board[cell] != pip) break;
      }
    }
  }

  void _supportShortTraces(Set<int> incoming) {
    if (!incoming.any((i) => board[i].pip)) return;
    var pairs = 0;
    for (final (i, tile) in board.indexed) {
      if (heldByCover(i) || !tile.pip && !tile.traceableElement) continue;
      for (final j in size.neighbours(i)) {
        if (j > i && !fenced(i, j) && _extends([i], j) && ++pairs >= 4) return;
      }
    }
    if (outlines.any(_matching)) return;
    for (final cell in incoming) {
      final original = board[cell];
      if (!original.pip || heldByCover(cell)) {
        continue;
      }
      final adjacent = size
          .neighbours(cell)
          .where((i) => !heldByCover(i) && !fenced(cell, i));
      if (adjacent.any((i) => _extends([cell], i))) continue;
      for (final i in adjacent) {
        if (!board[i].pip) continue;
        board[cell] = board[i];
        if (!outlines.any(_matching)) return;
        board[cell] = original;
      }
    }
  }

  void _connectArrival(Set<int> incoming, _SupplyEdit edit) {
    final candidates = <({int cell, int near, int score})>[];
    for (final cell in incoming) {
      final old = board[cell];
      if (!old.pip ||
          !_repairSlot(cell) ||
          _owed(old) > 0 ||
          cell == stalledRescue) {
        continue;
      }
      final adjacent = size.neighbours(cell).where((j) => !fenced(cell, j));
      if (adjacent.any((j) => _extends([cell], j))) continue;
      if (outlines.any((o) => o.path.contains(cell) && _matching(o))) continue;
      for (final near in adjacent) {
        final suit = board[near];
        if (!suit.pip || !_repairSlot(near)) continue;
        final extend = size
            .neighbours(near)
            .any((j) => board[j] == suit && !covered(j) && !fenced(near, j));
        final gold =
            level.spreadsByContact &&
            (!gilded.contains(cell) || !gilded.contains(near)) &&
            (_touchesGold(cell, gilded) || _touchesGold(near, gilded));
        candidates.add((
          cell: cell,
          near: near,
          score: (gold ? 2 : 0) + (extend ? 1 : 0),
        ));
      }
    }
    if (candidates.isEmpty) return;
    candidates.shuffle(math.Random(refillSeed! ^ moves * 0x91e10da5));
    candidates.sort((a, b) => b.score.compareTo(a.score));
    for (final c in candidates) {
      if (edit(
        {c.cell: board[c.near]},
        () =>
            !_crowded(c.cell) &&
            !outlines.any((o) => o.path.contains(c.cell) && _matching(o)) &&
            inspect([c.cell, c.near]) != null,
      )) {
        return;
      }
    }
  }

  bool _joinsElement(int cell) {
    final tile = board[cell].base;
    return (tile.traceableElement || level.refillInterval(tile) != null) &&
        size.neighbours(cell).any((i) => board[i].base == tile);
  }

  void _returnStagedTile(ElementTile tile) {
    if (!level.stagedRefills || !_elementSupply.containsKey(tile)) return;
    _elementSupply.update(tile, (n) => n - 1);
    if (tile == ElementTile.salt) _saltArrivals--;
  }

  void _limitRefills(Set<int> incoming, {Set<int>? returned}) {
    if (_randomSupply) {
      _parcelGoals(incoming);
    }
    for (final cell in incoming) {
      final x = size.columnOf(cell);
      final run = _columnRuns[x];
      var tile = board[cell].base;
      final avoid =
          !_mixedWave &&
              _uniformMoves.count >= 2 &&
              (_waveTile == null || _waveTile == _uniformMoves.tile) &&
              cell == incoming.last
          ? _uniformMoves.tile
          : null;
      if (returned != null &&
          _deferred.isNotEmpty &&
          _deliverDeferred(cell, avoid, run)) {
        returned.add(cell);
        tile = board[cell].base;
      }
      final repeatsSalt =
          tile == ElementTile.salt && _repeatedSalt.contains(cell);
      final repeated =
          (tile.pip || level.refillInterval(tile) != null) &&
          (repeatsSalt || tile == avoid || run.tile == tile && run.count >= 4);
      if (repeated || _pairCooldown && _joinsElement(cell)) {
        _returnStagedTile(tile);
        var next = (_seed + cell + moves) % 4;
        while (ElementTile.values[next] == tile ||
            ElementTile.values[next] == avoid ||
            run.count >= 4 && run.tile == ElementTile.values[next]) {
          next = (next + 1) % 4;
        }
        board[cell] = tile = ElementTile.values[next];
      }
      if (tile == ElementTile.salt) _saltThisMove.add(cell);
      _columnRuns[x] = (
        tile: tile,
        count: run.tile == tile ? run.count + 1 : 1,
      );
      _waveTile ??= tile;
      if (_waveTile != tile) _mixedWave = true;
    }
    if (elementCooldown && !_pairCooldown && !_pairThisMove) {
      _pairThisMove = incoming.any(_joinsElement);
    }
  }
}
