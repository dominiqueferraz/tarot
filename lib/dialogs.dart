import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'hint_bubble.dart';
import 'fool/chapter_painting.dart';
import 'fool/puzzle_definition.dart';
import 'fool/puzzle_presentation.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

class SettingsScope extends InheritedWidget {
  const SettingsScope({
    required this.open,
    required this.hapticsEnabled,
    required this.onHapticsChanged,
    required this.showElementSymbols,
    required this.onElementSymbolsChanged,
    required super.child,
    super.key,
  });

  final bool hapticsEnabled;
  final ValueChanged<bool> onHapticsChanged;
  final bool showElementSymbols;
  final ValueChanged<bool> onElementSymbolsChanged;

  static SettingsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>();

  final void Function(BuildContext) open;

  static void show(BuildContext context) {
    context.getInheritedWidgetOfExactType<SettingsScope>()!.open(context);
  }

  @override
  bool updateShouldNotify(SettingsScope oldWidget) =>
      hapticsEnabled != oldWidget.hapticsEnabled ||
      onHapticsChanged != oldWidget.onHapticsChanged ||
      showElementSymbols != oldWidget.showElementSymbols ||
      onElementSymbolsChanged != oldWidget.onElementSymbolsChanged ||
      open != oldWidget.open;
}

Future<T?> showDeckDialog<T>({
  required BuildContext context,
  ChapterPainting? chapter,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierColor: (chapter ?? ChapterTheme.of(context)).tint.withValues(
    alpha: .80,
  ),
  builder: (context) => BackdropFilter(
    filter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
    child: builder(context),
  ),
);

class DialogDeck extends StatelessWidget {
  const DialogDeck(this.chapter, {this.sideways = false, super.key});

  final bool sideways;

  final ChapterPainting chapter;

  @override
  Widget build(BuildContext context) {
    final animation = MediaQuery.disableAnimationsOf(context)
        ? null
        : ModalRoute.of(context)?.animation;
    Widget card(double turns, Color face, Color inset) {
      return RotationTransition(
        turns: animation == null
            ? AlwaysStoppedAnimation(turns)
            : animation
                  .drive(CurveTween(curve: Curves.easeOutCubic))
                  .drive(Tween(begin: 0.0, end: turns)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            color: face,
            border: Border.all(color: chapter.ink),
            boxShadow: const [
              BoxShadow(
                color: Color(0x48000000),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: inset, width: .75),
            ),
          ),
        ),
      );
    }

    return RotatedBox(
      quarterTurns: sideways ? 1 : 0,
      child: LayoutBuilder(
        builder: (context, box) {
          final screen = MediaQuery.sizeOf(context);
          final span = sideways ? screen.height : screen.width;
          final margin = math.max(0.0, (span - box.maxWidth) / 2 - 4);
          final tilt = math.min(4.5 / 360, margin / (math.pi * box.maxHeight));
          return Stack(
            fit: StackFit.expand,
            children: [
              card(-tilt, chapter.accent, paleGold),
              card(tilt, chapter.tint, chapter.accent),
            ],
          );
        },
      ),
    );
  }
}

class DialogHeading extends StatelessWidget {
  const DialogHeading({
    required this.title,
    required this.leading,
    this.subtitle,
    super.key,
  });

