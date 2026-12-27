import 'package:material_ui/material_ui.dart';

import '../dialogs.dart';
import '../display_card.dart';
import '../fool/campaign_progress.dart';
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

Set<int> _clearedLevels(CampaignProgress progress) =>
    progress.completed.map((puzzle) => int.parse(puzzle.id)).toSet();

Future<void> showArcanaCard(
  BuildContext context,
  DisplayCard card,
  CampaignProgress progress,
) {
  final series = FragmentSeries.byCard[card]!;
  final cleared = _clearedLevels(progress);
  final earned = series.earned(cleared);
  return _showCards(
    context,
    TrailArt.arcana,
    card.localizedTitle(context)!,
    cleared.contains(series.reveal)
        ? DisplayCardFace(card: card)
        : Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              _JourneyCard(
                key: const Key('arcana-fragment-target'),
                card: card,
                earned: earned,
              ),
              _fragmentCount(context, earned.length),
            ],
          ),
  );
}

Future<void> showTrumpAlbum(BuildContext context, CampaignProgress progress) {
  final strings = AppLocalizations.of(context)!;
  final cleared = _clearedLevels(progress);
  final cards = [
    for (final series in FragmentSeries.values)
      if (cleared.contains(series.reveal)) DisplayCardFace(card: series.card),
  ];
  return _showCards(
    context,
    TrailArt.deck,
    strings.trumpAlbum,
    cards.isEmpty
        ? Text(
            strings.emptyDeck(FragmentSeries.fool.reveal),
            textAlign: TextAlign.center,
          )
        : Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: cards),
  );
}

Future<void> _showCards(
  BuildContext context,
  TrailArt icon,
  String title,
  Widget content,
) => showDeckDialog<void>(
  context: context,
  builder: (_) => PaperDialog(
    icon: icon,
    showDeck: true,
    pinHeader: true,
    maxWidth: _journeyWidth(context),
    title: title,
    content: content,
  ),
);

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

