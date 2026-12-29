import 'package:material_ui/material_ui.dart';

import 'fool/puzzle_definition.dart' show HintTail;
import 'visuals.dart';

class HintBubble extends Decoration {
  const HintBubble(this.anchor) : _tooltip = false;
  const HintBubble._tooltip(this.anchor) : _tooltip = true;
  final bool _tooltip;
  final HintAnchor anchor;
  HintTail get tail => anchor.tail;

  static Widget tooltip({
    required String message,
    required Widget child,
    bool tap = false,
  }) {
    final anchor = HintAnchor(HintTail.top);
    return Tooltip(
      message: message,
      triggerMode: tap ? TooltipTriggerMode.tap : null,
      excludeFromSemantics: tap,
      decoration: HintBubble._tooltip(anchor),
      padding:
          BoardStyle.hintPadding +
          const EdgeInsets.symmetric(vertical: BoardStyle.hintTail),
      positionDelegate: (context) {
        final origin = positionDependentBox(
          size: context.overlaySize,
          childSize: context.tooltipSize,
          target: context.target,
          verticalOffset: context.targetSize.height / 2,
          preferBelow: context.preferBelow,
        );
        anchor.tail = origin.dy > context.target.dy
            ? HintTail.top
            : HintTail.bottom;
        anchor.align(context.target - origin, context.tooltipSize);
        return origin;
      },
      child: child,
    );
  }

  static final textStyle = bodyType.copyWith(
    inherit: false,
    fontSize: 16,
    height: 1.35,
  );
  static final theme = TooltipThemeData(
    textStyle: textStyle,
    textAlign: TextAlign.start,
    padding: BoardStyle.hintPadding,
    constraints: const BoxConstraints(maxWidth: BoardStyle.hintWidth),
  );

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _HintPainter(this);
}

class HintAnchor {
  HintAnchor(this.tail);
  HintTail tail;
  Offset? _point;
  Offset? get point => _point;

  void align(Offset local, Size size) {
    double fit(double value, double span) =>
        span <= 16 ? span / 2 : value.clamp(8.0, span - 8);
    _point = Offset(fit(local.dx, size.width), fit(local.dy, size.height));
  }
}

class _HintPainter extends BoxPainter {
  _HintPainter(this.bubble);
  final HintBubble bubble;

  static const hintShadow = BoxShadow(
    color: Color(0xFFC3B292),
    offset: Offset(1.5, 1.5),
  );
  static const hintBorder = BorderSide(color: ink, width: 1.2);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size!;
    final tail = bubble.tail;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    final top = bubble._tooltip && tail == HintTail.bottom
        ? BoardStyle.hintTail
        : 0.0;
    final bottom = bubble._tooltip && tail == HintTail.top
        ? BoardStyle.hintTail
        : 0.0;
    final body = Rect.fromLTRB(
      tail == HintTail.left ? BoardStyle.hintTail : .6,
      tail == HintTail.top ? BoardStyle.hintTail : top + .6,
      size.width - (tail == HintTail.right ? BoardStyle.hintTail : 2),
      size.height -
          (tail == HintTail.bottom ? BoardStyle.hintTail : bottom + 2),
    );
    final point = bubble.anchor.point ?? body.center;
    final x = point.dx;
    final y = point.dy;
    final outline = Path()
      ..addPolygon([
        body.topLeft,
        if (tail == HintTail.top) ...[
          Offset(x, body.top) - const Offset(5, 0),
          Offset(x, .6),
          Offset(x, body.top) + const Offset(5, 0),
        ],
        body.topRight,
        if (tail == HintTail.right) ...[
          Offset(body.right, y) - const Offset(0, 5),
          Offset(size.width - 2, y),
          Offset(body.right, y) + const Offset(0, 5),
        ],
        body.bottomRight,
        if (tail == HintTail.bottom) ...[
          Offset(x, body.bottom) + const Offset(5, 0),
          Offset(x, size.height - 2),
          Offset(x, body.bottom) - const Offset(5, 0),
        ],
        body.bottomLeft,
        if (tail == HintTail.left) ...[
          Offset(body.left, y) + const Offset(0, 5),
          Offset(.6, y),
          Offset(body.left, y) - const Offset(0, 5),
        ],
      ], true);
    canvas.drawPath(
      outline.shift(hintShadow.offset),
      Paint()..color = hintShadow.color,
    );
    canvas.drawPath(outline, Paint()..color = paper);
    canvas.drawPath(
      outline,
      Paint()
        ..color = hintBorder.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = hintBorder.width,
    );
    canvas.restore();
  }
}
