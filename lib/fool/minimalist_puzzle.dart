part of 'puzzle_page.dart';

extension _MinimalistPuzzle on _PuzzlePageState {
  Widget _minimalistPuzzle(AppLocalizations strings) {
    return Scaffold(
      body: PaperSurface(
        child: SafeArea(
          left: false,
          right: false,
          minimum: const EdgeInsets.only(top: 5, bottom: 9),
          child: LayoutBuilder(
            builder: (context, box) {
              final safe = MediaQuery.paddingOf(context);
              final sides = EdgeInsets.only(
                left: math.max(BoardStyle.outerPadding, safe.left),
                right: math.max(BoardStyle.outerPadding, safe.right),
              );
              final contentWidth = box.maxWidth - sides.horizontal;
              final wide =
                  contentWidth >= BoardStyle.wideBreakpoint &&
                  box.maxWidth > box.maxHeight;
              final scaler = MediaQuery.textScalerOf(context);
              final headerSpace = wide
                  ? 58.0
                  : 132 * scaler.scale(1).clamp(1, 2);
              final maxWidth = wide
                  ? contentWidth -
                        BoardStyle.sidebarWidth -
                        BoardStyle.sidebarGap
                  : box.maxWidth -
                        math.max(BoardStyle.gridGutter, safe.left) -
                        math.max(BoardStyle.gridGutter, safe.right);
              final sceneRatio = SceneLayout.ratio + 1;
              final tableauRatio = 1 / _size.aspectRatio + 1 / sceneRatio;
              final words = puzzleWords(strings, _puzzle.textKey);
              final titleStyle = displayType(wide ? 29 : 34);
              final nominalHeight =
                  box.maxHeight -
                  headerSpace -
                  BoardStyle.spacing -
                  BoardStyle.frameWidth * 4 -
                  _statusHeight;
              final availableHeight = wide
                  ? nominalHeight
                  : math.min(
                      nominalHeight,
                      box.maxHeight -
                          kMinInteractiveDimension -
                          10 -
                          BoardStyle.spacing * 2 -
                          BoardStyle.frameWidth * 4 -
                          _statusHeight -
                          _minimalistHeadingHeight(
                            context,
                            words,
                            contentWidth,
                            titleStyle,
                          ),
                    );
              final boardWidth = math.max(
                1.0,
                math.min(
                  maxWidth - 2 * BoardStyle.frameWidth,
                  availableHeight / tableauRatio,
                ),
              );
              final width = boardWidth + 2 * BoardStyle.frameWidth;
              final panelHeight = boardWidth / sceneRatio;
              final heading = _minimalistHeading(words, titleStyle);
              final resultOnBoard =
                  boardWidth / _size.aspectRatio >= BoardStyle.resultMinHeight;
              final board = _minimalistTableau(
                strings,
                width,
                panelHeight,
                boardWidth,
                showResult: _showResult && resultOnBoard,
              );
              final content = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _minimalistNavigation(strings, sides),
                  const SizedBox(height: 5),
                  if (wide)
                    Padding(
                      padding: sides,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: BoardStyle.sidebarWidth,
                            child: heading,
                          ),
                          const SizedBox(width: BoardStyle.sidebarGap),
                          board,
                        ],
                      ),
                    )
                  else ...[
                    Padding(padding: sides, child: heading),
                    const SizedBox(height: 5),
                    Padding(
                      padding: EdgeInsets.only(
                        left: safe.left,
                        right: safe.right,
                      ),
                      child: Center(child: board),
                    ),
                    const SizedBox(height: BoardStyle.spacing),
                  ],
                ],
              );
              final positioned = Align(
                alignment: wide ? Alignment.center : const Alignment(0, -.30),
                child: content,
              );
              return _showResult && !resultOnBoard
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        positioned,
                        BlockSemantics(child: _result(strings)),
                      ],
                    )
                  : positioned;
            },
          ),
        ),
      ),
    );
  }

  Widget _minimalistNavigation(AppLocalizations strings, EdgeInsets sides) {
    final link = _visibleLink;
    final trailingInset = Directionality.of(context) == TextDirection.ltr
        ? sides.right
        : sides.left;
    return Stack(
      alignment: Alignment.center,
      children: [
        PositionedDirectional(
          start: 0,
          end: trailingInset + kMinInteractiveDimension,
          child: const Divider(
            key: Key('fool-header-rule'),
            height: 1,
            color: rule,
          ),
        ),
        Padding(
          padding: sides,
          child: Row(
            children: [
              PaperSurface(
                child: IconButton(
                  onPressed: _returnToPath,
                  tooltip: strings.returnToPath,
                  icon: const Icon(Icons.route_outlined),
                ),
              ),
              PaperSurface(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(2, 4, 10, 4),
                  child: Text(
                    strings.puzzleIndex(widget.phaseNumber),
                    semanticsLabel: strings.puzzleNumber(widget.phaseNumber),
                    style: labelType.copyWith(color: mutedInk),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (link != null)
                        PaperSurface(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              strings.linkMovesRemaining(link.movesLeft),
                              style: labelType.copyWith(color: blue),
                            ),
                          ),
                        ),
                      if (_deal.guide != null)
                        PaperSurface(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Semantics(
                              label: strings.guideStepProgress(
                                _deal.moves + 1,
                                _deal.guideLength,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 5,
                                runSpacing: 3,
                                children: [
                                  for (var i = 0; i < _deal.guideLength; i++)
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: i < _deal.moves
                                            ? ink
                                            : i == _deal.moves
                                            ? gold
                                            : Colors.transparent,
                                        border: Border.all(
                                          color: i <= _deal.moves ? ink : rule,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              PaperSurface(
                child: PuzzleHelpButton(onPressed: _showHelp, minimalist: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  TextStyle get _minimalistObjectiveStyle =>
      labelType.copyWith(fontSize: 14, color: mutedInk);

  double _minimalistHeadingHeight(
    BuildContext context,
    ({String title, String objective}) words,
    double width,
    TextStyle titleStyle,
  ) {
    final inheritedStyle = DefaultTextStyle.of(context).style;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
    double measure(String text, TextStyle style) {
      painter.text = TextSpan(text: text, style: inheritedStyle.merge(style));
      painter.layout(maxWidth: width);
      return painter.height;
    }

    final height =
        measure(words.title, titleStyle) +
        5 +
        measure(words.objective, _minimalistObjectiveStyle);
    painter.dispose();
    return math.max(height, 50.0);
  }

  Widget _minimalistHeading(
    ({String title, String objective}) words,
    TextStyle titleStyle,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(header: true, child: Text(words.title, style: titleStyle)),
      const SizedBox(height: 5),
      Text(words.objective, style: _minimalistObjectiveStyle),
    ],
  );

  Widget _minimalistTableau(
    AppLocalizations strings,
    double width,
    double sceneHeight,
    double boardWidth, {
    required bool showResult,
  }) => SizedBox(
    width: width,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _minimalistFrame(_scene(width, sceneHeight)),
        const SizedBox(height: BoardStyle.spacing),
        _minimalistFrame(
          ColoredBox(
            color: parchment,
            child: SizedBox(
              width: boardWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: ink,
                          width: BoardStyle.frameWidth,
                        ),
                      ),
                    ),
                    position: DecorationPosition.foreground,
                    child: _statusRail(strings),
                  ),
                  _boardSurface(strings, boardWidth, showResult: showResult),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _minimalistFrame(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: ink,
      border: Border.all(color: ink, width: BoardStyle.frameWidth),
      boxShadow: const [
        BoxShadow(color: Color(0xFFC6B897), offset: Offset(3, 3)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(BoardStyle.frameWidth),
      child: child,
    ),
  );

  Widget _minimalistWinResult(AppLocalizations strings) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      if (widget.fragmentReward case final reward?)
        Semantics(
          container: true,
          label: strings.journeyFragmentFound,
          excludeSemantics: true,
          child: DecoratedBox(
            key: const Key('fragment-reward-box'),
            decoration: BoxDecoration(
              color: parchment,
              border: Border.all(color: rule),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                spacing: 10,
                children: [
                  SizedBox(
                    width: 52,
                    height: 44,
                    child: CustomPaint(
                      painter: _FragmentRewardPainter(widget.artwork, reward),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      strings.journeyFragmentFound,
                      style: labelType.copyWith(
                        letterSpacing: 0,
                        fontSize: 14,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      Semantics(
        label: strings.starRating(_deal.stars),
        excludeSemantics: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Icon(
                i < _deal.stars
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: i < _deal.stars ? rust : rule,
                size: 27,
              ),
          ],
        ),
      ),
    ],
  );
}
