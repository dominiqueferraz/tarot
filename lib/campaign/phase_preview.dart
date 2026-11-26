import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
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
    final story = puzzleOpeningStory(strings, puzzle.textKey);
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
      illustratedHeader: (controls) =>
          _PreviewArt(artwork: artwork, puzzle: puzzle, controls: controls),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (minimalist)
            _MinimalistPreviewArt(artwork: artwork, puzzle: puzzle),
          Text(story ?? words.objective, textAlign: TextAlign.center),
          _PhaseTargets(artwork: artwork, puzzle: puzzle),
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
            .clamp(64.0, 94.0)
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
                  strings.suitAndQuota(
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
                          vertical: 4,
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
                                dimension: 28,
                                child: CustomPaint(
                                  painter: SuitPainter(artwork, {target.suit}),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                numbers.formatDecimal(target.quota),
                                style: artwork.isMinimalist
                                    ? displayType(25)
                                    : boardValueType(25),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        targetName(strings, target.label),
                        textAlign: TextAlign.center,
                        style: labelType.copyWith(
                          fontSize: 12,
                          color: mutedInk,
                        ),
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
    required this.artwork,
    required this.puzzle,
    required this.controls,
  });

  final Artwork artwork;
  final PuzzleDefinition puzzle;
  final Widget controls;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(9),
    child: IllustratedWorld(
      key: const Key('phase-scene'),
      landscape: puzzleLandscape(puzzle.scene),
      alignment: const Alignment(0, -.44),
      child: LayoutBuilder(
        builder: (context, view) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 7, 4, 0),
              child: controls,
            ),
            SizedBox(
              key: const Key('phase-illustration'),
              height: view.maxWidth * .49,
              child: PuzzleIllustration(artwork: artwork, puzzle: puzzle),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MinimalistPreviewArt extends StatelessWidget {
  const _MinimalistPreviewArt({required this.artwork, required this.puzzle});

  final Artwork artwork;
  final PuzzleDefinition puzzle;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('phase-illustration'),
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: parchment,
      border: Border.all(color: ink, width: BoardStyle.frameWidth),
      boxShadow: const [BoxShadow(color: rule, offset: Offset(4, 4))],
    ),
    child: AspectRatio(
      aspectRatio: 3.2,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: SceneLayout.width,
            height: SceneLayout.height,
            child: PuzzleIllustration(artwork: artwork, puzzle: puzzle),
          ),
        ),
      ),
    ),
  );
}
