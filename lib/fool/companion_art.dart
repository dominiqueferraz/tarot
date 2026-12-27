part of 'element_page.dart';

enum _CompanionSprite {
  lion(Rect.fromLTWH(0, 0, 100, 100)),
  den(Rect.fromLTWH(0, 0, 100, 100)),
  squirrel(Rect.fromLTRB(0, 0, 100, 100)),
  clockNest(Rect.fromLTRB(0, 0, 100, 100)),
  foal(Rect.fromLTRB(0, 0, 512, 512)),
  carriage(Rect.fromLTRB(0, 0, 512, 512)),
  foalPair(Rect.fromLTRB(512, 0, 1024, 512)),
  moth(Rect.fromLTRB(0, 0, 100, 100)),
  lamp(Rect.fromLTRB(0, 0, 100, 100)),
  magpie(Rect.fromLTRB(32, 144, 454, 456)),
  magpieNest(Rect.fromLTRB(34, 680, 463, 942)),
  magpieNestFull(Rect.fromLTRB(549, 604, 993, 942)),
  puppy(Rect.fromLTRB(24, 18, 289, 296)),
  house(Rect.fromLTRB(326, 16, 613, 289)),
  kitten(Rect.fromLTRB(648, 14, 895, 297)),
  hat(Rect.fromLTRB(961, 18, 1234, 298)),
  owlet(Rect.fromLTRB(30, 328, 279, 613)),
  perch(Rect.fromLTRB(332, 331, 607, 611)),
  eaglet(Rect.fromLTRB(647, 327, 896, 614)),
  nest(Rect.fromLTRB(949, 330, 1239, 613)),
  ram(Rect.fromLTRB(23, 641, 296, 924)),
  gate(Rect.fromLTRB(332, 652, 606, 918)),
  elephant(Rect.fromLTRB(637, 645, 924, 924)),
  pavilion(Rect.fromLTRB(962, 640, 1231, 918)),
  blush(Rect.fromLTRB(22, 954, 293, 1236)),
  red(Rect.fromLTRB(330, 954, 607, 1236)),
  pair(Rect.fromLTRB(641, 967, 926, 1237)),
  occupiedHouse(Rect.fromLTRB(952, 953, 1239, 1236));

  const _CompanionSprite(this.source);
  final Rect source;

  static final _original = _paint([
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
  ]);

  static Paint _paint(List<double> rgb) => Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = ColorFilter.matrix([...rgb, -6, -6, -6, 0, 4536]);

  static Paint _match(
    Color source,
    Color target, {
    double detail = .32,
    double separation = 0,
  }) {
    final from = [source.r, source.g, source.b];
    final to = [target.r, target.g, target.b];
    final mean = (source.r + source.g + source.b) / 3;

    final rgb = <double>[];
    for (var channel = 0; channel < 3; channel++) {
      final shade = mean + detail * (from[channel] - mean);
      final gain = (1 - to[channel]) / (1 - shade);
      for (var input = 0; input < 3; input++) {
        rgb.add(gain * ((1 - detail) / 3 + (input == channel ? detail : 0)));
      }
      rgb[channel * 5] -= separation;
      rgb[channel * 5 + 1] += separation;
      rgb.addAll([0, 255 * (1 - gain)]);
    }
    return _paint(rgb);
  }

  static final _fool = _match(const Color(0xffc36150), const Color(0xffae6d57));
  static final _lovers = _match(
    const Color(0xff787878),
    const Color(0xffc8848a),
    detail: 0,
    separation: .55,
  );
  static final _paints = {
    puppy: _fool,
    occupiedHouse: _fool,
    kitten: _match(const Color(0xff87647e), const Color(0xff8a6884)),
    owlet: _match(const Color(0xff6f906f), const Color(0xff6a8a88)),
    eaglet: _match(const Color(0xff888c51), const Color(0xff8b8664)),
    ram: _match(const Color(0xff7e717c), const Color(0xff836d72)),
    elephant: _match(const Color(0xffb35f62), const Color(0xffa7656b)),
    blush: _lovers,
    red: _lovers,
    pair: _lovers,
  };

  static final _transparent = Paint()..filterQuality = FilterQuality.medium;
  Paint get _brush => switch (this) {
    magpie || magpieNest || magpieNestFull => _transparent,
    _ => _paints[this] ?? _original,
  };

  void _lion(Canvas canvas, ui.Image sheet, int pose, Rect target) {
    final width = sheet.width / 2, height = sheet.height / 2;
    canvas.drawImageRect(
      sheet,
      Rect.fromLTWH(pose % 2 * width, pose ~/ 2 * height, width, height),
      target,
      _transparent,
    );
  }

