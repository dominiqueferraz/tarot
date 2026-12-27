import 'package:material_ui/material_ui.dart';

import 'dialogs.dart';
import 'illustrated_chrome.dart';
import 'fool/chapter_painting.dart';
import 'l10n/generated/app_localizations.dart';
import 'lives.dart';
import 'visuals.dart';

class LivesIndicator extends StatelessWidget {
  const LivesIndicator({required this.lives, this.onPath = false, super.key});

  final LifePool lives;
  final bool onPath;

  void _showDetails(BuildContext context, AppLocalizations strings) {
    showDialog<void>(
      context: context,
      builder: (context) => PaperDialog(
        icon: TrailArt.life,
        title: strings.lives,
        content: LifeDialogContent(
          lives: lives,
          message: strings.livesExplanation,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final status = LifeStatus(
      lives: lives,
      onPath: onPath,
      showCountdown: onPath,
    );
    return TextButton(
      onPressed: () => _showDetails(context, strings),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: onPath
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      ),
      child: onPath
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: status,
            )
          : FittedBox(fit: BoxFit.scaleDown, child: status),
    );
  }
}

class LifeDialogContent extends StatelessWidget {
  const LifeDialogContent({
    required this.lives,
    required this.message,
    super.key,
  });

  final LifePool lives;
  final String message;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      LifeStatus(lives: lives, inDialog: true),
      StoryReadout(padding: const EdgeInsets.all(12), child: Text(message)),
    ],
  );
}

class LifeStatus extends StatelessWidget {
  const LifeStatus({
    required this.lives,
    this.showCountdown = true,
    this.showDepletedLabel = false,
    this.onPath = false,
    this.inDialog = false,
    super.key,
  });

  final LifePool lives;
  final bool showCountdown;
  final bool showDepletedLabel;
  final bool inDialog;
  final bool onPath;

  String _countdown(AppLocalizations strings, int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    final time = '$minutes:$remainder';
    return showDepletedLabel && lives.remaining == 0
        ? strings.noLivesRefillsIn(time)
        : strings.refillsIn(time);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: lives,
      builder: (context, child) {
        final remaining = lives.remaining;
        final icons = [
          for (var i = 0; i < LifePool.capacity; i++)
            PaintedIcon(
              i < remaining ? TrailArt.life : TrailArt.spentLife,
              size: onPath ? 22 : 26,
            ),
        ];
        final hearts = onPath
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final icon in icons) Flexible(child: icon)],
              )
            : Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: icons,
              );
        final heartRow = Semantics(
          label: strings.livesRemaining(remaining, LifePool.capacity),
          excludeSemantics: true,
          child: hearts,
        );
        if (!showCountdown) return heartRow;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            heartRow,
            if (lives.secondsUntilNext case final seconds?)
              Padding(
                padding: EdgeInsets.only(top: onPath ? 2 : 6),
                child: onPath
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _countdown(strings, seconds),
                          style: boardValueType(
                            12,
                            color:
                                ChapterTheme.paletteOf(context)?.ink ??
                                washIndigo,
                          ),
                        ),
                      )
                    : Text(
                        _countdown(strings, seconds),
                        textAlign: TextAlign.center,
                        style: inDialog
                            ? boardValueType(17)
                            : labelType.copyWith(
                                fontSize: 14,
                                letterSpacing: 0,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                      ),
              ),
          ],
        );
      },
    );
  }
}
