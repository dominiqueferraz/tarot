import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'stroke.dart';

enum StrokeShape { rectangle, diamond }

typedef Delivery = ({int target, int cell});
typedef CaneSweep = ({int origin, bool horizontal, int? sweptBy});
typedef CaneLaunch = ({int fool, int? sweptBy});
typedef _PowerResolution = ({
  Set<int> replacements,
  Map<int, CaneLaunch> launches,
  Set<int> lines,
  List<CaneSweep> sweeps,
  Map<int, ({Piece piece, CaneSweep sweep})> collected,
});

class Stroke {
  const Stroke(
    this.suit,
    this.path,
    this.cleared,
    this.gains, {
    this.shape,
    this.linkedTargets = const {},
    this.packed = const {},
    this.card,
    this.delivery,
    this.aimedCell,
    this.effect = const {},
    this.deliveries = const {},
    this.cornerSuits,
    this.powerReplacements = const {},
    this.caneLaunches = const {},
    this.caneLines = const {},
    this.caneGains = const {},
    this.caneSources = const {},
    this.caneSweeps = const [],
    this.caneCards = const {},
  });

  final Suit suit;
  final Set<Suit>? cornerSuits;
  final Set<int> powerReplacements;
  final Map<int, CaneLaunch> caneLaunches;
  bool get hasCaneMotion => caneLaunches.isNotEmpty || caneSweeps.isNotEmpty;
  final Set<int> caneLines;
  final Map<int, int> caneGains;
  final Map<int, Set<int>> caneSources;
  final List<CaneSweep> caneSweeps;
  final Map<int, Piece> caneCards;
  Set<Suit> get suits => cornerSuits ?? {suit};
  final List<int> path;
  final Set<int> cleared;
  final Map<int, int> gains;
  int get totalGain => gains.values.fold(0, (total, value) => total + value);
  final StrokeShape? shape;
  bool get isRectangle => shape == StrokeShape.rectangle;
  bool get isDiamond => shape == StrokeShape.diamond;
  bool get isShape => shape != null;
  final Set<int> linkedTargets;
  final Map<int, int> packed;
  final int? card;
  final Delivery? delivery;
  final int? aimedCell;
  Iterable<int> get cards =>
      delivery == null ? path : path.take(path.length - 1);
  final Map<int, Piece> effect;
  ({int cell, int value})? get merge => switch (packed[path.last]) {
    final value? => (cell: path.last, value: value),
    null => null,
  };
  final Map<int, Set<Suit>> deliveries;
}

class TargetLink {
  const TargetLink(this.cells, this.movesLeft);

  final Set<int> cells;
  final int movesLeft;
}

class StrokeChecker {
  const StrokeChecker(this.puzzle);

  final PuzzleDefinition puzzle;
  BoardSize get _size => puzzle.size;

