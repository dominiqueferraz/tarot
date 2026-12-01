import 'package:material_ui/material_ui.dart';

import 'dialogs.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'lives.dart';
import 'visuals.dart';

class LivesIndicator extends StatelessWidget {
  const LivesIndicator({
    required this.lives,
    this.onPath = false,
    this.countdownOnly = false,
    super.key,
  });

  final LifePool lives;
  final bool onPath;
  final bool countdownOnly;

  void _showDetails(BuildContext context, AppLocalizations strings) {
    showDialog<void>(
      context: context,
      builder: (context) => PaperDialog(
        title: strings.lives,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            LifeStatus(lives: lives, inDialog: true),
            Text(strings.livesExplanation),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final button = TextButton(
      onPressed: () => _showDetails(context, strings),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 128),
        child: LifeStatus(
          lives: lives,
          compact: true,
          onPath: onPath,
          showHearts: !countdownOnly,
        ),
      ),
    );
    if (!countdownOnly) return button;
    return ListenableBuilder(
      listenable: lives,
      child: button,
      builder: (context, child) =>
          lives.secondsUntilNext == null ? const SizedBox.shrink() : child!,
    );
  }
}

class LifeStatus extends StatelessWidget {
  const LifeStatus({
    required this.lives,
    this.compact = false,
    this.showHearts = true,
    this.showDepletedLabel = false,
    this.onPath = false,
    this.inDialog = false,
    super.key,
  });

  final LifePool lives;
  final bool compact;
  final bool showHearts;
  final bool showDepletedLabel;
  final bool inDialog;
  final bool onPath;

  static const _compactSlotSize = 20.0;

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
        final full = remaining == LifePool.capacity;
        final icons = [
          for (var i = 0; i < LifePool.capacity; i++)
            PaintedIcon(
              i < remaining ? TrailArt.life : TrailArt.spentLife,
              size: compact ? (full ? 19 : 16) : 26,
            ),
        ];
        final slots = compact
            ? [
                for (final icon in icons)
                  SizedBox(
                    width: _compactSlotSize,
                    child: Center(heightFactor: 1, child: icon),
                  ),
              ]
            : icons;
        final hearts = onPath
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: compact ? 0 : 2,
                children: slots,
              )
            : Wrap(
                alignment: WrapAlignment.center,
                spacing: compact ? 0 : 8,
                runSpacing: 4,
                children: slots,
              );
        final heartRow = Semantics(
          label: strings.livesRemaining(remaining, LifePool.capacity),
          excludeSemantics: true,
          child: onPath
              ? FittedBox(fit: BoxFit.scaleDown, child: hearts)
              : hearts,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showHearts) heartRow,
            if (lives.secondsUntilNext case final seconds?)
              Padding(
                padding: EdgeInsets.only(top: compact ? 2 : 6),
                child: Text(
                  _countdown(strings, seconds),
                  textAlign: TextAlign.center,
                  style: onPath
                      ? boardValueType(12, color: washIndigo)
                      : inDialog
                      ? boardValueType(17)
                      : labelType.copyWith(
                          fontSize: compact ? 11 : 14,
                          letterSpacing: 0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}
