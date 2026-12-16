import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'fool/chapter_painting.dart';
import 'illustrated_chrome.dart';
import 'visuals.dart';

class HomeTitle extends StatelessWidget {
  const HomeTitle({required this.title, super.key});

  static const size = Size(360, 160);
  static const plaqueTop = 52 / 360;
  final String title;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: size.aspectRatio,
    child: FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                'assets/art/home-title.svg',
                excludeFromSemantics: true,
              ),
            ),
            const Positioned(
              left: 151,
              top: 22,
              width: 58,
              height: 58,
              child: ChapterMedallion(
                chapter: ChapterPainting.fool,
                child: CustomPaint(painter: _HomeStar()),
              ),
            ),
            Positioned(
              left: 39,
              right: 39,
              top: 82,
              height: 55,
              child: Semantics(
                header: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: headingType(50, color: ChapterPainting.fool.ink)
                        .copyWith(
                          height: 1,
                          letterSpacing: -.9,
                          shadows: const [
                            Shadow(
                              color: Color(0xA1CF8D70),
                              offset: Offset(0, 1),
                            ),
                            Shadow(
                              color: Color(0x2AAC573A),
                              offset: Offset(0, 3),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HomeStar extends CustomPainter {
  const _HomeStar();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .39;
    final points = [
      for (var i = 0; i < 8; i++)
        center +
            Offset.fromDirection(
              i * math.pi / 4,
              i.isEven ? radius : radius * .32,
            ),
    ];
    final pen = Paint();
    for (var i = 0; i < 8; i++) {
      canvas.drawPath(
        Path()..addPolygon([center, points[i], points[(i + 1) % 8]], true),
        pen..color = i.isEven ? Colors.white : ChapterPainting.fool.tint,
      );
    }
  }

  @override
  bool shouldRepaint(_HomeStar oldDelegate) => false;
}
