part of 'campaign_page.dart';

extension _MinimalistPath on _CampaignPageState {
  Widget _buildMinimalistPath(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final puzzles = widget.catalog.puzzles;
    return Scaffold(
      key: const Key('campaign-path'),
      body: PaperSurface(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _MinimalistCampaignStyle.sideInset,
                  5,
                  _MinimalistCampaignStyle.sideInset,
                  10,
                ),
                child: _pathHeader(
                  controls: Padding(
                    padding: _pathControlsPadding,
                    child: _pathControls(strings, illustrated: false),
                  ),
                  title: _journeyButton(
                    strings,
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        border: Border.fromBorderSide(BorderSide(color: rule)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              Semantics(
                                header: true,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 6,
                                  children: [
                                    const Icon(
                                      Icons.style_outlined,
                                      size: _pathCardIconSize,
                                    ),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          strings.foolChapter,
                                          style: displayType(33),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                strings.foolPrologueSubtitle,
                                textAlign: TextAlign.center,
                                style: _pathSubtitleStyle.copyWith(
                                  color: mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: rule),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, view) {
                    final width = math.min(
                      view.maxWidth,
                      _MinimalistCampaignStyle.maxWidth,
                    );
                    final routeHeight =
                        _MinimalistCampaignStyle.lowerMargin +
                        _MinimalistCampaignStyle.upperMargin +
                        _MinimalistCampaignStyle.phaseSpacing *
                            (puzzles.length - 1);
                    final height = math.max(view.maxHeight, routeHeight);
                    final stops = [
                      for (var index = 0; index < puzzles.length; index++)
                        Offset(
                          width / 2 +
                              (index.isEven ? -1 : 1) *
                                  _MinimalistCampaignStyle.phaseLaneOffset,
                          height -
                              _MinimalistCampaignStyle.lowerMargin -
                              index * _MinimalistCampaignStyle.phaseSpacing,
                        ),
                    ];
                    final cardStops = stops.indexed.where(
                      (entry) =>
                          entry.$1 % _MinimalistCampaignStyle.cardCycle < 2,
                    );
                    return SingleChildScrollView(
                      controller: _scroll,
                      reverse: true,
                      child: Center(
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: ValueListenableBuilder<CampaignProgress>(
                            valueListenable: widget.progress,
                            builder: (context, progress, child) => Stack(
                              fit: StackFit.expand,
                              children: [
                                CustomPaint(
                                  painter: _MinimalistTrailPainter(
                                    stops,
                                    progress.unlockedIndex,
                                  ),
                                ),
                                for (final (slot, (index, stop))
                                    in cardStops.indexed)
                                  _minimalistPathCard(
                                    slot,
                                    width,
                                    stop.dy,
                                    right: index.isEven,
                                  ),
                                for (final (index, puzzle) in puzzles.indexed)
                                  _minimalistPhase(
                                    strings,
                                    puzzle,
                                    stops[index],
                                    index,
                                    progress,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _minimalistPathCard(
    int slot,
    double width,
    double stopY, {
    required bool right,
  }) {
    final cardWidth = math.min(
      width * _MinimalistCampaignStyle.cardWidthFraction,
      _MinimalistCampaignStyle.cardMaxWidth,
    );
    final center = width * (right ? .79 : .21);
    return Positioned(
      left: center - cardWidth / 2,
      top: stopY - cardWidth / TarotCardFace.aspectRatio / 2,
      width: cardWidth,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Transform.rotate(
            angle: right ? .12 : -.13,
            child: DisplayCardFace(
              key: ValueKey('path-card-$slot'),
              card: _minimalistCards[slot % _minimalistCards.length],
            ),
          ),
        ),
      ),
    );
  }

  Widget _minimalistPhase(
    AppLocalizations strings,
    PuzzleDefinition puzzle,
    Offset stop,
    int index,
    CampaignProgress progress,
  ) {
    final title = puzzleWords(strings, puzzle.textKey).title;
    final count = puzzle.elements?.goals.length ?? puzzle.scoringSuits.length;
    final positions = suitOffsets(
      count,
      _MinimalistCampaignStyle.suitBadgeRadius,
      start: count.isEven ? -math.pi / 4 : 0,
    );
    const lockRadius = _MinimalistCampaignStyle.lockBadge / 2;
    const medallionRadius = _MinimalistCampaignStyle.medallion / 2;
    final lockOffset = count == 1
        ? medallionRadius +
              _MinimalistCampaignStyle.suitBadgeOverhang -
              lockRadius
        : medallionRadius + lockRadius + 1.0;
    final tapWidth =
        2.0 *
        math.max(
          lockOffset + lockRadius,
          positions.map((offset) => offset.dx.abs()).reduce(math.max) +
              _MinimalistCampaignStyle.suitBadge / 2,
        );
    final tapHeight = math.max(
      _MinimalistCampaignStyle.phaseTapHeight,
      2 * positions.map((offset) => offset.dy.abs()).reduce(math.max) +
          _MinimalistCampaignStyle.suitBadge,
    );
    final locked = !_canPlay(index, progress.unlockedIndex);
    final current = index == progress.unlockedIndex;
    final stars = index < progress.unlockedIndex
        ? progress.stars[puzzle.id]
        : null;
    final open = locked ? null : () => _openPreview(index);

    return Positioned(
      left: stop.dx - tapWidth / 2,
      top: stop.dy - tapHeight / 2,
      width: tapWidth,
      child: Semantics(
        sortKey: OrdinalSortKey(index.toDouble()),
        label: strings.labelWithDetail(
          strings.phaseLabel(index + 1, title),
          puzzle.scoringSuits.isEmpty
              ? strings.elementSalt
              : suitNames(strings, puzzle.scoringSuits),
        ),
        value: locked
            ? strings.lockedPhase
            : stars == null
            ? null
            : strings.starRating(stars),
        button: true,
        enabled: !locked,
        onTap: open,
        child: ExcludeSemantics(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: Key('phase-${puzzle.id}'),
              borderRadius: BorderRadius.circular(tapHeight / 2),
              onTap: open,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: tapHeight,
                    child: _minimalistMedallion(
                      puzzle: puzzle,
                      number: index + 1,
                      locked: locked,
                      border: current ? rust : rule,
                      badgePositions: positions,
                      lockOffset: lockOffset,
                    ),
                  ),
                  if (stars != null) _PathStars(stars),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _minimalistMedallion({
    required PuzzleDefinition puzzle,
    required int number,
    required bool locked,
    required Color border,
    required List<Offset> badgePositions,
    required double lockOffset,
  }) {
    final suits = puzzle.scoringSuits.toList();

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          key: Key('phase-medallion-${puzzle.id}'),
          width: _MinimalistCampaignStyle.medallion,
          height: _MinimalistCampaignStyle.medallion,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: paper,
            shape: BoxShape.circle,
            border: Border.all(color: border, width: 1.6),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: locked ? parchment : ink,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  AppLocalizations.of(context)!.puzzleIndex(number),
                  style: displayType(_MinimalistCampaignStyle.phaseNumberSize)
                      .copyWith(color: locked ? mutedInk : paleGold),
                ),
              ),
            ),
          ),
        ),
        if (locked)
          Transform.translate(
            offset: Offset(-lockOffset, 0),
            child: Container(
              width: _MinimalistCampaignStyle.lockBadge,
              height: _MinimalistCampaignStyle.lockBadge,
              decoration: BoxDecoration(
                color: paper,
                shape: BoxShape.circle,
                border: Border.all(color: border),
              ),
              child: const Icon(Icons.lock_outline, size: 11, color: mutedInk),
            ),
          ),
        if (suits.isEmpty && puzzle.elements != null)
          Transform.translate(
            offset: badgePositions.first,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: paper,
                shape: BoxShape.circle,
                border: Border.all(color: border),
              ),
              child: SizedBox.square(
                dimension: _MinimalistCampaignStyle.suitBadge,
                child: ElementGlyph(ElementTile.salt, widget.artwork),
              ),
            ),
          ),
        for (final (index, suit) in suits.indexed)
          Transform.translate(
            offset: badgePositions[index],
            child: Container(
              key: Key('phase-suit-${puzzle.id}-${suit.name}'),
              width: _MinimalistCampaignStyle.suitBadge,
              height: _MinimalistCampaignStyle.suitBadge,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: paper,
                shape: BoxShape.circle,
                border: Border.all(color: border),
              ),
              child: CustomPaint(painter: SuitPainter(widget.artwork, {suit})),
            ),
          ),
      ],
    );
  }
}

class _MinimalistTrailPainter extends CustomPainter {
  const _MinimalistTrailPainter(this.stops, this.unlocked);

  final List<Offset> stops;
  final int unlocked;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(
      size.width / 2,
      size.height - _MinimalistCampaignStyle.trailEndInset,
    );
    final finish = Offset(
      size.width / 2,
      _MinimalistCampaignStyle.trailEndInset,
    );
    final points = [start, ...stops, finish];
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      final extensionBend = i == points.length - 2
          ? math.min(size.width * .16, (from.dy - to.dy) / 9)
          : 0.0;
      final drift = (to.dx - from.dx) * .22 + extensionBend;
      final bend = (to.dy - from.dy) * .46;
      final segment = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(
          from.dx - drift,
          from.dy + bend,
          to.dx + drift,
          to.dy - bend,
          to.dx,
          to.dy,
        );
      canvas.drawPath(segment, _stroke(rule.withValues(alpha: .17), 13));
      if (i <= unlocked) {
        canvas.drawPath(segment, _stroke(gold, 3));
      } else {
        final metric = segment.computeMetrics().single;
        for (var position = 0.0; position < metric.length; position += 11) {
          canvas.drawPath(
            metric.extractPath(position, math.min(position + 5, metric.length)),
            _stroke(mutedInk.withValues(alpha: .55), 1.8),
          );
        }
      }
    }
    _star(canvas, start, 9, rust);
    _star(canvas, finish, 14, gold);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  void _star(Canvas canvas, Offset center, double radius, Color color) {
    final inset = radius * .23;
    canvas.drawCircle(center, radius + 6, _stroke(rule, 1));
    final star = Path()
      ..addPolygon([
        center.translate(0, -radius),
        center.translate(inset, -inset),
        center.translate(radius, 0),
        center.translate(inset, inset),
        center.translate(0, radius),
        center.translate(-inset, inset),
        center.translate(-radius, 0),
        center.translate(-inset, -inset),
      ], true);
    canvas.drawPath(star, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MinimalistTrailPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked || !listEquals(oldDelegate.stops, stops);
}

abstract final class _MinimalistCampaignStyle {
  static const maxWidth = 460.0;
  static const sideInset = 22.0;
  static const phaseSpacing = 80.0;
  static const phaseLaneOffset = 9.0;
  static const lowerMargin = 106.0;
  static const upperMargin = 110.0;
  static const trailEndInset = 24.0;
  static const medallion = 46.0;
  static const phaseNumberSize = 24.0;
  static const phaseTapHeight = 48.0;
  static const lockBadge = 18.0;
  static const suitBadge = 24.0;
  static const suitBadgeOverhang = 13.0;
  static const suitBadgeRadius =
      (medallion - suitBadge) / 2 + suitBadgeOverhang;
  static const cardWidthFraction = .21;
  static const cardMaxWidth = 80.0;
  static const cardCycle = 4;
}
