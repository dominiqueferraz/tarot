import 'dart:math' as math;

import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke_checker.dart' show StrokeChecker;

enum _Strategy { area, progress, aim, link, diamond, delivery, enclosure }

const _maxTraceLength = 8;
const _maxPathsPerStart = 192;
const _shortcutAttempts = 48;
const _enclosureAttempts = 16;
const _slotValue = 8;

typedef EnclosureFootprint = ({int topLeft, int bottomRight});
typedef _ScoringEnclosure = ({int target, EnclosureFootprint footprint});

EnclosureFootprint enclosureFootprint(Stroke stroke) => (
  topLeft: stroke.path.reduce(math.min),
  bottomRight: stroke.path.reduce(math.max),
);

typedef ProbeResult = ({
  String label,
  List<String> route,
  bool won,
  bool enclosure,
});
typedef _Move = ({List<int> path, bool armLink, double score});

Iterable<ProbeResult> probeCampaignDeal(
  PuzzleDefinition puzzle, {
  int? minimumClear,
}) sync* {
  final size = puzzle.size;
  final neighbours = [
    for (var cell = 0; cell < size.cellCount; cell++)
      size.neighbours(cell).toList(),
  ];
  final checker = StrokeChecker(puzzle);
  final outlines = [
    for (final corners in checker.rectangleOutlines())
      [...corners, corners.first],
    if (puzzle.allowsDiamonds)
      for (final corners in checker.diamondOutlines())
        [...corners, corners.first],
  ];
  final hasExact = puzzle.targets.values.any((target) => target.isExact);
  final strategies = _Strategy.values
      .where(
        (strategy) =>
            strategy != _Strategy.enclosure &&
            (strategy != _Strategy.delivery || hasExact),
      )
      .toList();

  ProbeResult simulate(
    _Strategy strategy, {
    required int stopAt,
    math.Random? random,
    int attempt = 0,
  }) {
    final deal = PuzzleDeal(puzzle);
    final route = <String>[];
    final scoringEnclosures = <_ScoringEnclosure>{};
    while (!deal.finished && deal.moves < stopAt) {
      final guide = deal.guide;
      final move = guide == null
          ? _pickMove(
              deal,
              strategy,
              neighbours,
              outlines,
              scoringEnclosures: scoringEnclosures,
              random: random,
              attempt: attempt,
            )
          : (path: guide.path, armLink: guide.cue.createsLink, score: 0.0);
      if (move == null) break;
      final turn = deal.play(move.path, armLink: move.armLink);
      if (turn == null) {
        throw StateError('Probe chose an illegal stroke on ${puzzle.id}.');
      }
      if (strategy == _Strategy.enclosure &&
          guide == null &&
          turn.stroke.isRectangle) {
        final footprint = enclosureFootprint(turn.stroke);
        for (final target in turn.stroke.gains.keys) {
          if (deal.progressAt(target) > (turn.progressBefore[target] ?? 0)) {
            scoringEnclosures.add((target: target, footprint: footprint));
          }
        }
      }
      final trace = move.path.map(size.cellLabel).join(' ');
      route.add(move.armLink ? 'LINK $trace' : trace);
    }
    return (
      label: random == null
          ? strategy.name
          : '${strategy.name} search ${attempt + 1}',
      route: route,
      won: deal.won,
      enclosure: strategy == _Strategy.enclosure,
    );
  }

  for (final strategy in strategies) {
    if (strategy == _Strategy.diamond) continue;
    if (strategy == _Strategy.link && puzzle.linkHand == null) continue;
    yield simulate(strategy, stopAt: puzzle.limit);
  }

  if (puzzle.targets.keys.any(puzzle.hasFixedTarget)) {
    final random = math.Random(157);
    for (var attempt = 0; attempt < _enclosureAttempts; attempt++) {
      final result = simulate(
        _Strategy.enclosure,
        stopAt: puzzle.limit,
        random: random,
        attempt: attempt,
      );
      if (attempt == 0 || result.won) yield result;
    }
  }

  if (minimumClear == null || minimumClear <= puzzle.guide.length + 1) return;
  final random = math.Random(241119);
  var stopAt = minimumClear - 1;
  for (var attempt = 0; attempt < _shortcutAttempts; attempt++) {
    final strategy = strategies[attempt % strategies.length];
    final result = simulate(
      strategy,
      stopAt: stopAt,
      random: random,
      attempt: attempt,
    );
    if (result.won) {
      yield result;
      stopAt = result.route.length - 1;
    }
  }
}

