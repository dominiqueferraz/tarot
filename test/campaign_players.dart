import 'dart:math' as math;

import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke.dart' show BoardDirection;
import 'package:tarot_squared/fool/stroke_checker.dart'
    show StrokeChecker, StrokeShape;

enum PlayerStyle {
  casual(noticed: .55, variation: 14, traceLength: 5, snakeLength: 6),
  steady(noticed: .9, variation: 4, scores: 2, setups: 6),
  planner(variation: 2, scores: 6, setups: 14),
  looper(variation: 1),
  tracer(variation: 2, scores: 6, setups: 14),
  shaper(variation: 2, scores: 6, setups: 14);

  const PlayerStyle({
    this.noticed = 1,
    required this.variation,
    this.traceLength = 9,
    this.snakeLength = 16,
    this.scores = 0,
    this.setups = 0,
  });

  final double noticed;
  final double variation;
  final int traceLength;
  final int snakeLength;
  final int scores;
  final int setups;

  bool get plans => setups > 0;

  bool allows(Stroke stroke, int gain, {required bool ranked}) =>
      switch (this) {
        PlayerStyle.tracer => gain == 0 || !stroke.isShape,
        PlayerStyle.shaper => ranked || gain == 0 || stroke.isShape,
        _ => true,
      };
}

enum ScoringMethod { aim, linkedAim, area, diamond, cane }

enum RankedMechanic {
  rankUp,
  aiming,
  leap,
  sameSuitRectangle,
  mixedSuitRectangle,
  waterLeap,
  switchingRequest,
  targetLeap,
  diamond,
  fool,
  cane,
  movingTarget,
}

class PlayedRun {
  final route = <String>[];
  final footprints = <String>[];
  final progress = <Map<int, int>>[];
  final methods = <int, Map<ScoringMethod, int>>{};
  final scoringChoices = <int>[];
  final misses = <int>[];
  final missedScores = <int, String>{};
  final freePlayMechanics = <RankedMechanic>{};
  final _deliveryDirections = <int, Map<BoardDirection, int>>{};
  final recurrences = <bool>[];
  final _seenBoards = <String>{};
  bool won = false;
  bool linked = false;

  int get moves => route.length;

  bool clearedWithin(int limit) => won && moves <= limit;

  void record(PuzzleDeal deal, Turn turn, String step, {required bool guided}) {
    route.add(step);
    won = deal.won;
    final stroke = turn.stroke;
    final method = switch (stroke.shape) {
      StrokeShape.diamond => ScoringMethod.diamond,
      StrokeShape.rectangle => ScoringMethod.area,
      null =>
        turn.linkBefore == null ? ScoringMethod.aim : ScoringMethod.linkedAim,
    };
    final earned = {
      for (final cell in stroke.gains.keys)
        if (deal.progressAt(cell) > (turn.progressBefore[cell] ?? 0))
          cell: deal.progressAt(cell) - (turn.progressBefore[cell] ?? 0),
    };
    for (final entry in earned.entries) {
      final parts = methods.putIfAbsent(entry.key, () => {});
      final swept = math.min(stroke.caneGains[entry.key] ?? 0, entry.value);
      final direct = entry.value - swept;
      if (direct > 0) {
        parts.update(
          method,
          (points) => points + direct,
          ifAbsent: () => direct,
        );
      }
      if (swept > 0) {
        parts.update(
          ScoringMethod.cane,
          (points) => points + swept,
          ifAbsent: () => swept,
        );
      }
    }
    if (stroke.delivery case final delivery?
        when !guided && earned.containsKey(delivery.target)) {
      final direction = BoardDirection.values.firstWhere(
        (direction) => deal.puzzle.size.aimsAlong(
          stroke.cards.last,
          delivery.cell,
          direction,
        ),
      );
      _deliveryDirections
          .putIfAbsent(delivery.target, () => {})
          .update(
            direction,
            (pips) => pips + earned[delivery.target]!,
            ifAbsent: () => earned[delivery.target]!,
          );
    }
    linked = linked || stroke.linkedTargets.isNotEmpty;
    if (guided) return;
    if (deal.puzzle.rankLimit != null) {
      freePlayMechanics.addAll(_rankedMechanics(deal.puzzle, turn));
    }
    footprints.add(strokeFootprint(stroke));
    progress.add(earned);
    recurrences.add(
      !_seenBoards.add(
        [
          for (final suit in deal.board) suit?.symbol ?? '-',
          for (var cell = 0; cell < deal.board.length; cell++)
            if (deal.valueAt(cell) > 1) '$cell=${deal.valueAt(cell)}',
          ...deal.markerCells.values,
          for (final entry in deal.powers.entries)
            '${entry.key}:${entry.value.name}',
        ].join(' '),
      ),
    );
  }

