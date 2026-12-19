import 'package:material_ui/material_ui.dart';

import 'visuals.dart';

class TarotCardFace extends StatelessWidget {
  const TarotCardFace({
    required this.title,
    required this.illustration,
    this.numeral = '',
    super.key,
  });

  static const aspectRatio = 70 / 120;
  static const _paper = Color(0xFFFFEED4);
  static const _outline = Color(0xFF935225);
  static const _ink = Color(0xFF543620);

  final String? title;
  final Widget illustration;
  final String numeral;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio,
    child: LayoutBuilder(
      builder: (context, box) {
        final inset = box.maxWidth * .045;
        final corners = BorderRadius.circular(box.maxWidth * .071);
        final artCorners = BorderRadius.circular(inset / 2);
        final outline = Border.all(color: _outline, width: box.maxWidth * .005);
        final caption = displayType(15).copyWith(color: _ink);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _paper,
            border: outline,
            borderRadius: corners,
            boxShadow: const [
              BoxShadow(color: Color(0x73463122), offset: Offset(2, 3)),
            ],
          ),
          child: CustomPaint(
            painter: _EngravedBorder(numeral.isEmpty),
            child: Padding(
              padding: EdgeInsets.all(inset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _band(
                    numeral,
                    box.maxHeight * .065,
                    caption,
                    announce: title == null,
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: artCorners,
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          border: outline,
                          borderRadius: artCorners,
                        ),
                        child: illustration,
                      ),
                    ),
                  ),
                  _band(
                    title?.toUpperCase() ?? '',
                    box.maxHeight * .088,
                    caption,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _band(
    String text,
    double height,
    TextStyle style, {
    bool announce = true,
  }) => SizedBox(
    height: height,
    child: text.isEmpty
        ? null
        : Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: height * 1.04),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ExcludeSemantics(
                  excluding: !announce,
                  child: Text(text, style: style),
                ),
              ),
            ),
          ),
  );
}

class _EngravedBorder extends CustomPainter {
  const _EngravedBorder(this.star);

  final bool star;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 350;
    final height = size.height / scale;
    final ink = Paint()
      ..color = const Color(0xFFB56C29)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.scale(scale);
    canvas.drawRRect(
      RRect.fromLTRBR(8, 8, 342, height - 8, const Radius.circular(19)),
      ink,
    );
    if (star) {
      canvas.drawPath(
        Path()
          ..moveTo(175, 13)
          ..lineTo(178, 31)
          ..lineTo(192, 34)
          ..lineTo(178, 37)
          ..lineTo(175, 51)
          ..lineTo(172, 37)
          ..lineTo(158, 34)
          ..lineTo(172, 31)
          ..close(),
        ink..style = PaintingStyle.fill,
      );
    }
    for (final mirror in [false, true]) {
      canvas.save();
      if (mirror) {
        canvas.translate(350, 0);
        canvas.scale(-1, 1);
      }
      for (final bottom in [false, true]) {
        canvas.save();
        if (bottom) {
          canvas.translate(0, height);
          canvas.scale(1, -1);
        }
        ink.style = PaintingStyle.stroke;
        canvas.drawPath(
          Path()
            ..moveTo(19, 52)
            ..quadraticBezierTo(28, 24, 65, 19),
          ink,
        );
        for (var i = 0; i < 3; i++) {
          canvas.save();
          canvas.translate(24 + i * 10.0, 40 - i * 7.0);
          canvas.rotate(.28 * i);
          canvas.drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(-9, -6, -3, -17)
              ..quadraticBezierTo(3, -10, 0, 0)
              ..moveTo(0, 0)
              ..quadraticBezierTo(7, -4, 17, 1)
              ..quadraticBezierTo(8, 6, 0, 0),
            ink..style = PaintingStyle.fill,
          );
          canvas.restore();
        }
        canvas.restore();
      }
      canvas.drawPath(
        Path()
          ..moveTo(51, 55)
          ..quadraticBezierTo(88, 21, 142, 20),
        ink..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EngravedBorder oldDelegate) => star != oldDelegate.star;
}
