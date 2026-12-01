import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../display_card.dart';
import '../fool/fool_fragments.dart';
import '../fool/power_deck.dart';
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
}) {
  final strings = AppLocalizations.of(context)!;
  final reducedMotion = MediaQuery.disableAnimationsOf(context);
  final journeyArt = CardEditionScope.of(context).journeyArt;
  return showDialog<void>(
    context: context,
    builder: (context) => PaperDialog(
      key: Key(
        acquiring
            ? (foolAcquired ? 'fool-power-acquisition' : 'link-acquisition')
            : 'fool-journey',
      ),
      title: linkAcquired ? strings.linkPower : strings.foolChapter,
      titleContent: linkAcquired
          ? (artwork.isMinimalist
                ? StoryPaper(
                    key: const Key('link-title-box'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        const LinkSymbol(),
                        Flexible(
                          child: Text(
                            strings.linkPower,
                            style: boardValueType(25),
                          ),
                        ),
                      ],
                    ),
                  )
                : StoryPlaque(
                    key: const Key('link-title-box'),
                    title: strings.linkPower,
                    leading: const StoryEmblem(
                      diameter: 32,
                      child: LinkSymbol(),
                    ),
                    titleSize: 27,
                  ))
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
                  key: const Key('abstract-fool-card'),
                  title: strings.foolChapter,
                  minimalist: artwork.isMinimalist,
                  illustration: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: acquiring && !reducedMotion && earned.isNotEmpty
                        ? GameMotion.durationOf(
                            context,
                            const Duration(milliseconds: 1850),
                          )
                        : Duration.zero,
                    child: artwork.isMinimalist
                        ? SvgPicture.asset(
                            AppAssets.foolCard,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          )
                        : const DisplayCardArt(card: DisplayCard.fool),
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
                title: strings.foolChapter,
                minimalist: artwork.isMinimalist,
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
            if (artwork.isMinimalist)
              Text(
                strings.foolFragments(
                  earned.length,
                  FoolFragment.values.length,
                ),
                style: labelType,
                textAlign: TextAlign.center,
              )
            else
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