  String get approach => [
    for (final entry
        in methods.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
      '${entry.key}:${_emphasis(entry.value)}'
          '${_deliveryDirections[entry.key] == null ? '' : _mainDirection(_deliveryDirections[entry.key]!)}',
    if (linked) 'link',
  ].join(' ');

  static String _mainDirection(Map<BoardDirection, int> points) {
    final directions = points.entries.toList()
      ..sort((a, b) {
        final delta = b.value.compareTo(a.value);
        return delta == 0 ? a.key.index.compareTo(b.key.index) : delta;
      });
    return '-${directions.first.key.name}';
  }

  static String _emphasis(Map<ScoringMethod, int> earned) {
    final total = earned.values.reduce((sum, points) => sum + points);
    final best = earned.entries.reduce(
      (best, next) => next.value > best.value ? next : best,
    );
    return 3 * best.value >= 2 * total ? best.key.name : 'mixed';
  }
}

Set<RankedMechanic> _rankedMechanics(PuzzleDefinition puzzle, Turn turn) {
  final stroke = turn.stroke;
  final delivery = stroke.delivery;
  final markers = {
    ...puzzle.targets.keys.where(puzzle.hasFixedTarget),
    ...turn.markersBefore.values,
  };
  var leap = false;
  var water = false;
  var target = false;
  if (!stroke.isShape) {
    final size = puzzle.size;
    for (var step = 1; step < stroke.path.length; step++) {
      final from = stroke.path[step - 1];
      final to = stroke.path[step];
      final dx = size.columnOf(to) - size.columnOf(from);
      final dy = size.rowOf(to) - size.rowOf(from);
      final stride = dx.sign + dy.sign * size.columns;
      final distance = math.max(dx.abs(), dy.abs());
      for (var offset = 1; offset < distance; offset++) {
        final cell = from + offset * stride;
        leap = true;
        water = water || puzzle.isWaterGap(cell);
        target = target || markers.contains(cell);
      }
    }
  }
  return {
    if (stroke.packed.isNotEmpty) RankedMechanic.rankUp,
    if (delivery != null) RankedMechanic.aiming,
    if (leap) RankedMechanic.leap,
    if (stroke.isRectangle && stroke.suits.length == 1)
      RankedMechanic.sameSuitRectangle,
    if (stroke.isRectangle && stroke.suits.length == 4)
      RankedMechanic.mixedSuitRectangle,
    if (water) RankedMechanic.waterLeap,
    if (puzzle.targets[delivery?.target]?.switchesSuit == true)
      RankedMechanic.switchingRequest,
    if (target) RankedMechanic.targetLeap,
    if (stroke.isDiamond) RankedMechanic.diamond,
    if (stroke.powerReplacements.isNotEmpty) RankedMechanic.fool,
    if (stroke.caneSweeps.isNotEmpty) RankedMechanic.cane,
    if (delivery != null && delivery.cell != delivery.target)
      RankedMechanic.movingTarget,
  };
}

String strokeFootprint(Stroke stroke) {
  final cells = stroke.path.toSet().toList()..sort();
  if (stroke.isRectangle) return 'R${cells.first}-${cells.last}';
  if (stroke.isDiamond) return 'D${cells.first}-${cells.last}';
  return 'T${cells.join('.')}>${stroke.path.last}';
}

typedef _Move = ({
  List<int> path,
  bool armLink,
  bool rankUp,
  Stroke stroke,
  int gain,
});
typedef _Card = (Suit, int);

const _tracesPerStart = 160;
const _pointValue = 16.0;
const _followUpDiscount = .6;

class CampaignTable {
  CampaignTable(this.puzzle)
    : _checker = StrokeChecker(puzzle),
      _goalScale = _goalScales(puzzle),
      _neighbours = [
        for (var cell = 0; cell < puzzle.size.cellCount; cell++)
          puzzle.size.neighbours(cell).toList(),
      ] {
    final fixed = puzzle.targets.keys.where(puzzle.hasFixedTarget).toList();
    final size = puzzle.size;
    for (final corners in _checker.rectangleOutlines()) {
      _addOutline(corners, fixed.any((cell) => size.coversCell(corners, cell)));
    }
    if (puzzle.allowsDiamonds) {
      for (final corners in _checker.diamondOutlines()) {
        _addOutline(
          corners,
          fixed.any((cell) => size.coversDiamond(corners, cell)),
        );
      }
    }
  }

