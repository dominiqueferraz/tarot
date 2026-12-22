part of 'element_page.dart';

class _ElementMark extends CustomPainter {
  const _ElementMark(this.tile);
  final ElementTile tile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    if (tile.isSulfur) {
      canvas.translate(0, -4);
      _sulfur(canvas);
    } else {
      _ball(canvas);
    }
    canvas.restore();
  }

  void _sulfur(Canvas canvas) {
    final hot = tile == ElementTile.kindled || tile == ElementTile.burning;
    final mound = Path()
      ..moveTo(7, 77)
      ..quadraticBezierTo(15, 67, 24, 63)
      ..quadraticBezierTo(33, 50, 42, 49)
      ..quadraticBezierTo(53, 33, 64, 51)
      ..quadraticBezierTo(69, 59, 81, 63)
      ..lineTo(94, 79)
      ..quadraticBezierTo(54, 96, 7, 77)
      ..close();
    canvas.drawPath(
      mound,
      Paint()..color = hot ? const Color(0xFFA94523) : const Color(0xFFEFC64C),
    );
    canvas.drawPath(
      mound,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF695023),
    );
    final speck = Paint()..color = hot ? paleGold : const Color(0xFFB88C2F);
    for (final (x, y, r) in const [
      (25.0, 74.0, 2.5),
      (39.0, 63.0, 3.0),
      (47.0, 78.0, 2.5),
      (60.0, 57.0, 3.0),
      (68.0, 74.0, 3.0),
      (78.0, 70.0, 2.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, speck);
    }
    final sign = Paint()
      ..color = hot ? rust : ink
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(70, 7)
        ..lineTo(61, 22)
        ..lineTo(79, 22)
        ..close()
        ..moveTo(70, 22)
        ..lineTo(70, 38)
        ..moveTo(63, 31)
        ..lineTo(77, 31),
      sign,
    );
    if (hot) {
      canvas.drawPath(
        Path()
          ..moveTo(33, 49)
          ..quadraticBezierTo(22, 40, 32, 30)
          ..quadraticBezierTo(36, 23, 32, 17)
          ..quadraticBezierTo(46, 28, 40, 39)
          ..lineTo(33, 49)
          ..close(),
        Paint()..color = rust,
      );
    }
  }

  void _ball(Canvas canvas) {
    const center = Offset(50, 51);
    canvas.drawCircle(
      center,
      34,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.42, -.48),
          colors: [Color(0xFFFAE8A5), Color(0xFFCAA256), Color(0xFF775420)],
        ).createShader(Rect.fromCircle(center: center, radius: 34)),
    );
    canvas.drawCircle(
      center,
      34,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 30)
        ..quadraticBezierTo(52, 48, 68, 51)
        ..quadraticBezierTo(53, 54, 50, 70)
        ..quadraticBezierTo(47, 55, 33, 51)
        ..quadraticBezierTo(47, 46, 50, 30)
        ..close(),
      Paint()..color = ricePaper,
    );
  }

  @override
  bool shouldRepaint(_ElementMark old) => old.tile != tile;
}

Widget _wallFace({Key? key, required _StoneWall painter}) =>
    FractionallySizedBox(
      widthFactor: .9,
      heightFactor: .9,
      child: CustomPaint(key: key, painter: painter),
    );

class _StoneWall extends CustomPainter {
  const _StoneWall(
    this.artwork, {
    required this.strength,
    required this.remaining,
    this.crumble = 0,
    this.mirror = false,
    this.joinsAbove = false,
    this.joinsBelow = false,
  });

  factory _StoneWall.at(
    Artwork artwork,
    List<ElementTile> board,
    int cell,
    int columns, {
    required int strength,
    required int remaining,
    ElementStroke? action,
    required int wave,
    required double phase,
  }) {
    var intact = remaining;
    var crumble = 0.0;
    if (phase > 0 && action != null && action.resolutions.isNotEmpty) {
      final resolution = action.resolutions[wave];
      if (resolution.targets.contains(cell)) {
        final next = wave + 1 < action.resolutions.length
            ? action.resolutions[wave + 1].refillBefore!.wallStrength[cell] ?? 0
            : math.max(0, remaining - action.stoneDamage);
        final damage = remaining - next;
        final impact = const Interval(.14, .46).transform(phase);
        intact -= (damage * impact).ceil();
        if (next == 0) {
          crumble = const Interval(
            .65,
            .98,
            curve: Curves.easeIn,
          ).transform(phase);
        }
      }
    }
    return _StoneWall(
      artwork,
      strength: strength,
      remaining: intact,
      crumble: crumble,
      mirror: (cell % columns).isOdd,
      joinsAbove: cell >= columns && board[cell - columns] == ElementTile.stone,
      joinsBelow:
          cell + columns < board.length &&
          board[cell + columns] == ElementTile.stone,
    );
  }

  final Artwork artwork;
  final int strength, remaining;
  final double crumble;
  final bool mirror, joinsAbove, joinsBelow;

