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
  static const _paper = Color(0xFFF5E4BB);
  static const _outline = Color(0xFF61452F);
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
        final corners = BorderRadius.circular(box.maxWidth * .028);
        final artCorners = BorderRadius.circular(inset / 2);
        final outline = Border.all(color: _outline, width: box.maxWidth * .009);
        final caption = displayType(15)
            .copyWith(color: _ink, fontWeight: FontWeight.w700);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _paper,
            border: outline,
            borderRadius: corners,
            boxShadow: const [
              BoxShadow(color: Color(0x73463122), offset: Offset(2, 3)),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _band(
                  numeral,
                  box.maxHeight * .072,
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
                  box.maxHeight * .116,
                  caption,
                ),
              ],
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
              padding: const EdgeInsets.symmetric(horizontal: 3),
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
