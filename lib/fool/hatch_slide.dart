import 'package:flutter/widgets.dart';

import 'element_level.dart';

extension HatchSlide on ElementLevel {
  int fallSource(int cell, int rows) {
    if (triangles.isEmpty) return cell - rows * size.columns;
    for (var i = 0; i < rows; i++) {
      cell = upstream(cell);
    }
    return cell;
  }

  bool crossesHatch(Map<int, int> falls) =>
      triangles.isNotEmpty &&
      falls.entries.any((fall) {
        var cell = fall.key;
        for (var row = 0; row < fall.value; row++) {
          if (outlets.containsKey(cell)) return true;
          cell -= size.columns;
          if (triangles.containsKey(cell)) break;
        }
        return false;
      });
}

Widget fallingPiece(
  ElementLevel level,
  int cell,
  double pitch,
  double remaining,
  Widget? child, {
  Key? key,
}) {
  double dx = 0;
  double dy = -remaining;
  if (level.triangles.isNotEmpty) {
    for (var rows = remaining; rows > 0; rows--) {
      final step = rows.clamp(0.0, 1.0);
      if (level.outlets[cell] case final direction?) {
        final bend = .88 * step * (1 - step);
        dx -= direction * (step + bend);
        dy += bend;
      }
      cell = level.upstream(cell);
      if (level.triangles.containsKey(cell)) {
        child = Transform.scale(scale: 1 - step, child: child);
        break;
      }
    }
  }
  return Transform.translate(
    key: key,
    offset: Offset(dx, dy) * pitch,
    child: child,
  );
}