  final PuzzleDefinition puzzle;
  final StrokeChecker _checker;
  final Map<int, double> _goalScale;
  final List<List<int>> _neighbours;
  final _outlines = <List<int>>[];
  final _scoringOutlines = <List<int>>[];

  static Map<int, double> _goalScales(PuzzleDefinition puzzle) {
    if (puzzle.rankLimit == null ||
        !puzzle.targets.values.any((target) => target.switchesSuit)) {
      return const {};
    }
    final pipQuota = puzzle.targets.values
        .where((target) => !target.switchesSuit)
        .fold(0, (quota, target) => math.max(quota, target.quota));
    return {
      if (pipQuota > 0)
        for (final entry in puzzle.targets.entries)
          if (entry.value.quota != pipQuota)
            entry.key: pipQuota / entry.value.quota,
    };
  }

  void _addOutline(List<int> corners, bool scores) {
    final path = [...corners, corners.first];
    _outlines.add(path);
    if (scores) _scoringOutlines.add(path);
  }

  PlayedRun play(
    PlayerStyle style,
    int seed, {
    required int stopAt,
    int stumbles = 0,
    int stumbleAfter = 0,
  }) {
    final deal = PuzzleDeal(puzzle);
    final random = math.Random(seed);
    final run = PlayedRun();
    final scoredFootprints = <String>{};
    var weakMoves = stumbles;
    String? lastScored;

    while (!deal.finished && deal.moves < stopAt) {
      final lesson = deal.guide;
      if (lesson != null) {
        final armLink = lesson.cue.createsLink;
        final rankUp = puzzle.rankLimit != null && lesson.cue == GuideCue.merge;
        final turn = deal.play(lesson.path, armLink: armLink, rankUp: rankUp)!;
        run.record(
          deal,
          turn,
          _label(lesson.path, armLink, rankUp: rankUp),
          guided: true,
        );
        continue;
      }
      final progress = {
        for (final cell in puzzle.targets.keys) cell: deal.progressAt(cell),
      };
      final moves = _moves(deal, style, progress, random);
      if (moves.isEmpty) break;
      run.scoringChoices.add(moves.where((move) => move.gain > 0).length);
      final setups = moves.where((move) => move.gain == 0).toList();
      final scoring = run.scoringChoices.last;
      final _Move move;
      if (weakMoves > 0 &&
          run.footprints.length >= stumbleAfter &&
          setups.isNotEmpty &&
          (stumbleAfter == 0 || scoring > 0)) {
        run.misses.add(deal.moves + 1);
        if (stumbleAfter > 0) {
          final skipped = moves.firstWhere((move) => move.gain > 0);
          run.missedScores[deal.moves + 1] = _label(
            skipped.path,
            skipped.armLink,
          );
        }
        weakMoves--;
        move = setups[random.nextInt(setups.length)];
      } else {
        move = _choose(
          deal,
          style,
          moves,
          progress,
          random,
          lastScored: lastScored,
          scoredFootprints: scoredFootprints,
        );
      }
      final turn = deal.play(
        move.path,
        armLink: move.armLink,
        rankUp: move.rankUp,
      )!;
      run.record(
        deal,
        turn,
        _label(move.path, move.armLink, rankUp: move.rankUp),
        guided: false,
      );
      if (run.progress.last.isNotEmpty) {
        lastScored = run.footprints.last;
        scoredFootprints.add(lastScored);
      }
    }
    return run;
  }

