part of 'element_page.dart';

class _OrchardMark extends CustomPainter {
  const _OrchardMark(this.tile);

  final ElementTile tile;
  static const outline = Color(0xff543728);
  static const copper = Color(0xffbf724b);
  static const glint = Color(0xffffd29a);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide);
    if (tile.isCopper) {
      canvas.translate(-.055, .105);
      canvas.scale(.84);
    }
    final brush = Paint();
    final pen = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = .036
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void fill(Path shape, Color colour) {
      canvas.drawPath(shape, brush..color = colour);
      canvas.drawPath(shape, pen);
    }

    switch (tile) {
      case ElementTile.copperOre:
        fill(
          Path()
            ..moveTo(-.41, .14)
            ..lineTo(-.32, -.16)
            ..lineTo(-.13, -.32)
            ..lineTo(.03, -.25)
            ..lineTo(.19, -.31)
            ..lineTo(.37, -.10)
            ..lineTo(.43, .14)
            ..lineTo(.22, .32)
            ..lineTo(-.18, .31)
            ..close(),
          const Color(0xff926846),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.33, .10)
            ..lineTo(-.12, -.10)
            ..lineTo(.02, -.02)
            ..lineTo(.20, -.21)
            ..moveTo(-.11, -.10)
            ..lineTo(-.01, .20),
          pen
            ..color = glint
            ..strokeWidth = .065,
        );
      case ElementTile.moltenCopper:
        fill(
          Path()
            ..moveTo(-.46, .17)
            ..quadraticBezierTo(-.48, .02, -.27, -.03)
            ..quadraticBezierTo(-.27, -.16, -.08, -.16)
            ..cubicTo(.04, -.17, .08, -.03, .20, -.06)
            ..cubicTo(.42, -.09, .51, .09, .39, .22)
            ..cubicTo(.24, .32, .08, .25, -.02, .30)
            ..quadraticBezierTo(-.37, .37, -.46, .17)
            ..close(),
          const Color(0xffe78d44),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.30, .11)
            ..quadraticBezierTo(-.17, .02, -.04, .06)
            ..moveTo(.18, .14)
            ..lineTo(.28, .12),
          pen
            ..color = const Color(0xffffe0a0)
            ..strokeWidth = .05,
        );
      case ElementTile.copperIngot:
        fill(
          Path()
            ..moveTo(-.41, .20)
            ..lineTo(-.32, -.11)
            ..lineTo(-.09, -.27)
            ..lineTo(.35, -.22)
            ..lineTo(.43, .06)
            ..lineTo(.17, .25)
            ..close(),
          copper,
        );
        fill(
          Path()
            ..moveTo(-.32, -.11)
            ..lineTo(-.09, -.27)
            ..lineTo(.35, -.22)
            ..lineTo(.13, -.06)
            ..close(),
          glint,
        );
        canvas.drawLine(const Offset(.13, -.06), const Offset(.17, .25), pen);
      case ElementTile.empress:
        fill(
          Path()
            ..moveTo(-.05, -.24)
            ..cubicTo(.12, -.30, .15, -.12, .21, -.03)
            ..cubicTo(.29, .08, .40, .19, .30, .34)
            ..cubicTo(.20, .50, -.15, .50, -.30, .35)
            ..cubicTo(-.43, .21, -.31, .04, -.22, -.06)
            ..cubicTo(-.14, -.15, -.15, -.22, -.05, -.24)
            ..close(),
          const Color(0xffe3ad43),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-.19, .17)
            ..quadraticBezierTo(-.22, .23, -.16, .28),
          pen
            ..color = const Color(0xffffdc85)
            ..strokeWidth = .055,
        );
        pen
          ..color = outline
          ..strokeWidth = .043;
        canvas.drawPath(
          Path()
            ..moveTo(-.015, -.21)
            ..quadraticBezierTo(-.02, -.36, .09, -.47),
          pen,
        );
        fill(
          Path()
            ..moveTo(.025, -.32)
            ..quadraticBezierTo(.10, -.52, .38, -.43)
            ..quadraticBezierTo(.28, -.20, .025, -.32)
            ..close(),
          const Color(0xff628453),
        );
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_OrchardMark old) => old.tile != tile;
}

enum _Fastening { roots, press }

class _OrchardFastening extends CustomPainter {
  const _OrchardFastening(this.kind);
  final _Fastening kind;

  static _OrchardFastening? forCell(
    int cell,
    Set<int> roots,
    Set<int> presses,
  ) {
    if (roots.contains(cell)) return const _OrchardFastening(_Fastening.roots);
    if (presses.contains(cell)) {
      return const _OrchardFastening(_Fastening.press);
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width, size.height);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (kind == _Fastening.roots) {
      final roots = Path()
        ..moveTo(.40, .67)
        ..quadraticBezierTo(.44, .77, .51, .80)
        ..quadraticBezierTo(.43, .85, .28, .89)
        ..lineTo(.17, .87)
        ..moveTo(.40, .85)
        ..lineTo(.36, .93)
        ..moveTo(.50, .80)
        ..quadraticBezierTo(.63, .84, .74, .91)
        ..lineTo(.84, .89)
        ..moveTo(.68, .87)
        ..lineTo(.68, .94)
        ..moveTo(.50, .80)
        ..lineTo(.51, .93);
      canvas.drawPath(
        roots,
        pen
          ..color = const Color(0xfff5e5c3)
          ..strokeWidth = .068,
      );
      canvas.drawPath(
        roots,
        pen
          ..color = const Color(0xff704628)
          ..strokeWidth = .035,
      );
    } else {
      for (final y in [.20, .80]) {
        for (final x in [.21, .79]) {
          final jaw = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: .19, height: .095),
            const Radius.circular(.025),
          );
          canvas.drawRRect(jaw, Paint()..color = const Color(0xffc7965e));
          canvas.drawRRect(
            jaw,
            pen
              ..color = const Color(0xff66462b)
              ..strokeWidth = .025,
          );
          canvas.drawCircle(
            Offset(x, y),
            .021,
            Paint()..color = const Color(0xff58423c),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_OrchardFastening old) => old.kind != kind;
}

class _CopperStages extends StatelessWidget {
  const _CopperStages(this.artwork);
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tile in [
          ElementTile.copperOre,
          ElementTile.moltenCopper,
          ElementTile.copperIngot,
          ElementTile.coin,
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(
                  dimension: 36,
                  child: ElementGlyph(tile, artwork),
                ),
                Text(
                  elementName(s, tile, DeckTradition.of(context)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
