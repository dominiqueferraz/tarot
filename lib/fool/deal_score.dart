import 'dart:math' as math;

import 'stroke.dart';

class DealScore {
  int _area = 0;
  int _trace = 0;
  int _cascade = 0;

  void record({int enclosed = 0, int traced = 0, int waves = 0}) {
    _area = math.max(_area, enclosed);
    _trace = math.max(_trace, traced);
    _cascade = math.max(_cascade, waves);
  }

  int total({required int stars, required int movesLeft}) {
    if (stars == 0) return 0;
    final fullScore =
        1750 +
        movesLeft * 100 +
        (_area * 25).clamp(0, 300) +
        ((_trace - 3) * 50).clamp(0, 300) +
        ((_cascade - 1) * 75).clamp(0, 300);
    return switch (stars) {
      1 => (fullScore * 0.3).round(),
      2 => (fullScore * 0.6).round(),
      _ => fullScore,
    };
  }

  static int enclosedCells(BoardSize size, List<int> path) {
    final corners = size.rectangleCorners(path);
    if (corners != null) {
      final width = (size.columnOf(corners.first) - size.columnOf(corners[2]))
          .abs();
      final height = (size.rowOf(corners.first) - size.rowOf(corners[2])).abs();
      return (width - 1) * (height - 1);
    }
    final tips = size.diamondCorners(path)!;
    final radius = (size.columnOf(tips.first) - size.columnOf(tips[1])).abs();
    return 1 + 2 * radius * (radius - 1);
  }
}
