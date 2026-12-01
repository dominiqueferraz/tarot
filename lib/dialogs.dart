import 'package:material_ui/material_ui.dart';

import 'display_card.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

class PaperDialog extends StatelessWidget {
  const PaperDialog({
    required this.title,
    required this.content,
    this.actions = const [],
    this.titleContent,
    this.titleLeading,
    this.headerExtra,
    this.illustratedHeader,
    this.closeEnabled = true,
    this.pinHeader = false,
    this.scrollContent = true,
    this.bodyHeight,
    super.key,
  }) : assert(scrollContent || pinHeader);

  final String title;
  final Widget? titleContent;
  final Widget? titleLeading;
  final Widget? headerExtra;
  final Widget Function(Widget controls)? illustratedHeader;
  final bool closeEnabled;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final minimalist = CardEditionScope.of(context).isAbstract;
    final controls = Row(
      spacing: 6,
      children: [
        Expanded(
          child: minimalist
              ? Semantics(
                  header: true,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: titleContent ?? Text(title, style: displayType(30)),
                  ),
                )
              : titleContent == null
              ? StoryPlaque(title: title, titleSize: 29, leading: titleLeading)
              : Semantics(header: true, child: titleContent),
        ),
        DialogCloseButton(enabled: closeEnabled),
      ],
    );
    final heading = minimalist
        ? controls
        : illustratedHeader?.call(controls) ?? controls;
    final extra = headerExtra;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(14),
      child: DialogPanel(
        pinHeader: pinHeader,
        scrollContent: scrollContent,
        bodyHeight: bodyHeight,
        header: extra == null
            ? heading
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 7,
                children: [heading, extra],
              ),
        content: minimalist
            ? content
            : DefaultTextStyle.merge(
                style: labelType.copyWith(
                  fontSize: 15,
                  height: 1.32,
                  letterSpacing: .15,
                ),
                child: content,
              ),
        actions: actions,
      ),
    );
  }
}

class DialogNote extends StatelessWidget {
  const DialogNote({required this.icon, required this.text, super.key});

  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (CardEditionScope.of(context).isAbstract) return Text(text);
    return StoryReadout(
      padding: const EdgeInsets.all(9),
      child: Row(
        spacing: 9,
        children: [
          StoryEmblem(diameter: 32, child: ExcludeSemantics(child: icon)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class DialogCloseButton extends StatelessWidget {
  const DialogCloseButton({this.enabled = true, this.onPressed, super.key});

  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final close = enabled
        ? onPressed ?? () => Navigator.of(context).maybePop()
        : null;
    final label = AppLocalizations.of(context)!.close;
    return CardEditionScope.of(context).isAbstract
        ? IconButton.outlined(
            tooltip: label,
            style: IconButton.styleFrom(
              foregroundColor: ink,
              fixedSize: const Size.square(48),
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: close,
            icon: const Icon(Icons.close),
          )
        : TrailButton(
            tooltip: label,
            onPressed: close,
            icon: const Icon(Icons.close),
          );
  }
}

class DialogPanel extends StatelessWidget {
  const DialogPanel({
    this.header,
    required this.content,
    required this.actions,
    this.pinHeader = false,
    this.scrollContent = true,
    this.bodyHeight,
    super.key,
  }) : assert(scrollContent || pinHeader);

  final Widget? header;
  final Widget content;
  final List<Widget> actions;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;

  @override
  Widget build(BuildContext context) => CardEditionScope.of(context).isAbstract
      ? _minimalistPanel()
      : ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 358),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF765137),
              border: Border.all(color: const Color(0xFFE5C37A), width: 1.3),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(color: Color(0xFF4C3528), offset: Offset(0, 5)),
                BoxShadow(
                  color: Color(0x990F231C),
                  blurRadius: 18,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: const _DialogCorners(),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: StoryPaper(
                  child: Material(
                    type: MaterialType.transparency,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 13,
                        children: [
                          if (pinHeader) ?header,
                          Flexible(
                            child: SizedBox(
                              height: bodyHeight,
                              child: !scrollContent
                                  ? content
                                  : SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        spacing: 13,
                                        children: [
                                          if (!pinHeader) ?header,
                                          content,
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                          if (actions.length == 1)
                            actions.single
                          else if (actions.isNotEmpty)
                            OverflowBar(
                              alignment: MainAxisAlignment.spaceBetween,
                              overflowAlignment: OverflowBarAlignment.end,
                              spacing: 8,
                              overflowSpacing: 8,
                              children: actions,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

  Widget _minimalistPanel() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 312),
    child: Material(
      color: paper,
      surfaceTintColor: Colors.transparent,
      shadowColor: ink.withValues(alpha: .35),
      elevation: 4,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: ink),
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: pinHeader
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  ?header,
                  Flexible(
                    child: SizedBox(
                      height: bodyHeight,
                      child: scrollContent
                          ? SingleChildScrollView(child: _minimalistBody())
                          : _minimalistBody(),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _minimalistBody(),
            ),
    ),
  );

  Widget _minimalistBody() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      if (!pinHeader) ?header,
      if (scrollContent) content else Flexible(child: content),
      if (actions.length == 1)
        actions.single
      else if (actions.isNotEmpty)
        OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowAlignment: OverflowBarAlignment.end,
          spacing: 8,
          overflowSpacing: 8,
          children: actions,
        ),
    ],
  );
}

class _DialogCorners extends CustomPainter {
  const _DialogCorners();

  @override
  void paint(Canvas canvas, Size size) {
    final trim = Paint()
      ..color = const Color(0xFFDCB66A)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final ornament = Paint()..color = const Color(0xFFDCB66A);
    for (final corner in <(double, double)>[(0, 0), (1, 0), (0, 1), (1, 1)]) {
      final (x, y) = corner;
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.scale(x == 0 ? 1 : -1, y == 0 ? 1 : -1);
      final scroll = Path()
        ..moveTo(5, 24)
        ..lineTo(5, 15)
        ..quadraticBezierTo(5, 5, 15, 5)
        ..lineTo(24, 5);
      canvas.drawPath(scroll, trim);
      canvas.drawCircle(const Offset(5, 27), 1.2, ornament);
      canvas.drawCircle(const Offset(27, 5), 1.2, ornament);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_DialogCorners oldDelegate) => false;
}

enum DialogActionKind { primary, secondary, destructive }

class DialogAction extends StatelessWidget {
  const DialogAction({
    required this.label,
    required this.onPressed,
    this.kind = DialogActionKind.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DialogActionKind kind;

  @override
  Widget build(BuildContext context) {
    if (CardEditionScope.of(context).isAbstract) return _minimalistAction();
    final (background, foreground, border) = switch (kind) {
      DialogActionKind.primary => (
        const Color(0xFFAA492F),
        paper,
        const Color(0xFFE4B56A),
      ),
      DialogActionKind.secondary => (
        const Color(0xFFF4DFAD),
        ink,
        const Color(0xFF947349),
      ),
      DialogActionKind.destructive => (
        const Color(0xFF852F26),
        paper,
        const Color(0xFFA96A47),
      ),
    };
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: BorderSide(color: border, width: 1.4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(9)),
        ),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: boardValueType(16),
        elevation: 2,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  Widget _minimalistAction() {
    final (background, foreground, side) = switch (kind) {
      DialogActionKind.primary => (ink, paper, null),
      DialogActionKind.secondary => (paper, ink, const BorderSide(color: ink)),
      DialogActionKind.destructive => (rust, paper, null),
    };
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: side,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: labelType.copyWith(fontSize: 14, letterSpacing: .2),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