  Stroke? inspect(
    List<Suit?> board,
    List<int> path, {
    TargetLink? link,
    Map<int, int> aimableMarkers = const {},
    Map<int, int> values = const {},
    Map<int, int> progress = const {},
    bool armLink = false,
    bool rankUp = false,
    Map<int, BoardPower> powers = const {},
    int move = 0,
  }) {
    if (path.length < 2 ||
        path.any((cell) => cell < 0 || cell >= _size.cellCount)) {
      return null;
    }
    if (rankUp) {
      final limit = puzzle.rankLimit;
      if (limit == null || path.length != 2) return null;
      final [source, destination] = path;
      final suit = board[source];
      final rank = values[destination] ?? 1;
      if (suit == null ||
          board[destination] != suit ||
          rank >= limit ||
          !_size.neighbours(source).contains(destination)) {
        return null;
      }
      final total = (values[source] ?? 1) + rank;
      return Stroke(
        suit,
        List.unmodifiable(path),
        total <= limit ? {source} : const {},
        const {},
        packed: {
          destination: math.min(limit, total),
          if (total > limit) source: total - limit,
        },
      );
    }
    if (path.first == path.last) {
      final corners = _size.rectangleCorners(path);
      if (corners != null) {
        return _shape(
          board,
          corners,
          StrokeShape.rectangle,
          armLink,
          values,
          progress,
          powers,
          move,
        );
      }
      if (!puzzle.allowsDiamonds) return null;
      final diamond = _size.diamondCorners(path);
      return diamond == null
          ? null
          : _shape(
              board,
              diamond,
              StrokeShape.diamond,
              armLink,
              values,
              progress,
              powers,
              move,
            );
    }
    if ((board[path.first] == null && !powers.containsKey(path.first)) ||
        path.toSet().length != path.length) {
      return null;
    }
    if (puzzle.rankLimit case final limit?) {
      return _card(
        board,
        path,
        limit,
        aimableMarkers,
        values,
        progress,
        powers,
        move,
      );
    }
    final suit = board[path.first]!;
    for (var i = 1; i < path.length; i++) {
      if (board[path[i]] != suit ||
          !_size.neighbours(path[i - 1]).contains(path[i])) {
        return null;
      }
    }
    final aim = _size.aimOf(path);
    final target =
        aimableMarkers[aim] ??
        (puzzle.movingMarkers.containsKey(aim) ? null : aim);
    final previous = path[path.length - 2];
    final end = path.last;
    final value = values[end] ?? 1;
    final cleared = path.toSet();
    final accepted = acceptsAim(
      target,
      suit,
      previous,
      end,
      value: value,
      progress: progress,
    );
    final gains = <int, int>{};
    final deliveries = <int, Set<Suit>>{};
    final packed = <int, int>{};
    if (accepted) {
      final recipients = (link?.cells.contains(target) ?? false)
          ? link!.cells
          : {target!};
      if (puzzle.groupsTraces) {
        for (final cell in recipients) {
          if (!_matchesRequest(cell, suit, value, progress)) continue;
          gains[cell] = 1;
          deliveries[cell] = Set.unmodifiable([suit]);
        }
      } else {
        final count = path.where((cell) => (values[cell] ?? 1) == value).length;
        for (final cell in recipients) {
          gains[cell] = count;
        }
      }
    } else if (puzzle.groupsTraces) {
      final total = path.fold(0, (sum, cell) => sum + (values[cell] ?? 1));
      if (total <= 5) {
        cleared.remove(end);
        packed[end] = total;
      }
    }
    return Stroke(
      suit,
      List.unmodifiable(path),
      cleared,
      Map.unmodifiable(gains),
      packed: Map.unmodifiable(packed),
      deliveries: Map.unmodifiable(deliveries),
      aimedCell: gains.isEmpty ? null : aim,
    );
  }

  bool _joins(List<Suit?> board, Map<int, int> values, int from, int to) {
    if (board[from] == null || board[to] == null) return false;
    return board[from] == board[to] ||
        puzzle.pivots && (values[from] ?? 1) == (values[to] ?? 1);
  }

  int? _targetAt(int cell, Map<int, int> markers) =>
      markers[cell] ?? (puzzle.hasFixedTarget(cell) ? cell : null);

  Iterable<int> stepsFrom(
    List<Suit?> board,
    Map<int, int> values,
    int from, {
    Map<int, int> markers = const {},
    int? reach,
    Map<int, BoardPower> powers = const {},
    int? previousCard,
    Map<int, int> progress = const {},
  }) sync* {
    final rank = math.min(puzzle.rankLimit ?? 1, reach ?? values[from] ?? 1);
    final suit =
        board[from] ?? (previousCard == null ? null : board[previousCard]);
    final ordinary = switch (powers[from]) {
      BoardPower.fool => null,
      BoardPower.cane => previousCard,
      null => from,
    };
    for (final direction in BoardDirection.values) {
      for (var distance = 1; distance <= rank; distance++) {
        final cell = _size.cellAt(
          _size.columnOf(from) + direction.dx * distance,
          _size.rowOf(from) + direction.dy * distance,
        );
        if (cell == null || puzzle.rocks.contains(cell)) break;
        final target = _targetAt(cell, markers);
        if (target != null &&
            suit != null &&
            puzzle.targets[target]!.suitAt(progress[target] ?? 0) != suit) {
          continue;
        }
        if (target != null ||
            powers.containsKey(cell) ||
            (board[cell] != null &&
                (ordinary == null || _joins(board, values, ordinary, cell)))) {
          yield cell;
          break;
        }
      }
    }
  }