  PlayedRun replay(List<String> route) {
    final deal = PuzzleDeal(puzzle);
    final run = PlayedRun();
    for (final step in route) {
      final armLink = step.startsWith('LINK ');
      final rankUp = step.startsWith('RANK ');
      final path = (armLink || rankUp ? step.substring(5) : step)
          .split(' ')
          .map(puzzle.size.parseCell)
          .toList();
      final guided = deal.guide != null;
      final turn = deal.play(path, armLink: armLink, rankUp: rankUp);
      if (turn == null) {
        throw StateError(
          '${puzzle.id} rejected $step on move ${deal.moves + 1}.',
        );
      }
      run.record(deal, turn, step, guided: guided);
    }
    return run;
  }

  String _label(List<int> path, bool armLink, {bool rankUp = false}) {
    final trace = path.map(puzzle.size.cellLabel).join(' ');
    if (rankUp) return 'RANK $trace';
    return armLink ? 'LINK $trace' : trace;
  }

  List<_Move> _moves(
    PuzzleDeal deal,
    PlayerStyle style,
    Map<int, int> progress,
    math.Random random,
  ) {
    final remaining = _remaining(progress);
    final effects = <Object, _Move>{};
    void consider(List<int> path, {bool armLink = false, bool rankUp = false}) {
      final stroke = deal.inspect(path, armLink: armLink, rankUp: rankUp);
      if (stroke == null || armLink && stroke.linkedTargets.isEmpty) return;
      final gain = _usefulGain(stroke, remaining);
      if (!style.allows(stroke, gain, ranked: puzzle.rankLimit != null)) return;
      effects.putIfAbsent(
        _effect(stroke, gain, armLink),
        () => (
          path: path,
          armLink: armLink,
          rankUp: rankUp,
          stroke: stroke,
          gain: gain,
        ),
      );
    }

    if (puzzle.rankLimit == null) {
      _traces(deal.board, style.traceLength).forEach(consider);
      _snakes(
        deal.board,
        {
          for (final cell in puzzle.targets.keys)
            if (remaining[cell]! > 0) deal.markerCells[cell] ?? cell: cell,
        },
        style.snakeLength,
        random,
        variants: style.snakeLength > 8 ? 3 : 1,
      ).forEach(consider);
    } else {
      _rankedTraces(
        deal.board,
        deal.values,
        deal.aimableMarkerCells(),
        math.min(6, style.traceLength),
        progress: progress,
        powers: deal.powers,
      ).forEach(consider);
      for (final (source, suit) in deal.board.indexed) {
        if (suit == null) continue;
        for (final destination in _neighbours[source]) {
          if (deal.board[destination] == suit) {
            consider([source, destination], rankUp: true);
          }
        }
      }
    }
    for (final outline in _outlines) {
      consider(outline);
      if (deal.linkAvailable) consider(outline, armLink: true);
    }
    return effects.values.toList();
  }

  Object _effect(Stroke stroke, int gain, bool armLink) {
    if (puzzle.rankLimit != null) {
      final cleared = stroke.cleared.toList()..sort();
      final packed = stroke.packed.keys.toList()..sort();
      final affected = stroke.effect.keys.toList()..sort();
      return (
        cleared: cleared.join(','),
        packed: packed.map((cell) => '$cell:${stroke.packed[cell]}').join(','),
        affected: affected
            .map((cell) => '$cell:${stroke.effect[cell]}')
            .join(','),
        delivery: stroke.delivery,
        gain: gain,
      );
    }
    var hash = armLink ? 7 : 3;
    for (final cell in stroke.cleared.toList()..sort()) {
      hash = hash * 131 + cell + 1;
    }
    final merge = stroke.merge;
    hash = hash * 131 + (merge == null ? 0 : merge.cell * 8 + merge.value);
    return hash * 1009 + gain;
  }

