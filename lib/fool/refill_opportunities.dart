import 'dart:math' as math;

import 'puzzle_definition.dart';
import 'stroke_checker.dart';

class RefillOpportunities {
  RefillOpportunities(this.puzzle, this.checker)
    : _neighbours = [
        for (var cell = 0; cell < puzzle.size.cellCount; cell++)
          puzzle.size.neighbours(cell).toList(),
      ] {
    final size = puzzle.size;
    void add(List<int> corners, {required bool diamond}) {
      final covered = [
        for (final entry in puzzle.targets.entries)
          if (puzzle.hasFixedTarget(entry.key) &&
              entry.value.aimDirection == null &&
              (diamond
                  ? size.coversDiamond(corners, entry.key)
                  : size.coversCell(corners, entry.key)))
            entry.key,
      ];
      if (covered.isEmpty) return;
      _outlines.add((
        corners: corners,
        covered: covered,
        diamond: diamond,
        cells: [
          for (var cell = 0; cell < size.cellCount; cell++)
            if (diamond
                ? size.coversDiamond(corners, cell)
                : size.coversCell(corners, cell))
              cell,
        ],
      ));
    }

    for (final corners in checker.rectangleOutlines()) {
      add(corners, diamond: false);
    }
    if (puzzle.allowsDiamonds) {
      for (final corners in checker.diamondOutlines()) {
        add(corners, diamond: true);
      }
    }
  }

  final PuzzleDefinition puzzle;
  final StrokeChecker checker;
  final List<List<int>> _neighbours;
  final _outlines =
      <
        ({List<int> corners, List<int> covered, bool diamond, List<int> cells})
      >[];

  static const _optionsWanted = 4;
  static const _longestAim = 8;

  late final double _pace =
      puzzle.targets.values.fold(0, (sum, target) => sum + target.quota) /
      math.max(1, puzzle.par - puzzle.guide.length);

  double score(
    List<Suit?> layout,
    Map<int, int> values,
    Map<int, int> progress,
    Map<int, int> targetCells,
    List<Set<int>> recentPaths,
  ) {
    final remaining = _remaining(progress);
    final components = _components(layout);
    final gains = <int>[];
    var repeatable = 0;
    var bestAim = 0;
    var bestShape = 0;
    for (final (path, gain) in _options(
      layout,
      values,
      remaining,
      targetCells,
      components,
    )) {
      if (recentPaths.any(
        (other) => other.length == path.length && path.every(other.contains),
      )) {
        repeatable = math.max(repeatable, gain);
      } else {
        gains.add(gain);
        if (path.length == 2) {
          bestAim = math.max(bestAim, gain);
        } else {
          bestShape = math.max(bestShape, gain);
        }
      }
    }
    final best = math.max(bestAim, bestShape);
    final useful = gains.where((gain) => gain >= math.max(1, _pace / 2)).length;
    var result = 6.0 * math.min(_optionsWanted, useful);
    final wanted = math.max(1, 1.5 * _pace);
    result += 10 * math.min(1, bestAim / wanted);
    result += 10 * math.min(1, bestShape / wanted);
    final windfall = best / math.max(1, 3 * _pace);
    if (windfall > 1) result -= 4 * math.min(3, windfall - 1);
    if (repeatable > 0) result -= repeatable >= best ? 10 : 4;
    return result + _groupingChances(layout, values, components, remaining);
  }

  double bestOption(
    List<Suit?> layout,
    Map<int, int> values,
    Map<int, int> progress,
    Map<int, int> targetCells,
  ) {
    var best = 0;
    for (final (_, gain) in _options(
      layout,
      values,
      _remaining(progress),
      targetCells,
      _components(layout),
    )) {
      best = math.max(best, gain);
    }
    return math.min(1, best / math.max(1, 1.5 * _pace));
  }

  Map<int, int> _remaining(Map<int, int> progress) => {
    for (final entry in puzzle.targets.entries)
      entry.key: entry.value.quota - (progress[entry.key] ?? 0),
  };

  Iterable<(List<int>, int)> _options(
    List<Suit?> layout,
    Map<int, int> values,
    Map<int, int> remaining,
    Map<int, int> targetCells,
    List<int> components,
  ) sync* {
    for (final entry in puzzle.targets.entries) {
      final left = remaining[entry.key]!;
      if (left <= 0) continue;
      final target = entry.value;
      final cell = targetCells[entry.key]!;
      for (final end in _neighbours[cell]) {
        final previous = 2 * end - cell;
        final direction = target.aimDirection;
        if (layout[end] != target.suit ||
            (values[end] ?? 1) != target.rank ||
            !_neighbours[end].contains(previous) ||
            layout[previous] != target.suit ||
            direction != null &&
                !puzzle.size.aimsAlong(previous, end, direction)) {
          continue;
        }
        yield (
          [previous, end],
          puzzle.groupsTraces
              ? 1
              : math.min(left, math.min(_longestAim, components[end])),
        );
      }
    }
    for (final outline in _outlines) {
      if (outline.covered.every((cell) => remaining[cell]! <= 0)) continue;
      final corners = outline.corners;
      Suit? single;
      if (outline.diamond) {
        single = layout[corners.first];
        if (single == null || corners.any((cell) => layout[cell] != single)) {
          continue;
        }
      } else {
        final suits = checker.rectangleSuits(layout, corners);
        if (suits == null) continue;
        single = suits.singleOrNull;
      }
      var gain = 0;
      for (final covered in outline.covered) {
        final left = remaining[covered]!;
        final target = puzzle.targets[covered]!;
        if (left <= 0 ||
            (outline.diamond || !puzzle.groupsTraces) &&
                single != target.suit) {
          continue;
        }
        var count = 0;
        for (final cell in outline.cells) {
          if (layout[cell] == target.suit &&
              (values[cell] ?? 1) == target.rank) {
            count++;
          }
        }
        if (!puzzle.groupsTraces && !corners.contains(covered)) {
          count += puzzle.rules.shapeProgress;
        }
        gain += math.min(left, count);
      }
      if (gain > 0) yield (corners, gain);
    }
  }

  double _groupingChances(
    List<Suit?> layout,
    Map<int, int> values,
    List<int> components,
    Map<int, int> remaining,
  ) {
    if (!puzzle.groupsTraces) return 0;
    var result = 0.0;
    final requests = {
      for (final entry in puzzle.targets.entries)
        if (remaining[entry.key]! > 0 && entry.value.rank > 1)
          (entry.value.suit, entry.value.rank),
    };
    for (final (suit, rank) in requests) {
      var chances = 0;
      for (var cell = 0; cell < layout.length; cell++) {
        if (layout[cell] == suit &&
            (values[cell] ?? 1) == 1 &&
            components[cell] >= rank) {
          chances++;
        }
      }
      result += math.min(6, 6 * chances / (2 * rank));
    }
    return result;
  }

  List<int> _components(List<Suit?> layout) {
    final sizes = List<int>.filled(layout.length, 0);
    final seen = List<bool>.filled(layout.length, false);
    for (var start = 0; start < layout.length; start++) {
      final suit = layout[start];
      if (suit == null || seen[start]) continue;
      final group = [start];
      seen[start] = true;
      for (var index = 0; index < group.length; index++) {
        for (final next in _neighbours[group[index]]) {
          if (!seen[next] && layout[next] == suit) {
            seen[next] = true;
            group.add(next);
          }
        }
      }
      for (final cell in group) {
        sizes[cell] = group.length;
      }
    }
    return sizes;
  }
}
