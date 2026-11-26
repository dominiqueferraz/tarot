import 'package:material_ui/material_ui.dart';

import 'visuals.dart';

class TarotCardFace extends StatelessWidget {
  const TarotCardFace({
    required this.title,
    required this.illustration,
    this.numeral = '',
    this.minimalist = false,
    super.key,
  });

  static const aspectRatio = 70 / 120;
  static const _paper = Color(0xFFF5E4BB);
  static const _outline = Color(0xFF61452F);
  static const _ink = Color(0xFF543620);

  final String? title;
  final Widget illustration;
  final String numeral;
  final bool minimalist;

  @override
  Widget build(BuildContext context) => minimalist
      ? _minimalistFace()
      : AspectRatio(
          aspectRatio: aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) {
              final inset = box.maxWidth * .045;
              final corners = BorderRadius.circular(box.maxWidth * .028);
              final artCorners = BorderRadius.circular(inset / 2);
              final outline = Border.all(
                color: _outline,
                width: box.maxWidth * .009,
              );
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

  Widget _minimalistFace() => AspectRatio(
    aspectRatio: aspectRatio,
    child: LayoutBuilder(
      builder: (context, box) => Container(
        decoration: BoxDecoration(
          color: parchment,
          border: Border.all(color: ink, width: 1.4),
          boxShadow: const [
            BoxShadow(color: Color(0xFFC4B595), offset: Offset(4, 5)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    illustration,
                    if (numeral.isNotEmpty) ...[
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFF7E2BB),
                              Color(0xFFF7E2BB),
                              Color(0x00F7E2BB),
                            ],
                            stops: [0, .075, .10],
                          ),
                        ),
                      ),
                      Positioned(
                        top: box.maxWidth * .055,
                        left: 0,
                        right: 0,
                        child: ExcludeSemantics(
                          excluding: title != null,
                          child: Text(
                            numeral,
                            textAlign: TextAlign.center,
                            textScaler: TextScaler.noScaling,
                            style: displayType(box.maxWidth * .085)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: ink),
            _band(
              title?.toUpperCase() ?? '',
              box.maxHeight * .145,
              displayType(15),
            ),
          ],
        ),
      ),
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
