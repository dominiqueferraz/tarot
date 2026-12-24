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

double _journeyWidth(BuildContext context) {
  final media = MediaQuery.of(context);
  final height = GameViewport.dialogHeight(
    media.size.height - media.padding.vertical,
  );
  return ((height - 182) * TarotCardFace.aspectRatio + 46).clamp(218.0, 276.0);
}

Future<void> showArcanaPuzzle(BuildContext context, DisplayCard card) {
  final title = card.localizedTitle(context)!;
  return showDeckDialog<void>(
    context: context,
    builder: (_) => PaperDialog(
      icon: TrailArt.cards,
      showDeck: true,
      pinHeader: true,
      maxWidth: _journeyWidth(context),
      title: title,
      showCloseButton: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          TarotCardFace(
            numeral: DeckTradition.of(context).numeral(card),
            title: title,
            illustration: CustomPaint(
              foregroundPainter: const _EmptyPuzzlePainter(),
              child: DisplayCardArt(card: card),
            ),
          ),
          _fragmentCount(context, 0),
        ],
      ),
    ),
  );
}

Widget _fragmentCount(BuildContext context, int count) => StoryReadout(
  child: Text(
    AppLocalizations.of(context)!
        .foolFragments(count, FoolFragment.values.length),
    style: boardValueType(17),
    textAlign: TextAlign.center,
  ),
);

void _drawSocket(Canvas canvas, Path path) {
  canvas.drawPath(path, Paint()..color = _socket.withValues(alpha: .95));
  canvas.drawPath(
    path,
    Paint()
      ..color = mutedInk.withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );
}

class _EmptyPuzzlePainter extends CustomPainter {
  const _EmptyPuzzlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / foolJourneyArea.width,
      size.height / foolJourneyArea.height,
    );
    canvas.translate(-foolJourneyArea.left, -foolJourneyArea.top);
    for (final fragment in FoolFragment.values) {
      _drawSocket(canvas, fragment.path);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EmptyPuzzlePainter oldDelegate) => false;
}

Future<void> showFoolJourney(
  BuildContext context,
  Artwork artwork,
  Set<FoolFragment> earned, {
  bool foolAcquired = false,
  bool acquiring = false,
  bool hasMagician = false,
  bool hasPopess = false,
  bool hasEmpress = false,
  bool hasEmperor = false,
  bool hasPope = false,
  bool hasChariot = false,
  bool hasLovers = false,
}) {
  final strings = AppLocalizations.of(context)!;
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  final journeyArt = CardEditionScope.of(context).journeyArt;
  final introduction = acquiring && foolAcquired;
  return showDeckDialog<void>(
    barrierDismissible: !introduction,
    context: context,
    builder: (_) => PaperDialog(
      icon: TrailArt.cards,
      key: Key(acquiring ? 'fool-power-acquisition' : 'fool-journey'),
      showDeck: true,
      pinHeader: true,
      maxWidth: _journeyWidth(context),
      showCloseButton: !introduction,
      actions: [
        if (introduction)
          DialogAction(
            label: strings.continueFromTheme,
            onPressed: () => Navigator.of(context).pop(),
          ),
      ],
      title: hasMagician ? strings.trumpAlbum : strings.foolChapter,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: foolAcquired ? 10 : 14,
        children: [
          if (foolAcquired) ...[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 252),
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
              strings.elementRenew,
              textAlign: TextAlign.center,
              style: labelType.copyWith(letterSpacing: 0, height: 1.25),
            ),
          ] else ...[
            _JourneyCard(
              key: const Key('fool-fragment-target'),
              artwork: artwork,
              earned: earned,
            ),
            _fragmentCount(context, earned.length),
          ],
          if (hasMagician) _albumCard(DisplayCard.magician, width: 252),
          if (hasPopess) _albumCard(DisplayCard.popess, width: 252),
          if (hasEmpress) _albumCard(DisplayCard.empress, width: 252),
          if (hasEmperor) _albumCard(DisplayCard.emperor, width: 252),
          if (hasPope) _albumCard(DisplayCard.pope, width: 252),
          if (hasChariot) _albumCard(DisplayCard.chariot, width: 252),
          if (hasLovers) _albumCard(DisplayCard.lovers, width: 252),
        ],
      ),
    ),
  );
}