  List<int>? trail(
    List<Suit?> board,
    Map<int, int> values,
    List<int> path, {
    Map<int, int> markers = const {},
    Map<int, BoardPower> powers = const {},
    Map<int, int> progress = const {},
  }) {
    final cells = [path.first];
    int? ordinary = board[path.first] == null ? null : path.first;
    var total = ordinary == null ? 0 : values[path.first] ?? 1;
    var index = 0;
    while (index < path.length - 1) {
      final from = cells.last;
      if (board[from] == null && !powers.containsKey(from)) return null;
      final reachable = stepsFrom(
        board,
        values,
        from,
        markers: markers,
        reach: math.max(1, total),
        powers: powers,
        previousCard: ordinary,
        progress: progress,
      ).toSet();
      var next = index + 1;
      while (next < path.length && !reachable.contains(path[next])) {
        if (!_between(from, path[next], reachable)) return null;
        next++;
      }
      if (next == path.length) return null;
      final cell = path[next];
      cells.add(cell);
      if (board[cell] != null) {
        ordinary = cell;
        total += values[cell] ?? 1;
      }
      index = next;
    }
    return cells;
  }

  bool canJumpPast(
    List<Suit?> board,
    Map<int, int> values,
    List<int> path,
    int cell, {
    required Map<int, int> markers,
    Map<int, BoardPower> powers = const {},
    Map<int, int> progress = const {},
  }) {
    final cards = trail(
      board,
      values,
      path,
      markers: markers,
      powers: powers,
      progress: progress,
    );
    if (cards == null || _targetAt(cards.last, markers) != null) return false;
    final ordinary = cards.where((cell) => board[cell] != null);
    final total = ordinary.fold(0, (sum, card) => sum + (values[card] ?? 1));
    final reachable = stepsFrom(
      board,
      values,
      cards.last,
      markers: markers,
      reach: math.max(1, total),
      powers: powers,
      previousCard: ordinary.lastOrNull,
      progress: progress,
    ).where((end) => !cards.contains(end)).toSet();
    return _between(cards.last, cell, reachable);
  }

  bool _between(int from, int cell, Set<int> reachable) => reachable.any(
    (end) =>
        _size.columnOf(end) == _size.columnOf(from) &&
            _size.columnOf(cell) == _size.columnOf(from) &&
            (_size.rowOf(cell) - _size.rowOf(from)) *
                    (_size.rowOf(end) - _size.rowOf(cell)) >
                0 ||
        _size.rowOf(end) == _size.rowOf(from) &&
            _size.rowOf(cell) == _size.rowOf(from) &&
            (_size.columnOf(cell) - _size.columnOf(from)) *
                    (_size.columnOf(end) - _size.columnOf(cell)) >
                0,
  );

  bool _straight(int previous, int end, int target) =>
      (_size.columnOf(end) - _size.columnOf(previous)).sign ==
          (_size.columnOf(target) - _size.columnOf(end)).sign &&
      (_size.rowOf(end) - _size.rowOf(previous)).sign ==
          (_size.rowOf(target) - _size.rowOf(end)).sign;