  void drawMotion(Canvas canvas, ui.Image sheet, int frame) {
    if (this == lion) {
      _lion(
        canvas,
        sheet,
        frame == 24 ? 1 : 2,
        const Rect.fromLTWH(-50, -50, 100, 100),
      );
      return;
    }
    if (this == squirrel) {
      _drawSquirrel(canvas, leaping: frame == 22);
      return;
    }
    if (this == moth) {
      _drawMoth(canvas, folded: frame == 21);
      return;
    }
    if (this == magpie) {
      canvas.drawImageRect(
        sheet,
        Rect.fromLTWH(frame == 18 ? 512 : 1024, 0, 512, 512),
        const Rect.fromLTWH(-50, -50, 100, 100),
        _brush,
      );
      return;
    }
    final side = sheet.width / 4;
    final source = Rect.fromLTWH(
      frame % 4 * side,
      frame ~/ 4 * side,
      side,
      side,
    );
    canvas.drawImageRect(
      sheet,
      source,
      const Rect.fromLTWH(-50, -50, 100, 100),
      _brush,
    );
  }

  Size fit(double extent) =>
      applyBoxFit(BoxFit.contain, source.size, Size.square(extent)).destination;

  void draw(Canvas canvas, ui.Image sheet, Offset center, double extent) {
    if (this == moth || this == lamp || this == squirrel || this == clockNest) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(extent / 100);
      if (this == squirrel) {
        _drawSquirrel(canvas);
      } else if (this == clockNest) {
        _drawClockNest(canvas);
      } else if (this == moth) {
        _drawMoth(canvas);
      } else {
        _drawLamp(canvas);
      }
      canvas.restore();
      return;
    }
    final bounds = Rect.fromCenter(
      center: center,
      width: extent,
      height: extent,
    );
    if (this == lion || this == den) {
      _lion(canvas, sheet, this == lion ? 0 : 3, bounds);
      return;
    }
    canvas.drawImageRect(
      sheet,
      source,
      Alignment.center.inscribe(fit(extent), bounds),
      _brush,
    );
  }
}

extension _CompanionIllustration on Companion {
  _CompanionSprite get figure => switch (this) {
    Companion.lion => _CompanionSprite.lion,
    Companion.squirrel => _CompanionSprite.squirrel,
    Companion.magpie => _CompanionSprite.magpie,
    Companion.moth => _CompanionSprite.moth,
    Companion.puppy => _CompanionSprite.puppy,
    Companion.kitten => _CompanionSprite.kitten,
    Companion.owlet => _CompanionSprite.owlet,
    Companion.eaglet => _CompanionSprite.eaglet,
    Companion.ram => _CompanionSprite.ram,
    Companion.elephant => _CompanionSprite.elephant,
    Companion.foals => _CompanionSprite.foal,
    Companion.serpents => _CompanionSprite.blush,
  };
  _CompanionSprite get shelter => switch (this) {
    Companion.lion => _CompanionSprite.den,
    Companion.squirrel => _CompanionSprite.clockNest,
    Companion.magpie => _CompanionSprite.magpieNest,
    Companion.moth => _CompanionSprite.lamp,
    Companion.puppy => _CompanionSprite.house,
    Companion.kitten => _CompanionSprite.hat,
    Companion.owlet => _CompanionSprite.perch,
    Companion.eaglet => _CompanionSprite.nest,
    Companion.ram => _CompanionSprite.gate,
    Companion.elephant => _CompanionSprite.pavilion,
    Companion.foals => _CompanionSprite.carriage,
    Companion.serpents => _CompanionSprite.red,
  };
  _CompanionSprite get goal => switch (this) {
    Companion.magpie => _CompanionSprite.magpieNestFull,
    Companion.foals => _CompanionSprite.foalPair,
    Companion.serpents => _CompanionSprite.pair,
    _ => figure,
  };
}

class _CompanionGoal extends CustomPainter {
  const _CompanionGoal(this.sprite, this.sheet);
  final _CompanionSprite sprite;
  final ui.Image sheet;
  @override
  void paint(Canvas canvas, Size size) {
    sprite.draw(
      canvas,
      sheet,
      size.center(Offset.zero),
      math.min(
        size.width / sprite.fit(1).width,
        size.height / sprite.fit(1).height,
      ),
    );
  }

  @override
  bool shouldRepaint(_CompanionGoal old) =>
      old.sprite != sprite || old.sheet != sheet;
}