  Map<int, int> _remaining(Map<int, int> progress) => {
    for (final entry in puzzle.targets.entries)
      entry.key: entry.value.quota - progress[entry.key]!,
  };

  int _usefulGain(Stroke stroke, Map<int, int> remaining) =>
      stroke.gains.entries.fold(
        0,
        (sum, entry) => sum + math.min(entry.value, remaining[entry.key]!),
      );

  double _goalProgress(Stroke stroke, int gain) =>
      gain +
      _goalScale.entries.fold(
        0.0,
        (extra, entry) =>
            extra + (stroke.gains[entry.key] ?? 0) * (entry.value - 1),
      );

  _Move _choose(
    PuzzleDeal deal,
    PlayerStyle style,
    List<_Move> moves,
    Map<int, int> progress,
    math.Random random, {
    required String? lastScored,
    required Set<String> scoredFootprints,
  }) {
    final value = _moveValues(deal, progress);
    final ranked = <(double, _Move)>[];
    for (final move in moves) {
      if (style.noticed < 1 && random.nextDouble() >= style.noticed) continue;
      var score = value(move) + random.nextDouble() * style.variation;
      if (style == PlayerStyle.shaper && puzzle.rankLimit != null) {
        score += switch (move.stroke.shape) {
          StrokeShape.diamond => 9,
          StrokeShape.rectangle => 5,
          null => 0,
        };
      }
      if (style == PlayerStyle.looper && move.gain > 0) {
        final footprint = strokeFootprint(move.stroke);
        if (footprint == lastScored) {
          score += 200;
        } else if (scoredFootprints.contains(footprint)) {
          score += 40;
        }
      }
      ranked.add((score, move));
    }
    if (ranked.isEmpty) return moves[random.nextInt(moves.length)];
    if (!style.plans) {
      return ranked.reduce((best, next) => next.$1 > best.$1 ? next : best).$2;
    }
    ranked.sort((a, b) => b.$1.compareTo(a.$1));
    final considered = [
      ...ranked.take(style.scores),
      ...ranked
          .skip(style.scores)
          .where(
            (entry) =>
                entry.$2.gain == 0 &&
                (!entry.$2.stroke.isShape ||
                    (style == PlayerStyle.shaper && puzzle.rankLimit != null)),
          )
          .take(style.setups),
    ];
    (double, _Move)? best;
    for (final (score, move) in considered) {
      final planned =
          score +
          _followUpDiscount *
              _pointValue *
              _visibleFollowUp(deal, style, move, progress, random);
      if (best == null || planned > best.$1) best = (planned, move);
    }
    return best!.$2;
  }

