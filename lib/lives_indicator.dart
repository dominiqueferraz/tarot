import 'package:material_ui/material_ui.dart';

import 'dialogs.dart';
import 'display_card.dart';
import 'illustrated_chrome.dart';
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
    return TextButton(
      onPressed: () => _showDetails(context, strings),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 128),
        child: LifeStatus(lives: lives, compact: true, onPath: onPath),
      ),
    );
  }
}

class LifeStatus extends StatelessWidget {
  const LifeStatus({
    required this.lives,
    this.compact = false,
    this.showDepletedLabel = false,
    this.onPath = false,
    this.inDialog = false,
    super.key,
  });

  final LifePool lives;
  final bool compact;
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
    final illustratedDialog =
        inDialog && !CardEditionScope.of(context).isAbstract;
    return ListenableBuilder(
      listenable: lives,
      builder: (context, child) {
        final remaining = lives.remaining;
        final full = remaining == LifePool.capacity;
        final icons = [
          for (var i = 0; i < LifePool.capacity; i++)
            Icon(
              i < remaining ? Icons.favorite : Icons.heart_broken,
              size: compact ? (full ? 19 : 16) : 26,
              color: onPath
                  ? (i < remaining
                        ? const Color(0xFFFFBA88)
                        : const Color(0xFF9EB5A1))
                  : (i < remaining ? rust : mutedInk),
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
        final status = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            heartRow,
            if (lives.secondsUntilNext case final seconds?)
              Padding(
                padding: EdgeInsets.only(top: compact ? 2 : 6),
                child: Text(
                  _countdown(strings, seconds),
                  textAlign: TextAlign.center,
                  style: onPath
                      ? boardValueType(12, color: const Color(0xFFF9E3B1))
                      : illustratedDialog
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
        return illustratedDialog
            ? StoryReadout(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: status,
              )
            : status;
      },
    );
  }
}