Future<void> showPopessAward(BuildContext context) {
  final s = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (_) => PaperDialog(
      icon: TrailArt.cards,
      key: const Key('popess-acquisition'),
      title: DeckTradition.of(context).popess(s),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _albumCard(DisplayCard.popess),
          Text(s.archivePopessRule, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

Widget _albumCard(DisplayCard card, {double width = 156}) => Center(
  child: SizedBox(
    width: width,
    child: DisplayCardFace(card: card),
  ),
);

Future<void> showEmpressAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.empress,
  AppLocalizations.of(context)!.orchardGrowRule,
);

Future<void> showChariotAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.chariot,
  AppLocalizations.of(context)!.chariotAdvanceRule,
);
Future<void> showLoversAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.lovers,
  AppLocalizations.of(context)!.loversAttractionRule,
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
    icon: TrailArt.cards,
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

Future<void> showMagicianAward(BuildContext context) {
  final strings = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (context) => PaperDialog(
      icon: TrailArt.cards,
      key: const Key('magician-power-acquisition'),
      title: strings.elementTransmute,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          _albumCard(DisplayCard.magician),
          Text(strings.elementMagicianHint, textAlign: TextAlign.center),
          Text(strings.reserveMagicianAward, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class FragmentReward extends StatelessWidget {
  const FragmentReward(this.artwork, this.fragment, this.earned, {super.key});

  final Artwork artwork;
  final FoolFragment? fragment;
  final Set<FoolFragment> earned;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return StoryReadout(
      key: const Key('fragment-reward-box'),
      padding: const EdgeInsets.all(12),
      child: Row(
        spacing: 14,
        children: [
          SizedBox(
            width: 80,
            child: _JourneyCard(
              artwork: artwork,
              earned: earned,
              highlight: fragment,
              animate: fragment != null,
            ),
          ),
          Expanded(
            child: Text(
              fragment == null
                  ? strings.journeyKeepPlaying
                  : strings.journeyFragmentFound,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({
    required this.artwork,
    required this.earned,
    this.highlight,
    this.animate = true,
    super.key,
  });

  final Artwork artwork;
  final Set<FoolFragment> earned;
  final FoolFragment? highlight;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final source = CardEditionScope.of(context).journeyArt;
    return TarotCardFace(
      numeral: DeckTradition.of(context).numeral(DisplayCard.fool),
      title: AppLocalizations.of(context)!.foolChapter,
      illustration: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: !animate || reduced || earned.isEmpty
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
                source,
                highlight: highlight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoolJourneyPainter extends CustomPainter {
  const _FoolJourneyPainter(
    this.artwork,
    this.earned,
    this.progress,
    this.source, {
    this.highlight,
  });

  final FoolFragment? highlight;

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

    Path? highlighted;
    final moving = <(Path, Offset)>[];
    for (final fragment in FoolFragment.values) {
      final owned = earned.contains(fragment);
      if (owned && highlight != null && fragment != highlight) continue;
      final delay = fragment.index * .045;
      final arrival = ((progress - delay) / .54).clamp(0.0, 1.0);
      final path = fragment.path;
      if (owned && arrival == 1) {
        if (fragment == highlight) highlighted = path;
        continue;
      }
      _drawSocket(canvas, path);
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
    if (highlighted case final path?) {
      canvas.drawPath(
        path,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = paleGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoolJourneyPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.highlight != highlight ||
      oldDelegate.earned != earned ||
      oldDelegate.progress != progress ||
      oldDelegate.source != source;
}
