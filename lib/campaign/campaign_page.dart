import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../display_card.dart';
import '../tarot_card_face.dart';
import '../fool/fool_fragments.dart';
import '../fool/help_progress.dart';
import '../fool/puzzle_definition.dart';
import '../fool/puzzle_help.dart';
import '../fool/puzzle_page.dart';
import '../fool/element_page.dart';
import '../fool/element_level.dart';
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

typedef CampaignProgress = ({int unlockedIndex, Map<String, int> stars});

class CampaignPage extends StatefulWidget {
  const CampaignPage({
    required this.catalog,
    required this.artwork,
    required this.lives,
    required this.progress,
    required this.helpProgress,
    required this.onClear,
    required this.routes,
    this.allowLockedLevels = false,
    super.key,
  });

  final PuzzleCatalog catalog;
  final Artwork artwork;
  final LifePool lives;
  final ValueListenable<CampaignProgress> progress;
  final HelpProgress helpProgress;
  final void Function(PuzzleDefinition, int stars) onClear;
  final RouteObserver<PageRoute<dynamic>> routes;
  final bool allowLockedLevels;

  @override
  State<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends State<CampaignPage> with RouteAware {
  final _scroll = ScrollController();
  var _phaseSpacing = CampaignStyle.phaseSpacing;
  late var _minimalistCards = DisplayCard.shuffled();

  int get _unlockedIndex => widget.progress.value.unlockedIndex;

  bool _canPlay(int phase, int unlockedIndex) =>
      widget.allowLockedLevels || phase <= unlockedIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(
        math.min(
          math.min(_unlockedIndex, widget.catalog.puzzles.length - 1) *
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
    if (!_canPlay(phase, _unlockedIndex) ||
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
        _canPlay(phase, _unlockedIndex) &&
        widget.lives.remaining > 0) {
      final before = _unlockedIndex;
      final reducedMotion = MediaQuery.disableAnimationsOf(context);
      await Navigator.of(context).push(_puzzleRoute(phase));
      if (!mounted || !_scroll.hasClients) return;
      final unlocked = _unlockedIndex;
      if (unlocked > before) {
        final offset = math.min(
          math.min(unlocked, widget.catalog.puzzles.length - 1) * _phaseSpacing,
          _scroll.position.maxScrollExtent,
        );
        if (reducedMotion) {
          _scroll.jumpTo(offset);
        } else {
          await _scroll.animateTo(
            offset,
            duration: GameMotion.durationOf(
              context,
              const Duration(milliseconds: 380),
            ),
            curve: Curves.easeOutCubic,
          );
        }
      }
    } else {
      _refreshMinimalistCards();
    }
  }

  Set<FoolFragment> _earnedFragments() => {
    for (final puzzle in widget.catalog.puzzles.take(_unlockedIndex))
      ?FoolFragment.byPhase[puzzle.id],
  };

  void _showJourney() {
    showFoolJourney(
      context,
      widget.artwork,
      _earnedFragments(),
      linkAcquired: widget.catalog.puzzles
          .take(_unlockedIndex)
          .any((puzzle) => puzzle.linkHand == LinkHand.loaned),
      newBeginnings: widget.catalog.puzzles.first.elements != null,
      foolAcquired: widget.catalog.puzzles
          .take(_unlockedIndex)
          .any((puzzle) => puzzle.awardsFool),
    );
  }

  Widget _journeyButton(AppLocalizations strings, Widget title) => Tooltip(
    message: strings.openFoolCard,
    child: TextButton(
      key: const Key('view-fool-journey'),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: _showJourney,
      child: SizedBox.expand(child: title),
    ),
  );

  Widget _pathHeader({
    required Widget controls,
    required Widget title,
    double controlsWidth = _pathControlsWidth,
  }) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _pathHeaderSpacing,
      children: [
        SizedBox(width: controlsWidth, child: controls),
        Expanded(child: title),
      ],
    ),
  );

