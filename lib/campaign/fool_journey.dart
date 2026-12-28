import 'package:material_ui/material_ui.dart';

import '../dialogs.dart';
import '../display_card.dart';
import '../fool/campaign_progress.dart';
import '../fool/chapter_painting.dart';
import '../fool/element_page.dart' show ArcanaSymbol;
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
  final complete = cleared.contains(series.reveal);
  final earned = series.earned(cleared);
  return _showCards(
    context,
    TrailArt.arcana,
    card.localizedTitle(context)!,
    complete
        ? _TrumpCard(series)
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
    maxWidth: complete ? null : _journeyWidth(context),
  );
}

Future<void> showTrumpAlbum(BuildContext context, CampaignProgress progress) {
  final strings = AppLocalizations.of(context)!;
  final cleared = _clearedLevels(progress);
  final cards = [
    for (final series in FragmentSeries.values)
      if (cleared.contains(series.reveal)) _TrumpCard(series),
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
        : Column(mainAxisSize: MainAxisSize.min, spacing: 28, children: cards),
  );
}

Future<void> _showCards(
  BuildContext context,
  TrailArt icon,
  String title,
  Widget content, {
  double? maxWidth,
  Key? key,
  bool introduction = false,
}) => showDeckDialog<void>(
  barrierDismissible: !introduction,
  context: context,
  builder: (context) => PaperDialog(
    key: key,
    icon: icon,
    showDeck: true,
    showCloseButton: !introduction,
    actions: [
      if (introduction)
        DialogAction(
          label: AppLocalizations.of(context)!.continueFromTheme,
          onPressed: () => Navigator.of(context).pop(),
        ),
    ],
    pinHeader: true,
    maxWidth: maxWidth ?? (_sideBySide(context) ? 520 : 354),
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

Future<void> showFoolAward(BuildContext context, Set<FoolFragment> earned) =>
    showCardAward(context, FragmentSeries.fool, earned: earned);

Future<void> showCardAward(
  BuildContext context,
  FragmentSeries series, {
  Set<FoolFragment> earned = const {},
}) {
  final card = series.card;
  final introduction = series == FragmentSeries.fool;
  return _showCards(
    context,
    TrailArt.cards,
    card.localizedTitle(context)!,
    _TrumpCard(series, award: true, earned: earned),
    key: Key(switch (series) {
      FragmentSeries.fool ||
      FragmentSeries.magician => '${card.name}-power-acquisition',
      _ => '${card.name}-acquisition',
    }),
    introduction: introduction,
  );
}

bool _sideBySide(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.height < 560 && size.width >= 540;
}

class _TrumpCard extends StatelessWidget {
  const _TrumpCard(this.series, {this.award = false, this.earned = const {}});

  final FragmentSeries series;
  final bool award;
  final Set<FoolFragment> earned;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final (name, rule) = switch (series) {
      FragmentSeries.fool => (s.foolNewBeginnings, s.elementRenew),
      FragmentSeries.magician => (s.elementTransmute, s.elementMagicianHint),
      FragmentSeries.popess => (s.popessSweep, s.archivePopessRule),
      FragmentSeries.empress => (s.orchardGrow, s.empressCardPower),
      FragmentSeries.emperor => (s.emperorOrder, s.emperorCardPower),
      FragmentSeries.pope => (s.foundryRite, s.foundryRiteRule),
      FragmentSeries.lovers => (s.loversAttraction, s.loversAttractionRule),
      FragmentSeries.chariot => (s.chariotAdvance, s.chariotAdvanceRule),
      FragmentSeries.justice => (s.justiceEqualize, s.justiceEqualizeRule),
      FragmentSeries.hermit => (s.hermitSolitude, s.hermitSolitudeRule),
      FragmentSeries.wheel => (s.revolution, s.revolutionRule),
      FragmentSeries.strength => (s.whirlwind, s.whirlwindRule),
    };
    final card = series.card;
    final chapter = ChapterPainting.forLevel(series.first)!;
    final introduction = award && series == FragmentSeries.fool;
    final reserve = award && series == FragmentSeries.magician;
    final sideBySide = _sideBySide(context);
    final available = GameViewport.dialogHeight(
      MediaQuery.sizeOf(context).height,
    );
    final extra = introduction || reserve ? 62.0 : 0.0;
    final height = available - (sideBySide ? 128 : 258) - extra;
    final face = SizedBox(
      width: (height * TarotCardFace.aspectRatio).clamp(115.0, 212.0),
      child: introduction
          ? _assembleFool(context, s)
          : DisplayCardFace(card: card),
    );
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: [
        Semantics(
          header: true,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Divider(color: chapter.accent.withValues(alpha: .55), height: 1),
              ColoredBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 7,
                    children: [
                      SizedBox.square(dimension: 36, child: ArcanaSymbol(card)),
                      Flexible(
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          style: headingType(21, color: chapter.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Text(rule, textAlign: TextAlign.center),
        if (reserve) Text(s.reserveMagicianAward, textAlign: TextAlign.center),
      ],
    );
    if (sideBySide) {
      return Row(
        spacing: 18,
        children: [
          face,
          Expanded(child: caption),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [face, caption],
    );
  }

  Widget _assembleFool(BuildContext context, AppLocalizations strings) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return TarotCardFace(
      key: const Key('acquired-fool-card'),
      numeral: DeckTradition.of(context).numeral(DisplayCard.fool),
      title: strings.foolChapter,
      illustration: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: !reducedMotion && earned.isNotEmpty
            ? GameMotion.durationOf(context, const Duration(milliseconds: 1850))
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
    );
  }
}

class FragmentReward extends StatelessWidget {
  const FragmentReward(this.card, this.fragment, this.earned, {super.key})
    : complete = false;

  FragmentReward.complete(this.card, {super.key})
    : fragment = null,
      earned = FoolFragment.values.toSet(),
      complete = true;

  final bool complete;
  DisplayCard? get completedCard => complete ? card : null;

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
            child: complete
                ? DisplayCardFace(card: card)
                : _JourneyCard(
                    card: card,
                    earned: earned,
                    highlight: fragment,
                    animate: fragment != null,
                  ),
          ),
          Expanded(
            child: Text(
              complete
                  ? strings.journeyEarned
                  : fragment == null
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
