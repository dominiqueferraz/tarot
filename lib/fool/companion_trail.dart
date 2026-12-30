part of 'element_page.dart';

class _CompanionTrail extends CustomPainter {
  _CompanionTrail(
    this.sheet,
    this.motionSheet,
    this.chapter,
    this.pitch,
    this.home,
    this.points,
    this.run, {
    required this.canEnter,
    required this.animal,
    required this.reverse,
    required this.persistent,
    required this.selected,
    required this.paintBase,
  }) : super(repaint: run);
  final ui.Image sheet;
  final ui.Image motionSheet;
  final ChapterPalette chapter;
  final double pitch;
  final Offset home;
  final List<Offset> points;
  final Animation<double>? run;
  final Companion animal;
  final bool reverse;
  final bool canEnter;
  final bool persistent;
  final bool selected, paintBase;

  static const _welcome = 1500;
  static const _trumpet = 440;
  static const walkOut = Interval(.38, 1);

  static int _walk(int steps) => math.min(2600, steps * 340);
  static Duration duration(
    int steps,
    bool arriving,
    Companion animal, {
    bool leaving = false,
  }) => Duration(
    milliseconds:
        _walk(steps) +
        (arriving ? _welcome : 0) +
        (!leaving && animal == Companion.elephant ? _trumpet : 0),
  );