class _FoalProfile extends CustomClipper<Path> {
  const _FoalProfile(this.dark);
  final bool dark;

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    final edge = dark ? h : 0.0;
    return Path()
      ..moveTo(0, edge)
      ..lineTo(0, .72 * h)
      ..cubicTo(.18 * w, .69 * h, .04 * w, .50 * h, .26 * w, .535 * h)
      ..cubicTo(.47 * w, .58 * h, .45 * w, .30 * h, .73 * w, .47 * h)
      ..cubicTo(.91 * w, .57 * h, .89 * w, .36 * h, w, .31 * h)
      ..lineTo(w, edge)
      ..close();
  }

  @override
  bool shouldReclip(_FoalProfile oldClipper) => dark != oldClipper.dark;
}

void _drawSquirrel(Canvas canvas, {bool leaping = false}) {
  final ink = Paint()
    ..color = const Color(0xff4a2c25)
    ..strokeWidth = 3.6
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final paint = Paint();
  const fur = Color(0xffbc763e);
  const cream = Color(0xffffebbb);
  void draw(Path path, Color color) {
    canvas.drawPath(path, paint..color = color);
    canvas.drawPath(path, ink);
  }

  canvas.save();
  if (leaping) canvas.rotate(.24);
  draw(
    Path()
      ..moveTo(-11, 32)
      ..cubicTo(-58, 25, -52, -46, -22, -42)
      ..cubicTo(-3, -40, -5, -17, -19, -17)
      ..cubicTo(-35, -17, -29, 13, -8, 16)
      ..close(),
    fur,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-26, 17)
      ..quadraticBezierTo(-49, -23, -24, -33),
    ink..color = cream,
  );
  ink.color = const Color(0xff4a2c25);
  draw(
    Path()
      ..moveTo(-22, 25)
      ..cubicTo(-28, 5, 3, 2, 6, -22)
      ..lineTo(28, -10)
      ..cubicTo(23, 13, 7, 15, 4, 30)
      ..lineTo(14, 33)
      ..quadraticBezierTo(18, 40, 4, 40)
      ..lineTo(-14, 40)
      ..close(),
    fur,
  );
  for (final x in [0.0, 6.3, 12.6]) {
    canvas.drawPath(
      Path()
        ..moveTo(-18 + x, 21)
        ..cubicTo(-16 + x, 9, 5 + x, 4, 8 + x, -16),
      ink..color = cream,
    );
  }
  ink.color = const Color(0xff4a2c25);
  draw(
    Path()
      ..moveTo(5, -21)
      ..quadraticBezierTo(-6, -49, 14, -35)
      ..quadraticBezierTo(33, -43, 46, -20)
      ..quadraticBezierTo(32, -4, 10, -11)
      ..close(),
    fur,
  );
  canvas.drawCircle(const Offset(28, -25), 5, paint..color = ink.color);
  canvas.drawCircle(const Offset(29, -26), 1.6, paint..color = Colors.white);
  canvas.drawCircle(const Offset(44, -20), 3.8, paint..color = ink.color);
  draw(
    Path()
      ..moveTo(18, 0)
      ..lineTo(leaping ? 44 : 32, leaping ? -4 : 6)
      ..quadraticBezierTo(leaping ? 48 : 38, 14, 13, 10),
    cream,
  );
  canvas.restore();
}

void _drawClockNest(Canvas canvas) {
  final ink = Paint()
    ..color = const Color(0xff633a2d)
    ..strokeWidth = 4
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  final fill = Paint()..color = const Color(0xfff9c868);
  canvas.drawCircle(const Offset(0, -7), 36, fill);
  canvas.drawCircle(const Offset(0, -7), 36, ink);
  canvas.drawCircle(
    const Offset(0, -7),
    29,
    fill..color = const Color(0xff574666),
  );
  canvas.drawPath(
    Path()
      ..moveTo(0, -29)
      ..lineTo(0, -6)
      ..lineTo(17, -15),
    ink..color = const Color(0xffffdc85),
  );
  final nest = Path()
    ..moveTo(-45, 8)
    ..quadraticBezierTo(0, 20, 45, 8)
    ..quadraticBezierTo(37, 42, 0, 43)
    ..quadraticBezierTo(-37, 42, -45, 8)
    ..close();
  canvas.drawPath(nest, fill..color = const Color(0xffba7141));
  canvas.drawPath(nest, ink..color = const Color(0xff633a2d));
  for (final sign in [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(-44 * sign, 17)
        ..quadraticBezierTo(-18 * sign, 26, 22 * sign, 33),
      ink,
    );
  }
}
