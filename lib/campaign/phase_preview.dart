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
        title: words.title,
        pinHeader: true,
        titleContent: Row(
          key: const Key('phase-heading'),
          spacing: 6,
          children: [
            StagePin(
              number: strings.puzzleIndex(phaseNumber),
              label: strings.puzzleNumber(phaseNumber),
              diameter: 38,
              current: true,
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  words.title,
                  maxLines: 1,
                  softWrap: false,
                  style: headingType(27, color: chapter.ink),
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
                  padding: EdgeInsets.only(bottom: bestStars == null ? 0 : 13),
                  child: AspectRatio(
                    key: const Key('phase-illustration'),
                    aspectRatio: level == null
                        ? PaintedPuzzleScene.aspectRatio
                        : ChapterPainting.aspectRatio,
                    child: PaintedPuzzleScene(
                      key: const Key('phase-scene'),
                      scene: puzzle.scene,
                      level: level,
                      artwork: artwork,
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
                SizedBox(
                  height: 24,
                  child: VerticalDivider(
                    width: 12,
                    thickness: line.width,
                    color: line.color,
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
              final action = DialogAction(
                label: waiting ? strings.noLivesLeft : strings.play,
                onPressed: waiting ? null : onPlay,
              );
              final hearts = LivesIndicator(lives: lives);
              if (lives.secondsUntilNext != null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [hearts, action],
                );
              }
              return Row(
                spacing: 12,
                children: [
                  Expanded(flex: 3, child: hearts),
                  Expanded(flex: 2, child: action),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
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
