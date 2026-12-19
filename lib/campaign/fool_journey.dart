import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../display_card.dart';
import '../fool/fool_fragments.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../tarot_card_face.dart';
import '../visuals.dart';

const _socket = Color(0xFFE8D6AA);

Future<void> showFoolJourney(
  BuildContext context,
  Artwork artwork,
  Set<FoolFragment> earned, {
  bool linkAcquired = false,
  bool foolAcquired = false,
  bool acquiring = false,
  bool newBeginnings = false,
  bool hasMagician = false,
  bool hasPopess = false,
  bool hasEmpress = false,
  bool hasEmperor = false,
  bool hasPope = false,
}) {
  final strings = AppLocalizations.of(context)!;
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  final journeyArt = CardEditionScope.of(context).journeyArt;
  final introduction = acquiring && foolAcquired && newBeginnings;
  return showDialog<void>(
    barrierDismissible: !introduction,
    context: context,
    builder: (context) => PaperDialog(
      key: Key(
        acquiring
            ? (foolAcquired ? 'fool-power-acquisition' : 'link-acquisition')
            : 'fool-journey',
      ),
      showCloseButton: !introduction,
      actions: [
        if (introduction)
          DialogAction(
            label: strings.continueFromTheme,
            onPressed: () => Navigator.of(context).pop(),
          ),
      ],
      title: hasMagician
          ? strings.trumpAlbum
          : linkAcquired
          ? strings.linkPower
          : strings.foolChapter,
      titleContent: linkAcquired
          ? StoryPlaque(
              key: const Key('link-title-box'),
              title: strings.linkPower,
              leading: const StoryEmblem(
                diameter: 32,
                child: PaintedIcon(TrailArt.link, size: 26),
              ),
              titleSize: 27,
            )
          : null,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          if (linkAcquired || foolAcquired) ...[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 156),
                child: TarotCardFace(
                  key: const Key('acquired-fool-card'),
                  numeral: DeckTradition.of(context).numeral(DisplayCard.fool),
                  title: strings.foolChapter,
                  illustration: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: acquiring && !reducedMotion && earned.isNotEmpty
                        ? GameMotion.durationOf(
                            context,
                            const Duration(milliseconds: 1850),
                          )
                        : Duration.zero,
                    child: const DisplayCardArt(card: DisplayCard.fool),
                    builder: (context, progress, face) {
                      final assembly = (progress / .68).clamp(0.0, 1.0);
                      final reveal = Curves.easeInOut.transform(
                        ((progress - .78) / .22).clamp(0.0, 1.0),
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox.fromSize(
                              size: foolJourneyArea.size,
                              child: CustomPaint(
                                key: const Key('fool-card-fragment-slots'),
                                painter: _FoolJourneyPainter(
                                  artwork,
                                  earned,
                                  assembly,
                                  journeyArt,
                                ),
                              ),
                            ),
                          ),
                          Opacity(opacity: reveal, child: face),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Text(
              foolAcquired
                  ? (newBeginnings
                        ? strings.elementRenew
                        : strings.helpFoolPower)
                  : strings.linkDescription,
              textAlign: TextAlign.center,
              style: labelType.copyWith(letterSpacing: 0, height: 1.25),
            ),
            if (linkAcquired)
              Text(
                strings.linkUsesPerAttempt,
                textAlign: TextAlign.center,
                style: labelType.copyWith(color: mutedInk, letterSpacing: 0),
              ),
          ] else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 172),
              child: TarotCardFace(
                key: const Key('fool-fragment-target'),
                numeral: DeckTradition.of(context).numeral(DisplayCard.fool),
                title: strings.foolChapter,
                illustration: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: reducedMotion || earned.isEmpty
                      ? Duration.zero
                      : GameMotion.durationOf(
                          context,
                          const Duration(milliseconds: 1050),
                        ),
                  builder: (context, progress, child) => FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox.fromSize(
                      size: foolJourneyArea.size,
                      child: CustomPaint(
                        painter: _FoolJourneyPainter(
                          artwork,
                          earned,
                          progress,
                          journeyArt,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            StoryReadout(
              child: Text(
                strings.foolFragments(
                  earned.length,
                  FoolFragment.values.length,
                ),
                style: boardValueType(17),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (hasMagician) const _MagicianCard(),
          if (hasPopess) const _ArchivistCard(),
          if (hasEmpress) _albumCard(DisplayCard.empress),
          if (hasEmperor) _albumCard(DisplayCard.emperor),
          if (hasPope) _albumCard(DisplayCard.pope),
        ],
      ),
    ),
  );
}

class _ArchivistCard extends StatelessWidget {
  const _ArchivistCard();
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 156,
      child: TarotCardFace(
        title: DisplayCard.popess.localizedTitle(context),
        numeral: 'II',
        illustration: Image.asset(Art.archivist.path, fit: BoxFit.contain),
      ),
    ),
  );
}

Future<void> showPopessAward(BuildContext context) {
  final s = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (_) => PaperDialog(
      key: const Key('popess-acquisition'),
      title: DeckTradition.of(context).popess(s),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _ArchivistCard(),
          Text(s.archivePopessRule, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

Widget _albumCard(DisplayCard card) => Center(
  child: SizedBox(width: 156, child: DisplayCardFace(card: card)),
);

Future<void> showEmpressAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.empress,
  AppLocalizations.of(context)!.orchardGrowRule,
);

Future<void> showPopeAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.pope,
  AppLocalizations.of(context)!.foundryRiteRule,
);

Future<void> showEmperorAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.emperor,
  AppLocalizations.of(context)!.emperorOrderRule,
);

Future<void> _showCardAward(
  BuildContext context,
  DisplayCard card,
  String rule,
) => showDialog<void>(
  context: context,
  builder: (_) => PaperDialog(
    key: Key('${card.name}-acquisition'),
    title: card.localizedTitle(context)!,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _albumCard(card),
        Text(rule, textAlign: TextAlign.center),
      ],
    ),
  ),
);

