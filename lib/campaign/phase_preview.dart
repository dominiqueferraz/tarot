import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../fool/element_page.dart';
import '../fool/chapter_painting.dart';
import '../fool/painted_puzzle_scene.dart';
import '../fool/puzzle_definition.dart';
import '../fool/puzzle_presentation.dart';
import '../fool/tableau_art.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../lives_indicator.dart';
import '../visuals.dart';

class PhasePreview extends StatelessWidget {
  const PhasePreview({
    required this.puzzle,
    required this.phaseNumber,
    required this.artwork,
    required this.lives,
    required this.onPlay,
    this.bestStars,
    super.key,
  });

  final PuzzleDefinition puzzle;
  final int phaseNumber;
  final Artwork artwork;
  final LifePool lives;
  final VoidCallback onPlay;
  final int? bestStars;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final words = puzzleWords(strings, puzzle.textKey);
    final level = ChapterPainting.levelFor(puzzle);
    final chapter =
        ChapterPainting.forLevel(level ?? 0) ?? ChapterPainting.fool;
    final line = BorderSide(
      color: chapter.accent.withValues(alpha: .48),
      width: .75,
    );
    return ChapterTheme(
      chapter: chapter,
      child: PaperDialog(
        key: const Key('phase-preview'),
        maxWidth: GameViewport.previewWidth(MediaQuery.sizeOf(context)),
        title: words.title,
        backdrop: _Deck(chapter),
        pinHeader: true,
        titleContent: Row(
          key: const Key('phase-heading'),
          spacing: 6,
          children: [
            StagePin(
              number: strings.puzzleIndex(phaseNumber),
              label: strings.puzzleNumber(phaseNumber),
              diameter: 42,
              current: true,
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  words.title,
                  maxLines: 1,
                  softWrap: false,
                  style: headingType(30, color: chapter.ink).copyWith(
                    shadows: [
                      Shadow(color: chapter.tint, offset: const Offset(0, 1.5)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: bestStars == null ? 0 : 21),
                  child: AspectRatio(
                    key: const Key('phase-illustration'),
                    aspectRatio: level == null
                        ? PaintedPuzzleScene.aspectRatio
                        : ChapterPainting.aspectRatio,
                    child: CustomPaint(
                      foregroundPainter: _SceneFrame(chapter),
                      child: PaintedPuzzleScene(
                        key: const Key('phase-scene'),
                        scene: puzzle.scene,
                        level: level,
                        artwork: artwork,
                      ),
                    ),
                  ),
                ),
                if (bestStars case final stars?)
                  Semantics(
                    label: strings.starRating(stars),
                    excludeSemantics: true,
                    child: CampaignStars(stars, chapter),
                  ),
              ],
            ),
            FittedBox(
              key: const Key('phase-story-goal'),
              fit: BoxFit.scaleDown,
              child: Text(
                puzzle.elements == null
                    ? words.objective
                    : elementObjective(strings, puzzle),
                style: bodyType.copyWith(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: chapter.ink,
                ),
                maxLines: 1,
                softWrap: false,
              ),
            ),
            DecoratedBox(
              key: const Key('phase-objectives'),
              decoration: BoxDecoration(
                border: Border(top: line, bottom: line),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: puzzle.elements == null
                    ? _PhaseTargets(artwork: artwork, puzzle: puzzle)
                    : Center(
                        child: ElementGoals(puzzle, artwork, preview: true),
                      ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _PreviewReadout(
                    icon: TrailArt.moves,
                    label: strings.moveLimit(puzzle.limit),
                  ),
                ),
                Transform.rotate(
                  angle: math.pi / 4,
                  child: SizedBox.square(
                    dimension: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: paleGold,
                        border: Border.all(color: chapter.accent, width: .8),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _PreviewReadout(
                    icon: TrailArt.difficulty,
                    label: difficultyName(strings, puzzle.difficulty),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          ListenableBuilder(
            listenable: lives,
            builder: (context, child) {
              final waiting = lives.remaining == 0;
              return Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  LivesIndicator(lives: lives),
                  FractionallySizedBox(
                    widthFactor: .76,
                    child: DialogAction.play(
                      label: waiting ? strings.noLivesLeft : strings.play,
                      onPressed: waiting ? null : onPlay,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Deck extends StatelessWidget {
  const _Deck(this.chapter);

  final ChapterPainting chapter;

  @override
  Widget build(BuildContext context) {
    const tilt = 4.5 / 360;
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

    return Stack(
      fit: StackFit.expand,
      children: [
        card(-tilt, chapter.accent, paleGold),
        card(tilt, chapter.tint, chapter.accent),
      ],
    );
  }
}

class _SceneFrame extends CustomPainter {
  const _SceneFrame(this.chapter);

  final ChapterPainting chapter;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(9),
    );
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = chapter.ink
      ..strokeWidth = .7;
    final gilt = Paint()..color = paleGold;
    final rays = Path();
    for (var i = 1; i < 8; i++) {
      final angle = math.pi * i / 16;
      rays.addPolygon([
        Offset.fromDirection(angle - .085, 11),
        Offset.fromDirection(angle, i.isEven ? 16 : 22),
        Offset.fromDirection(angle + .085, 11),
      ], true);
    }
    canvas.save();
    canvas.clipRRect(edge);
    for (final x in [1.0, -1.0]) {
      for (final y in [1.0, -1.0]) {
        canvas.save();
        canvas.translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0);
        canvas.scale(x, y);
        canvas.drawPath(rays, gilt);
        canvas.drawPath(rays, outline);
        canvas.drawCircle(Offset.zero, 9, gilt);
        canvas.drawCircle(Offset.zero, 9, outline);
        canvas.restore();
      }
    }
    canvas.restore();
    canvas.drawRRect(edge.deflate(.5), outline..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_SceneFrame oldDelegate) => chapter != oldDelegate.chapter;
}

class _PreviewReadout extends StatelessWidget {
  const _PreviewReadout({required this.icon, required this.label});

  final TrailArt icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 6,
    children: [
      PaintedIcon(icon, size: 26),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: boardValueType(17, color: ChapterTheme.of(context).ink),
          ),
        ),
      ),
    ],
  );
}

class _PhaseTargets extends StatelessWidget {
  const _PhaseTargets({required this.artwork, required this.puzzle});

  final Artwork artwork;
  final PuzzleDefinition puzzle;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final numbers = MaterialLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final target in puzzle.targets.values)
          Semantics(
            label: strings.labelWithDetail(
              targetName(strings, target.label),
              (target.isExact || target.switchesSuit)
                  ? markerRequestLabel(strings, target)
                  : strings.suitAndQuota(
                      suitName(strings, target.suit),
                      target.quota,
                    ),
            ),
            excludeSemantics: true,
            child: SizedBox(
              width: 104,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      spacing: 3,
                      children: [
                        SizedBox.square(
                          dimension: 24,
                          child: CustomPaint(
                            painter: target.isExact
                                ? RankedPipsPainter(
                                    artwork,
                                    target.suit,
                                    target.requirements.values.single,
                                  )
                                : SuitPainter(artwork, {target.suit}),
                          ),
                        ),
                        Text(
                          numbers.formatDecimal(target.quota),
                          style: boardValueType(17),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    targetName(strings, target.label),
                    textAlign: TextAlign.center,
                    style: labelType.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