  Map<int, Map<BoardDirection, int>> shortDeliveryLanes(
    List<Suit?> board,
    Map<int, int> values,
    Map<int, int> progress, {
    Map<int, int> markers = const {},
  }) {
    final lanes = <int, Map<BoardDirection, int>>{};
    void search(int previous, int end, int total, int length, Set<int> used) {
      for (final next in stepsFrom(
        board,
        values,
        end,
        reach: total,
        markers: markers,
        progress: progress,
      )) {
        if (used.contains(next)) continue;
        final target = _targetAt(next, markers);
        if (target != null) {
          if (!_acceptsDelivery(
            puzzle.targets[target]!,
            board[end]!,
            progress[target] ?? 0,
            previous,
            end,
            next,
          )) {
            continue;
          }
          final direction = BoardDirection.values.firstWhere(
            (direction) => _size.aimsAlong(end, next, direction),
          );
          lanes
              .putIfAbsent(target, () => {})
              .update(
                direction,
                (shortest) => math.min(shortest, length),
                ifAbsent: () => length,
              );
        } else if (length == 2) {
          search(end, next, total + (values[next] ?? 1), 3, {...used, next});
        }
      }
    }

    for (var start = 0; start < board.length; start++) {
      if (board[start] == null) continue;
      final rank = values[start] ?? 1;
      for (final next in stepsFrom(
        board,
        values,
        start,
        reach: rank,
        markers: markers,
        progress: progress,
      )) {
        if (board[next] == null) continue;
        search(start, next, rank + (values[next] ?? 1), 2, {start, next});
      }
    }
    return lanes;
  }

  bool _acceptsDelivery(
    PuzzleTarget goal,
    Suit suit,
    int progress,
    int previous,
    int end,
    int target,
  ) {
    final direction = goal.aimDirection;
    return progress < goal.quota &&
        goal.suitAt(progress) == suit &&
        _straight(previous, end, target) &&
        (direction == null || _size.aimsAlong(end, target, direction));
  }

  Stroke? _card(
    List<Suit?> board,
    List<int> path,
    int limit,
    Map<int, int> markers,
    Map<int, int> values,
    Map<int, int> progress,
    Map<int, BoardPower> powers,
    int move,
  ) {
    final cells = trail(
      board,
      values,
      path,
      markers: markers,
      powers: powers,
      progress: progress,
    );
    if (cells == null) return null;
    final target = _targetAt(cells.last, markers);
    final cards = target == null ? cells : cells.sublist(0, cells.length - 1);
    final ordinary = cards.where((cell) => board[cell] != null).toList();
    if (cards.length < 2 || ordinary.isEmpty) return null;
    final end = cards.last;
    final suit = board[ordinary.last]!;
    final total = ordinary.fold(0, (sum, cell) => sum + (values[cell] ?? 1));
    final goal = puzzle.targets[target];
    final requestsCard = goal?.switchesSuit ?? false;
    final terminalRank = values[end] ?? 1;
    if (requestsCard && board[end] == null) return null;
    final card = requestsCard ? terminalRank : math.min(limit, total);
    final effect = <int, Piece>{};
    if (target != null) {
      if (!_acceptsDelivery(
        goal!,
        suit,
        progress[target] ?? 0,
        cards[cards.length - 2],
        end,
        cells.last,
      )) {
        return null;
      }
    }
    final cleared = cards.toSet();
    final delivery = target == null ? null : (target: target, cell: cells.last);
    if (delivery != null && puzzle.markerPowers) {
      _power(delivery, card, limit, board, values, cleared, effect, powers);
    }
    final gains = <int, int>{};
    if (target != null) {
      gains[target] = requestsCard
          ? 1
          : math.min(total, goal!.quota - (progress[target] ?? 0));
    }
    final resolution = _resolvePowers(
      board,
      values,
      powers,
      cells,
      cleared,
      move,
      effect: effect,
    );
    final caneGains = <int, int>{};
    final caneSources = <int, Set<int>>{};
    final markerPositions = {
      for (final entry in markers.entries) entry.value: entry.key,
    };
    for (final entry in puzzle.targets.entries) {
      final marker = entry.value;
      final position = puzzle.hasFixedTarget(entry.key)
          ? entry.key
          : markerPositions[entry.key];
      if (marker.switchesSuit || position == null) continue;
      final start = (progress[entry.key] ?? 0) + (gains[entry.key] ?? 0);
      var amount = start;
      for (final MapEntry(key: cell, value: (:piece, :sweep))
          in resolution.collected.entries) {
        if (amount >= marker.quota) break;
        if (piece.suit != marker.suit || !_sweepCrosses(sweep, position)) {
          continue;
        }
        final rank = piece.rank;
        amount += math.min(rank, marker.quota - amount);
        (caneSources[entry.key] ??= {}).add(cell);
      }
      if (amount > start) {
        final collected = amount - start;
        caneGains[entry.key] = collected;
        gains.update(
          entry.key,
          (direct) => direct + collected,
          ifAbsent: () => collected,
        );
      }
    }
    return Stroke(
      suit,
      List.unmodifiable(cells),
      Set.unmodifiable(cleared),
      Map.unmodifiable(gains),
      card: card,
      delivery: delivery,
      aimedCell: delivery?.cell,
      effect: Map.unmodifiable(effect),
      powerReplacements: resolution.replacements,
      caneLaunches: resolution.launches,
      caneLines: resolution.lines,
      caneSweeps: resolution.sweeps,
      caneCards: Map.unmodifiable({
        for (final entry in resolution.collected.entries)
          entry.key: entry.value.piece,
      }),
      caneGains: Map.unmodifiable(caneGains),
      caneSources: Map.unmodifiable(
        caneSources.map((key, cells) => MapEntry(key, Set.unmodifiable(cells))),
      ),
    );
  }

