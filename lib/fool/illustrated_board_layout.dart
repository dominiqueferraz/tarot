import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../hint_bubble.dart';
import '../dialogs.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'chapter_painting.dart';
import 'painted_puzzle_scene.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';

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

abstract class BoardGoals extends StatelessWidget {
  const BoardGoals({super.key});

  double contentHeight(BuildContext context, double width);
}

class IllustratedBoardLayout extends StatefulWidget {
  const IllustratedBoardLayout({
    required this.puzzle,
    required this.phase,
    required this.title,
    required this.objective,
    required this.onBack,
    required this.onHelp,
    required this.goals,
    required this.remaining,
    this.control,
    required this.board,
    this.result,
    super.key,
  });

  final PuzzleDefinition puzzle;
  final int phase;
  final String title, objective;
  final VoidCallback onBack, onHelp;
  final BoardGoals goals;
  final int remaining;
  final Widget Function(double height)? control;
  final Widget Function(double width, bool showResult) board;
  final Widget Function()? result;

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
    final chapter =
        ChapterPainting.forLevel(widget.phase) ?? ChapterPainting.fool;
    final header = ChapterTheme(
      chapter: chapter,
      child: _chapterHeader(strings, chapter),
    );
    return Scaffold(
      body: GameplayPainting(
        level: widget.phase,
        artAnchor: _artAnchor,
        landscape: MediaQuery.orientationOf(context) == Orientation.landscape,
        headerAnchor: _headerAnchor,
        trayAnchor: _trayAnchor,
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
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => _boardArea(chapter, box),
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
        children: [
          header,
          _scene(
            artWidth,
            artHeight +
                2 * (gap - artGap) +
                (split ? 0 : BoardStyle.sceneAllowance),
          ),
        ],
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
    final gridSpace = available - (_inlineNumber ? _numberOverhang : 0);
    final minScene = math.min(BoardStyle.minSceneHeight, gridSpace * .2);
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
        _scene(boardWidth, sceneHeight + BoardStyle.sceneAllowance),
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

  bool get _large => GameViewport.isLarge(MediaQuery.sizeOf(context));
  bool get _compact => MediaQuery.sizeOf(context).height < 720;
  bool get _inlineNumber =>
      !_large && _compact && MediaQuery.paddingOf(context).horizontal > 0;
  double get _medallion => _inlineNumber ? 42 : (_compact ? 46 : 50);
  double get _numberOverhang => _compact ? 37 : 45;
  double get _numberOffset => _inlineNumber ? 0 : _numberOverhang;
  double get _headingHeight {
    final extra = (MediaQuery.textScalerOf(context).scale(14) - 14).clamp(
      0.0,
      7.0,
    );
    return _numberOffset + (_compact ? 76 : 94) + 4 * extra;
  }

  Widget _chapterHeader(AppLocalizations strings, ChapterPainting chapter) {
    final large = _large;
    final compact = _compact;
    final inline = _inlineNumber;
    const controlSize = BoardStyle.controlSize;
    const iconGap = 14.0;
    const gearWidth = 29.0;
    const cardsWidth = 25.0;
    final multiDigit = widget.phase >= 10;
    final numberWidth = _medallion * CampaignStyle.medallionAspectRatio;
    const inlineOverlap = 15.0;
    final railBorder = Border.all(color: chapter.accent);
    final numberLeft = railBorder.left.width + controlSize;
    final titleRight =
        railBorder.right.width + controlSize + (inline ? controlSize : 0);
    final titleLeft = inline
        ? numberLeft + numberWidth - inlineOverlap
        : titleRight;
    final number = Semantics(
      label: levelBadgeLabel(
        strings,
        strings.puzzleNumber(widget.phase),
        widget.puzzle.difficulty,
      ),
      excludeSemantics: true,
      child: SizedBox(
        key: const Key('puzzle-phase-number'),
        width: numberWidth,
        height: _medallion,
        child: ChapterMedallion(
          chapter: chapter,
          difficulty: widget.puzzle.difficulty,
          child: Center(
            child: SizedBox(
              width: numberWidth * (multiDigit && widget.phase < 100 ? .4 : .6),
              height: _medallion * (multiDigit ? .58 : .64),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  strings.puzzleIndex(widget.phase),
                  maxLines: 1,
                  softWrap: false,
                  style: displayType(multiDigit ? 30 : 33).copyWith(
                    height: 1.1,
                    color: const Color(0xFFFFFFFF),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Widget control(
      String tooltip,
      VoidCallback action,
      Widget icon, {
      EdgeInsets padding = EdgeInsets.zero,
    }) {
      return HintBubble.tooltip(
        message: tooltip,
        child: IconButton(
          onPressed: action,
          style: IconButton.styleFrom(
            foregroundColor: chapter.ink,
            fixedSize: Size.square(controlSize),
            padding: padding,
          ),
          icon: icon,
        ),
      );
    }

    final settings = Builder(
      builder: (context) => HintBubble.tooltip(
        message: strings.settings,
        child: IconButton(
          onPressed: () => SettingsScope.show(context),
          style: IconButton.styleFrom(
            fixedSize: const Size.square(controlSize),
            padding: inline
                ? const EdgeInsets.only(
                    left: 2 * iconGap + gearWidth - controlSize,
                  )
                : EdgeInsets.only(top: compact ? 6 : 0),
          ),
          icon: const PaintedIcon(TrailArt.settings, size: 32),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: BoardStyle.headerWidth),
      child: Container(
        alignment: Alignment.topCenter,
        width: double.infinity,
        height: _headingHeight,
        padding: EdgeInsets.only(bottom: large && !compact ? 10 : 0),
        child: Stack(
          key: const Key('puzzle-header'),
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(
              top: _numberOffset + 7,
              bottom: 7,
              child: Center(
                child: Container(
                  key: const Key('puzzle-header-rail'),
                  height: compact ? 60 : 68,
                  decoration: BoxDecoration(
                    color: chapter.mist,
                    border: railBorder,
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
                      Row(
                        children: [
                          if (inline) settings,
                          control(
                            strings.howToPlay,
                            widget.onHelp,
                            StoryCards(help: true, scale: inline ? .9 : .94),
                            padding: inline
                                ? const EdgeInsets.only(
                                    right:
                                        2 * iconGap + cardsWidth - controlSize,
                                  )
                                : EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.fromLTRB(
                titleLeft,
                _numberOffset,
                titleRight,
                0,
              ),
              constraints: const BoxConstraints(minHeight: 64),
              child: StoryPlaque(
                key: _headerAnchor,
                title: widget.title,
                subtitle: widget.objective,
                singleLine: true,
                adaptiveHeading: true,
                titleSize: large ? 22 : (compact ? 17 : 19),
                titleColor: chapter.ink,
                borderColor: chapter.accent,
                horizontalPadding: inline ? 16 : 12,
                topPadding: inline ? 5 : 18,
                titleLift: inline ? 0 : 4,
                bottomPadding: inline ? 5 : 4,
                subtitleStyle: labelType.copyWith(
                  color: chapter.ink,
                  fontSize: large ? 17 : 16,
                  height: 1.1,
                  letterSpacing: .05,
                ),
              ),
            ),
            if (inline)
              Positioned(
                left: numberLeft,
                top: 0,
                bottom: 0,
                child: Center(child: number),
              )
            else
              Positioned(top: _numberOffset + 18 - _medallion, child: number),
            if (!inline)
              Positioned(right: 0, top: compact ? 0 : 8, child: settings),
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
    const railGap = BoardStyle.railGap;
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
                width: boardWidth,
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
    required this.width,
    required this.chapter,
    required this.goals,
    required this.remaining,
    required this.control,
  });

  final double width;
  final ChapterPainting chapter;
  final BoardGoals goals;
  final int remaining;
  final Widget Function(double height)? control;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final urgent = remaining < 5;
    final reserved = control == null ? 9.0 : BoardStyle.statusHeight;
    var diameter = BoardStyle.readoutHeight;
    for (var pass = 0; pass < 3; pass++) {
      final height = goals.contentHeight(context, width - reserved - diameter);
      final next = height.clamp(34.0, BoardStyle.readoutHeight);
      if (next == diameter) break;
      diameter = next;
    }
    return SizedBox(
      key: const Key('board-rail'),
      height: BoardStyle.statusHeight,
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              key: const Key('board-goals'),
              height: BoardStyle.readoutHeight,
              child: Align(alignment: Alignment.centerLeft, child: goals),
            ),
          ),
          if (control != null)
            SizedBox.square(
              key: const Key('board-control'),
              dimension: BoardStyle.statusHeight,
              child: control!(diameter),
            )
          else
            const SizedBox(width: 9),
          Semantics(
            label: strings.movesRemaining(remaining),
            excludeSemantics: true,
            child: SizedBox.square(
              key: const Key('board-moves-background'),
              dimension: diameter,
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
                            23 * diameter / BoardStyle.readoutHeight,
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
