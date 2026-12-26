import 'dart:math' as math;

import 'package:flutter/widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    final (:x, :y, :tail) = placement;
    final anchor = Offset(x * pitch, y * pitch);
    final hasActions = actions.isNotEmpty;
    final insets = hasActions
        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
        : const EdgeInsets.fromLTRB(10, 7, 11, 8);
    final text = Text(
      explanation,
      textAlign: hasActions ? TextAlign.center : TextAlign.start,
      textWidthBasis: TextWidthBasis.longestLine,
      style: labelType.copyWith(
        fontSize: hasActions ? 16 : BoardStyle.hintTypeSize,
        height: 1.22,
        letterSpacing: 0,
      ),
    );
    final message = leading == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              leading!,
              Flexible(child: text),
            ],
          );
    return IgnorePointer(
      ignoring: !hasActions,
      child: CustomSingleChildLayout(
        delegate: _HintPosition(
          anchor,
          tail,
          hasActions: hasActions,
          centerTail: centerTail,
        ),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: CustomPaint(
            key: bubbleKey,
            painter: _HintOutline(tail),
            child: Padding(
              padding:
                  insets +
                  EdgeInsets.fromLTRB(
                    tail == HintTail.left ? BoardStyle.hintTail : 0,
                    tail == HintTail.top ? BoardStyle.hintTail : 0,
                    tail == HintTail.right ? BoardStyle.hintTail : 0,
                    tail == HintTail.bottom ? BoardStyle.hintTail : 0,
                  ),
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
  const _HintPosition(
    this.anchor,
    this.tail, {
    required this.hasActions,
    required this.centerTail,
  });

  final bool hasActions;
  final bool centerTail;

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
      _ when hasActions => board.width - BoardStyle.hintMargin * 2,
      _ => board.width * .63,
    };
    final maxWidth = hasActions ? 280.0 : BoardStyle.hintWidth;
    return BoxConstraints(
      maxWidth: math.max(0, math.min(span, maxWidth)),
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
    return Offset(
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
  }

  @override
  bool shouldRelayout(_HintPosition oldDelegate) =>
      anchor != oldDelegate.anchor ||
      tail != oldDelegate.tail ||
      hasActions != oldDelegate.hasActions ||
      centerTail != oldDelegate.centerTail;
}

class _HintOutline extends CustomPainter {
  const _HintOutline(this.tail);

  final HintTail tail;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Rect.fromLTRB(
      tail == HintTail.left ? BoardStyle.hintTail : .6,
      tail == HintTail.top ? BoardStyle.hintTail : .6,
      size.width - (tail == HintTail.right ? BoardStyle.hintTail : 2),
      size.height - (tail == HintTail.bottom ? BoardStyle.hintTail : 2),
    );
    final outline = Path()
      ..addPolygon([
        body.topLeft,
        if (tail == HintTail.top) ...[
          body.topCenter - const Offset(5, 0),
          Offset(body.center.dx, .6),
          body.topCenter + const Offset(5, 0),
        ],
        body.topRight,
        if (tail == HintTail.right) ...[
          body.centerRight - const Offset(0, 5),
          Offset(size.width - 2, body.center.dy),
          body.centerRight + const Offset(0, 5),
        ],
        body.bottomRight,
        if (tail == HintTail.bottom) ...[
          body.bottomCenter + const Offset(5, 0),
          Offset(body.center.dx, size.height - 2),
          body.bottomCenter - const Offset(5, 0),
        ],
        body.bottomLeft,
        if (tail == HintTail.left) ...[
          body.centerLeft + const Offset(0, 5),
          Offset(.6, body.center.dy),
          body.centerLeft - const Offset(0, 5),
        ],
      ], true);
    canvas.drawPath(
      outline.shift(const Offset(1.5, 1.5)),
      Paint()..color = const Color(0xFFC3B292),
    );
    canvas.drawPath(outline, Paint()..color = paper);
    canvas.drawPath(
      outline,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_HintOutline oldDelegate) => tail != oldDelegate.tail;
}