  bool _sweepCrosses(CaneSweep sweep, int cell) => sweep.horizontal
      ? _size.rowOf(cell) == _size.rowOf(sweep.origin)
      : _size.columnOf(cell) == _size.columnOf(sweep.origin);

  _PowerResolution _resolvePowers(
    List<Suit?> board,
    Map<int, int> values,
    Map<int, BoardPower> powers,
    List<int> path,
    Set<int> cleared,
    int move, {
    Map<int, Piece> effect = const {},
    bool trace = true,
  }) {
    if (powers.isEmpty) {
      return (
        replacements: const {},
        launches: const {},
        lines: const {},
        sweeps: const [],
        collected: const {},
      );
    }
    final replacements = <int>{};
    final launches = <int, CaneLaunch>{};
    final lines = <int>{};
    final sweeps = <CaneSweep>[];
    final collected = <int, ({Piece piece, CaneSweep sweep})>{};
    final queue =
        <({int cell, BoardPower power, bool horizontal, int? sweptBy})>[];
    final queued = <int>{};
    final random = math.Random((int.tryParse(puzzle.id) ?? 0) * 1009 + move);
    bool sameRow(int first, int second) =>
        _size.rowOf(first) == _size.rowOf(second);
    void enqueue(int cell, BoardPower? power, bool horizontal, {int? sweptBy}) {
      if (power == null || !queued.add(cell)) return;
      queue.add((
        cell: cell,
        power: power,
        horizontal: horizontal,
        sweptBy: sweptBy,
      ));
    }

    for (final (index, cell) in path.indexed) {
      final power = powers[cell];
      if (!cleared.contains(cell) || !trace && power != BoardPower.fool) {
        continue;
      }
      enqueue(cell, power, sameRow(cell, path[index == 0 ? 1 : index - 1]));
    }
    final sorted = cleared.toList()..sort();
    final attackAcross = sameRow(path[path.length - 2], path.last);
    for (final cell in sorted) {
      final power = powers[cell];
      if (trace || power == BoardPower.fool) enqueue(cell, power, attackAcross);
    }

    for (var index = 0; index < queue.length; index++) {
      final (:cell, :power, :horizontal, :sweptBy) = queue[index];
      if (power == BoardPower.fool) {
        final survivors = <int>[];
        final vacancies = <int>[];
        for (var candidate = 0; candidate < board.length; candidate++) {
          if (powers.containsKey(candidate) ||
              replacements.contains(candidate) ||
              queued.contains(candidate)) {
            continue;
          }
          if (cleared.contains(candidate)) {
            vacancies.add(candidate);
          } else if (board[candidate] != null) {
            survivors.add(candidate);
          }
        }
        survivors.shuffle(random);
        vacancies.shuffle(random);
        for (final replacement in survivors.followedBy(vacancies).take(4)) {
          replacements.add(replacement);
          launches[replacement] = (fool: cell, sweptBy: sweptBy);
        }
        continue;
      }
      final sweep = (origin: cell, horizontal: horizontal, sweptBy: sweptBy);
      sweeps.add(sweep);
      for (var candidate = 0; candidate < board.length; candidate++) {
        if (!_sweepCrosses(sweep, candidate) ||
            !puzzle.holdsPiece(candidate, const {})) {
          continue;
        }
        lines.add(candidate);
        final spawned = replacements.remove(candidate);
        if (spawned || cleared.add(candidate)) {
          cleared.add(candidate);
          if (spawned) {
            enqueue(candidate, BoardPower.cane, !horizontal, sweptBy: cell);
          } else if (powers[candidate] case final hit?) {
            enqueue(candidate, hit, !horizontal, sweptBy: cell);
          } else if (board[candidate] case final suit?) {
            collected[candidate] = (
              piece:
                  effect[candidate] ??
                  (suit: suit, rank: values[candidate] ?? 1),
              sweep: sweep,
            );
          }
        }
      }
    }
    return (
      replacements: Set.unmodifiable(replacements),
      launches: Map.unmodifiable(launches),
      lines: Set.unmodifiable(lines),
      sweeps: List.unmodifiable(sweeps),
      collected: Map.unmodifiable(collected),
    );
  }

