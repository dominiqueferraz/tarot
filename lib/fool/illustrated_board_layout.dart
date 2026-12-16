import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'chapter_painting.dart';
import 'painted_puzzle_scene.dart';
import 'puzzle_definition.dart';

Key gameplaySceneKey(PuzzleScene scene) => ValueKey(switch (scene) {
  PuzzleScene.ridge => 'fool-ridge',
  PuzzleScene.breadStall => 'bread-stall-scene',
  PuzzleScene.lampPath => 'lamp-path-scene',
  PuzzleScene.fishingLanding => 'fishing-landing-scene',
  PuzzleScene.nightFishing => 'night-fishing-scene',
  PuzzleScene.brokenRoad => 'broken-road-scene',
  PuzzleScene.landingLight => 'landing-light-scene',
  PuzzleScene.acrossTheWeir => 'weir-scene',
  PuzzleScene.farBank => 'far-bank-scene',
  final scene => '${scene.name}-scene',
});

class IllustratedBoardLayout extends StatefulWidget {
  const IllustratedBoardLayout({
    required this.puzzle,
    required this.artwork,
    required this.phase,
    required this.title,
    required this.objective,
    required this.onBack,
    required this.onHelp,
    required this.goals,
    required this.remaining,
    this.control,
    required this.board,
    this.headerStatus = const SizedBox.shrink(),
    this.feedback = GameplayPainting.noFeedback,
    this.animation,
    this.result,
    super.key,
  });

  static const safeInsets = EdgeInsets.fromLTRB(6, 5, 6, 9);

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final int phase;
  final String title, objective;
  final VoidCallback onBack, onHelp;
  final Widget headerStatus;
  final Widget Function(double width) goals;
  final int remaining;
  final Widget? control;
  final Widget Function(double width, bool showResult) board;
  final Widget Function()? result;
  final Map<TargetLabel, PaintedTargetFeedback> Function() feedback;
  final Listenable? animation;

  @override
  State<IllustratedBoardLayout> createState() => _IllustratedBoardLayoutState();
}

