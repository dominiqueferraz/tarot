import 'package:material_ui/material_ui.dart';

import 'fool/chapter_painting.dart';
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
    this.titlePin,
    this.singleLineTitle = false,
    this.headerExtra,
    this.illustratedHeader,
    this.showCloseButton = true,
    this.closeEnabled = true,
    this.pinHeader = false,
    this.scrollContent = true,
    this.bodyHeight,
    super.key,
  }) : assert(scrollContent || pinHeader);

  final String title;
  final Widget? titleContent;
  final Widget? titleLeading;
  final StagePin? titlePin;
  final bool singleLineTitle;
  final Widget? headerExtra;
  final Widget Function(Widget controls)? illustratedHeader;
  final bool showCloseButton;
  final bool closeEnabled;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    final overlap = (titlePin?.diameter ?? 0) / 2;
    final plaque = titleContent == null
        ? StoryPlaque(
            title: title,
            titleSize: 29,
            borderColor: chapter.accent,
            titleColor: chapter.ink,
            leading: titleLeading,
            singleLine: singleLineTitle,
            topPadding: titlePin == null ? 13 : overlap + 5,
          )
        : Semantics(header: true, child: titleContent);
    final controls = Row(
      spacing: 6,
      children: [
        Expanded(
          child: titlePin == null
              ? plaque
              : Stack(
                  fit: StackFit.passthrough,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: overlap),
                      child: plaque,
                    ),
                    Positioned(left: 20, top: 0, child: titlePin!),
                  ],
                ),
        ),
        if (showCloseButton)
          Padding(
            padding: EdgeInsets.only(top: overlap),
            child: DialogCloseButton(enabled: closeEnabled),
          ),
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
            color: chapter.ink,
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
    final chapter = ChapterTheme.of(context);
    final close = enabled
        ? onPressed ?? () => Navigator.of(context).maybePop()
        : null;
    final label = AppLocalizations.of(context)!.close;
    return IconButton(
      tooltip: label,
      onPressed: close,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(48),
        padding: EdgeInsets.zero,
        foregroundColor: chapter.ink,
        disabledForegroundColor: rule,
      ),
      icon: DecoratedBox(
        decoration: BoxDecoration(
          color: chapter.mist,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: enabled ? chapter.accent : rule, width: .9),
        ),
        child: SizedBox.square(
          dimension: 34,
          child: Center(
            child: PaintedIcon(TrailArt.close, size: 20, enabled: enabled),
          ),
        ),
      ),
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

  static const sectionSpacing = 13.0;

  final Widget? header;
  final Widget content;
  final List<Widget> actions;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    return ChapterTheme(
      chapter: chapter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 358),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: chapter.accent),
          ),
          child: Padding(
            padding: const EdgeInsets.all(BoardStyle.trayInset),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: chapter.accent.withValues(alpha: .55),
                  width: .8,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: sectionSpacing,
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
                                    spacing: sectionSpacing,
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
  }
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
    final chapter = ChapterTheme.of(context);
    final (background, foreground, border) = switch (kind) {
      DialogActionKind.primary => (chapter.ink, Colors.white, chapter.ink),
      DialogActionKind.secondary => (chapter.mist, chapter.ink, chapter.accent),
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
