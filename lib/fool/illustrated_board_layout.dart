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
    this.fitSubject = false,
    this.headerStatus = const SizedBox.shrink(),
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
  final Widget headerStatus;
  final Widget Function(double width) goals;
  final int remaining;
  final Widget? control;
  final bool fitSubject;
  final double minimumRailWidth;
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
    final screen = MediaQuery.sizeOf(context);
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
        fitSubject: widget.fitSubject,
        trayAnchor: _trayAnchor,
        feedback: widget.feedback,
        animation: widget.animation,
        child: SafeArea(
          minimum: IllustratedBoardLayout.safeInsets,
          child: Column(
            children: [
              ChapterTheme(
                chapter: chapter,
                child: _chapterHeader(strings, chapter),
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
                    builder: (context, box) => archive
                        ? _archiveTableau(box, screen)
                        : _chapterTableau(chapter, box, screen.width),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _archiveTableau(BoxConstraints box, Size screen) {
    final composition = GameplayComposition.forScene(widget.puzzle.scene);
    const inset = BoardStyle.trayInset;
    final maxBoardWidth = box.maxWidth - 2 * inset;
    final vertical = math.max(
      2.0,
      box.maxHeight - BoardStyle.statusHeight - BoardStyle.sceneGap - 2 * inset,
    );
    final portraitGap = composition.portraitGapFor(
      screen.width,
      widget.puzzle.targets.values.map((target) => target.label),
    );
    const targetPitch = BoardStyle.portraitTargetCellPitch;
    final canFitTargetPitch =
        maxBoardWidth >= widget.puzzle.size.columns * targetPitch;
    const sceneChromeHeight =
        BoardStyle.headingStatusHeight + BoardStyle.sceneGap;
    final subjectGap = composition.portraitGapFor(screen.width, const []);
    final sceneLimit = vertical * .56;
    final minimumSceneReserve = (subjectGap - sceneChromeHeight).clamp(
      vertical * .20,
      sceneLimit,
    );
    final maximumSceneReserve =
        (canFitTargetPitch
                ? vertical - widget.puzzle.size.rows * targetPitch
                : vertical)
            .clamp(minimumSceneReserve, sceneLimit);
    final sceneReserve = (portraitGap - sceneChromeHeight).clamp(
      minimumSceneReserve,
      maximumSceneReserve,
    );
    final boardWidth = math.max(
      1.0,
      math.min(
        maxBoardWidth,
        (vertical - sceneReserve) * widget.puzzle.size.aspectRatio,
      ),
    );
    final boardHeight = boardWidth / widget.puzzle.size.aspectRatio;
    final sceneHeight = vertical - boardHeight;
    final resultOnBoard =
        boardHeight >= BoardStyle.resultMinHeight &&
        boardWidth >= BoardStyle.resultMinWidth;
    final board = _tableau(
      math.max(1.0, sceneHeight),
      boardWidth,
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

  Widget _chapterTableau(
    ChapterPainting chapter,
    BoxConstraints box,
    double screenWidth,
  ) {
    const inset = BoardStyle.trayInset;
    final grid = widget.puzzle.size;
    final available =
        box.maxHeight -
        BoardStyle.statusHeight -
        2 * inset -
        BoardStyle.sceneGap;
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
    return _tableau(
      available - boardWidth / grid.aspectRatio,
      boardWidth,
      chapter: chapter,
      showResult: false,
    );
  }

  Widget _tableau(
    double sceneHeight,
    double boardWidth, {
    ChapterPainting chapter = ChapterPainting.fool,
    required bool showResult,
  }) {
    const inset = BoardStyle.trayInset;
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
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: chapter.accent, width: .85),
            ),
            child: Padding(
              key: _trayAnchor,
              padding: const EdgeInsets.all(BoardStyle.trayInkInset),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.5),
                  border: Border.all(
                    color: chapter.accent.withValues(alpha: .45),
                    width: .7,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    inset - BoardStyle.trayInkInset,
                    inset / 2 - BoardStyle.trayInkInset,
                    inset - BoardStyle.trayInkInset,
                    inset - BoardStyle.trayInkInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _BoardRail(
                        chapter: chapter,
                        goals: widget.goals,
                        remaining: widget.remaining,
                        control: widget.control,
                      ),
                      const SizedBox(height: inset / 2),
                      widget.board(boardWidth, showResult),
                    ],
                  ),
                ),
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
            child: BoardReadout(
              key: const Key('board-suits-background'),
              borderColor: chapter.accent,
              readoutHeight: BoardStyle.readoutHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: BoardStyle.goalInset,
                vertical: 4,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  child: goals(constraints.maxWidth),
                ),
              ),
            ),
          ),
          CustomPaint(
            key: const Key('board-readout-link'),
            painter: _ReadoutLink(chapter.accent),
            child: SizedBox.square(
              dimension: BoardStyle.statusHeight,
              child: control,
            ),
          ),
          SizedBox(
            width: BoardStyle.moveWidth,
            child: Semantics(
              label: strings.movesRemaining(remaining),
              excludeSemantics: true,
              child: BoardReadout(
                key: const Key('board-moves-background'),
                urgent: urgent,
                borderColor: chapter.accent,
                readoutHeight: BoardStyle.readoutHeight,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    strings.puzzleIndex(remaining),
                    style: boardValueType(
                      22,
                      color: urgent ? rust : chapter.ink,
                    ),
                    key: const Key('board-moves'),
                    maxLines: 1,
                    softWrap: false,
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

class _ReadoutLink extends CustomPainter {
  const _ReadoutLink(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final paper = Paint()..color = Colors.white;
    canvas.drawLine(
      size.centerLeft(Offset.zero),
      size.centerRight(Offset.zero),
      pen,
    );
    final inset = (size.width - BoardControlFace.width) / 4;
    for (final x in [inset, size.width - inset]) {
      final diamond = Path()
        ..moveTo(x, size.height / 2 - 3.25)
        ..relativeLineTo(2.5, 3.25)
        ..relativeLineTo(-2.5, 3.25)
        ..relativeLineTo(-2.5, -3.25)
        ..close();
      canvas.drawPath(diamond, paper);
      canvas.drawPath(diamond, pen);
    }
  }

  @override
  bool shouldRepaint(_ReadoutLink oldDelegate) => color != oldDelegate.color;
}
