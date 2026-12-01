import 'package:material_ui/material_ui.dart';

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
    final controls = Row(
      spacing: 6,
      children: [
        Expanded(
          child: titleContent == null
              ? StoryPlaque(title: title, titleSize: 29, leading: titleLeading)
              : Semantics(header: true, child: titleContent),
        ),
        DialogCloseButton(enabled: closeEnabled),
      ],
    );
    final heading = illustratedHeader?.call(controls) ?? controls;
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
        content: DefaultTextStyle.merge(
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
    return IconButton(
      tooltip: label,
      onPressed: close,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        foregroundColor: washIndigo,
      ),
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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 358),
    child: StoryPaper(
      padding: const EdgeInsets.all(BoardStyle.trayInset),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/art/board-grid-ink.webp'),
            scale: 2,
            fit: BoxFit.fill,
            centerSlice: Rect.fromLTRB(8, 8, 350.5, 426.5),
          ),
        ),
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 13,
                              children: [if (!pinHeader) ?header, content],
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
  );
}

class PaperTabs extends StatelessWidget {
  const PaperTabs({
    required this.tabs,
    this.scrollable = false,
    this.onTap,
    super.key,
  });
  final List<Widget> tabs;
  final bool scrollable;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) => TabBar(
    isScrollable: scrollable,
    tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
    labelPadding: const EdgeInsets.symmetric(horizontal: 10),
    labelStyle: boardValueType(16),
    labelColor: washIndigo,
    unselectedLabelColor: mutedInk,
    dividerColor: rule,
    dividerHeight: .7,
    indicatorSize: TabBarIndicatorSize.tab,
    indicator: const BoxDecoration(
      color: celadonWash,
      border: Border(bottom: BorderSide(color: washIndigo, width: 2)),
    ),
    onTap: onTap,
    tabs: tabs,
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
    final (background, foreground, border) = switch (kind) {
      DialogActionKind.primary => (washIndigo, ricePaper, washIndigo),
      DialogActionKind.secondary => (ricePaper, ink, rule),
      DialogActionKind.destructive => (
        const Color(0xFF934735),
        ricePaper,
        const Color(0xFF804333),
      ),
    };
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: BorderSide(color: border, width: 1),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(9)),
        ),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: boardValueType(16),
        elevation: 0,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
