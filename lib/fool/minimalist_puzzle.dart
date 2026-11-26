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
                  : math.min(BoardStyle.maxWidth, contentWidth);
              final tableauRatio =
                  1 / _size.aspectRatio + 1 / SceneLayout.ratio;
              double widthFor(double height) => math
                  .min(maxWidth, height / tableauRatio)
                  .clamp(128.0, contentWidth)
                  .toDouble();
              double panelHeightFor(double width) =>
                  (width - BoardStyle.spacing - BoardStyle.frameWidth * 4) /
                  (SceneLayout.ratio + 1);
              final nominalHeight =
                  box.maxHeight - headerSpace - BoardStyle.spacing;
              final headingWidth = widthFor(nominalHeight);
              final suitWidth =
                  panelHeightFor(headingWidth) + BoardStyle.frameWidth * 2;
              final words = puzzleWords(strings, _puzzle.textKey);
              final availableHeight = wide
                  ? nominalHeight
                  : math.min(
                      nominalHeight,
                      box.maxHeight -
                          kMinInteractiveDimension -
                          10 -
                          BoardStyle.spacing * 2 -
                          BoardStyle.frameWidth * 4 -
                          _minimalistHeadingHeight(
                            context,
                            words,
                            headingWidth - suitWidth - 12,
                          ),
                    );
              final width = widthFor(availableHeight);
              final panelHeight = panelHeightFor(width);
              final heading = _minimalistHeading(
                strings,
                words,
                wide: wide,
                suitWidth: suitWidth,
              );
              final boardWidth = math.min(
                width - BoardStyle.frameWidth * 2,
                math.max(1.0, availableHeight - panelHeight) *
                    _size.aspectRatio,
              );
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
                  Padding(
                    padding: sides,
                    child: wide
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: BoardStyle.sidebarWidth,
                                child: heading,
                              ),
                              const SizedBox(width: BoardStyle.sidebarGap),
                              board,
                            ],
                          )
                        : Center(
                            child: SizedBox(
                              width: headingWidth,
                              child: Column(
                                children: [
                                  heading,
                                  const SizedBox(height: 5),
                                  board,
                                  const SizedBox(height: BoardStyle.spacing),
                                ],
                              ),
                            ),
                          ),
                  ),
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
    final showDeck = _turn == null && _deal.leapAvailable;
    final trailingInset = Directionality.of(context) == TextDirection.ltr
        ? sides.right
        : sides.left;
    return Stack(
      alignment: Alignment.center,
      children: [
        PositionedDirectional(
          start: 0,
          end: trailingInset + kMinInteractiveDimension * (showDeck ? 2 : 1),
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
                      if (showDeck)
                        PowerDeck(
                          key: const Key('open-power-deck'),
                          label: strings.powerDeck,
                          powers: [
                            DeckPower(
                              key: const Key('arm-leap'),
                              command: strings.leapPower,
                              symbol: const LeapSymbol(),
                              card: TarotCardFace(
                                key: const Key('deck-fool-card'),
                                title: strings.foolChapter,
                                illustration: SvgPicture.asset(
                                  AppAssets.foolCard,
                                  fit: BoxFit.cover,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              selected: _leapArmed,
                              onSelected: _toggleLeap,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              PaperSurface(
                child: IconButton(
                  onPressed: _showHelp,
                  tooltip: strings.howToPlay,
                  icon: const Icon(Icons.help_outline_rounded),
                ),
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
        measure(words.title, displayType(38)) +
        5 +
        measure(words.objective, _minimalistObjectiveStyle);
    painter.dispose();
    return math.max(height, 50.0);
  }

  Widget _minimalistHeading(
    AppLocalizations strings,
    ({String title, String objective}) words, {
    required bool wide,
    required double suitWidth,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(words.title, style: displayType(wide ? 32 : 38)),
              ),
              const SizedBox(height: 5),
              Text(words.objective, style: _minimalistObjectiveStyle),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: suitWidth,
          child: Center(child: _minimalistMoves(strings, suitWidth)),
        ),
      ],
    );
  }

  Widget _minimalistMoves(AppLocalizations strings, double maxDiameter) {
    final preferredDiameter =
        MediaQuery.textScalerOf(context).scale(21).clamp(21, 34).toDouble() +
        (50.0 - 21);
    return Semantics(
      label: strings.movesRemaining(_deal.movesLeft),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: math.min(preferredDiameter, maxDiameter),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _deal.movesLeft < 5 ? rust : ink,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  strings.puzzleIndex(_deal.movesLeft),
                  style: labelType.copyWith(
                    color: paper,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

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
        Row(
          children: [
            Expanded(child: _minimalistFrame(_scene(boardWidth, sceneHeight))),
            const SizedBox(width: BoardStyle.spacing),
            _minimalistSuitPanel(strings, sceneHeight),
          ],
        ),
        const SizedBox(height: BoardStyle.spacing),
        _minimalistFrame(
          _boardSurface(strings, boardWidth, showResult: showResult),
        ),
      ],
    ),
  );

  Widget _minimalistSuitPanel(AppLocalizations strings, double size) {
    final suits = _puzzle.scoringSuits.toList();
    final mixed = suits.length > 1;
    final radius = mixed ? size * .28 : 0.0;
    final positions = suitOffsets(suits.length, radius, start: -math.pi / 2);
    final symbolSize = size * (mixed ? .42 : .82);

    return _minimalistFrame(
      SizedBox.square(
        key: const Key('fool-suit-panel'),
        dimension: size,
        child: ColoredBox(
          color: parchment,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (mixed)
                SizedBox.square(
                  key: const Key('puzzle-suit-ring'),
                  dimension: 2 * radius,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(
                          color: mutedInk,
                          width: 1.25,
                          strokeAlign: BorderSide.strokeAlignCenter,
                        ),
                      ),
                    ),
                  ),
                ),
              for (final (index, suit) in suits.indexed)
                Transform.translate(
                  offset: positions[index],
                  child: Semantics(
                    key: Key('puzzle-suit-${suit.name}'),
                    label: suitName(strings, suit),
                    image: true,
                    child: SizedBox.square(
                      dimension: symbolSize,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (mixed)
                            SizedBox.square(
                              dimension: symbolSize * .72,
                              child: const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: parchment,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          Positioned.fill(
                            child: CustomPaint(
                              painter: SuitPainter(widget.artwork, {suit}),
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
    );
  }

  Widget _minimalistTargetValue(
    AppLocalizations strings,
    int cell,
    double pitch,
  ) {
    final target = _puzzle.targets[cell]!;
    final progress = _displayProgress(cell);
    return Positioned(
      left: _size.columnOf(cell) * pitch,
      top: (_size.rowOf(cell) + .73) * pitch,
      width: pitch,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Center(
            child: ColoredBox(
              color: ink,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pitch * .07),
                child: Text(
                  strings.targetProgress(progress, target.quota),
                  key: Key('target-value-${_size.cellLabel(cell)}'),
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: paper,
                    fontWeight: FontWeight.w800,
                    fontSize: pitch * .15,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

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
