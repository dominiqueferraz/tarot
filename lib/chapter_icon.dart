import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'fool/chapter_painting.dart';

enum TrailArt {
  settings,
  home,
  cards,
  arcana,
  deck,
  help,
  life,
  spentLife,
  lock,
  star,
  emptyStar,
  close,
  next,
  previous,
  check,
  reset,
  helpIndex,
  moves,
  difficulty,
  forward,
  down,
  link;

  void paintAt(
    Canvas canvas,
    ChapterPalette palette,
    Offset center,
    double extent,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.translate(-extent / 2, -extent / 2);
    _ChapterIcon(this, palette).paint(canvas, Size.square(extent));
    canvas.restore();
  }
}

class PaintedIcon extends StatelessWidget {
  const PaintedIcon(
    this.art, {
    this.size = 24,
    this.chapter,
    this.enabled = true,
    super.key,
  });

  final TrailArt art;
  final double size;
  final ChapterPainting? chapter;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final icon = CustomPaint(
      size: Size.square(size),
      painter: _ChapterIcon(
        art,
        chapter ?? ChapterTheme.paletteOf(context) ?? ChapterPainting.fool,
      ),
    );
    return enabled ? icon : Opacity(opacity: .38, child: icon);
  }
}

class _ChapterIcon extends CustomPainter {
  const _ChapterIcon(this.art, this.chapter);

  final TrailArt art;
  final ChapterPalette chapter;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 32;
    canvas.translate(
      (size.width - 32 * scale) / 2,
      (size.height - 32 * scale) / 2,
    );
    canvas.scale(scale);
    final ink = chapter.ink;
    final rim = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void paper(Path shape, Color fill, {Color? fold, Color? edge}) {
      canvas.drawPath(shape, Paint()..color = fill);
      if (fold != null) {
        final bounds = shape.getBounds();
        canvas.save();
        canvas.clipPath(shape);
        canvas.drawPath(
          Path()..addPolygon([
            bounds.topRight,
            bounds.bottomRight,
            bounds.bottomLeft,
            Offset.lerp(bounds.topLeft, bounds.bottomRight, .48)!,
          ], true),
          Paint()..color = fold,
        );
        canvas.restore();
      }
      canvas.drawPath(shape, rim..color = edge ?? ink);
    }

    void ribbon(List<Offset> points) {
      paper(
        Path()..addPolygon(points, true),
        chapter.tint,
        fold: chapter.accent,
      );
    }

