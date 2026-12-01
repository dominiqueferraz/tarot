import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../fool/board_footprint.dart';
import '../fool/element_page.dart';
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
    final minimalist = artwork.isMinimalist;
    return PaperDialog(
      key: const Key('phase-preview'),
      title: words.title,
      titleLeading: StagePin(
        number: strings.puzzleIndex(phaseNumber),
        label: strings.puzzleNumber(phaseNumber),
        diameter: 38,
        current: true,
      ),
      illustratedHeader: (controls) => _PreviewArt(
        scene: puzzle.scene,
        artwork: artwork,
        controls: controls,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (minimalist)
            _MinimalistPreviewArt(artwork: artwork, puzzle: puzzle),
          Text(
            puzzle.elements == null
                ? words.objective
                : elementObjective(strings, puzzle),
            textAlign: TextAlign.center,
          ),
          if (puzzle.elements != null)
            ElementGoals(puzzle, artwork)
          else
            _PhaseTargets(artwork: artwork, puzzle: puzzle),
          if (puzzle.elements != null && puzzle.id == '016') const SaltStages(),
          _PhaseStats(
            minimalist: minimalist,
            moves: strings.moveLimit(puzzle.limit),
            difficulty: difficultyName(strings, puzzle.difficulty),
          ),
          Center(child: LivesIndicator(lives: lives)),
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
    const gap = 8.0;
    final columns = puzzle.targets.length.clamp(1, 4);
    return LayoutBuilder(
      builder: (context, box) {
        final width = ((box.maxWidth - gap * (columns - 1)) / columns)
            .clamp(64.0, 112.0)
            .toDouble();
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: gap,
          runSpacing: 12,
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
                  width: width,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: parchment,
                          border: Border.all(color: rule),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              SizedBox.square(
                                dimension: 34,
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
                              const SizedBox(width: 5),
                              Text(
                                numbers.formatDecimal(target.quota),
                                style: artwork.isMinimalist
                                    ? displayType(30)
                                    : boardValueType(30),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        targetName(strings, target.label),
                        textAlign: TextAlign.center,
                        style: labelType.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PhaseStats extends StatelessWidget {
  const _PhaseStats({
    required this.moves,
    required this.difficulty,
    required this.minimalist,
  });

  final String moves;
  final String difficulty;
  final bool minimalist;

  @override
  Widget build(BuildContext context) => minimalist
      ? _minimalistStats()
      : Row(
          spacing: 8,
          children: [
            Expanded(
              child: _PreviewReadout(icon: Icons.route_rounded, label: moves),
            ),
            Expanded(
              child: _PreviewReadout(
                icon: Icons.terrain_rounded,
                label: difficulty,
              ),
            ),
          ],
        );

  Widget _minimalistStats() => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(color: rule),
        bottom: BorderSide(color: rule),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(moves, textAlign: TextAlign.center, style: labelType),
          ),
          const SizedBox(height: 18, width: 1, child: ColoredBox(color: rule)),
          Expanded(
            child: Text(
              difficulty,
              textAlign: TextAlign.center,
              style: labelType,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PreviewReadout extends StatelessWidget {
  const _PreviewReadout({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => StoryReadout(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        StoryEmblem(
          child: Icon(icon, size: 16, color: const Color(0xFF493024)),
        ),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: boardValueType(16),
          ),
        ),
      ],
    ),
  );
}

class _PreviewArt extends StatelessWidget {
  const _PreviewArt({
    required this.scene,
    required this.artwork,
    required this.controls,
  });

  final PuzzleScene scene;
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
        aspectRatio: PaintedPuzzleScene.aspectRatio,
        child: PaintedPuzzleScene(
          key: const Key('phase-scene'),
          scene: scene,
          artwork: artwork,
        ),
      ),
    ],
  );
}

class _MinimalistPreviewArt extends StatelessWidget {
  const _MinimalistPreviewArt({required this.artwork, required this.puzzle});

  final Artwork artwork;
  final PuzzleDefinition puzzle;

  @override
  Widget build(BuildContext context) {
    if (puzzle.elements case final level?) {
      return SizedBox(
        height: 132,
        child: Center(
          child: AspectRatio(
            aspectRatio: puzzle.size.aspectRatio,
            child: CustomPaint(
              key: const Key('phase-illustration'),
              painter: BoardFootprintPainter(
                puzzle: puzzle,
                abstractStyle: true,
              ),
              child: Column(
                children: [
                  for (var y = 0; y < puzzle.size.rows; y++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var x = 0; x < puzzle.size.columns; x++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: ElementGlyph(
                                  level.opening[y * puzzle.size.columns + x],
                                  artwork,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final frame = _illustrationFrame(puzzle.scene);
    return Container(
      key: const Key('phase-illustration'),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: parchment,
        border: Border.all(color: ink, width: BoardStyle.frameWidth),
        boxShadow: const [BoxShadow(color: rule, offset: Offset(4, 4))],
      ),
      child: AspectRatio(
        aspectRatio: frame.width / frame.height,
        child: PuzzleIllustration(
          artwork: artwork,
          puzzle: puzzle,
          sceneFrame: frame,
        ),
      ),
    );
  }
}

Rect _illustrationFrame(PuzzleScene scene) {
  final (left, right) = switch (scene) {
    PuzzleScene.ridge => (101.0, 439.0),
    PuzzleScene.quay => (110.0, 368.0),
    PuzzleScene.mill => (76.0, 355.0),
    PuzzleScene.dock => (123.0, 470.0),
    PuzzleScene.market => (140.0, 448.0),
    PuzzleScene.breadStall => (139.0, 525.0),
    PuzzleScene.sluice => (43.0, 480.0),
    PuzzleScene.lampPath => (101.0, 449.0),
    PuzzleScene.fishingLanding => (90.0, 407.0),
    PuzzleScene.nightFishing => (110.0, 467.0),
    PuzzleScene.brokenRoad => (146.0, 511.0),
    PuzzleScene.drawbridge => (156.0, 530.0),
    PuzzleScene.landingLight => (84.0, 531.0),
    PuzzleScene.acrossTheWeir => (81.0, 309.0),
    PuzzleScene.sharedBerth => (80.0, 530.0),
    PuzzleScene.farBank => (80.0, 524.0),
  };
  return Rect.fromLTRB(left, 0, right, SceneLayout.height);
}