  @override
  void paint(Canvas canvas, Size size) {
    if (crumble >= 1) return;
    if (crumble == 0) {
      _paintWall(canvas, size);
      return;
    }
    final recorder = ui.PictureRecorder();
    _paintWall(Canvas(recorder), const Size.square(100));
    final wall = recorder.endRecording();
    const edges = [
      Offset(0, 0),
      Offset(54, 0),
      Offset(100, 0),
      Offset(100, 64),
      Offset(100, 100),
      Offset(37, 100),
      Offset(0, 100),
      Offset(0, 39),
    ];
    const joint = Offset(48, 53);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    const bounds = Rect.fromLTWH(0, 0, 100, 100);
    canvas.clipRect(bounds);
    canvas.saveLayer(
      bounds,
      Paint()..color = Colors.white.withValues(alpha: 1 - crumble),
    );
    for (var i = 0; i < edges.length; i += 2) {
      final corner = edges[i];
      final shard = Path()
        ..addPolygon([
          joint,
          edges[(i + edges.length - 1) % edges.length],
          corner,
          edges[i + 1],
        ], true);
      canvas.save();
      canvas.translate(
        (corner.dx - joint.dx) * .46 * crumble,
        (18 + corner.dy * .34) * crumble,
      );
      canvas.clipPath(shard);
      canvas.drawPicture(wall);
      canvas.restore();
    }
    canvas.restore();
    canvas.restore();
    wall.dispose();
  }

  void _paintWall(Canvas canvas, Size size) {
    const face = Rect.fromLTWH(0, 0, 100, 100);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(face, doAntiAlias: false);
    final fill = Paint()..isAntiAlias = false;
    canvas.drawRect(face, fill..color = const Color(0xFFB9AE98));
    canvas.save();
    if (mirror) {
      canvas.translate(100, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 35, 15),
      fill..color = const Color(0xFFC7BCA9),
    );
    canvas.drawRect(
      const Rect.fromLTWH(61, 85, 39, 15),
      fill..color = const Color(0xFFC5B8A1),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 16)
        ..lineTo(39, 15)
        ..lineTo(69, 17)
        ..lineTo(100, 16)
        ..lineTo(100, 83)
        ..lineTo(64, 84)
        ..lineTo(32, 82)
        ..lineTo(0, 83)
        ..close(),
      Paint()..color = const Color(0xFFD2C7B4),
    );
    final mortar = Path()
      ..moveTo(35, 0)
      ..lineTo(33, 8)
      ..lineTo(35, 15)
      ..moveTo(0, 15)
      ..lineTo(39, 14)
      ..lineTo(69, 16)
      ..lineTo(100, 15)
      ..moveTo(0, 84)
      ..lineTo(32, 83)
      ..lineTo(64, 85)
      ..lineTo(100, 84)
      ..moveTo(61, 85)
      ..lineTo(60, 92)
      ..lineTo(62, 100);
    final joint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawPath(
      mortar.shift(const Offset(0, 2)),
      joint..color = const Color(0xFFE8DDC9),
    );
    canvas.drawPath(mortar, joint..color = const Color(0xFF9A8E7B));
    final stone = artwork.image(Art.ruinedWall);
    final w = stone.width.toDouble(), h = stone.height.toDouble();
    canvas.drawImageRect(
      stone,
      Rect.fromLTRB(.27 * w, .50 * h, .43 * w, .60 * h),
      face,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = const Color(0x36FFFFFF),
    );
    if (!joinsAbove) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 100, 2),
        fill..color = const Color(0xFFDFD2B9),
      );
    }
    if (!joinsBelow) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 98, 100, 2),
        fill..color = const Color(0xFFA29580),
      );
    }
    canvas.restore();

    final rows = (strength / 3).ceil();
    var left = strength;
    var mark = 0;
    final lip = Paint()..color = const Color(0xFFFFEED2);
    final cut = Paint()..color = const Color(0xFF302820);
    final stud = Paint()..color = const Color(0xFFFFF2D7);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..color = const Color(0xFF806F57);
    for (var row = 0; row < rows; row++) {
      final count = (left / (rows - row)).ceil();
      left -= count;
      final rowHeight = 62 / rows;
      for (var column = 0; column < count; column++) {
        final x = 50 + (column - (count - 1) / 2) * 25;
        final y = 19 + row * rowHeight;
        final h = rowHeight * .90;
        final handedness = (row + column).isOdd ? -1.0 : 1.0;
        canvas.save();
        canvas.translate(x, y + (column.isOdd ? 2 : 0));
        canvas.scale(handedness, 1);
        if (mark++ >= strength - remaining) {
          final center = Offset(0, h * .49);
          final radius = math.min(8.7, h * .32);
          canvas.drawCircle(center, radius, stud);
          canvas.drawCircle(center, radius, rim);
          canvas.restore();
          continue;
        }
        final fracture = Path()
          ..moveTo(3, 0)
          ..lineTo(-5, h * .23)
          ..lineTo(-3, h * .43)
          ..lineTo(-7, h * .59)
          ..lineTo(-3, h * .74)
          ..lineTo(-5, h)
          ..lineTo(1, h * .74)
          ..lineTo(-2, h * .61)
          ..lineTo(3, h * .43)
          ..lineTo(0, h * .24)
          ..close()
          ..moveTo(1, h * .43)
          ..lineTo(8, h * .38)
          ..lineTo(11, h * .24)
          ..lineTo(6, h * .33)
          ..lineTo(0, h * .36)
          ..close();
        canvas.drawPath(fracture.shift(Offset(2.2 * handedness, 1)), lip);
        canvas.drawPath(fracture, cut);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StoneWall old) =>
      artwork != old.artwork ||
      strength != old.strength ||
      remaining != old.remaining ||
      crumble != old.crumble ||
      mirror != old.mirror ||
      joinsAbove != old.joinsAbove ||
      joinsBelow != old.joinsBelow;
}