  void _power(
    Delivery hit,
    int card,
    int limit,
    List<Suit?> board,
    Map<int, int> values,
    Set<int> cleared,
    Map<int, Piece> effect,
    Map<int, BoardPower> powers,
  ) {
    const ring = [
      (0, -1),
      (1, -1),
      (1, 0),
      (1, 1),
      (0, 1),
      (-1, 1),
      (-1, 0),
      (-1, -1),
    ];
    final cells = <int>[];
    for (final (dx, dy) in ring) {
      final cell = _size.cellAt(
        _size.columnOf(hit.cell) + dx,
        _size.rowOf(hit.cell) + dy,
      );
      if (cell != null &&
          (board[cell] != null ||
              puzzle.targets[hit.target]!.suit == Suit.sword &&
                  powers.containsKey(cell)) &&
          !cleared.contains(cell)) {
        cells.add(cell);
      }
    }
    Piece pieceAt(int cell) => (suit: board[cell]!, rank: values[cell] ?? 1);
    switch (puzzle.targets[hit.target]!.suit) {
      case Suit.wand:
        for (final cell in cells) {
          final piece = pieceAt(cell);
          effect[cell] = (
            suit: piece.suit,
            rank: math.min(limit, piece.rank + 1),
          );
        }
      case Suit.cup:
        final pieces = cells.map(pieceAt).toList();
        for (var i = 0; i < cells.length; i++) {
          effect[cells[(i + 1) % cells.length]] = pieces[i];
        }
      case Suit.sword:
        cleared.addAll(cells);
      case Suit.coin:
        for (final cell in cells) {
          effect[cell] = (suit: board[cell]!, rank: card);
        }
    }
  }

  bool acceptsAim(
    int? cell,
    Suit suit,
    int previous,
    int end, {
    int value = 1,
    Map<int, int> progress = const {},
  }) {
    final target = puzzle.targets[cell];
    if (target == null ||
        !target.acceptsCard(suit, value) ||
        puzzle.groupsTraces && (progress[cell] ?? 0) >= target.quota) {
      return false;
    }
    final direction = target.aimDirection;
    return direction == null || _size.aimsAlong(previous, end, direction);
  }

  bool _matchesRequest(int cell, Suit suit, int value, Map<int, int> progress) {
    final target = puzzle.targets[cell];
    return target != null &&
        target.acceptsCard(suit, value) &&
        (progress[cell] ?? 0) < target.quota;
  }

