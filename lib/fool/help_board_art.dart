part of 'tableau_art.dart';

class HelpBoardPainter extends CustomPainter {
  const HelpBoardPainter({
    required this.artwork,
    required this.board,
    required this.pieces,
    required this.path,
    this.targets = const {},
    this.gains = const {},
    this.ranks = const {},
    this.delivered = const {},
    this.linked = const [],
    this.skipped,
  });

  final Artwork artwork;
  final BoardSize board;
  final Map<int, Suit> pieces;
  final List<int> path;
  final Map<int, PuzzleTarget> targets;
  final Map<int, String> gains;
  final Map<int, int> ranks;
  final Set<int> delivered;
  final List<int> linked;
  final int? skipped;

  Offset _center(int cell) => Offset(
    (board.columnOf(cell) + .5) * _tile,
    (board.rowOf(cell) + .5) * _tile,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final closed = path.length > 1 && path.first == path.last;
    final diamond = closed && board.diamondCorners(path) != null;
    final bounds = Offset.zero & size;
    final pitch = size.width / board.columns;
    canvas.save();
    canvas.clipRect(bounds);
    canvas.scale(pitch / _tile);
    final pieceInk = Paint();
    for (var cell = 0; cell < board.cellCount; cell++) {
      final point = _center(cell);
      final covered = closed && !diamond && board.coversCell(path, cell);
      final tile = Rect.fromCenter(center: point, width: _tile, height: _tile);
      pieceInk.color = targets.containsKey(cell)
          ? const Color(0xFFEACD94)
          : covered
          ? const Color(0xFFF3D99E)
          : (board.columnOf(cell) + board.rowOf(cell)).isEven
          ? const Color(0xFFFCF3DF)
          : const Color(0xFFEEDDBA);
      canvas.drawRect(tile, pieceInk);
      canvas.drawRect(tile, _pen(rule, 1.4));
    }

    if (linked.length == 2) {
      final from = _center(linked.first);
      final to = _center(linked.last);
      final vector = to - from;
      final normal = Offset(-vector.dy, vector.dx) / vector.distance;
      final bolt = _path([
        from,
        from + vector * .34 + normal * 13,
        from + vector * .46 - normal * 11,
        from + vector * .54 + normal * 11,
        to,
      ]);
      canvas.drawPath(bolt, _pen(paper, 13));
      canvas.drawPath(bolt, _pen(blue, 6));
      for (final cell in linked) {
        canvas.drawCircle(_center(cell), 41, _pen(blue, 5));
      }
    }

    final skip = skipped;
    final routeInk = _pen(traceCopper, 6);
    for (var i = 1; i < path.length; i++) {
      final start = _center(path[i - 1]);
      final end = _center(path[i]);
      if (skip != null && board.jumpOver(path[i - 1], path[i]) == skip) {
        final point = _center(skip);
        final control =
            point +
            (start.dy == end.dy ? const Offset(0, -82) : const Offset(82, 0));
        final arc = Path()
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
        final length = arc.computeMetrics().single;
        for (var dash = 0.0; dash < length.length; dash += 19) {
          canvas.drawPath(
            length.extractPath(dash, math.min(dash + 10, length.length)),
            routeInk,
          );
        }
      } else {
        canvas.drawLine(start, end, routeInk);
      }
    }

    for (final cell in diamond ? const <int>{} : path.toSet()) {
      final center = _center(cell);
      canvas.drawCircle(center, 36, Paint()..color = const Color(0xFFFAEBC6));
      canvas.drawCircle(center, 36, _pen(traceCopper, 4));
    }

    for (final entry in pieces.entries) {
      final active =
          path.contains(entry.key) ||
          closed && !diamond && board.coversCell(path, entry.key);
      final opacity = path.isEmpty || active ? 1.0 : .7;
      if (ranks[entry.key] case final rank?) {
        _paintPips(
          canvas,
          artwork,
          entry.value,
          rank,
          _pipBounds(_center(entry.key)),
          opacity: opacity,
        );
        continue;
      }
      artwork.paint(
        canvas,
        _suitArt(entry.value),
        origin: _center(entry.key),
        scale: artwork.isMinimalist ? .92 : 1.05,
        opacity: opacity,
      );
    }
    if (skip != null && !pieces.containsKey(skip)) {
      canvas.drawCircle(_center(skip), 23, _pen(blue, 3));
      canvas.drawLine(
        _center(skip) + const Offset(-15, 15),
        _center(skip) + const Offset(15, -15),
        _pen(blue, 3),
      );
    }

    for (final entry in targets.entries) {
      final center = _center(entry.key);
      _paintBoardFixture(
        canvas,
        artwork,
        entry.value,
        center,
        entry.value.isExact ? (delivered.contains(entry.key) ? 1 : 0) : .45,
      );
      _paintFixtureSuit(
        canvas,
        artwork,
        entry.value,
        center,
        complete: delivered.contains(entry.key),
      );
    }
    final aim = closed ? null : board.aimOf(path);
    if (aim != null && gains.containsKey(aim)) {
      _arrow(canvas, _center(path.last), _center(aim), traceCopper, .5);
    }
    for (final entry in gains.entries) {
      _gain(canvas, _center(entry.key) + const Offset(12, 31), entry.value);
    }
    canvas.restore();
    canvas.drawRect(
      bounds.deflate(.65),
      _pen(artwork.isMinimalist ? ink : mutedInk, 1.3),
    );
  }

  void _gain(Canvas canvas, Offset center, String gain) {
    final label = TextPainter(
      text: TextSpan(
        text: gain,
        style: boardValueType(29, color: paper),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final plate = Rect.fromCenter(
      center: center,
      width: label.width + 15,
      height: label.height + 4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate, const Radius.circular(11)),
      Paint()..color = blue,
    );
    label.paint(canvas, center - Offset(label.width, label.height) / 2);
    label.dispose();
  }

  @override
  bool shouldRepaint(HelpBoardPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      board != oldDelegate.board ||
      pieces != oldDelegate.pieces ||
      path != oldDelegate.path ||
      targets != oldDelegate.targets ||
      gains != oldDelegate.gains ||
      linked != oldDelegate.linked ||
      skipped != oldDelegate.skipped ||
      ranks != oldDelegate.ranks ||
      delivered != oldDelegate.delivered;
}
