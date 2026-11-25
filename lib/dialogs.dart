import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

class PaperDialog extends StatelessWidget {
  const PaperDialog({
    required this.title,
    required this.content,
    this.actions = const [],
    this.titleContent,
    this.closeEnabled = true,
    super.key,
  });

  final String title;
  final Widget? titleContent;
  final Widget content;
  final List<Widget> actions;
  final bool closeEnabled;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    child: DialogPanel(
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: titleContent ?? Text(title, style: displayType(30)),
                ),
              ),
            ),
          ),
          DialogCloseButton(enabled: closeEnabled),
        ],
      ),
      content: content,
      actions: actions,
    ),
  );
}

class DialogCloseButton extends StatelessWidget {
  const DialogCloseButton({this.enabled = true, super.key});

  final bool enabled;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: AppLocalizations.of(context)!.close,
    style: IconButton.styleFrom(
      foregroundColor: ink,
      fixedSize: const Size.square(48),
      shape: const RoundedRectangleBorder(),
    ),
    onPressed: enabled ? () => Navigator.of(context).maybePop() : null,
    icon: const Icon(Icons.close),
  );
}

class DialogPanel extends StatelessWidget {
  const DialogPanel({
    this.header,
    required this.content,
    required this.actions,
    super.key,
  });

  final Widget? header;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ?header,
            content,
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
  );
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