class _SulfurFlame extends CustomPainter {
  const _SulfurFlame(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final strength = 1 - const Interval(.66, 1).transform(progress);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final rise = 16 * math.sin(progress * math.pi);
    final flame = Path()
      ..moveTo(50, 86)
      ..cubicTo(15, 83, 24, 51, 37, 40)
      ..quadraticBezierTo(39, 54, 45, 52)
      ..quadraticBezierTo(54, 38, 50, 17 - rise)
      ..cubicTo(84, 43, 86, 78, 50, 86)
      ..close();
    canvas.drawPath(
      flame,
      Paint()..color = const Color(0xFF1779A3).withValues(alpha: strength),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 80)
        ..quadraticBezierTo(33, 71, 49, 47)
        ..quadraticBezierTo(53, 62, 59, 57)
        ..quadraticBezierTo(69, 72, 50, 80)
        ..close(),
      Paint()..color = const Color(0xFFBEF1FF).withValues(alpha: strength),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SulfurFlame old) => old.progress != progress;
}

void _paintMixedFire(
  Canvas canvas,
  Iterable<Offset> cells,
  double pitch,
  double t,
) {
  for (final (i, point) in cells.indexed) {
    final local = (t - .18 * i / cells.length) / .82;
    if (local < 0 || local >= 1) continue;
    _paintFlame(
      canvas,
      point,
      pitch * (.52 + .42 * math.sin(local * math.pi)),
      local,
      i,
    );
  }
}

void _paintFlame(
  Canvas canvas,
  Offset at,
  double side,
  double progress,
  int cell,
) {
  final fade = const Interval(.68, 1).transform(progress);
  final wave = progress * 3 * math.pi + cell * 2.4;
  final curl = math.sin(wave);
  final flicker = math.cos(wave);
  final tip = 49 + 10 * curl;
  final brush = Paint();
  void fill(Path path, Color color) {
    canvas.drawPath(path, brush..color = color.withValues(alpha: 1 - fade));
  }

  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(side / 100);
  canvas.translate(-50, -50);
  canvas.translate(50, 89 - 26 * fade);
  canvas.scale(1 - .48 * fade, .76 + .24 * math.sin(progress * math.pi));
  canvas.translate(-50, -89);
  fill(
    Path()
      ..moveTo(50, 89)
      ..cubicTo(15, 89, 22, 59, 15 + 4 * flicker, 44 + 7 * curl)
      ..quadraticBezierTo(29, 49, 34, 60)
      ..cubicTo(28, 35, 55 - 9 * curl, 31, tip, 5 + 4 * flicker)
      ..cubicTo(73, 25, 55, 39, 65, 47)
      ..quadraticBezierTo(74, 40, 76 - 5 * curl, 27 - 6 * flicker)
      ..cubicTo(88, 54, 85, 88, 50, 89)
      ..close(),
    const Color(0xFFBA3815),
  );
  fill(
    Path()
      ..moveTo(50, 85)
      ..quadraticBezierTo(30, 84, 27, 60)
      ..quadraticBezierTo(33, 67, 41, 68)
      ..cubicTo(34, 48, 54, 43, 51 + 5 * curl, 25 + 5 * flicker)
      ..cubicTo(62, 41, 50, 52, 63, 61)
      ..quadraticBezierTo(72, 57, 76, 47 - 5 * curl)
      ..quadraticBezierTo(80, 83, 50, 85)
      ..close(),
    const Color(0xFFFF961F),
  );
  fill(
    Path()
      ..moveTo(50, 82)
      ..cubicTo(35, 78, 51, 63, 49 - 4 * curl, 49 + 6 * flicker)
      ..quadraticBezierTo(58, 57, 57, 70)
      ..lineTo(65, 64)
      ..quadraticBezierTo(63, 82, 50, 82)
      ..close(),
    const Color(0xFFFFF5A5),
  );
  for (final side in [-1, 1]) {
    final age = (progress + .37 * side + cell * .31) % 1;
    final radius = 3.5 * math.sin(age * math.pi);
    final x = 50 + side * (27 + 9 * age);
    final y = (side < 0 ? 43 : 30) - 32 * age;
    fill(
      Path()
        ..moveTo(x, y - 2 * radius)
        ..quadraticBezierTo(x + 2 * radius, y + radius, x, y + radius)
        ..quadraticBezierTo(x - 2 * radius, y + radius, x, y - 2 * radius),
      const Color(0xFFE85810),
    );
  }
  canvas.restore();
}
