import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../hint_bubble.dart';
import '../visuals.dart';
import 'puzzle_definition.dart';

class GuideHint extends StatelessWidget {
  const GuideHint({
    required this.placement,
    required this.pitch,
    required this.explanation,
    this.actions = const [],
    this.leading,
    this.centerTail = false,
    this.bubbleKey = const Key('fool-help-bubble'),
    super.key,
  });

  final bool centerTail;
  final Key bubbleKey;
  final HintPlacement placement;
  final double pitch;
  final String explanation;
  final Widget? leading;
  final List<Widget> actions;

  static HintPlacement clearPlacement(
    BuildContext context,
    Size board,
    double pitch,
    String text,
    Iterable<Offset> path,
    HintPlacement preferred,
    HintPlacement fallback, {
    required bool centerTail,
  }) {
    if (preferred == fallback) return preferred;
    final layout = _HintPosition(
      Offset(preferred.x, preferred.y) * pitch,
      preferred.tail,
      centerTail: centerTail,
    );
    final padding = layout.padding;
    final constraints = layout.getConstraintsForChild(
      BoxConstraints.tight(board),
    );
    final painter = TextPainter(
      text: TextSpan(text: text, style: HintBubble.textStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textWidthBasis: TextWidthBasis.longestLine,
    )..layout(maxWidth: constraints.deflate(padding).maxWidth);
    final size = constraints.constrain(padding.inflateSize(painter.size));
    painter.dispose();
    final bubble = layout.getPositionForChild(board, size) & size;
    return path.any(bubble.inflate(pitch * .15).contains)
        ? fallback
        : preferred;
  }

  @override
  Widget build(BuildContext context) {
    final (:x, :y, :tail) = placement;
    final anchor = Offset(x * pitch, y * pitch);
    final layout = _HintPosition(anchor, tail, centerTail: centerTail);
    final hasActions = actions.isNotEmpty;
    final text = Text(
      explanation,
      textAlign: TextAlign.start,
      textWidthBasis: TextWidthBasis.longestLine,
      style: HintBubble.textStyle,
    );
    final message = leading == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              leading!,
              Flexible(child: text),
            ],
          );
    return IgnorePointer(
      ignoring: !hasActions,
      child: CustomSingleChildLayout(
        delegate: layout,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: DecoratedBox(
            key: bubbleKey,
            decoration: HintBubble(layout.pointer),
            child: Padding(
              padding: layout.padding,
              child: !hasActions
                  ? message
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          message,
                          OverflowBar(
                            alignment: MainAxisAlignment.center,
                            overflowAlignment: OverflowBarAlignment.center,
                            spacing: 8,
                            overflowSpacing: 8,
                            children: [
                              for (final action in actions)
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minWidth: 64,
                                  ),
                                  child: action,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HintPosition extends SingleChildLayoutDelegate {
  _HintPosition(this.anchor, this.tail, {required this.centerTail})
    : pointer = HintAnchor(tail);
  final HintAnchor pointer;

  final bool centerTail;

  EdgeInsets get padding =>
      BoardStyle.hintPadding +
      EdgeInsets.fromLTRB(
        tail == HintTail.left ? BoardStyle.hintTail : 0,
        tail == HintTail.top ? BoardStyle.hintTail : 0,
        tail == HintTail.right ? BoardStyle.hintTail : 0,
        tail == HintTail.bottom ? BoardStyle.hintTail : 0,
      );

  final Offset anchor;
  final HintTail tail;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final board = constraints.biggest;
    final span = switch (tail) {
      HintTail.right => anchor.dx - BoardStyle.hintMargin,
      HintTail.left => board.width - anchor.dx - BoardStyle.hintMargin,
      _ when centerTail =>
        2 *
            (math.min(anchor.dx, board.width - anchor.dx) -
                BoardStyle.hintMargin),
      _ => board.width - BoardStyle.hintMargin * 2,
    };
    return BoxConstraints(
      maxWidth: math.max(0, math.min(span, BoardStyle.hintWidth)),
      maxHeight: math.max(0, board.height - BoardStyle.hintMargin * 2),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Offset(dx: x, dy: y) = anchor;
    final origin = switch (tail) {
      HintTail.top => Offset(x - childSize.width / 2, y),
      HintTail.right => Offset(x - childSize.width, y - childSize.height / 2),
      HintTail.left => Offset(x, y - childSize.height / 2),
      HintTail.bottom => Offset(x - childSize.width / 2, y - childSize.height),
    };
    final position = Offset(
      origin.dx.clamp(
        BoardStyle.hintMargin,
        math.max(
          BoardStyle.hintMargin,
          size.width - childSize.width - BoardStyle.hintMargin,
        ),
      ),
      origin.dy.clamp(
        BoardStyle.hintMargin,
        math.max(
          BoardStyle.hintMargin,
          size.height - childSize.height - BoardStyle.hintMargin,
        ),
      ),
    );
    pointer.align(anchor - position, childSize);
    return position;
  }

  @override
  bool shouldRelayout(_HintPosition oldDelegate) =>
      pointer != oldDelegate.pointer;
}