  Widget _pathControls(AppLocalizations strings, {required bool illustrated}) {
    void openHome() => Navigator.of(context).pop();

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 4,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: _pathControlSpacing,
          children: [
            if (illustrated)
              TrailButton(
                tooltip: strings.home,
                onPressed: openHome,
                icon: const Icon(Icons.home_outlined),
                emphasized: true,
              )
            else
              IconButton(
                tooltip: strings.home,
                onPressed: openHome,
                icon: const Icon(Icons.home_outlined),
              ),
            SizedBox(
              width: kMinInteractiveDimension,
              child: PuzzleHelpButton(
                onPressed: _showHelp,
                minimalist: !illustrated,
              ),
            ),
          ],
        ),
        LivesIndicator(lives: widget.lives, onPath: illustrated),
      ],
    );
  }

  void _showHelp() {
    final puzzles = widget.catalog.puzzles;
    final current = math.min(_unlockedIndex, puzzles.length - 1);
    if (puzzles[current].elements != null) {
      showElementHelp(context, puzzles[current]);
      return;
    }
    PuzzleHelp.show(
      context,
      puzzle: puzzles[current],
      artwork: widget.artwork,
      progress: widget.helpProgress,
    );
  }

  MaterialPageRoute<void> _puzzleRoute(int phase) {
    final puzzle = widget.catalog.puzzles[phase];
    final locked = phase > _unlockedIndex;
    final helpProgress = locked
        ? HelpProgress(
            catalog: widget.catalog,
            clearedCount: _unlockedIndex,
            saved: widget.helpProgress.revealed
                .map((item) => item.name)
                .toList(),
          )
        : widget.helpProgress;
    final firstClear = phase == _unlockedIndex;
    final fragmentReward = firstClear ? FoolFragment.byPhase[puzzle.id] : null;
    final earnsLink = firstClear && puzzle.linkHand == LinkHand.loaned;
    final earnsFool = firstClear && puzzle.awardsFool;
    final Future<void> Function(BuildContext)? reward = earnsLink || earnsFool
        ? (context) => showFoolJourney(
            context,
            widget.artwork,
            _earnedFragments(),
            linkAcquired: earnsLink,
            foolAcquired: earnsFool,
            acquiring: true,
            newBeginnings: puzzle.elements != null,
          )
        : null;
    void cleared(int stars) => widget.onClear(puzzle, stars);
    return MaterialPageRoute(
      builder: (context) => puzzle.elements != null
          ? ElementPage(
              puzzle: puzzle,
              helpPuzzle:
                  widget.catalog.puzzles[math.max(
                    phase,
                    math.min(_unlockedIndex, widget.catalog.puzzles.length - 1),
                  )],
              artwork: widget.artwork,
              lives: widget.lives,
              onClear: cleared,
              fragment: fragmentReward,
              reward: reward,
            )
          : PuzzlePage(
              puzzle: puzzle,
              phaseNumber: phase + 1,
              artwork: widget.artwork,
              lives: widget.lives,
              helpProgress: helpProgress,
              onClear: cleared,
              fragmentReward: fragmentReward,
              onWinReward: reward,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.artwork.isMinimalist) return _buildMinimalistPath(context);
    final strings = AppLocalizations.of(context)!;
    final puzzles = widget.catalog.puzzles;
    final leadingBleed = StoryEdgeControl.insetOf(context, leading: true);
    return Scaffold(
      key: const Key('campaign-path'),
      body: IllustratedWorld(
        landscape: StoryLandscape.journey,
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(7, 5, 7, 9),
          child: LayoutBuilder(
            builder: (context, frame) {
              const controlsWidth = _pathControlsWidth + _pathHelpCardInset;
              const titleInset = controlsWidth + _pathHeaderSpacing;
              final titleWidth = frame.maxWidth - titleInset;
              final titleCenter =
                  titleWidth / 2 +
                  (Directionality.of(context) == TextDirection.ltr
                      ? titleInset
                      : 0);
              return ValueListenableBuilder<CampaignProgress>(
                valueListenable: widget.progress,
                builder: (context, progress, child) => CustomPaint(
                  key: const Key('campaign-trail'),
                  painter: _TrailPainter(
                    scroll: _scroll,
                    puzzleCount: puzzles.length,
                    unlocked: progress.unlockedIndex,
                    titleCenter: titleCenter,
                  ),
                  child: Column(
                    children: [
                      _pathHeader(
                        controlsWidth: controlsWidth,
                        controls: StoryEdgeControl(
                          leading: true,
                          bleed: leadingBleed,
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            _pathControlsInset,
                            6,
                            _pathControlsInset + _pathHelpCardInset,
                            6,
                          ),
                          child: _pathControls(strings, illustrated: true),
                        ),
                        title: _journeyButton(
                          strings,
                          StoryPlaque(
                            title: strings.foolChapter,
                            subtitle: strings.foolPrologueSubtitle,
                            subtitleStyle: _pathSubtitleStyle.copyWith(
                              color: const Color(0xFF6A4930),
                            ),
                            leading: const Icon(
                              Icons.style_outlined,
                              size: _pathCardIconSize,
                              color: Color(0xFF412720),
                            ),
                            titleSize: (titleWidth * .16).clamp(23.0, 34.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: _mapHeaderGap),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, view) => _buildIllustratedMap(
                            strings,
                            puzzles,
                            progress,
                            view.biggest,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildIllustratedMap(
    AppLocalizations strings,
    List<PuzzleDefinition> puzzles,
    CampaignProgress progress,
    Size viewport,
  ) {
    final route = _IllustratedRoute(viewport, puzzles.length);
    _phaseSpacing = route.phaseSpacing;
    const foolClearance = CampaignStyle.medallion / 2 + 14;
    final foolLeftLimit = route.stops.first.dx - foolClearance;
    final foolWidth = math.min(
      math.min(route.width * .26, math.max(1.0, foolLeftLimit - 6)),
      viewport.height * .31 * Art.fool.rasterSize!.aspectRatio,
    );
    final foolHeight = foolWidth / Art.fool.rasterSize!.aspectRatio;
    return SingleChildScrollView(
      controller: _scroll,
      reverse: true,
      child: Center(
        child: SizedBox(
          width: route.width,
          height: route.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: foolLeftLimit - foolWidth,
                top:
                    route.stops.first.dy -
                    foolHeight +
                    math.min(30, route.lowerMargin * .55),
                child: FoolSprite(width: foolWidth),
              ),
              for (final (index, puzzle) in puzzles.indexed)
                _phase(
                  strings,
                  puzzle,
                  route.stops[index],
                  index,
                  progress,
                  initialMapTop: route.height - viewport.height,
                ),
            ],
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
    CampaignProgress progress, {
    required double initialMapTop,
  }) {
    final title = puzzleWords(strings, puzzle.textKey).title;
    const tapHeight = CampaignStyle.medallion + 22;
    const titleWidth = 170.0;
    const labelHeight = 29.0;
    final locked = !_canPlay(index, progress.unlockedIndex);
    final current = index == progress.unlockedIndex;
    final stars = index < progress.unlockedIndex
        ? progress.stars[puzzle.id]
        : null;
    final open = locked ? null : () => _openPreview(index);

    return Positioned(
      left: stop.dx - titleWidth / 2,
      top: stop.dy - tapHeight / 2,
      width: titleWidth,
      height: tapHeight + labelHeight,
      child: ListenableBuilder(
        listenable: _scroll,
        builder: (context, child) {
          final distance =
              stop.dy -
              initialMapTop +
              (_scroll.hasClients ? _scroll.offset : 0);
          final opacity = ((distance - 20) / 32).clamp(0.0, 1.0);
          return IgnorePointer(
            ignoring: opacity == 0,
            child: Opacity(opacity: opacity, child: child),
          );
        },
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
                  children: [
                    SizedBox(
                      height: tapHeight,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: _pin(
                              phaseId: puzzle.id,
                              number: strings.puzzleIndex(index + 1),
                              locked: locked,
                              current: current,
                            ),
                          ),
                          if (stars != null)
                            Positioned(bottom: 0, child: _PathStars(stars)),
                        ],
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

class _PathStars extends StatelessWidget {
  const _PathStars(this.stars);

  final int stars;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: paper,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: rule),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < 3; index++)
            Icon(
              index < stars ? Icons.star_rounded : Icons.star_border_rounded,
              color: index < stars ? rust : mutedInk,
              size: 12,
            ),
        ],
      ),
    ),
  );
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

const _pathHeaderSpacing = 12.0;
const _pathCardIconSize = 34.0;
const _pathControlSpacing = 8.0;
const _pathControlsInset = 3.0;
const _pathHelpCardInset = 12.0;
const _pathControlsPadding = EdgeInsets.symmetric(
  horizontal: _pathControlsInset,
  vertical: 6,
);
const _pathControlsWidth = 116.0;
final _pathSubtitleStyle = displayType(21)
    .copyWith(fontWeight: FontWeight.w600, height: 1.12, letterSpacing: .15);
const _mapHeaderGap = 12.0;
const _trailFadeDepth = 34.0;

class _IllustratedRoute {
  _IllustratedRoute(Size viewport, int puzzleCount)
    : width = math.min(viewport.width, CampaignStyle.maxWidth),
      phaseSpacing = math.min(
        CampaignStyle.phaseSpacing,
        math.max(
          CampaignStyle.minimumPhaseSpacing,
          viewport.height * CampaignStyle.phaseSpacingFraction,
        ),
      ),
      lowerMargin = (viewport.height * .22).clamp(
        math.min(72, viewport.height / 2),
        CampaignStyle.lowerMargin,
      ) {
    height = math.max(
      viewport.height,
      lowerMargin +
          CampaignStyle.upperMargin +
          phaseSpacing * (puzzleCount - 1),
    );
    const landmarks = [.46, .65, .53];
    stops = [
      for (var index = 0; index < puzzleCount; index++)
        Offset(
          index < landmarks.length
              ? width * landmarks[index]
              : width / 2 +
                    math.sin(index * 1.55 - .33) * math.min(width * .13, 64),
          height - lowerMargin - index * phaseSpacing,
        ),
    ];
  }

  final double width;
  final double phaseSpacing;
  final double lowerMargin;
  late final double height;
  late final List<Offset> stops;
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.scroll,
    required this.puzzleCount,
    required this.unlocked,
    required this.titleCenter,
  }) : super(repaint: scroll);

  final ScrollController scroll;
  final int puzzleCount;
  final int unlocked;
  final double titleCenter;

  @override
  void paint(Canvas canvas, Size size) {
    if (!scroll.hasClients || !scroll.position.hasContentDimensions) return;
    final viewportHeight = scroll.position.viewportDimension;
    if (viewportHeight <= 0) return;
    final route = _IllustratedRoute(
      Size(size.width, viewportHeight),
      puzzleCount,
    );
    final viewportTop = size.height - viewportHeight;
    final mapInset = (size.width - route.width) / 2;
    final visibleTop = scroll.position.maxScrollExtent - scroll.offset;
    final visibleBottom = visibleTop + viewportHeight;
    final title = Offset(titleCenter - mapInset, -_mapHeaderGap - 12);
    final titleReveal = (1 - visibleTop / _trailFadeDepth).clamp(0.0, 1.0);
    final fadeTop =
        visibleTop - titleReveal * (_mapHeaderGap + _trailFadeDepth + 24);
    final points = [...route.stops, title];
    double keepOnMap(double x) => x.clamp(route.width * .36, route.width * .86);

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, viewportTop + title.dy, size.width, size.height),
    );
    canvas.translate(mapInset, viewportTop - visibleTop);
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      if (to.dy > visibleBottom + 14) continue;
      if (from.dy < fadeTop - 14) break;
      final climb = from.dy - to.dy;
      final last = i == points.length - 2;
      final swing =
          math.min(route.width * .17, climb * .37) * (i.isEven ? 1 : -1);
      final segment = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(
          keepOnMap(from.dx + swing),
          from.dy - climb * .30,
          last ? to.dx : keepOnMap(to.dx + swing),
          to.dy + climb * .38,
          to.dx,
          to.dy,
        );
      _drawTrail(canvas, segment, cleared: i < unlocked, fadeTop: fadeTop);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.unlocked != unlocked ||
      oldDelegate.titleCenter != titleCenter ||
      oldDelegate.puzzleCount != puzzleCount ||
      oldDelegate.scroll != scroll;
}

void _drawTrail(
  Canvas canvas,
  Path segment, {
  required bool cleared,
  required double fadeTop,
}) {
  Paint stroke(Color color, double width) => Paint()
    ..shader = ui.Gradient.linear(
      Offset(0, fadeTop),
      Offset(0, fadeTop + _trailFadeDepth),
      [color.withValues(alpha: 0), color],
    )
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;
  canvas.drawPath(
    segment.shift(const Offset(0, 2)),
    stroke(const Color(0x684C3528), 24),
  );
  canvas.drawPath(segment, stroke(const Color(0xFFF6E5B5), 23));
  final dash = stroke(cleared ? rust : const Color(0xFF4C3528), 2.4);
  for (final metric in segment.computeMetrics()) {
    for (var position = 0.0; position < metric.length; position += 14) {
      canvas.drawPath(
        metric.extractPath(position, math.min(position + 6, metric.length)),
        dash,
      );
    }
  }
}
