part of 'tableau_art.dart';

extension _MinimalistRidge on RidgePainter {
  void _paintMinimalist(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / SceneLayout.width,
      size.height / SceneLayout.height,
    );
    canvas.clipRect(
      const Rect.fromLTWH(0, 0, SceneLayout.width, SceneLayout.height),
    );
    artwork.paint(canvas, Art.ridge);
    final points = SceneLayout.ridgeTrail;
    final trail = _path(points);
    final metric = trail.computeMetrics().single;
    final revealed = light * metric.length;
    if (light == 1) {
      canvas.drawPath(trail, _pen(paleGold, 3));
    } else {
      for (var index = 0.0; index < metric.length; index += 13) {
        final end = math.min(index + 7.5, metric.length);
        canvas.drawPath(
          metric.extractPath(index, end),
          _pen(const Color(0xFF96886B), 2),
        );
        if (index < revealed) {
          canvas.drawPath(
            metric.extractPath(index, math.min(end, revealed)),
            _pen(paleGold, 3),
          );
        }
      }
    }
    final radius = 10.0 + (21.0 - 10.0) * math.sqrt(light);
    final center = SceneLayout.ridgeMarkerFoot - Offset(0, radius * (32 / 24));
    _sceneGlow(canvas, center, SceneLight.ridgeGlowRadius, light);
    _minimalistMarker(canvas, artwork, center, radius, light);
    _sceneFlare(canvas, center + Offset(radius * .40, -radius * .48), light);
    final feet = Offset.lerp(points[0], points[1], walk)!;
    final bob =
        math.sin(walk * math.pi * 6).abs() * math.sin(walk * math.pi) * 4;
    artwork.paint(canvas, Art.fool, origin: feet - Offset(0, bob));
    canvas.restore();
  }
}

void _minimalistFishingPier(Canvas canvas, Artwork artwork) {
  artwork.paint(canvas, Art.quaySky);
  _polygon(canvas, [0, 78, 362, 76, 445, 110, 0, 110], const Color(0xFF877257));
  for (final y in [86.0, 96.0, 106.0]) {
    canvas.drawLine(
      Offset(0, y),
      Offset(359 + (y - 76) * 2.35, y),
      _pen(ink, 1.5),
    );
  }
}

void _minimalistMarker(
  Canvas canvas,
  Artwork artwork,
  Offset point,
  double radius,
  double fraction,
) {
  canvas.save();
  canvas.translate(point.dx, point.dy);
  canvas.scale(radius / 24);
  artwork.paint(canvas, Art.marker);
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 20)),
  );
  _rect(canvas, -20, 20 - fraction * 40, 40, fraction * 40, paleGold);
  canvas.restore();
  _polygon(canvas, [
    0,
    -10,
    10,
    0,
    0,
    10,
    -10,
    0,
  ], fraction > .72 ? ink : paper);
  canvas.restore();
}

extension _MinimalistBoard on TableauPainter {
  void _paintMinimalistGrid(Canvas canvas, double width, double height) {
    for (var cell = 0; cell < _size.cellCount; cell++) {
      final color = puzzle.targets.containsKey(cell)
          ? const Color(0xFFDDCCA3)
          : (_size.rowOf(cell) + _size.columnOf(cell)).isEven
          ? paper
          : parchment;
      _rect(
        canvas,
        _size.columnOf(cell) * _tile,
        _size.rowOf(cell) * _tile,
        _tile,
        _tile,
        color,
      );
    }
    final gridLine = _pen(rule, .9);
    for (var column = 1; column < _size.columns; column++) {
      final x = column * _tile;
      canvas.drawLine(Offset(x, 0), Offset(x, height), gridLine);
    }
    for (var row = 1; row < _size.rows; row++) {
      final y = row * _tile;
      canvas.drawLine(Offset(0, y), Offset(width, y), gridLine);
    }
  }
}
