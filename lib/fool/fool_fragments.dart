import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../artwork.dart';

enum FoolFragment {
  trail('001', 2, 0),
  sun('003', 0, 0),
  millstream('005', 3, 1),
  knot('007', 1, 2),
  fare('009', 2, 1),
  bundle('012', 1, 1),
  channels('014', 3, 0),
  star('016', 0, 1),
  dog('018', 1, 0),
  sail('020', 3, 2);

  const FoolFragment(this.phase, this.row, this.column);

  final String phase;
  final int row;
  final int column;

  static final byPhase = {
    for (final fragment in values) fragment.phase: fragment,
  };

  Path get path {
    final columns = row.isEven ? 2 : 3;
    final width = foolJourneyArea.width / columns;
    final height = foolJourneyArea.height / 4;
    final left = foolJourneyArea.left + column * width;
    final right = left + width;
    final top = foolJourneyArea.top + row * height;
    final bottom = top + height;
    final path = Path()..moveTo(left, top);

    void horizontal(int seam, double y, double direction) {
      if (seam == 0 || seam == 4) return;
      final centers = [foolJourneyArea.left + 36, foolJourneyArea.right - 36];
      for (final x in direction > 0 ? centers : centers.reversed) {
        if (x < left || x > right) continue;
        final up = (x < foolJourneyArea.center.dx) == seam.isOdd;
        _tab(path, Offset(x, y), Offset(direction, 0), Offset(0, up ? -1 : 1));
      }
    }

    void vertical(int seam, double x, double direction) {
      if (seam == 0 || seam == columns) return;
      final outward = (row + seam).isEven;
      _tab(
        path,
        Offset(x, top + height / 2),
        Offset(0, direction),
        Offset(outward ? 1 : -1, 0),
      );
    }

    horizontal(row, top, 1);
    path.lineTo(right, top);
    vertical(column + 1, right, 1);
    path.lineTo(right, bottom);
    horizontal(row + 1, bottom, -1);
    path.lineTo(left, bottom);
    vertical(column, left, -1);
    return path..close();
  }
}

void _tab(Path path, Offset center, Offset along, Offset normal) {
  Offset point(double x, double y) => center + along * x + normal * y;
  void curve(Offset a, Offset b, Offset end) =>
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);

  final start = point(-14, 0);
  path.lineTo(start.dx, start.dy);
  curve(point(-2, 0), point(-11, 5), point(-11, 11));
  curve(point(-11, 23), point(11, 23), point(11, 11));
  curve(point(11, 5), point(2, 0), point(14, 0));
}

const foolJourneyArea = Rect.fromLTWH(14, 29, 212, 303);

void paintFoolJourney(Canvas canvas, Artwork artwork, Art source) {
  final raster = source.rasterSize;
  final scale = math.max(
    foolJourneyArea.width / raster.width,
    foolJourneyArea.height / raster.height,
  );
  final topLeft =
      foolJourneyArea.center -
      Offset(raster.width, raster.height) * (scale / 2);
  canvas.save();
  canvas.clipRect(foolJourneyArea);
  artwork.paint(canvas, source, origin: topLeft, scale: scale);
  canvas.restore();
}

void paintFoolFragment(
  Canvas canvas,
  Artwork artwork,
  Path shape, {
  required Art source,
}) {
  canvas.save();
  canvas.clipPath(shape);
  paintFoolJourney(canvas, artwork, source);
  canvas.restore();
}