class _IllustratedBoardLayoutState extends State<IllustratedBoardLayout> {
  final _artAnchor = GlobalKey(),
      _headerAnchor = GlobalKey(),
      _trayAnchor = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final archive = widget.puzzle.elements == null;
    final chapter = archive
        ? ChapterPainting.fool
        : ChapterPainting.forLevel(widget.phase) ?? ChapterPainting.fool;
    return Scaffold(
      body: GameplayPainting(
        scene: widget.puzzle.scene,
        level: ChapterPainting.levelFor(widget.puzzle),
        artwork: widget.artwork,
        artAnchor: _artAnchor,
        headerAnchor: _headerAnchor,
        trayAnchor: _trayAnchor,
        feedback: widget.feedback,
        animation: widget.animation,
        child: SafeArea(
          minimum: IllustratedBoardLayout.safeInsets,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: ChapterTheme(
                  chapter: chapter,
                  child: _chapterHeader(strings, chapter),
                ),
              ),
              if (archive)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: BoardStyle.headingStatusHeight,
                      maxWidth: BoardStyle.headerWidth - 24,
                    ),
                    child: widget.headerStatus,
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: archive
                      ? const EdgeInsets.only(top: 3, bottom: 7)
                      : EdgeInsets.zero,
                  child: LayoutBuilder(
                    builder: (context, box) => _boardArea(chapter, box),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _boardArea(ChapterPainting chapter, BoxConstraints box) {
    const inset = BoardStyle.trayInset;
    final grid = widget.puzzle.size;
    final available =
        box.maxHeight -
        BoardStyle.readoutHeight -
        3 * inset -
        BoardStyle.sceneGap;
    final reserved = widget.puzzle.elements == null
        ? BoardStyle.headingStatusHeight
        : 0.0;
    final minScene = math.min(
      BoardStyle.minSceneHeight - reserved,
      available * .2,
    );
    final boardWidth = math.min(
      box.maxWidth - 2 * inset,
      (available - minScene) * grid.aspectRatio,
    );
    final boardHeight = boardWidth / grid.aspectRatio;
    final sceneHeight = available - boardHeight;
    final resultOnBoard =
        boardHeight >= BoardStyle.resultMinHeight &&
        boardWidth >= BoardStyle.resultMinWidth;
    final board = _tableau(
      sceneHeight,
      boardWidth,
      chapter: chapter,
      showResult: widget.result != null && resultOnBoard,
    );
    final content = Align(alignment: Alignment.topCenter, child: board);
    return widget.result != null && !resultOnBoard
        ? Stack(
            fit: StackFit.expand,
            children: [
              content,
              BlockSemantics(child: widget.result!()),
            ],
          )
        : content;
  }

  Widget _chapterHeader(AppLocalizations strings, ChapterPainting chapter) {
    final compact = MediaQuery.sizeOf(context).height < 720;
    final size = compact ? 50.0 : 58.0;
    final plaqueHeight = compact ? 76.0 : 94.0;
    final offset = size - 13;
    Widget control(String tooltip, VoidCallback action, Widget icon) {
      return IconButton(
        tooltip: tooltip,
        onPressed: action,
        style: IconButton.styleFrom(
          foregroundColor: chapter.ink,
          fixedSize: const Size.square(BoardStyle.controlSize),
          padding: EdgeInsets.zero,
        ),
        icon: icon,
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: BoardStyle.headerWidth),
      child: SizedBox(
        width: double.infinity,
        height: offset + plaqueHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              top: offset,
              child: Center(
                child: Container(
                  height: compact ? 60 : 68,
                  decoration: BoxDecoration(
                    color: chapter.mist,
                    border: Border.all(color: chapter.accent),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      control(
                        strings.returnToPath,
                        widget.onBack,
                        const Icon(Icons.route_outlined, size: 28),
                      ),
                      control(
                        strings.howToPlay,
                        widget.onHelp,
                        const StoryCards(help: true, scale: .94),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: offset,
              bottom: 0,
              left: 57,
              right: 57,
              child: StoryPlaque(
                key: _headerAnchor,
                title: widget.title,
                subtitle: widget.objective,
                singleLine: true,
                titleSize: compact ? 20 : 24,
                titleColor: chapter.ink,
                borderColor: chapter.accent,
                horizontalPadding: 6,
                topPadding: compact ? 10 : 13,
                subtitleStyle: labelType.copyWith(
                  color: chapter.ink.withValues(alpha: .92),
                  fontSize: 14,
                  letterSpacing: .05,
                ),
              ),
            ),
            Semantics(
              label: strings.puzzleNumber(widget.phase),
              excludeSemantics: true,
              child: SizedBox.square(
                key: const Key('puzzle-phase-number'),
                dimension: size,
                child: ChapterMedallion(
                  chapter: chapter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        strings.puzzleIndex(widget.phase),
                        style: displayType(
                          33,
                        ).copyWith(height: 1.1, color: const Color(0xFFFFFFFF)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableau(
    double sceneHeight,
    double boardWidth, {
    required ChapterPainting chapter,
    required bool showResult,
  }) {
    const inset = BoardStyle.trayInset;
    const railGap =
        inset - (BoardStyle.statusHeight - BoardStyle.readoutHeight) / 2;
    return Column(
      children: [
        SizedBox(
          key: gameplaySceneKey(widget.puzzle.scene),
          height: sceneHeight,
          width: boardWidth,
          child: SizedBox.expand(key: _artAnchor),
        ),
        const SizedBox(height: BoardStyle.sceneGap),
        SizedBox(
          key: const Key('puzzle-board-tray'),
          width: boardWidth + 2 * inset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: chapter.accent, width: .85),
            ),
            child: Padding(
              key: _trayAnchor,
              padding: const EdgeInsets.fromLTRB(inset, railGap, inset, inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BoardRail(
                    chapter: chapter,
                    goals: widget.goals,
                    remaining: widget.remaining,
                    control: widget.control,
                  ),
                  const SizedBox(height: railGap),
                  widget.board(boardWidth, showResult),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BoardRail extends StatelessWidget {
  const _BoardRail({
    required this.chapter,
    required this.goals,
    required this.remaining,
    required this.control,
  });

  final ChapterPainting chapter;
  final Widget Function(double width) goals;
  final int remaining;
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final urgent = remaining < 5;
    return SizedBox(
      key: const Key('board-rail'),
      height: BoardStyle.statusHeight,
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              key: const Key('board-goals'),
              height: BoardStyle.readoutHeight,
              child: LayoutBuilder(
                builder: (context, constraints) => Align(
                  alignment: Alignment.centerLeft,
                  child: goals(constraints.maxWidth),
                ),
              ),
            ),
          ),
          if (control != null) ...[
            const SizedBox(width: 2),
            SizedBox.square(
              key: const Key('board-control'),
              dimension: BoardStyle.statusHeight,
              child: control,
            ),
            const SizedBox(width: 12),
          ] else
            const SizedBox(width: 16),
          Semantics(
            label: strings.movesRemaining(remaining),
            excludeSemantics: true,
            child: SizedBox.square(
              key: const Key('board-moves-background'),
              dimension: BoardStyle.readoutHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: urgent ? rust : chapter.ink,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xB0FFFFFF),
                        width: .8,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          strings.puzzleIndex(remaining),
                          style: boardValueType(
                            23,
                            color: const Color(0xFFFFFFFF),
                          ),
                          key: const Key('board-moves'),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