class _MagicianCard extends StatelessWidget {
  const _MagicianCard();

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 156),
      child: TarotCardFace(
        title: AppLocalizations.of(context)!.winterMagician,
        numeral: 'I',
        illustration: Image.asset(Art.magician.path, fit: BoxFit.contain),
      ),
    ),
  );
}

Future<void> showMagicianAward(BuildContext context) {
  final strings = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (context) => PaperDialog(
      key: const Key('magician-power-acquisition'),
      title: strings.elementTransmute,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          const _MagicianCard(),
          Text(strings.elementMagicianHint, textAlign: TextAlign.center),
          Text(strings.reserveMagicianAward, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _FoolJourneyPainter extends CustomPainter {
  const _FoolJourneyPainter(
    this.artwork,
    this.earned,
    this.progress,
    this.source,
  );

  final Artwork artwork;
  final Set<FoolFragment> earned;
  final double progress;
  final Art source;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / foolJourneyArea.width);
    canvas.translate(-foolJourneyArea.left, -foolJourneyArea.top);
    canvas.clipRect(foolJourneyArea);
    paintFoolJourney(canvas, artwork, source);

    final moving = <(Path, Offset)>[];
    for (final fragment in FoolFragment.values) {
      final owned = earned.contains(fragment);
      final delay = fragment.index * .045;
      final arrival = ((progress - delay) / .54).clamp(0.0, 1.0);
      if (owned && arrival == 1) continue;
      final path = fragment.path;
      canvas.drawPath(path, Paint()..color = _socket.withValues(alpha: .50));
      canvas.drawPath(
        path,
        Paint()
          ..color = mutedInk.withValues(alpha: .72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      if (owned) {
        final distance = 1 - Curves.easeOutCubic.transform(arrival);
        final side = path.getBounds().center.dx < foolJourneyArea.center.dx
            ? 1
            : -1;
        moving.add((path, Offset(side * 35 * distance, -22 * distance)));
      }
    }

    for (final (path, offset) in moving) {
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.drawPath(
        path.shift(const Offset(2, 3)),
        Paint()..color = mutedInk,
      );
      paintFoolFragment(canvas, artwork, path, source: source);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoolJourneyPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.earned != earned ||
      oldDelegate.progress != progress ||
      oldDelegate.source != source;
}