_Move? _pickMove(
  PuzzleDeal deal,
  _Strategy strategy,
  List<List<int>> neighbours,
  List<List<int>> outlines, {
  required Set<_ScoringEnclosure> scoringEnclosures,
  required math.Random? random,
  required int attempt,
}) {
  final remaining = {
    for (final entry in deal.puzzle.targets.entries)
      entry.key: entry.value.quota - deal.progressAt(entry.key),
  };
  final size = deal.puzzle.size;
  final pending = <(Suit, int), Set<int>>{};
  if (strategy == _Strategy.delivery || strategy == _Strategy.enclosure) {
    for (final entry in deal.puzzle.targets.entries) {
      if (!entry.value.isExact || remaining[entry.key]! == 0) continue;
      final request = entry.value.requirements.entries.single;
      pending
          .putIfAbsent((request.key, request.value), () => {})
          .add(entry.key);
    }
  }
  _Move? best;
  void consider(List<int> path, {bool armLink = false}) {
    final stroke = deal.inspect(path, armLink: armLink);
    if (stroke == null || (armLink && stroke.linkedTargets.isEmpty)) return;
    if (strategy == _Strategy.enclosure &&
        !stroke.isRectangle &&
        stroke.gains.keys.any(
          (cell) => deal.puzzle.hasFixedTarget(cell) && remaining[cell]! > 0,
        )) {
      return;
    }
    final filled = stroke.gains.entries.fold(
      0,
      (total, entry) => total + math.min(entry.value, remaining[entry.key]!),
    );
    final ranked = deal.puzzle.rankLimit != null;
    final gain = ranked ? filled * _slotValue : filled;
    final area = ranked
        ? math.min(stroke.cleared.length, _slotValue)
        : stroke.cleared.length;
    final aim = stroke.isShape ? 0 : gain;
    final linked = stroke.linkedTargets
        .where((cell) => remaining[cell]! > 0)
        .length;
    var setup = 0;
    if (pending.isNotEmpty) {
      final merge = stroke.merge;
      if (merge != null && pending.containsKey((stroke.suit, merge.value))) {
        setup += 15;
      }
      final clearedRequests = <(Suit, int), int>{};
      for (final piece in deal.values.entries) {
        final card = (deal.board[piece.key]!, piece.value);
        final markers = pending[card];
        if (markers == null) continue;
        if (stroke.cleared.contains(piece.key)) {
          clearedRequests.update(card, (count) => count + 1, ifAbsent: () => 1);
        } else if (markers.any(
              (cell) =>
                  size.rowOf(deal.markerCells[cell] ?? cell) >
                  size.rowOf(piece.key),
            ) &&
            stroke.cleared.any(
              (cell) =>
                  size.columnOf(cell) == size.columnOf(piece.key) &&
                  size.rowOf(cell) > size.rowOf(piece.key),
            )) {
          setup += 6;
        }
      }
      for (final entry in clearedRequests.entries) {
        final markers = pending[entry.key]!;
        var credited = 0;
        var stillNeeded = false;
        for (final cell in markers) {
          final count = stroke.gains[cell] ?? 0;
          credited = math.max(credited, count);
          stillNeeded |= count < remaining[cell]!;
        }
        if (stillNeeded) setup -= 9 * math.max(0, entry.value - credited);
      }
    }
    var repeat = false;
    if (strategy == _Strategy.enclosure && stroke.isRectangle && gain > 0) {
      final footprint = enclosureFootprint(stroke);
      repeat = stroke.gains.keys.any(
        (target) =>
            remaining[target]! > 0 &&
            scoringEnclosures.contains((target: target, footprint: footprint)),
      );
    }
    final enclosureScore = 16.0 * gain + .28 * area + setup + (repeat ? 7 : 0);
    final double score;
    if (random == null) {
      score = switch (strategy) {
        _Strategy.progress => (16 * gain + area).toDouble(),
        _Strategy.aim => (12 * gain + 10 * aim + area).toDouble(),
        _Strategy.area => (4 * gain + 3 * area).toDouble(),
        _Strategy.link =>
          (14 * gain + area + (linked >= 2 ? 150 : 0)).toDouble(),
        _Strategy.diamond => (4 * gain + area).toDouble(),
        _Strategy.delivery => 24.0 * gain + .25 * area + setup,
        _Strategy.enclosure => enclosureScore,
      };
    } else {
      final value = switch (strategy) {
        _Strategy.area => 2 * gain + 1.4 * area,
        _Strategy.progress => 5 * gain + .25 * area,
        _Strategy.aim => 3 * (gain + aim) + .35 * area,
        _Strategy.link => 4 * gain + .7 * area + (linked >= 2 ? 33 : 0),
        _Strategy.diamond =>
          3 * gain +
              (stroke.isDiamond ? .9 : .35) * area +
              (linked >= 2 ? 14 : 0),
        _Strategy.delivery => 10 * gain + .2 * area + setup,
        _Strategy.enclosure => enclosureScore,
      };
      final variation = strategy == _Strategy.enclosure
          ? attempt + 1
          : 3 + attempt % 4 * 2;
      score = value + random.nextDouble() * variation;
    }
    final previous = best;
    if (previous == null || score > previous.score) {
      best = (path: List.of(path), armLink: armLink, score: score);
    }
  }

  final ranked = deal.puzzle.rankLimit != null;
  final maxPaths = ranked ? 24 : (random == null ? _maxPathsPerStart : 128);
  final maxLength = ranked ? 3 : (random == null ? _maxTraceLength : 10);
  final board = deal.board;
  final checker = StrokeChecker(deal.puzzle);
  final markers = {
    for (final marker in deal.markerCells.entries) marker.value: marker.key,
  };
  final progress = {
    for (final cell in deal.puzzle.targets.keys) cell: deal.progressAt(cell),
  };
  final path = <int>[];
  final visited = <int>{};
  for (var start = 0; start < board.length; start++) {
    final suit = board[start];
    if (suit == null) continue;
    var paths = 0;
    void trace(int cell) {
      if (paths == maxPaths) return;
      path.add(cell);
      visited.add(cell);
      if (path.length >= 2) {
        paths++;
        consider(path);
      }
      if (ranked) {
        for (final next in checker.stepsFrom(
          board,
          deal.values,
          cell,
          markers: markers,
          progress: progress,
          reach: path.fold<int>(0, (sum, card) => sum + deal.valueAt(card)),
        )) {
          if (visited.contains(next)) continue;
          if (board[next] == null) {
            if (path.length >= 2) consider([...path, next]);
          } else if (path.length < maxLength) {
            trace(next);
          }
        }
      } else if (path.length < maxLength) {
        for (final next in neighbours[cell]) {
          if (board[next] == suit && !visited.contains(next)) trace(next);
        }
      }
      visited.remove(cell);
      path.removeLast();
    }

    trace(start);
  }
  final tryLink = strategy == _Strategy.link || strategy == _Strategy.diamond;
  for (final outline in outlines) {
    consider(outline);
    if (tryLink && deal.linkAvailable) consider(outline, armLink: true);
  }
  return best;
}
