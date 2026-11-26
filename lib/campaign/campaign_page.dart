import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../display_card.dart';
import '../tarot_card_face.dart';
import '../fool/fool_fragments.dart';
import '../fool/help_progress.dart';
import '../fool/puzzle_definition.dart';
import '../fool/puzzle_page.dart';
import '../fool/puzzle_presentation.dart';
import '../fool/tableau_art.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../lives_indicator.dart';
import '../visuals.dart';
import 'fool_journey.dart';
import 'phase_preview.dart';

part 'minimalist_path.dart';

class CampaignPage extends StatefulWidget {
  const CampaignPage({
    required this.catalog,
    required this.artwork,
    required this.lives,
    required this.unlockedIndex,
    required this.helpProgress,
    required this.onClear,
    required this.routes,
    super.key,
  });

  final PuzzleCatalog catalog;
  final Artwork artwork;
  final LifePool lives;
  final ValueListenable<int> unlockedIndex;
  final HelpProgress helpProgress;
  final void Function(PuzzleDefinition) onClear;
  final RouteObserver<PageRoute<dynamic>> routes;

  @override
  State<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends State<CampaignPage> with RouteAware {
  final _scroll = ScrollController();
  var _phaseSpacing = CampaignStyle.phaseSpacing;
  late var _minimalistCards = DisplayCard.shuffled();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(
        math.min(
          math.min(
                widget.unlockedIndex.value,
                widget.catalog.puzzles.length - 1,
              ) *
              _phaseSpacing,
          _scroll.position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.artwork.isMinimalist) return;
    _phaseSpacing = _MinimalistCampaignStyle.phaseSpacing;
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) widget.routes.subscribe(this, route);
  }

  @override
  void didPopNext() => _refreshMinimalistCards();

