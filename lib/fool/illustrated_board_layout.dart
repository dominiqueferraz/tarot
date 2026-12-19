import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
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
    final safe = MediaQuery.paddingOf(context);
    final archive = widget.puzzle.elements == null;
    final chapter = archive
        ? ChapterPainting.fool
        : ChapterPainting.forLevel(widget.phase) ?? ChapterPainting.fool;
    final header = ChapterTheme(
      chapter: chapter,
      child: _chapterHeader(strings, chapter),
    );
    return Scaffold(
      body: GameplayPainting(
        scene: widget.puzzle.scene,
        level: ChapterPainting.levelFor(widget.puzzle),
        artwork: widget.artwork,
        artAnchor: _artAnchor,
        landscape: MediaQuery.orientationOf(context) == Orientation.landscape,
        headerAnchor: _headerAnchor,
        trayAnchor: _trayAnchor,
        feedback: widget.feedback,
        animation: widget.animation,
        child: SafeArea(
          minimum: EdgeInsets.fromLTRB(safe.left + 6, 5, safe.right + 6, 9),
          child: _large
              ? LayoutBuilder(
                  builder: (context, box) =>
                      _largeBoard(chapter, box.biggest, header),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: header,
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

  Widget _scene(double width, double height) => SizedBox(
    key: gameplaySceneKey(widget.puzzle.scene),
    height: height,
    width: width,
    child: SizedBox.expand(key: _artAnchor),
  );

  Widget _largeBoard(ChapterPainting chapter, Size safe, Widget header) {
    final grid = widget.puzzle.size;
    const inset = BoardStyle.trayInset;
    const rail = BoardStyle.readoutHeight + 3 * inset;
    final preferredCell = math.min(
      BoardStyle.maxCellSide,
      BoardStyle.maxGridSide / math.max(grid.columns, grid.rows),
    );
    const painting = Size(540, 300);
    final gap = ((safe.shortestSide - 520) * .08).clamp(0.0, 28.0);
    final height = safe.height - 2 * gap;
    final stackSpace = height - _headingHeight - rail - 2 * gap;
    final rowSpace = safe.width * .91 - 2 * inset - 2 * gap;
    final stackScale =
        stackSpace / (preferredCell * grid.rows + painting.height);
    final rowScale = rowSpace / (preferredCell * grid.columns + painting.width);
    final split = rowSpace >= 620 && rowScale > stackScale;
    final scale = split ? rowScale : stackScale;
    final maxGridHeight = split
        ? height - rail
        : stackSpace - BoardStyle.minSceneHeight;
    final minCell = math.max(42.0, BoardStyle.resultMinWidth / grid.columns);
    final cell = math.min(
      maxGridHeight / grid.rows,
      math.min(preferredCell, math.max(minCell, preferredCell * scale)),
    );
    final boardWidth = cell * grid.columns;
    final artWidth = split
        ? math.min(600.0, rowSpace - boardWidth)
        : math.min(780.0, safe.width - 2 * gap);
    final artHeight = math.min(
      artWidth / PaintedPuzzleScene.aspectRatio,
      split ? height - _headingHeight - gap : stackSpace - cell * grid.rows,
    );
    final artGap =
        !split && GameViewport.isPortraitTablet(MediaQuery.sizeOf(context))
        ? math.min(gap, BoardStyle.sceneGap)
        : gap;
    final illustration = SizedBox(
      width: artWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: artGap,
        children: [header, _scene(artWidth, artHeight + 2 * (gap - artGap))],
      ),
    );
    final tray = _tray(
      boardWidth,
      chapter: chapter,
      showResult: widget.result != null,
    );
    return Center(
      child: Flex(
        direction: split ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        spacing: split ? 2 * gap : artGap,
        children: [illustration, tray],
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
    final gridSpace = available - (_inlineNumber ? _numberOverhang : 0);
    final minScene = math.min(
      BoardStyle.minSceneHeight - reserved,
      gridSpace * .2,
    );
    final boardWidth = math.min(
      box.maxWidth - 2 * inset,
      (gridSpace - minScene) * grid.aspectRatio,
    );
    final boardHeight = boardWidth / grid.aspectRatio;
    final sceneHeight = available - boardHeight;
    final resultOnBoard =
        boardHeight >= BoardStyle.resultMinHeight &&
        boardWidth >= BoardStyle.resultMinWidth;
    final board = Column(
      children: [
        _scene(boardWidth, sceneHeight),
        const SizedBox(height: BoardStyle.sceneGap),
        _tray(
          boardWidth,
          chapter: chapter,
          showResult: widget.result != null && resultOnBoard,
        ),
      ],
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

  bool get _large =>
      GameViewport.isLarge(MediaQuery.sizeOf(context)) &&
      widget.puzzle.elements != null;
  bool get _compact => MediaQuery.sizeOf(context).height < 720;
  bool get _inlineNumber =>
      widget.puzzle.elements != null &&
      !_large &&
      _compact &&
      MediaQuery.paddingOf(context).horizontal > 0;
  double get _medallion => _compact ? 50 : 58;
  double get _numberOverhang => _medallion - 13;
  double get _numberOffset => _inlineNumber ? 0 : _numberOverhang;
  double get _headingHeight => _numberOffset + (_compact ? 76 : 94);

  Widget _chapterHeader(AppLocalizations strings, ChapterPainting chapter) {
    final large = _large;
    final compact = _compact;
    final inline = _inlineNumber;
    final controlSize = inline ? 48.0 : BoardStyle.controlSize;
    final titleInset = inline ? 97.0 : 57.0;
    final laterLevel = widget.phase > 100;
    const inlineDiameter = 38.0;
    const inlineOverlap = 15.0;
    final number = Semantics(
      label: strings.puzzleNumber(widget.phase),
      excludeSemantics: true,
      child: SizedBox.square(
        key: const Key('puzzle-phase-number'),
        dimension: inline ? inlineDiameter : _medallion,
        child: ChapterMedallion(
          chapter: chapter,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: (inline ? 2 : 4) + (laterLevel ? 2 : 0),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                strings.puzzleIndex(widget.phase),
                maxLines: 1,
                softWrap: false,
                style: displayType(laterLevel ? 30 : 33)
                    .copyWith(height: 1.1, color: const Color(0xFFFFFFFF)),
              ),
            ),
          ),
        ),
      ),
    );

    Widget control(String tooltip, VoidCallback action, Widget icon) {
      return IconButton(
        tooltip: tooltip,
        onPressed: action,
        style: IconButton.styleFrom(
          foregroundColor: chapter.ink,
          fixedSize: Size.square(controlSize),
          padding: EdgeInsets.zero,
        ),
        icon: icon,
      );
    }

    final settings = Builder(
      builder: (context) => IconButton(
        tooltip: strings.settings,
        onPressed: () => SettingsScope.show(context),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          padding: EdgeInsets.zero,
        ),
        icon: const PaintedIcon(TrailArt.settings, size: 32),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: BoardStyle.headerWidth),
      child: SizedBox(
        key: const Key('puzzle-header'),
        width: double.infinity,
        height: _headingHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              top: _numberOffset,
              left: inline ? 15 : 0,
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
                      Padding(
                        padding: EdgeInsets.only(left: inline ? 9 : 0),
                        child: control(
                          strings.returnToPath,
                          widget.onBack,
                          Padding(
                            padding: EdgeInsets.only(left: inline ? 8 : 0),
                            child: const Icon(Icons.route_outlined, size: 28),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          if (inline) settings,
                          control(
                            strings.howToPlay,
                            widget.onHelp,
                            const StoryCards(help: true, scale: .94),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: _numberOffset,
              bottom: 0,
              left: titleInset,
              right: titleInset,
              child: StoryPlaque(
                key: _headerAnchor,
                title: widget.title,
                subtitle: widget.objective,
                singleLine: true,
                wrapSubtitle: compact,
                titleSize: large ? (compact ? 23 : 29) : (compact ? 20 : 24),
                titleColor: chapter.ink,
                borderColor: chapter.accent,
                horizontalPadding: inline ? 16 : 6,
                topPadding: inline ? 5 : 18,
                bottomPadding: inline ? 10 : 4,
                subtitleStyle: labelType.copyWith(
                  color: chapter.ink.withValues(alpha: .92),
                  fontSize: inline ? 12 : (large ? 17 : 14),
                  height: compact ? 1.1 : null,
                  letterSpacing: .05,
                ),
              ),
            ),
            if (inline)
              Positioned(
                left: titleInset + inlineOverlap - inlineDiameter,
                top: 0,
                bottom: 0,
                child: Center(child: number),
              )
            else
              Positioned(top: 8, child: number),
            if (!inline) Positioned(right: 5, top: 0, child: settings),
          ],
        ),
      ),
    );
  }

  Widget _tray(
    double boardWidth, {
    required ChapterPainting chapter,
    required bool showResult,
  }) {
    const inset = BoardStyle.trayInset;
    const railGap =
        inset - (BoardStyle.statusHeight - BoardStyle.readoutHeight) / 2;
    return SizedBox(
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
