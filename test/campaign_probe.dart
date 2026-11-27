import 'dart:math' as math;

import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/stroke_checker.dart' show StrokeChecker;

enum ProbeStrategy { progress, aim, area, link }

const _maxTraceLength = 8;
const _maxPathsPerStart = 192;

typedef ProbeResult = ({ProbeStrategy strategy, List<String> route, bool won});
typedef _Move = ({List<int> path, bool armLink, int score});

Iterable<ProbeResult> probeCampaignDeal(PuzzleDefinition puzzle) sync* {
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

  for (final strategy in ProbeStrategy.values) {
    if (strategy == ProbeStrategy.link && puzzle.linkHand == null) continue;
    final deal = PuzzleDeal(puzzle);
    final route = <String>[];
    while (!deal.finished) {
      final guide = deal.guide;
      final move = guide == null
          ? _pickMove(deal, strategy, neighbours, outlines)
          : (path: guide.path, armLink: guide.cue.createsLink, score: 0);
      if (move == null) break;
      if (deal.play(move.path, armLink: move.armLink) == null) {
        throw StateError('Probe chose an illegal stroke on ${puzzle.id}.');
      }
      final trace = move.path.map(size.cellLabel).join(' ');
      route.add(move.armLink ? 'LINK $trace' : trace);
    }
    yield (strategy: strategy, route: route, won: deal.won);
  }
}

_Move? _pickMove(
  PuzzleDeal deal,
  ProbeStrategy strategy,
  List<List<int>> neighbours,
  List<List<int>> outlines,
) {
  final remaining = {
    for (final entry in deal.puzzle.targets.entries)
      entry.key: entry.value.quota - deal.progressAt(entry.key),
  };
  _Move? best;
  void consider(List<int> path, {bool armLink = false}) {
    final stroke = deal.inspect(path, armLink: armLink);
    if (stroke == null || (armLink && stroke.linkedTargets.isEmpty)) return;
    final gain = stroke.gains.entries.fold(
      0,
      (total, entry) => total + math.min(entry.value, remaining[entry.key]!),
    );
    final area = stroke.cleared.length;
    final aim = stroke.isShape ? 0 : gain;
    final linked = stroke.linkedTargets
        .where((cell) => remaining[cell]! > 0)
        .length;
    final score = switch (strategy) {
      ProbeStrategy.progress => 16 * gain + area,
      ProbeStrategy.aim => 12 * gain + 10 * aim + area,
      ProbeStrategy.area => 4 * gain + 3 * area,
      ProbeStrategy.link => 14 * gain + area + (linked >= 2 ? 150 : 0),
    };
    final previous = best;
    if (previous == null || score > previous.score) {
      best = (path: List.of(path), armLink: armLink, score: score);
    }
  }

  final board = deal.board;
  final path = <int>[];
  final visited = <int>{};
  for (var start = 0; start < board.length; start++) {
    final suit = board[start];
    if (suit == null) continue;
    var paths = 0;
    void trace(int cell) {
      if (paths == _maxPathsPerStart) return;
      path.add(cell);
      visited.add(cell);
      if (path.length >= 2) {
        paths++;
        consider(path);
      }
      if (path.length < _maxTraceLength) {
        for (final next in neighbours[cell]) {
          if (board[next] == suit && !visited.contains(next)) trace(next);
        }
      }
      visited.remove(cell);
      path.removeLast();
    }

    trace(start);
  }
  for (final outline in outlines) {
    consider(outline);
    if (strategy == ProbeStrategy.link && deal.linkAvailable) {
      consider(outline, armLink: true);
    }
  }
  return best;
}
