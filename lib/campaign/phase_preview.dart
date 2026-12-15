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
    super.key,
  });

  final PuzzleDefinition puzzle;
  final int phaseNumber;
  final Artwork artwork;
  final LifePool lives;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final words = puzzleWords(strings, puzzle.textKey);
    final dialog = PaperDialog(
      key: const Key('phase-preview'),
      title: words.title,
      singleLineTitle: true,
      titlePin: StagePin(
        number: strings.puzzleIndex(phaseNumber),
        label: strings.puzzleNumber(phaseNumber),
        diameter: 42,
        current: true,
      ),
      illustratedHeader: (controls) =>
          _PreviewArt(puzzle: puzzle, artwork: artwork, controls: controls),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DialogPanel.sectionSpacing,
        children: [
          FittedBox(
            key: const Key('phase-story-goal'),
            fit: BoxFit.scaleDown,
            child: Text(
              puzzle.elements == null
                  ? words.objective
                  : elementObjective(strings, puzzle),
              maxLines: 1,
              softWrap: false,
            ),
          ),
          _PhaseStats(
            moves: strings.moveLimit(puzzle.limit),
            difficulty: difficultyName(strings, puzzle.difficulty),
          ),
          LivesIndicator(lives: lives),
        ],
      ),
      actions: [
        ListenableBuilder(
          listenable: lives,
          builder: (context, child) {
            final waiting = lives.remaining == 0;
            return DialogAction(
              label: waiting ? strings.noLivesLeft : strings.play,
              onPressed: waiting ? null : onPlay,
            );
          },
        ),
      ],
    );
    final chapter = ChapterPainting.forLevel(
      ChapterPainting.levelFor(puzzle) ?? 0,
    );
    return chapter == null
        ? dialog
        : ChapterTheme(chapter: chapter, child: dialog);
  }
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

class _PhaseStats extends StatelessWidget {
  const _PhaseStats({required this.moves, required this.difficulty});

  final String moves;
  final String difficulty;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: _PreviewReadout(icon: TrailArt.moves, label: moves),
      ),
      Expanded(
        child: _PreviewReadout(icon: TrailArt.difficulty, label: difficulty),
      ),
    ],
  );
}

class _PreviewReadout extends StatelessWidget {
  const _PreviewReadout({required this.icon, required this.label});

  final TrailArt icon;
  final String label;

  @override
  Widget build(BuildContext context) => StoryReadout(
    background: Colors.white,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        PaintedIcon(icon, size: 19),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: boardValueType(16, color: ChapterTheme.of(context).ink),
          ),
        ),
      ],
    ),
  );
}

class _PreviewArt extends StatelessWidget {
  const _PreviewArt({
    required this.puzzle,
    required this.artwork,
    required this.controls,
  });

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Widget controls;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 7,
    children: [
      controls,
      AspectRatio(
        key: const Key('phase-illustration'),
        aspectRatio: puzzle.elements == null
            ? PaintedPuzzleScene.aspectRatio
            : ChapterPainting.aspectRatio,
        child: PaintedPuzzleScene(
          key: const Key('phase-scene'),
          scene: puzzle.scene,
          level: ChapterPainting.levelFor(puzzle),
          artwork: artwork,
        ),
      ),
      StoryReadout(
        key: const Key('phase-objectives'),
        background: Colors.white,
        child: puzzle.elements == null
            ? _PhaseTargets(artwork: artwork, puzzle: puzzle)
            : ElementGoals(puzzle, artwork, compact: true),
      ),
    ],
  );
}