  void _refreshMinimalistCards() {
    if (widget.artwork.isMinimalist) {
      setState(
        () => _minimalistCards = DisplayCard.shuffled(
          previousFirst: _minimalistCards.first,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.routes.unsubscribe(this);
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openPreview(int phase) async {
    if (phase > widget.unlockedIndex.value ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final play = await showDialog<bool>(
      context: context,
      builder: (context) => PhasePreview(
        puzzle: widget.catalog.puzzles[phase],
        phaseNumber: phase + 1,
        artwork: widget.artwork,
        lives: widget.lives,
        onPlay: () => Navigator.of(context).pop(true),
      ),
    );
    if (!mounted) return;
    if (play == true &&
        phase <= widget.unlockedIndex.value &&
        widget.lives.remaining > 0) {
      Navigator.of(context).push(_puzzleRoute(phase));
    } else {
      _refreshMinimalistCards();
    }
  }

  Set<FoolFragment> _earnedFragments() => {
    for (final puzzle in widget.catalog.puzzles.take(
      widget.unlockedIndex.value,
    ))
      ?FoolFragment.byPhase[puzzle.id],
  };

  MaterialPageRoute<void> _puzzleRoute(int phase) {
    final puzzle = widget.catalog.puzzles[phase];
    final hasNext = widget.catalog.next(puzzle) != null;
    final firstClear = phase == widget.unlockedIndex.value;
    final fragmentReward = firstClear ? FoolFragment.byPhase[puzzle.id] : null;
    final assemblesJourney = fragmentReward == FoolFragment.values.last;
    final earnsLeap = firstClear && puzzle.id == foolFirstReading;
    return MaterialPageRoute(
      builder: (context) => PuzzlePage(
        puzzle: puzzle,
        phaseNumber: phase + 1,
        artwork: widget.artwork,
        lives: widget.lives,
        helpProgress: widget.helpProgress,
        onClear: () => widget.onClear(puzzle),
        fragmentReward: fragmentReward,
        onWinReward: earnsLeap
            ? (context) => showFoolJourney(
                context,
                widget.artwork,
                _earnedFragments(),
                leapAcquired: true,
                acquiring: true,
              )
            : null,
        continueLabel: assemblesJourney
            ? AppLocalizations.of(context)!.viewFoolJourney
            : null,
        onContinue: hasNext || assemblesJourney
            ? (context) async {
                if (assemblesJourney) {
                  await showFoolJourney(
                    context,
                    widget.artwork,
                    _earnedFragments(),
                  );
                  if (!context.mounted) return;
                }
                Navigator.of(context).pop();
                if (hasNext) {
                  await _openPreview(phase + 1);
                }
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.artwork.isMinimalist) return _buildMinimalistPath(context);
    final strings = AppLocalizations.of(context)!;
    final puzzles = widget.catalog.puzzles;
    final leadingBleed = StoryEdgeControl.insetOf(context, leading: true);
    final trailingBleed = StoryEdgeControl.insetOf(context, leading: false);
    return Scaffold(
      key: const Key('campaign-path'),
      body: IllustratedWorld(
        landscape: StoryLandscape.journey,
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(7, 5, 7, 9),
          child: LayoutBuilder(
            builder: (context, frame) {
              const homeWidth = 62.0;
              final livesWidth = math.min(110.0, frame.maxWidth * .32);
              final titleWidth = frame.maxWidth - homeWidth - livesWidth;
              final leftWidth = Directionality.of(context) == TextDirection.ltr
                  ? homeWidth
                  : livesWidth;
              final titleCenter = leftWidth + titleWidth / 2;
              return Column(
                children: [
                  Stack(
                    children: [
                      Positioned(
                        left: titleCenter - 13,
                        width: 26,
                        top: 0,
                        bottom: 0,
                        child: const CustomPaint(
                          key: Key('campaign-title-trail'),
                          painter: _TitleTrailPainter(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            SizedBox(
                              width: homeWidth,
                              child: StoryEdgeControl(
                                leading: true,
                                bleed: leadingBleed,
                                child: TrailButton(
                                  tooltip: strings.home,
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(Icons.home_outlined),
                                  emphasized: true,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Tooltip(
                                  message: strings.viewFoolJourney,
                                  child: TextButton(
                                    key: const Key('view-fool-journey'),
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 48),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                    ),
                                    onPressed: () => showFoolJourney(
                                      context,
                                      widget.artwork,
                                      _earnedFragments(),
                                      leapAcquired: puzzles
                                          .take(widget.unlockedIndex.value)
                                          .any(
                                            (puzzle) =>
                                                puzzle.id == foolFirstReading,
                                          ),
                                    ),
                                    child: StoryPlaque(
                                      title: strings.foolChapter,
                                      titleSize: (titleWidth * .19).clamp(
                                        19.0,
                                        29.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: livesWidth,
                              child: StoryEdgeControl(
                                leading: false,
                                bleed: trailingBleed,
                                child: LivesIndicator(
                                  lives: widget.lives,
                                  onPath: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, view) {
                        final width = math.min(
                          view.maxWidth,
                          CampaignStyle.maxWidth,
                        );
                        _phaseSpacing = math.min(
                          CampaignStyle.phaseSpacing,
                          math.max(
                            CampaignStyle.minimumPhaseSpacing,
                            view.maxHeight * CampaignStyle.phaseSpacingFraction,
                          ),
                        );
                        final lowerMargin = math.min(
                          CampaignStyle.lowerMargin,
                          view.maxHeight * .22,
                        );
                        final routeHeight =
                            lowerMargin +
                            CampaignStyle.upperMargin +
                            _phaseSpacing * (puzzles.length - 1);
                        final height = math.max(view.maxHeight, routeHeight);
                        const landmarks = [.46, .65, .53];
                        final stops = [
                          for (var index = 0; index < puzzles.length; index++)
                            Offset(
                              index < landmarks.length
                                  ? width * landmarks[index]
                                  : width / 2 +
                                        math.sin(index * 1.55 - .33) *
                                            math.min(width * .16, 72),
                              height - lowerMargin - index * _phaseSpacing,
                            ),
                        ];
                        const foolClearance = CampaignStyle.medallion / 2 + 14;
                        final foolLeftLimit = stops.first.dx - foolClearance;
                        final foolWidth = math.min(
                          math.min(
                            width * .26,
                            math.max(1.0, foolLeftLimit - 6),
                          ),
                          view.maxHeight *
                              .31 *
                              Art.fool.rasterSize!.aspectRatio,
                        );
                        final foolHeight =
                            foolWidth / Art.fool.rasterSize!.aspectRatio;
                        return SingleChildScrollView(
                          controller: _scroll,
                          reverse: true,
                          child: Center(
                            child: SizedBox(
                              width: width,
                              height: height,
                              child: ValueListenableBuilder<int>(
                                valueListenable: widget.unlockedIndex,
                                builder: (context, unlocked, child) => Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CustomPaint(
                                      painter: _TrailPainter(
                                        stops,
                                        unlocked,
                                        _scroll,
                                        view.maxHeight,
                                        titleCenter -
                                            (view.maxWidth - width) / 2,
                                      ),
                                    ),
                                    Positioned(
                                      left: foolLeftLimit - foolWidth,
                                      top:
                                          stops.first.dy -
                                          foolHeight +
                                          math.min(30, lowerMargin * .55),
                                      child: FoolSprite(width: foolWidth),
                                    ),
                                    for (final (index, puzzle)
                                        in puzzles.indexed)
                                      _phase(
                                        strings,
                                        puzzle,
                                        stops[index],
                                        index,
                                        unlocked,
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
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _phase(
    AppLocalizations strings,
    PuzzleDefinition puzzle,
    Offset stop,
    int index,
    int unlocked,
  ) {
    final title = puzzleWords(strings, puzzle.textKey).title;
    const tapHeight = CampaignStyle.medallion + 22;
    const titleWidth = 170.0;
    const labelHeight = 29.0;
    final locked = index > unlocked;
    final current = index == unlocked;
    final open = locked ? null : () => _openPreview(index);

    return Positioned(
      left: stop.dx - titleWidth / 2,
      top: stop.dy - tapHeight / 2,
      width: titleWidth,
      height: tapHeight + labelHeight,
      child: Semantics(
        sortKey: OrdinalSortKey(index.toDouble()),
        label: strings.labelWithDetail(
          strings.phaseLabel(index + 1, title),
          suitNames(strings, puzzle.scoringSuits),
        ),
        value: locked ? strings.lockedPhase : null,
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
                children: [
                  SizedBox(
                    height: tapHeight,
                    child: Center(
                      child: _pin(
                        phaseId: puzzle.id,
                        number: strings.puzzleIndex(index + 1),
                        locked: locked,
                        current: current,
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: paper,
                      border: Border.all(
                        color: const Color(0xFF4C3528),
                        width: 1.4,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x604B3822),
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: SizedBox(
                        height: labelHeight - 10,
                        child: Center(
                          widthFactor: 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(title, style: labelType),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pin({
    required String phaseId,
    required String number,
    required bool locked,
    required bool current,
  }) {
    final pin = StagePin(
      key: Key('phase-medallion-$phaseId'),
      number: number,
      locked: locked,
      current: current,
    );
    return current
        ? CustomPaint(
            painter: const _PlayRays(),
            child: Padding(padding: const EdgeInsets.all(10), child: pin),
          )
        : pin;
  }
}

class _PlayRays extends CustomPainter {
  const _PlayRays();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = CampaignStyle.medallion / 2;
    final paint = Paint()
      ..color = const Color(0xFFF3BD4D)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    for (var i = 0; i < 7; i++) {
      final angle = math.pi + i * math.pi / 6;
      final ray = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + ray * (radius + 4),
        center + ray * (radius + 9),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayRays oldDelegate) => false;
}

class _TitleTrailPainter extends CustomPainter {
  const _TitleTrailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final segment = Path()
      ..moveTo(x, size.height / 2)
      ..lineTo(x, size.height + 1);
    _drawTrail(canvas, segment, false);
  }

  @override
  bool shouldRepaint(_TitleTrailPainter oldDelegate) => false;
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(
    this.stops,
    this.unlocked,
    this.scroll,
    this.viewportHeight,
    this.titleAnchor,
  ) : super(repaint: scroll);

  final List<Offset> stops;
  final int unlocked;
  final ScrollController scroll;
  final double viewportHeight;
  final double titleAnchor;

  @override
  void paint(Canvas canvas, Size size) {
    final visibleTop = math.max(
      0.0,
      size.height - viewportHeight - (scroll.hasClients ? scroll.offset : 0),
    );
    final points = [
      ...stops.where((stop) => stop.dy > visibleTop),
      Offset(titleAnchor, visibleTop),
    ];
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      final climb = from.dy - to.dy;
      final swing =
          math.min(size.width * .23, climb * .48) * (i.isEven ? 1 : -1);
      final segment = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(
          from.dx + swing,
          from.dy - climb * .30,
          to.dx + (i == points.length - 2 ? 0 : swing),
          to.dy + climb * .31,
          to.dx,
          to.dy,
        );
      _drawTrail(canvas, segment, i < unlocked);
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked ||
      oldDelegate.viewportHeight != viewportHeight ||
      oldDelegate.titleAnchor != titleAnchor ||
      oldDelegate.scroll != scroll ||
      !listEquals(oldDelegate.stops, stops);
}

void _drawTrail(Canvas canvas, Path segment, bool cleared) {
  Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;
  canvas.drawPath(
    segment.shift(const Offset(0, 2)),
    stroke(const Color(0x684C3528), 24),
  );
  canvas.drawPath(segment, stroke(const Color(0xFFF6E5B5), 23));
  for (final metric in segment.computeMetrics()) {
    for (var position = 0.0; position < metric.length; position += 14) {
      canvas.drawPath(
        metric.extractPath(position, math.min(position + 6, metric.length)),
        stroke(cleared ? rust : const Color(0xFF4C3528), 2.4),
      );
    }
  }
}