  final String title;
  final Widget leading;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    return Semantics(
      header: true,
      child: Row(
        spacing: 6,
        children: [
          leading,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: headingType(30, color: chapter.ink).copyWith(
                      shadows: [
                        Shadow(
                          color: chapter.tint,
                          offset: const Offset(0, 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                if (subtitle case final text?)
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: labelType.copyWith(color: mutedInk),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PaperDialog extends StatelessWidget {
  const PaperDialog({
    required this.title,
    required this.content,
    this.actions = const [],
    this.subtitle,
    this.backdrop,
    this.showDeck = false,
    this.level,
    this.difficulty = PuzzleDifficulty.normal,
    this.icon,
    this.headerExtra,
    this.showCloseButton = true,
    this.closeEnabled = true,
    this.pinHeader = false,
    this.scrollContent = true,
    this.bodyHeight,
    this.maxWidth,
    super.key,
  }) : assert((icon == null) != (level == null)),
       assert(!showDeck || backdrop == null),
       assert(scrollContent || pinHeader);

  final String title;
  final String? subtitle;
  final DialogDeck? backdrop;
  final bool showDeck;
  final int? level;
  final PuzzleDifficulty difficulty;
  final TrailArt? icon;
  final Widget? headerExtra;
  final bool showCloseButton;
  final bool closeEnabled;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;
  final double? maxWidth;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    final backdrop = showDeck ? DialogDeck(chapter) : this.backdrop;
    final size = MediaQuery.sizeOf(context);
    final maxWidth = showDeck
        ? math.min(this.maxWidth ?? 400.0, math.max(280.0, size.width * .78))
        : this.maxWidth ?? 358.0;
    final compact = maxWidth < 280;
    final strings = AppLocalizations.of(context)!;
    const diameter = 42.0;
    final badge = level;
    final plaque = DialogHeading(
      key: badge == null ? null : const Key('phase-heading'),
      title: title,
      subtitle: subtitle,
      leading: badge != null
          ? StagePin(
              number: strings.puzzleIndex(badge),
              difficulty: difficulty,
              label: levelBadgeLabel(
                strings,
                strings.puzzleNumber(badge),
                difficulty,
              ),
              diameter: diameter,
              current: true,
            )
          : SizedBox(
              width: diameter * CampaignStyle.medallionAspectRatio,
              height: diameter,
              child: ChapterMedallion(
                chapter: chapter,
                current: false,
                child: Center(child: PaintedIcon(icon!, size: 25)),
              ),
            ),
    );
    final heading = Row(
      spacing: compact ? 0 : 6,
      children: [
        Expanded(child: plaque),
        if (showCloseButton)
          DialogCloseButton(enabled: closeEnabled, alignEnd: compact),
      ],
    );
    final extra = headerExtra;
    final panel = DialogPanel(
      pinHeader: pinHeader,
      scrollContent: scrollContent,
      bodyHeight: bodyHeight,
      maxWidth: maxWidth,
      header: extra == null
          ? heading
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 7,
              children: [heading, extra],
            ),
      content: DefaultTextStyle.merge(
        style: bodyType.copyWith(color: chapter.ink),
        child: content,
      ),
      actions: actions,
    );
    return Dialog(
      constraints: showDeck
          ? BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: GameViewport.dialogHeight(size.height),
            )
          : compact
          ? BoxConstraints(maxWidth: maxWidth)
          : null,
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: showDeck
          ? const EdgeInsets.symmetric(horizontal: 20, vertical: 18)
          : switch (backdrop?.sideways) {
              null => const EdgeInsets.all(14),
              true => const EdgeInsets.symmetric(horizontal: 14, vertical: 26),
              false => const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
            },
      child: backdrop == null
          ? panel
          : Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: IgnorePointer(child: backdrop)),
                panel,
              ],
            ),
    );
  }
}

class DialogCloseButton extends StatelessWidget {
  const DialogCloseButton({
    this.enabled = true,
    this.onPressed,
    this.alignEnd = false,
    super.key,
  });

  final bool alignEnd;

  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    final close = enabled
        ? onPressed ?? () => Navigator.of(context).maybePop()
        : null;
    final label = AppLocalizations.of(context)!.close;
    return HintBubble.tooltip(
      message: label,
      child: IconButton(
        onPressed: close,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(48),
          alignment: alignEnd ? AlignmentDirectional.centerEnd : null,
          padding: EdgeInsets.zero,
          foregroundColor: chapter.ink,
          disabledForegroundColor: rule,
        ),
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: chapter.mist,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: enabled ? chapter.accent : rule,
              width: .9,
            ),
          ),
          child: SizedBox.square(
            dimension: 34,
            child: Center(
              child: PaintedIcon(TrailArt.close, size: 20, enabled: enabled),
            ),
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
    this.maxWidth = 358,
    super.key,
  }) : assert(scrollContent || pinHeader);

  static const sectionSpacing = 13.0;

  final Widget? header;
  final Widget content;
  final List<Widget> actions;
  final bool pinHeader;
  final bool scrollContent;
  final double? bodyHeight;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    return ChapterTheme(
      chapter: chapter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: chapter.accent),
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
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
  }) : _play = false;

  const DialogAction.play({
    required this.label,
    required this.onPressed,
    super.key,
  }) : kind = DialogActionKind.primary,
       _play = true;

  final String label;
  final VoidCallback? onPressed;
  final DialogActionKind kind;
  final bool _play;

  @override
  Widget build(BuildContext context) {
    final chapter = ChapterTheme.of(context);
    if (_play) return PlayAction(label: label, onPressed: onPressed);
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
        textStyle: buttonType(context, 16),
        elevation: 0,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