  double Function(_Move) _moveValues(PuzzleDeal deal, Map<int, int> progress) {
    final remaining = _remaining(progress);
    final needed = <_Card, int>{};
    final held = <_Card, int>{};
    if (puzzle.groupsTraces) {
      for (final entry in puzzle.targets.entries) {
        final count = remaining[entry.key]!;
        final rank = entry.value.rank;
        if (count == 0) continue;
        needed.update(
          (entry.value.suit, rank),
          (other) => math.max(other, count),
          ifAbsent: () => count,
        );
      }
      for (final (cell, suit) in deal.board.indexed) {
        if (suit == null) continue;
        held.update(
          (suit, deal.valueAt(cell)),
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }
    double scarcity(_Card card) {
      final count = held[card] ?? 0;
      return count >= (needed[card] ?? 0) ? 0 : 1 / (1 + .5 * count);
    }

    return (move) {
      final stroke = move.stroke;
      var score =
          _pointValue * _goalProgress(stroke, move.gain) +
          .25 * stroke.cleared.length;
      if (needed.isNotEmpty) {
        final merge = stroke.merge;
        if (merge != null) {
          final card = (stroke.suit, merge.value);
          if (needed.containsKey(card)) {
            score += 14 * scarcity(card);
          } else {
            for (final request in needed.keys) {
              if (request.$1 == card.$1 && request.$2 > card.$2) {
                score += 4 * scarcity(request);
              }
            }
          }
        }
        for (final entry in deal.values.entries) {
          final card = (deal.board[entry.key]!, entry.value);
          if (stroke.cleared.contains(entry.key) && needed.containsKey(card)) {
            score -= 10 * scarcity(card);
          }
        }
        score += 10 * move.gain;
      }
      if (move.armLink) {
        final useful = stroke.linkedTargets
            .where((cell) => remaining[cell]! > 0)
            .length;
        score += useful >= 2 ? 60 : -20;
      }
      return score;
    };
  }

  double _visibleFollowUp(
    PuzzleDeal deal,
    PlayerStyle style,
    _Move move,
    Map<int, int> progress,
    math.Random random,
  ) {
    final size = puzzle.size;
    final occupied = deal.markerCells.values.toSet();
    final board = List<Suit?>.filled(size.cellCount, null);
    final values = <int, int>{};
    final stroke = move.stroke;
    final powers = <int, BoardPower>{};
    for (var column = 0; column < size.columns; column++) {
      final slots = [
        for (var row = size.rows - 1; row >= 0; row--)
          if (puzzle.holdsPiece(row * size.columns + column, occupied))
            row * size.columns + column,
      ];
      var filled = 0;
      for (final from in slots) {
        final replacement = stroke.powerReplacements.contains(from);
        if (stroke.cleared.contains(from) && !replacement) continue;
        final to = slots[filled++];
        final power = replacement ? BoardPower.cane : deal.powers[from];
        if (power != null) {
          powers[to] = power;
          continue;
        }
        final changed = stroke.effect[from];
        board[to] = changed?.suit ?? deal.board[from];
        final value =
            changed?.rank ?? stroke.packed[from] ?? deal.valueAt(from);
        if (value > 1) values[to] = value;
      }
    }
    final projected = {
      for (final entry in progress.entries)
        entry.key: math.min(
          puzzle.targets[entry.key]!.quota,
          entry.value + (move.stroke.gains[entry.key] ?? 0),
        ),
    };
    final remaining = _remaining(projected);
    final positions = Map<int, int>.of(deal.markerCells);
    for (final (:target, from: from, to: at) in deal.markerStepsAfter(
      projected,
    )) {
      positions[target] = at;
      board[from] = board[at];
      board[at] = null;
      final value = values.remove(at);
      if (value != null) values[from] = value;
      final power = powers.remove(at);
      if (power != null) powers[from] = power;
    }
    final markers = deal.aimableMarkerCells(
      progress: projected,
      positions: positions,
    );
    final aims = <int, int>{};
    for (final cell in puzzle.targets.keys) {
      final at = positions[cell] ?? cell;
      if (remaining[cell]! > 0 &&
          (puzzle.hasFixedTarget(cell) || markers.containsKey(at))) {
        aims[at] = cell;
      }
    }
    final linked = move.stroke.linkedTargets;
    final activeLink = deal.link;
    final link = linked.isNotEmpty
        ? TargetLink(linked, linked.length)
        : activeLink != null && activeLink.movesLeft > 1
        ? TargetLink(activeLink.cells, activeLink.movesLeft - 1)
        : null;
    var best = 0.0;
    void consider(List<int> path) {
      final stroke = _checker.inspect(
        board,
        path,
        link: link,
        aimableMarkers: markers,
        values: values,
        progress: projected,
        powers: powers,
        move: deal.moves + 1,
      );
      if (stroke == null) return;
      final gain = _usefulGain(stroke, remaining);
      if (style.allows(stroke, gain, ranked: puzzle.rankLimit != null)) {
        best = math.max(best, _goalProgress(stroke, gain));
      }
    }

    if (puzzle.rankLimit == null) {
      _snakes(board, aims, 12, random, variants: 1).forEach(consider);
      _scoringOutlines.forEach(consider);
    } else {
      _rankedTraces(
        board,
        values,
        markers,
        3,
        deliveriesOnly: powers.isEmpty,
        progress: projected,
        powers: powers,
      ).forEach(consider);
    }
    return best;
  }

  Iterable<List<int>> _rankedTraces(
    List<Suit?> board,
    Map<int, int> values,
    Map<int, int> markers,
    int maxCards, {
    bool deliveriesOnly = false,
    required Map<int, int> progress,
    Map<int, BoardPower> powers = const {},
  }) sync* {
    for (var start = 0; start < board.length; start++) {
      if (board[start] == null && !powers.containsKey(start)) continue;
      var count = 0;
      var frontier = [
        ([start], board[start] == null ? 0 : values[start] ?? 1),
      ];
      for (
        var length = 1;
        length <= maxCards && frontier.isNotEmpty;
        length++
      ) {
        final longer = <(List<int>, int)>[];
        for (final (path, total) in frontier) {
          for (final next in _checker.stepsFrom(
            board,
            values,
            path.last,
            markers: markers,
            reach: math.max(1, total),
            progress: progress,
            powers: powers,
            previousCard: powers.containsKey(path.last)
                ? path.where((cell) => board[cell] != null).lastOrNull
                : null,
          )) {
            if (path.contains(next)) continue;
            if (board[next] == null && !powers.containsKey(next)) {
              if (path.length >= 2) yield [...path, next];
            } else if (length < maxCards && count < _tracesPerStart) {
              count++;
              final trace = [...path, next];
              longer.add((
                trace,
                total + (board[next] == null ? 0 : values[next] ?? 1),
              ));
              if (!deliveriesOnly) yield trace;
            }
          }
        }
        frontier = longer;
      }
    }
  }

  Iterable<List<int>> _traces(List<Suit?> board, int maximumLength) sync* {
    for (var start = 0; start < board.length; start++) {
      final suit = board[start];
      if (suit == null) continue;
      var frontier = [
        [start],
      ];
      var count = 0;
      for (
        var length = 1;
        length < maximumLength && frontier.isNotEmpty;
        length++
      ) {
        final longer = <List<int>>[];
        for (final path in frontier) {
          for (final next in _neighbours[path.last]) {
            if (board[next] != suit || path.contains(next)) continue;
            if (count == _tracesPerStart) break;
            count++;
            final trace = [...path, next];
            longer.add(trace);
            yield trace;
          }
        }
        frontier = longer;
      }
    }
  }

  Iterable<List<int>> _snakes(
    List<Suit?> board,
    Map<int, int> targetsByCell,
    int maximumLength,
    math.Random random, {
    required int variants,
  }) sync* {
    for (final entry in targetsByCell.entries) {
      final suit = puzzle.targets[entry.value]!.suit;
      for (final end in _neighbours[entry.key]) {
        final previous = 2 * end - entry.key;
        if (board[end] != suit ||
            !_neighbours[end].contains(previous) ||
            board[previous] != suit) {
          continue;
        }
        yield [previous, end];
        for (var variant = 0; variant < variants; variant++) {
          final backwards = [end, previous];
          while (backwards.length < maximumLength) {
            final choices = [
              for (final cell in _neighbours[backwards.last])
                if (board[cell] == suit && !backwards.contains(cell)) cell,
            ];
            if (choices.isEmpty) break;
            choices.shuffle(random);
            int onward(int cell) {
              final exits = _neighbours[cell]
                  .where(
                    (next) => board[next] == suit && !backwards.contains(next),
                  )
                  .length;
              return exits == 0 ? 9 : exits;
            }

            backwards.add(
              choices.reduce(
                (best, next) => onward(next) < onward(best) ? next : best,
              ),
            );
          }
          if (backwards.length > 2) yield backwards.reversed.toList();
        }
      }
    }
  }
}