    switch (art) {
      case TrailArt.lock:
        canvas.drawPath(
          Path()
            ..moveTo(9, 14)
            ..lineTo(9, 10)
            ..arcToPoint(const Offset(23, 10), radius: const Radius.circular(7))
            ..lineTo(23, 14),
          rim..strokeWidth = 3,
        );
        paper(
          Path()..addRRect(
            RRect.fromLTRBR(4, 12, 28, 29, const Radius.circular(4)),
          ),
          chapter.tint,
          fold: Color.lerp(chapter.tint, chapter.accent, .45),
        );
        canvas.drawCircle(const Offset(16, 19), 2.6, Paint()..color = ink);
        canvas.drawLine(const Offset(16, 20), const Offset(16, 24), rim);
      case TrailArt.close:
        ribbon(const [
          Offset(4, 8),
          Offset(8, 4),
          Offset(28, 24),
          Offset(24, 28),
        ]);
        ribbon(const [
          Offset(24, 4),
          Offset(28, 8),
          Offset(8, 28),
          Offset(4, 24),
        ]);
      case TrailArt.check:
        ribbon(const [
          Offset(2, 17),
          Offset(6, 13),
          Offset(13, 19),
          Offset(26, 5),
          Offset(30, 9),
          Offset(13, 27),
        ]);
      case TrailArt.previous:
      case TrailArt.next:
        if (art == TrailArt.previous) {
          canvas.translate(32, 0);
          canvas.scale(-1, 1);
        }
        ribbon(const [
          Offset(9, 6),
          Offset(13, 3),
          Offset(26, 16),
          Offset(13, 29),
          Offset(9, 26),
          Offset(18, 16),
        ]);
      case TrailArt.forward:
      case TrailArt.down:
        if (art == TrailArt.down) {
          canvas.translate(32, 0);
          canvas.rotate(math.pi / 2);
        }
        ribbon(const [
          Offset(2, 13),
          Offset(19, 13),
          Offset(13, 7),
          Offset(17, 3),
          Offset(30, 16),
          Offset(17, 29),
          Offset(13, 25),
          Offset(19, 19),
          Offset(2, 19),
        ]);
      case TrailArt.helpIndex:
        for (final y in [6.0, 16.0, 26.0]) {
          paper(
            Path()..addRect(
              Rect.fromCenter(center: Offset(5, y), width: 5, height: 5),
            ),
            chapter.accent,
          );
          paper(
            Path()..addRect(
              Rect.fromCenter(center: Offset(20.5, y), width: 17, height: 4),
            ),
            chapter.tint,
            fold: chapter.accent,
          );
        }
      case TrailArt.reset:
        paper(
          Path()
            ..moveTo(10, 6)
            ..arcToPoint(
              const Offset(28, 16),
              radius: const Radius.circular(12),
            )
            ..arcToPoint(const Offset(4, 16), radius: const Radius.circular(12))
            ..lineTo(9, 16)
            ..arcToPoint(
              const Offset(23, 16),
              radius: const Radius.circular(7),
              clockwise: false,
            )
            ..arcToPoint(
              const Offset(13, 10),
              radius: const Radius.circular(7),
              clockwise: false,
            )
            ..lineTo(16, 13)
            ..lineTo(5, 13)
            ..lineTo(5, 2)
            ..close(),
          chapter.tint,
          fold: chapter.accent,
        );
      case TrailArt.moves:
        canvas.drawPath(
          Path()
            ..moveTo(6, 7)
            ..lineTo(6, 20)
            ..cubicTo(6, 28, 16, 28, 16, 20)
            ..lineTo(16, 12)
            ..cubicTo(16, 4, 26, 4, 26, 12)
            ..lineTo(26, 25),
          rim..strokeWidth = 3,
        );
        rim.strokeWidth = 2;
        for (final point in const [Offset(6, 6), Offset(26, 26)]) {
          paper(
            Path()..addOval(Rect.fromCircle(center: point, radius: 4.5)),
            Colors.white,
            fold: chapter.accent,
          );
        }
      case TrailArt.difficulty:
        ribbon(const [Offset(1, 26), Offset(10, 11), Offset(20, 26)]);
        ribbon(const [Offset(9, 26), Offset(20, 5), Offset(31, 26)]);
        canvas.drawPath(
          Path()
            ..moveTo(15.5, 15)
            ..lineTo(20, 6.5)
            ..lineTo(24.5, 15)
            ..lineTo(20, 13)
            ..close(),
          Paint()..color = Colors.white,
        );
      case TrailArt.link:
        canvas.translate(16, 16);
        canvas.rotate(-math.pi / 4);
        for (final dx in [-9.0, 9.0]) {
          final band = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(dx, 0), width: 18, height: 14),
            const Radius.circular(7),
          );
          paper(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRRect(band)
              ..addRRect(band.deflate(4)),
            chapter.tint,
            fold: chapter.accent,
          );
        }
        paper(
          Path()
            ..addRRect(RRect.fromLTRBR(-8, -2, 8, 2, const Radius.circular(2))),
          chapter.accent,
        );

      case TrailArt.home:
        final house = Path()
          ..moveTo(5.5, 14)
          ..lineTo(16, 5)
          ..lineTo(26.5, 14)
          ..lineTo(26.5, 27)
          ..quadraticBezierTo(26.5, 28.5, 25, 28.5)
          ..lineTo(7, 28.5)
          ..quadraticBezierTo(5.5, 28.5, 5.5, 27)
          ..close();
        paper(house, Colors.white, fold: chapter.tint);
        paper(
          Path()
            ..moveTo(2, 15)
            ..lineTo(16, 2.5)
            ..lineTo(30, 15)
            ..lineTo(27, 17)
            ..lineTo(16, 7.5)
            ..lineTo(5, 17)
            ..close(),
          chapter.accent,
          fold: ink,
        );
        canvas.drawPath(
          Path()
            ..moveTo(12.5, 28.5)
            ..lineTo(12.5, 21)
            ..arcToPoint(
              const Offset(19.5, 21),
              radius: const Radius.circular(3.5),
            )
            ..lineTo(19.5, 28.5)
            ..close(),
          Paint()..color = ink,
        );
        canvas.drawCircle(
          const Offset(16, 13),
          1.6,
          Paint()..color = chapter.accent,
        );
      case TrailArt.deck:
        final layer = Path()
          ..moveTo(2.4, 14.3)
          ..lineTo(12.6, 2.7)
          ..quadraticBezierTo(13.5, 1.7, 15.1, 2.3)
          ..lineTo(29, 7.7)
          ..quadraticBezierTo(30.8, 8.4, 29.6, 9.8)
          ..lineTo(19.4, 21.4)
          ..quadraticBezierTo(18.5, 22.4, 16.9, 21.8)
          ..lineTo(3, 16.4)
          ..quadraticBezierTo(1.2, 15.7, 2.4, 14.3)
          ..close();
        for (final depth in [8.0, 5.3, 2.6]) {
          paper(
            layer.shift(Offset(0, depth)),
            Colors.white,
            fold: chapter.tint,
          );
        }
        paper(layer, chapter.accent, fold: ink);
        canvas.drawPath(
          Path()
            ..moveTo(19, 5.7)
            ..quadraticBezierTo(17.1, 11.5, 23.6, 12)
            ..quadraticBezierTo(16.4, 12.4, 13, 18.3)
            ..quadraticBezierTo(14.9, 12.5, 8.4, 12)
            ..quadraticBezierTo(15.6, 11.6, 19, 5.7),
          Paint()..color = Colors.white,
        );
      case TrailArt.arcana:
      case TrailArt.cards:
      case TrailArt.help:
        final help = art == TrailArt.help;
        final card = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-8.5, -12, 17, 24),
              const Radius.circular(2.2),
            ),
          );
        if (art != TrailArt.arcana) {
          canvas.save();
          canvas.translate(11.8, 15.6);
          canvas.rotate(-.19);
          paper(
            card,
            chapter.tint,
            fold: Color.lerp(chapter.tint, chapter.accent, .44),
          );
          canvas.restore();
        }
        canvas.save();
        if (art == TrailArt.arcana) {
          canvas.translate(16, 16);
        } else {
          canvas.translate(20, 16.4);
          canvas.rotate(.16);
        }
        paper(card, Colors.white, fold: chapter.mist);
        if (help) {
          canvas.drawPath(
            Path()
              ..moveTo(-3.4, -3.2)
              ..cubicTo(-3.3, -8.1, 4.1, -8.1, 3.5, -3.1)
              ..cubicTo(3.2, -.7, 0, -.8, 0, 2.2),
            rim..strokeWidth = 2.3,
          );
          canvas.drawCircle(const Offset(0, 6.1), 1.45, Paint()..color = ink);
        } else {
          paper(
            Path()
              ..moveTo(0, -6.2)
              ..lineTo(4.3, 0)
              ..lineTo(0, 6.2)
              ..lineTo(-4.3, 0)
              ..close(),
            chapter.accent,
            fold: ink,
          );
        }
        canvas.restore();
      case TrailArt.life:
      case TrailArt.spentLife:
        final spent = art == TrailArt.spentLife;
        final heart = Path()
          ..moveTo(16, 28.5)
          ..cubicTo(13, 26, 2, 18.5, 2, 11.3)
          ..cubicTo(2, 3.2, 11.4, 1, 16, 8.2)
          ..cubicTo(20.6, 1, 30, 3.2, 30, 11.3)
          ..cubicTo(30, 18.5, 19, 26, 16, 28.5)
          ..close();
        paper(
          heart,
          spent ? Colors.white : const Color(0xFFD98C89),
          fold: spent ? chapter.mist : const Color(0xFFB96065),
          edge: spent ? chapter.accent : const Color(0xFF8C424B),
        );
        if (spent) {
          canvas.drawPath(
            Path()
              ..moveTo(16, 8)
              ..lineTo(12.5, 15)
              ..lineTo(18, 15.5)
              ..lineTo(14, 23),
            rim..strokeWidth = 2,
          );
        }
      case TrailArt.star:
      case TrailArt.emptyStar:
      case TrailArt.settings:
        final gear = art == TrailArt.settings;
        final empty = art == TrailArt.emptyStar;
        final sides = gear ? 32 : 10;
        final shape = Path()
          ..addPolygon([
            for (var i = 0; i < sides; i++)
              const Offset(16, 16) +
                  Offset.fromDirection(
                    (i - (gear ? .5 : 0)) * 2 * math.pi / sides - math.pi / 2,
                    gear ? (i % 4 < 2 ? 14 : 10.7) : (i.isEven ? 14.8 : 7.8),
                  ),
          ], true);
        paper(
          shape,
          empty
              ? Colors.white
              : gear
              ? chapter.tint
              : const Color(0xFFEAC6A0),
          fold: empty
              ? null
              : gear
              ? Color.lerp(chapter.tint, chapter.accent, .5)
              : const Color(0xFFD79664),
        );
        if (gear) {
          paper(
            Path()..addOval(
              Rect.fromCircle(center: const Offset(16, 16), radius: 4.5),
            ),
            Colors.white,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_ChapterIcon oldDelegate) =>
      art != oldDelegate.art || chapter != oldDelegate.chapter;
}