  bool _outlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onRectanglePerimeter(corners, cell));

  bool isSquare(List<int> corners) {
    final a = corners[0];
    final b = corners[2];
    return (_size.columnOf(a) - _size.columnOf(b)).abs() ==
        (_size.rowOf(a) - _size.rowOf(b)).abs();
  }

  Set<Suit>? rectangleSuits(
    List<Suit?> layout,
    List<int> corners, {
    bool allowMixed = true,
  }) {
    if (puzzle.rankLimit != null) {
      return _rankedCornerSuits(layout, corners);
    }
    final square = isSquare(corners);
    final canMix = allowMixed && puzzle.allowsMixedSquares && square;
    final suits = <Suit>{};
    var wildCorners = 0;
    for (final cell in corners) {
      final suit = layout[cell];
      if (suit == null) {
        if (!puzzle.hasFixedTarget(cell)) return null;
        wildCorners++;
        if (!square && wildCorners > 1) return null;
      } else {
        suits.add(suit);
        if (!canMix && suits.length > 1) return null;
      }
    }
    return suits.isEmpty ? null : suits;
  }

  Set<Suit>? _rankedCornerSuits(
    List<Suit?> layout,
    List<int> corners, {
    int wild = 0,
  }) {
    final suits = <Suit>{};
    for (final cell in corners) {
      final suit = layout[cell];
      if (suit == null) return null;
      suits.add(suit);
    }
    return suits.length == 1 || suits.length + wild == Suit.values.length
        ? suits
        : null;
  }

  Suit? diamondSuit(List<Suit?> layout, List<int> corners) {
    final suit = layout[corners.first];
    return suit != null && corners.every((cell) => layout[cell] == suit)
        ? suit
        : null;
  }

  Stroke? _shape(
    List<Suit?> board,
    List<int> corners,
    StrokeShape shape,
    bool armLink,
    Map<int, int> values,
    Map<int, int> progress,
    Map<int, BoardPower> powers,
    int move,
  ) {
    final diamond = shape == StrokeShape.diamond;
    final covers = diamond ? _size.coversDiamond : _size.coversCell;
    final open = diamond
        ? _diamondOutlineIsOpen(corners)
        : _outlineIsOpen(corners);
    if (!open) return null;

    final square = !diamond && isSquare(corners);
    final targets = corners.where(puzzle.hasFixedTarget).toSet();
    final links = armLink && square && targets.length >= 2;

    final ordinary = corners
        .where((cell) => powers[cell] != BoardPower.fool)
        .toList();
    final tipSuit = diamond && ordinary.length >= 2
        ? diamondSuit(board, ordinary)
        : null;
    final suits = diamond
        ? (tipSuit == null ? null : {tipSuit})
        : ordinary.length == corners.length
        ? rectangleSuits(board, corners)
        : ordinary.length >= 2
        ? _rankedCornerSuits(
            board,
            ordinary,
            wild: corners.length - ordinary.length,
          )
        : null;
    if (suits == null) return null;
    final cleared = <int>{};
    final localRanks = <(Suit, int), int>{};
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = board[cell];
      if (suit == null) {
        if (powers.containsKey(cell) && covers(corners, cell)) {
          cleared.add(cell);
        }
        continue;
      }
      final covered = covers(corners, cell);
      final clears = diamond ? suit == tipSuit : covered;
      if (!clears) continue;
      cleared.add(cell);
      if (covered) {
        localRanks.update(
          (suit, values[cell] ?? 1),
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    final gains = <int, int>{};
    final deliveries = <int, Set<Suit>>{};
    final groupsTraces = puzzle.groupsTraces;
    for (final entry in puzzle.targets.entries) {
      final cell = entry.key;
      final target = entry.value;
      if (!puzzle.hasFixedTarget(cell) ||
          puzzle.rankLimit != null ||
          target.aimDirection != null ||
          !covers(corners, cell)) {
        continue;
      }
      final count = localRanks[(target.suit, target.rank)] ?? 0;
      if (groupsTraces) {
        final remaining = target.quota - (progress[cell] ?? 0);
        if (count == 0 || remaining <= 0) continue;
        deliveries[cell] = Set.unmodifiable([target.suit]);
        gains[cell] = math.min(count, remaining);
        continue;
      }
      if (suits.singleOrNull != target.suit) continue;
      final pieceGain = count * puzzle.rules.cornerProgressPerPiece;
      final bonus = targets.contains(cell) ? 0 : puzzle.rules.shapeProgress;
      if (pieceGain + bonus > 0) {
        gains[cell] = pieceGain + bonus;
      }
    }
    final powersResolved = _resolvePowers(
      board,
      values,
      powers,
      corners,
      cleared,
      move,
      trace: false,
    );
    return Stroke(
      Suit.values.firstWhere(suits.contains),
      [...corners, corners.first],
      cleared,
      Map.unmodifiable(gains),
      shape: shape,
      linkedTargets: links ? Set.unmodifiable(targets) : const {},
      deliveries: Map.unmodifiable(deliveries),
      cornerSuits: Set.unmodifiable(suits),
      powerReplacements: powersResolved.replacements,
      caneLaunches: powersResolved.launches,
    );
  }

  bool _diamondOutlineIsOpen(List<int> corners) =>
      !puzzle.masked.any((cell) => _size.onDiamondPerimeter(corners, cell));

  bool hasLegalStroke(
    List<Suit?> layout, {
    Map<int, int> values = const {},
    Map<int, BoardPower> powers = const {},
    Map<int, int> progress = const {},
  }) {
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final suit = layout[cell];
      if (suit == null) continue;
      if (puzzle.rankLimit == null
          ? _size.neighbours(cell).any((next) => layout[next] == suit)
          : stepsFrom(
              layout,
              values,
              cell,
              progress: progress,
            ).any((next) => layout[next] != null)) {
        return true;
      }
    }
    if (powers.keys.any(
      (cell) => stepsFrom(
        layout,
        values,
        cell,
        powers: powers,
        progress: progress,
      ).any((next) => layout[next] != null),
    )) {
      return true;
    }
    if (rectangleOutlines().any(
      (corners) => powers.isEmpty
          ? rectangleSuits(layout, corners) != null
          : inspect(
                  layout,
                  [...corners, corners.first],
                  values: values,
                  powers: powers,
                ) !=
                null,
    )) {
      return true;
    }
    return puzzle.allowsDiamonds &&
        diamondOutlines().any(
          (tips) => powers.isEmpty
              ? diamondSuit(layout, tips) != null
              : inspect(
                      layout,
                      [...tips, tips.first],
                      values: values,
                      powers: powers,
                    ) !=
                    null,
        );
  }

  Iterable<List<int>> diamondOutlines() sync* {
    for (var row = 1; row < _size.rows - 1; row++) {
      for (var column = 1; column < _size.columns - 1; column++) {
        for (
          var radius = 1;
          column - radius >= 0 &&
              column + radius < _size.columns &&
              row - radius >= 0 &&
              row + radius < _size.rows;
          radius++
        ) {
          final corners = [
            _size.cellAt(column, row - radius)!,
            _size.cellAt(column + radius, row)!,
            _size.cellAt(column, row + radius)!,
            _size.cellAt(column - radius, row)!,
          ];
          if (_diamondOutlineIsOpen(corners)) yield corners;
        }
      }
    }
  }

  Iterable<List<int>> rectangleOutlines({
    bool includeWildcardRectangles = true,
  }) sync* {
    for (var top = 0; top < _size.rows - 1; top++) {
      for (var bottom = top + 1; bottom < _size.rows; bottom++) {
        for (var left = 0; left < _size.columns - 1; left++) {
          for (var right = left + 1; right < _size.columns; right++) {
            final corners = [
              top * _size.columns + left,
              top * _size.columns + right,
              bottom * _size.columns + right,
              bottom * _size.columns + left,
            ];
            if (_outlineIsOpen(corners) &&
                (puzzle.rankLimit != null
                    ? !corners.any(puzzle.hasFixedTarget)
                    : isSquare(corners) ||
                          corners.where(puzzle.hasFixedTarget).length <=
                              (includeWildcardRectangles ? 1 : 0))) {
              yield corners;
            }
          }
        }
      }
    }
  }
}
