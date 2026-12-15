import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'chapter_painting.dart';
import 'painted_puzzle_scene.dart';
import 'puzzle_definition.dart';
import 'puzzle_help.dart';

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
    required this.rail,
    required this.board,
    this.fitSubject = false,
    this.headerStatus = const SizedBox.shrink(),
    this.statusHeight = BoardStyle.compactStatusHeight,
    this.minimumRailWidth = 0,
    this.feedback = GameplayPainting.noFeedback,
    this.animation,
    this.result,
    super.key,
  });

  static const safeInsets = EdgeInsets.fromLTRB(7, 5, 7, 9);

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final int phase;
  final String title, objective;
  final VoidCallback onBack, onHelp;
  final Widget headerStatus, rail;
  final bool fitSubject;
  final double statusHeight, minimumRailWidth;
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
    final leadingBleed = StoryEdgeControl.insetOf(context, leading: true);
    final trailingBleed = StoryEdgeControl.insetOf(context, leading: false);
    final screen = MediaQuery.sizeOf(context);
    final composition = GameplayComposition.forScene(widget.puzzle.scene);
    return Scaffold(
      body: GameplayPainting(
        scene: widget.puzzle.scene,
        level: ChapterPainting.levelFor(widget.puzzle),
        artwork: widget.artwork,
        artAnchor: _artAnchor,
        headerAnchor: _headerAnchor,
        fitSubject: widget.fitSubject,
        trayAnchor: _trayAnchor,
        feedback: widget.feedback,
        animation: widget.animation,
        child: SafeArea(
          minimum: IllustratedBoardLayout.safeInsets,
          child: LayoutBuilder(
            builder: (context, viewport) {
              final chapter = widget.puzzle.elements == null
                  ? null
                  : ChapterPainting.forLevel(widget.phase);
              if (chapter != null) {
                return Column(
                  children: [
                    _chapterHeader(strings, chapter),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) =>
                            _chapterTableau(chapter, box, screen.width),
                      ),
                    ),
                  ],
                );
              }
              const diameter = 60.0;
              const plaqueTop = diameter - 9;
              final compactTitle = viewport.maxWidth < 330;
              final insetFromHeaderWidth = math.max(
                0.0,
                (viewport.maxWidth - BoardStyle.headerWidth) / 2,
              );
              final heading = Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: plaqueTop),
                    child: SizedBox(
                      width: double.infinity,
                      child: StoryPlaque(
                        key: _headerAnchor,
                        title: widget.title,
                        subtitle: widget.objective,
                        singleLine: true,
                        titleSize: compactTitle ? 19 : 25,
                        horizontalPadding: compactTitle ? 9 : 15,
                        subtitleStyle: compactTitle
                            ? labelType.copyWith(
                                color: const Color(0xFF6A4930),
                                fontSize: 13,
                              )
                            : null,
                      ),
                    ),
                  ),
                  StagePin(
                    number: strings.puzzleIndex(widget.phase),
                    label: strings.puzzleNumber(widget.phase),
                    current: true,
                    diameter: diameter,
                    key: const Key('puzzle-phase-number'),
                  ),
                ],
              );
              return Column(
                children: [
                  _navigation(
                    strings,
                    heading: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compactTitle ? 6 : BoardStyle.spacing,
                      ),
                      child: heading,
                    ),
                    plaqueTop: plaqueTop,
                    controlsBesidePin:
                        viewport.maxWidth < 460 &&
                        widget.puzzle.elements != null,
                    leadingBleed: leadingBleed + insetFromHeaderWidth,
                    trailingBleed: trailingBleed + insetFromHeaderWidth,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3, bottom: 7),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          const inset = BoardStyle.trayInset;
                          final maxBoardWidth = box.maxWidth - 2 * inset;
                          final vertical = math.max(
                            2.0,
                            box.maxHeight -
                                widget.statusHeight -
                                BoardStyle.sceneGap -
                                2 * inset,
                          );
                          final portraitGap = composition.portraitGapFor(
                            screen.width,
                            widget.puzzle.targets.values.map(
                              (target) => target.label,
                            ),
                          );
                          const targetPitch =
                              BoardStyle.portraitTargetCellPitch;
                          final canFitTargetPitch =
                              maxBoardWidth >=
                              widget.puzzle.size.columns * targetPitch;
                          const sceneChromeHeight =
                              BoardStyle.headingStatusHeight +
                              BoardStyle.sceneGap;
                          final minimumPitch = screen.width >= 580
                              ? 36.0
                              : 22.0;
                          final subjectGap = composition.portraitGapFor(
                            screen.width,
                            const [],
                          );
                          final sceneLimit = widget.puzzle.elements == null
                              ? vertical * .56
                              : (vertical -
                                        widget.puzzle.size.rows * minimumPitch)
                                    .clamp(vertical * .20, vertical * .56);
                          final minimumSceneReserve =
                              (subjectGap - sceneChromeHeight).clamp(
                                vertical * .20,
                                sceneLimit,
                              );
                          final maximumSceneReserve =
                              (canFitTargetPitch
                                      ? vertical -
                                            widget.puzzle.size.rows *
                                                targetPitch
                                      : vertical)
                                  .clamp(minimumSceneReserve, sceneLimit);
                          final sceneReserve = (portraitGap - sceneChromeHeight)
                              .clamp(minimumSceneReserve, maximumSceneReserve);
                          final boardWidth = math.max(
                            1.0,
                            math.min(
                              maxBoardWidth,
                              (vertical - sceneReserve) *
                                  widget.puzzle.size.aspectRatio,
                            ),
                          );
                          final boardHeight =
                              boardWidth / widget.puzzle.size.aspectRatio;
                          final sceneHeight = vertical - boardHeight;
                          final resultOnBoard =
                              boardHeight >= BoardStyle.resultMinHeight &&
                              boardWidth >= BoardStyle.resultMinWidth;
                          final board = _tableau(
                            math.max(1.0, sceneHeight),
                            boardWidth,
                            showResult: widget.result != null && resultOnBoard,
                          );
                          final content = Align(
                            alignment: Alignment.topCenter,
                            child: board,
                          );
                          return widget.result != null && !resultOnBoard
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    content,
                                    BlockSemantics(child: widget.result!()),
                                  ],
                                )
                              : content;
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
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
                        style: displayType(33).copyWith(
                          height: 1.1,
                          color: const Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w700,
                        ),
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

  Widget _chapterTableau(
    ChapterPainting chapter,
    BoxConstraints box,
    double screenWidth,
  ) {
    const inset = BoardStyle.trayInset;
    final grid = widget.puzzle.size;
    final available =
        box.maxHeight - widget.statusHeight - 2 * inset - BoardStyle.sceneGap;
    final minPitch = screenWidth >= 580 ? 36.0 : 22.0;
    final preferred = math.min(
      screenWidth / ChapterPainting.aspectRatio,
      available * .48,
    );
    final minGridHeight = math.max(
      grid.rows * minPitch,
      math.min(widget.minimumRailWidth, box.maxWidth - 2 * inset) /
          grid.aspectRatio,
    );
    final reserve = math.min(
      preferred,
      math.max(available * .18, available - minGridHeight),
    );
    final boardWidth = math.min(
      box.maxWidth - 2 * inset,
      (available - reserve) * grid.aspectRatio,
    );
    final gap = available - boardWidth / grid.aspectRatio;
    return Column(
      children: [
        SizedBox(
          key: gameplaySceneKey(widget.puzzle.scene),
          height: gap,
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
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: chapter.accent, width: .85),
            ),
            child: Padding(
              key: _trayAnchor,
              padding: const EdgeInsets.fromLTRB(inset, 0, inset, inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: inset / 2),
                    child: widget.rail,
                  ),
                  widget.board(boardWidth, false),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _navigation(
    AppLocalizations strings, {
    required Widget heading,
    required double plaqueTop,
    required bool controlsBesidePin,
    required double leadingBleed,
    required double trailingBleed,
  }) {
    final status = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: BoardStyle.headingStatusHeight,
      ),
      child: widget.headerStatus,
    );
    final back = StoryEdgeControl(
      paperPanel: true,
      leading: true,
      bleed: leadingBleed,
      child: IconButton(
        tooltip: strings.returnToPath,
        onPressed: widget.onBack,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(BoardStyle.controlSize),
          padding: EdgeInsets.zero,
          foregroundColor: ink,
        ),
        icon: const Icon(Icons.route_outlined, size: 30),
      ),
    );
    final help = StoryEdgeControl(
      paperPanel: true,
      leading: false,
      bleed: trailingBleed,
      child: PuzzleHelpButton(onPressed: widget.onHelp),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: BoardStyle.headerWidth),
        child: Column(
          children: [
            if (controlsBesidePin)
              Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: BoardStyle.controlSize + 12 - plaqueTop,
                    ),
                    child: heading,
                  ),
                  Align(alignment: AlignmentDirectional.topStart, child: back),
                  Align(alignment: AlignmentDirectional.topEnd, child: help),
                ],
              )
            else
              Row(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: plaqueTop),
                    child: back,
                  ),
                  Expanded(child: heading),
                  Padding(
                    padding: EdgeInsets.only(top: plaqueTop),
                    child: help,
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: status,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tableau(
    double sceneHeight,
    double boardWidth, {
    required bool showResult,
  }) {
    return SizedBox(
      width:
          math.max(boardWidth, widget.minimumRailWidth) +
          2 * BoardStyle.trayInset,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            key: gameplaySceneKey(widget.puzzle.scene),
            width: boardWidth,
            height: sceneHeight,
            child: SizedBox.expand(key: _artAnchor),
          ),
          const SizedBox(height: BoardStyle.sceneGap),
          StoryPaper(
            key: const Key('puzzle-board-tray'),
            child: Padding(
              key: _trayAnchor,
              padding: const EdgeInsets.fromLTRB(
                BoardStyle.trayInset,
                BoardStyle.trayInkInset,
                BoardStyle.trayInset,
                BoardStyle.trayInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical:
                          (BoardStyle.trayInset - BoardStyle.trayInkInset) / 2,
                    ),
                    child: widget.rail,
                  ),
                  widget.board(boardWidth, showResult),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BoardMovesCounter extends StatelessWidget {
  const BoardMovesCounter({
    required this.remaining,
    this.chapter,
    this.readoutHeight = BoardReadout.height,
    super.key,
  });
  final double readoutHeight;
  final int remaining;
  final ChapterPainting? chapter;
  @override
  Widget build(BuildContext context) {
    final urgent = remaining < 5;
    final strings = AppLocalizations.of(context)!;
    final color = urgent ? rust : chapter?.ink ?? const Color(0xFF51311F);
    return Semantics(
      label: strings.movesRemaining(remaining),
      excludeSemantics: true,
      child: BoardReadout(
        key: const Key('board-moves-background'),
        urgent: urgent,
        borderColor: chapter?.accent,
        readoutHeight: readoutHeight,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            strings.puzzleIndex(remaining),
            style: boardValueType(
              20 * readoutHeight / BoardReadout.height,
              color: color,
            ),
            key: const Key('board-moves'),
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}