  static Animation<double> traceOpacity(
    Animation<double> run,
    int step,
    int steps,
    bool arriving,
    Companion animal,
  ) {
    final total = duration(steps, arriving, animal).inMilliseconds;
    final passed = math.min(step + .15, steps.toDouble());
    final cutoff = passed / steps * _walk(steps) / total;
    return ReverseAnimation(run.drive(CurveTween(curve: Threshold(cutoff))));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final swapped = animal == Companion.serpents && reverse;
    final houseScale = pitch * .008 * BoardStyle.iconScale;
    final inside = points.isEmpty;
    final leaving = !inside && points.first == home;
    final steps = inside ? 0 : points.length - 1;
    final arriving = !inside && points.last == home && run != null;
    final total = duration(
      steps,
      arriving,
      animal,
      leaving: leaving,
    ).inMilliseconds;
    final walk = _walk(steps);
    final t = run?.value ?? 0;
    final elapsed = (leaving ? walkOut.transform(t) : t) * total;
    final progress = steps == 0
        ? 0.0
        : (elapsed / walk).clamp(0.0, 1.0) * steps;
    final trumpet = !leaving && animal == Companion.elephant && run != null;
    final pause = trumpet ? _trumpet : 0;
    final pulse = trumpet ? ((elapsed - walk) / _trumpet).clamp(0.0, 1.0) : 0.0;
    final welcome = ((elapsed - walk - pause) / _welcome).clamp(0.0, 1.0);
    final enter = !arriving
        ? 0.0
        : trumpet
        ? (welcome * 5).clamp(0.0, 1.0)
        : (progress - steps + 1).clamp(0.0, 1.0);
    final exit = leaving ? (1 - progress).clamp(0.0, 1.0) : 0.0;

    if (run == null && paintBase) {
      for (final cell in {home, if (!inside) points.first}) {
        canvas.drawRect(
          Rect.fromCenter(center: cell, width: pitch - 2, height: pitch - 2),
          Paint()..color = Colors.white,
        );
      }
    }
    if (selected) {
      canvas.drawCircle(
        points.first,
        pitch * .46,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    if (canEnter || !inside && points.last == home && run == null) {
      canvas.drawCircle(home, pitch * .49, Paint()..color = paleGold);
    }
    canvas.save();
    final vanish = persistent
        ? 0.0
        : const Interval(.56, 1, curve: Curves.easeInOut).transform(welcome);
    if (vanish > 0) {
      canvas.saveLayer(
        Rect.fromCircle(center: home, radius: pitch * .6),
        Paint()..color = Colors.white.withValues(alpha: 1 - vanish),
      );
    }
    canvas.translate(home.dx, home.dy - pitch * .14 * vanish);
    canvas.scale(houseScale * (1 - .85 * vanish));
    final occupied = inside || enter > .65 || leaving && exit > .72;
    final bounce = math.sin(welcome * math.pi);
    canvas.scale(1 + .08 * bounce);
    if (occupied && animal == Companion.puppy) {
      _CompanionSprite.occupiedHouse.draw(canvas, sheet, Offset.zero, 92);
    } else if (occupied && animal == Companion.magpie) {
      _CompanionSprite.magpieNestFull.draw(canvas, sheet, Offset.zero, 92);
    } else if (occupied && animal == Companion.lion) {
      animal.shelter.draw(canvas, sheet, Offset.zero, 98);
      animal.figure.draw(canvas, sheet, const Offset(0, 15), 66);
    } else if (occupied && animal == Companion.serpents) {
      _CompanionSprite.pair.draw(canvas, sheet, Offset.zero, 92);
    } else {
      final shelter = swapped ? animal.figure : animal.shelter;
      if (occupied) {
        shelter.draw(canvas, sheet, const Offset(0, 15), 68);
        animal.figure.draw(canvas, sheet, const Offset(0, -23), 50);
      } else {
        shelter.draw(canvas, sheet, Offset.zero, 92);
      }
    }
    if (vanish > 0) canvas.restore();
    canvas.restore();
    if (inside) return;
    if (pulse > 0 && pulse < 1) {
      canvas.drawCircle(
        points.last,
        pitch * (.26 + .95 * pulse),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = const Color(0xffffb138)
              .withValues(alpha: math.sin(pulse * math.pi)),
      );
    }
    if (arriving && enter >= 1) {
      final pop = math.sin(welcome * math.pi);
      TrailArt.life.paintAt(
        canvas,
        chapter,
        home + Offset(0, -pitch * (.37 + .46 * welcome)),
        pitch * .46 * pop,
      );
      return;
    }
    final pose = animal.movingPose(progress, steps, red: swapped);
    var position = points.first;
    var left = false;
    for (var i = 1; i <= steps; i++) {
      final a = points[i - 1], b = points[i];
      if (progress >= i - 1) {
        position = Offset.lerp(a, b, (progress - i + 1).clamp(0, 1))!;
        if (a.dx != b.dx) left = b.dx < a.dx;
        if (progress < i && pose != null && pose.sway != 0) {
          final direction = b - a;
          position += Offset(-direction.dy, direction.dx) * pose.sway;
        }
      }
      if (progress < i) {
        canvas.save();
        canvas.translate((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
        canvas.rotate((b - a).direction + math.pi / 2);
        canvas.scale(pitch / 100);
        if (animal == Companion.puppy || animal == Companion.kitten) {
          _paw(canvas, chapter);
        } else {
          canvas.drawCircle(Offset.zero, 6, Paint()..color = chapter.accent);
        }
        canvas.restore();
      }
    }
    final lift = pose?.lift ?? 0.0;
    if (pose != null && lift > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: position.translate(0, pitch * .34),
          width: pitch * (.51 - lift) * BoardStyle.iconScale,
          height: pitch * .07 * BoardStyle.iconScale,
        ),
        Paint()..color = chapter.ink.withValues(alpha: .16 - lift * .45),
      );
    }
    final tuck = Curves.easeIn.transform(leaving ? exit : enter);
    final scale = pitch * .0085 * BoardStyle.iconScale * (1 - .72 * tuck);
    canvas.save();
    canvas.translate(
      position.dx - houseScale * 6 * tuck,
      position.dy + houseScale * 18 * tuck - pitch * lift,
    );
    canvas.scale(left && pose != null ? -scale : scale, scale);
    final trumpetLift = math.sin(pulse * math.pi);
    canvas.rotate((pose?.tilt ?? 0) - .19 * trumpetLift);
    canvas.scale(1 + .08 * trumpetLift);
    if (tuck > .5) {
      canvas.saveLayer(
        const Rect.fromLTWH(-50, -50, 100, 100),
        Paint()..color = Colors.white.withValues(alpha: 2 * (1 - tuck)),
      );
    }
    final sprite = swapped ? animal.shelter : animal.figure;
    if (pose != null) {
      sprite.drawMotion(canvas, motionSheet, pose.frame);
    } else {
      sprite.draw(canvas, sheet, Offset.zero, 90);
    }
    if (tuck > .5) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CompanionTrail old) =>
      old.sheet != sheet ||
      old.motionSheet != motionSheet ||
      old.animal != animal ||
      old.reverse != reverse ||
      old.persistent != persistent ||
      old.selected != selected ||
      old.paintBase != paintBase ||
      old.canEnter != canEnter ||
      old.chapter != chapter ||
      old.pitch != pitch ||
      old.home != home ||
      old.run != run ||
      !listEquals(old.points, points);
}

class _ProtectionHalo extends CustomPainter {
  const _ProtectionHalo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    const center = Offset(50, 50);
    canvas.drawCircle(
      center,
      52,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x00FFED97),
            Color(0x18FFF5C2),
            Color(0xA8FFDA59),
            Color(0x00FFE896),
          ],
          stops: [0, .68, .87, 1],
        ).createShader(const Rect.fromLTWH(-2, -2, 104, 104)),
    );
    final ring = Paint()..style = PaintingStyle.stroke;
    canvas.drawCircle(
      center,
      46,
      ring
        ..color = gold
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      center,
      46,
      ring
        ..color = const Color(0xFFFFFBD3)
        ..strokeWidth = 2,
    );
    final glint = Path()
      ..moveTo(0, -11)
      ..quadraticBezierTo(1, -1, 8, 0)
      ..quadraticBezierTo(1, 1, 0, 11)
      ..quadraticBezierTo(-1, 1, -8, 0)
      ..quadraticBezierTo(-1, -1, 0, -11)
      ..close();
    for (final (x, y, scale) in [
      (82.0, 17.0, 1.0),
      (12.0, 24.0, .72),
      (86.0, 79.0, .68),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      canvas.drawPath(
        glint,
        ring
          ..color = gold
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(glint, Paint()..color = const Color(0xFFFFFBD3));
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ProtectionHalo oldDelegate) => false;
}

void _paw(Canvas c, ChapterPalette chapter) {
  c.drawCircle(Offset.zero, 13, Paint()..color = chapter.mist);
  final ink = Paint()..color = chapter.ink;
  c.drawOval(const Rect.fromLTWH(-6, -1, 12, 10), ink);
  for (final x in [-7.0, 0.0, 7.0]) {
    c.drawCircle(Offset(x, x == 0 ? -7 : -4), 2.6, ink);
  }
}

class _TeamPainter extends CustomPainter {
  _TeamPainter(
    this.image,
    this.pitch,
    this.center,
    this.deal,
    this.path,
    this.run,
  ) : super(repaint: run);
  final ui.Image image;
  final double pitch;
  final Offset Function(int) center;
  final ElementDeal deal;
  final List<int> path;
  final Animation<double>? run;

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * .055
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xffac782f);
    final carriage = center(deal.homeCell!);
    final brush = Paint()
      ..filterQuality = FilterQuality.medium
      ..blendMode = BlendMode.multiply;
    void foal(Offset at, bool dark, {bool step = false}) {
      final side = image.width / 2;
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(step ? side : 0, dark ? side : 0, side, side),
        Rect.fromCenter(
          center: at.translate(0, pitch * .025),
          width: pitch * BoardStyle.iconScale,
          height: pitch * BoardStyle.iconScale,
        ),
        brush,
      );
    }

    final moving = path.isNotEmpty && deal.isAnimal(path.first);
    for (final cell in deal.level.harnesses) {
      final at = center(cell);
      final delta = carriage - at;
      final ready =
          moving &&
          (path.last == cell || deal.canExtendEscort([...path, cell]));
      if (ready) canvas.drawCircle(at, pitch * .47, Paint()..color = paleGold);
      canvas.drawLine(at + delta * .29, at + delta * .61, gold);
      if (deal.harnessed[cell] case final dark?) {
        foal(at, dark);
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: at, width: pitch * .49, height: pitch * .59),
          gold,
        );
        canvas.drawCircle(
          at + Offset(0, pitch * .29),
          pitch * .062,
          Paint()..color = gold.color,
        );
      }
    }
    for (final cell in [?deal.animalCell, ?deal.secondFoal]) {
      final active = moving && path.first == cell;
      final dark = cell == deal.secondFoal || deal.partnerMoved;
      if (active && run == null) {
        canvas.drawCircle(center(cell), pitch * .46, gold);
      }
      if (!active || run == null || path.length < 2) {
        foal(center(cell), dark);
        continue;
      }
      final steps = path.length - 1;
      final arriving = deal.level.harnesses.contains(path.last);
      final duration = _CompanionTrail.duration(
        steps,
        arriving,
        Companion.foals,
      );
      final progress =
          (run!.value * duration.inMilliseconds / _CompanionTrail._walk(steps))
              .clamp(0.0, 1.0) *
          steps;
      final i = math.min(steps - 1, progress.floor());
      final pose = Companion.foals.movingPose(progress, steps);
      final at = Offset.lerp(
        center(path[i]),
        center(path[i + 1]),
        progress - i,
      )!;
      foal(
        at.translate(0, -pitch * (pose?.lift ?? 0)),
        dark,
        step: pose?.frame == 17,
      );
    }
  }

  @override
  bool shouldRepaint(_TeamPainter oldDelegate) => true;
}