Future<void> showFoolAward(BuildContext context, Set<FoolFragment> earned) {
  final strings = AppLocalizations.of(context)!;
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  return showDeckDialog<void>(
    barrierDismissible: false,
    context: context,
    builder: (_) => PaperDialog(
      icon: TrailArt.cards,
      key: const Key('fool-power-acquisition'),
      showDeck: true,
      pinHeader: true,
      maxWidth: _journeyWidth(context),
      showCloseButton: false,
      actions: [
        DialogAction(
          label: strings.continueFromTheme,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      title: strings.foolChapter,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 252),
              child: TarotCardFace(
                key: const Key('acquired-fool-card'),
                numeral: DeckTradition.of(context).numeral(DisplayCard.fool),
                title: strings.foolChapter,
                illustration: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: !reducedMotion && earned.isNotEmpty
                      ? GameMotion.durationOf(
                          context,
                          const Duration(milliseconds: 1850),
                        )
                      : Duration.zero,
                  child: const DisplayCardArt(card: DisplayCard.fool),
                  builder: (context, progress, face) {
                    if (progress == 1) return face!;
                    final assembly = (progress / .68).clamp(0.0, 1.0);
                    final reveal = Curves.easeInOut.transform(
                      ((progress - .78) / .22).clamp(0.0, 1.0),
                    );
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        _PuzzleArt(
                          key: const Key('fool-card-fragment-slots'),
                          card: DisplayCard.fool,
                          earned: earned,
                          progress: assembly,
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
          _awardCard(DisplayCard.popess),
          Text(s.archivePopessRule, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

Widget _awardCard(DisplayCard card) => Center(
  child: SizedBox(width: 156, child: DisplayCardFace(card: card)),
);

Future<void> showEmpressAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.empress,
  AppLocalizations.of(context)!.orchardGrowRule,
);

Future<void> showWheelAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.wheelOfFortune,
  AppLocalizations.of(context)!.revolutionRule,
);

Future<void> showHermitAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.hermit,
  AppLocalizations.of(context)!.hermitSolitudeRule,
);

Future<void> showJusticeAward(BuildContext context) => _showCardAward(
  context,
  DisplayCard.justice,
  AppLocalizations.of(context)!.justiceChapter,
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
        _awardCard(card),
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
          _awardCard(DisplayCard.magician),
          Text(strings.elementMagicianHint, textAlign: TextAlign.center),
          Text(strings.reserveMagicianAward, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class FragmentReward extends StatelessWidget {
  const FragmentReward(this.card, this.fragment, this.earned, {super.key});

  final DisplayCard card;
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
              card: card,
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
    required this.card,
    required this.earned,
    this.highlight,
    this.animate = true,
    super.key,
  });

  final DisplayCard card;
  final Set<FoolFragment> earned;
  final FoolFragment? highlight;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TarotCardFace(
      numeral: DeckTradition.of(context).numeral(card),
      title: card.localizedTitle(context),
      illustration: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: !animate || reduced || earned.isEmpty
            ? Duration.zero
            : GameMotion.durationOf(
                context,
                const Duration(milliseconds: 1050),
              ),
        builder: (context, progress, child) => _PuzzleArt(
          card: card,
          earned: earned,
          progress: progress,
          highlight: highlight,
        ),
      ),
    );
  }
}

class _PuzzleArt extends StatelessWidget {
  const _PuzzleArt({
    required this.card,
    required this.earned,
    required this.progress,
    this.highlight,
    super.key,
  });

  final DisplayCard card;
  final Set<FoolFragment> earned;
  final double progress;
  final FoolFragment? highlight;

  @override
  Widget build(BuildContext context) {
    final art = DisplayCardArt(card: card);
    final missing = <FoolFragment>{};
    final moving = <Widget>[];
    for (final fragment in FoolFragment.values) {
      if (!earned.contains(fragment)) {
        missing.add(fragment);
        continue;
      }
      if (highlight != null && fragment != highlight) continue;
      final arrival = ((progress - fragment.index * .045) / .54).clamp(
        0.0,
        1.0,
      );
      if (arrival == 1) continue;
      missing.add(fragment);
      final distance = 1 - Curves.easeOutCubic.transform(arrival);
      final side =
          fragment.path.getBounds().center.dx < foolJourneyArea.center.dx
          ? 1
          : -1;
      moving.add(
        FractionalTranslation(
          translation: Offset(
            side * 35 * distance / foolJourneyArea.width,
            -22 * distance / foolJourneyArea.height,
          ),
          child: ClipPath(clipper: _PieceClipper(fragment), child: art),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          foregroundPainter: _Sockets(
            missing,
            missing.contains(highlight) ? null : highlight,
          ),
          child: art,
        ),
        ...moving,
      ],
    );
  }
}

class _PieceClipper extends CustomClipper<Path> {
  const _PieceClipper(this.fragment);
  final FoolFragment fragment;

  @override
  Path getClip(Size size) => fragment.path.transform(
    (Matrix4.identity()
          ..scaleByDouble(
            size.width / foolJourneyArea.width,
            size.height / foolJourneyArea.height,
            1,
            1,
          )
          ..translateByDouble(
            -foolJourneyArea.left,
            -foolJourneyArea.top,
            0,
            1,
          ))
        .storage,
  );

  @override
  bool shouldReclip(_PieceClipper oldClipper) =>
      fragment != oldClipper.fragment;
}

class _Sockets extends CustomPainter {
  const _Sockets(this.missing, this.highlight);
  final Set<FoolFragment> missing;
  final FoolFragment? highlight;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / foolJourneyArea.width,
      size.height / foolJourneyArea.height,
    );
    canvas.translate(-foolJourneyArea.left, -foolJourneyArea.top);
    canvas.clipRect(foolJourneyArea);
    for (final fragment in missing) {
      _drawSocket(canvas, fragment.path);
    }
    if (highlight?.path case final path?) {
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
  bool shouldRepaint(_Sockets oldDelegate) =>
      oldDelegate.highlight != highlight || oldDelegate.missing != missing;
}
