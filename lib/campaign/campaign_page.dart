import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../hint_bubble.dart';
import '../artwork.dart';
import '../dialogs.dart';
import '../diagnostics/playthrough_log.dart';
import '../fool/active_deal.dart';
import '../fool/campaign_pace.dart';
import '../fool/campaign_progress.dart';
import '../display_card.dart';
import '../fool/fool_fragments.dart';
import '../fool/chapter_painting.dart';
import '../fool/help_progress.dart';
import '../fool/puzzle_definition.dart';
import '../fool/element_page.dart';
import '../fool/arcana_reserve.dart';
import '../fool/element_level.dart';
import '../fool/puzzle_presentation.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../game_audio.dart';
import '../lives_indicator.dart';
import '../visuals.dart';
import 'fool_journey.dart';
import 'phase_preview.dart';

part 'campaign_route.dart';

class CampaignPage extends StatefulWidget {
  const CampaignPage({
    required this.catalog,
    required this.artwork,
    required this.lives,
    required this.progress,
    required this.helpProgress,
    required this.onClear,
    this.allowLockedLevels = false,
    this.resume,
    this.saveDeal,
    this.history,
    this.playthroughs,
    this.refillRandom,
    this.audio,
    this.reserve,
    super.key,
  });

  final CampaignPace? history;
  final ActiveDeal? resume;
  final PlaythroughLog? playthroughs;
  final Future<void> Function(String?)? saveDeal;
  final math.Random? refillRandom;
  final PuzzleCatalog catalog;
  final Artwork artwork;
  final LifePool lives;
  final ValueListenable<CampaignProgress> progress;
  final HelpProgress helpProgress;
  final void Function(PuzzleDefinition, int stars) onClear;
  final bool allowLockedLevels;
  final GameAudio? audio;
  final ArcanaReserve? reserve;

  @override
  State<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends State<CampaignPage> {
  static const _stopWidth = 170.0;

  static double _stopScale(double depth) => .73 + .27 * depth;

  final _scroll = ScrollController();
  var _phaseSpacing = CampaignStyle.phaseSpacing;

  int get _unlockedIndex => widget.progress.value.unlockedIndex;

  bool _canPlay(int phase) =>
      widget.allowLockedLevels || widget.progress.value.unlocked(phase);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final resume = widget.resume;
      if (resume != null) {
        _play(
          widget.catalog.puzzles.indexOf(resume.puzzle),
          resume,
          resumed: true,
        );
      }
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
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _withChapter(
    PuzzleDefinition puzzle,
    Widget child, {
    PathBlend? blend,
  }) {
    final chapter = ChapterPainting.forLevel(
      ChapterPainting.levelFor(puzzle) ?? 0,
    );
    return chapter == null
        ? child
        : ChapterTheme(chapter: chapter, blend: blend, child: child);
  }

  double _position(int unlocked) =>
      (_scroll.hasClients && _scroll.position.hasContentDimensions
              ? _scroll.offset / _phaseSpacing
              : unlocked.toDouble())
          .clamp(0.0, widget.catalog.puzzles.length - 1.0);

  Future<void> _openPreview(int phase) async {
    if (!_canPlay(phase) || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final puzzle = widget.catalog.puzzles[phase];
    final chapter =
        ChapterPainting.forLevel(ChapterPainting.levelFor(puzzle) ?? 0) ??
        ChapterPainting.fool;
    final history = widget.progress.value.cleared(phase)
        ? null
        : widget.history;
    final play = await showDeckDialog<bool>(
      context: context,
      chapter: chapter,
      builder: (context) => PhasePreview(
        puzzle: history?.paceFor(puzzle).targets(puzzle) ?? puzzle,
        phaseNumber: phase + 1,
        bestStars: widget.progress.value.stars[puzzle.id],
        artwork: widget.artwork,
        lives: widget.lives,
        onPlay: () => Navigator.of(context).pop(true),
      ),
    );
    if (!mounted) return;
    if (play == true && _canPlay(phase) && widget.lives.remaining > 0) {
      if (puzzle.awardsFool &&
          !widget.progress.value.cleared(phase) &&
          !widget.helpProgress.revealed.contains(HelpMechanic.elementFool)) {
        await showFoolAward(context, _earnedFragments(FragmentSeries.fool));
        if (!mounted) return;
      }
      await _play(
        phase,
        ActiveDeal(
          puzzle,
          widget.saveDeal,
          refillRandom: widget.refillRandom,
          history: history,
        ),
      );
    }
  }

  Future<void> _play(
    int phase,
    ActiveDeal active, {
    bool resumed = false,
  }) async {
    final puzzle = active.puzzle;
    final before = widget.progress.value;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final log = widget.playthroughs;
    if (widget.reserve case final reserve? when log == null) {
      active.beginReserve(reserve);
    }
    if (log != null) {
      await active.recordWith(
        log,
        resumed: resumed,
        locked: !before.unlocked(phase),
        previouslyCleared: before.cleared(phase),
        reserve: widget.reserve,
      );
      if (!mounted) return;
      active.checkpoint();
    } else if (!resumed) {
      active.checkpoint();
    }
    final audio = widget.audio;
    audio?.enter(int.tryParse(puzzle.id) ?? 0);
    try {
      await Navigator.of(context).push(_puzzleRoute(phase, active));
    } finally {
      active.leaveRecording();
      audio?.leave();
      await active.pending;
    }
    if (!mounted || !_scroll.hasClients) return;
    final after = widget.progress.value;
    if (!before.cleared(phase) && after.cleared(phase)) {
      final unlocked = after.nextUncleared(phase + 1);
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
  }

  Iterable<PuzzleDefinition> get _completed => widget.progress.value.completed;

  Set<FoolFragment> _earnedFragments(FragmentSeries series) =>
      series.earned(_completed.map((puzzle) => int.parse(puzzle.id)));

  List<ElementTile> get _earnedArcana => [
    if (_ownsFool) ElementTile.fool,
    if (_ownsMagician) ElementTile.magician,
    if (_ownsPopess) ElementTile.popessRow,
    if (_ownsEmpress) ElementTile.empress,
    if (_ownsEmperor) ElementTile.emperor,
    if (_ownsPope) ElementTile.pope,
    if (_ownsLovers) ElementTile.lovers,
    if (_ownsChariot) ElementTile.chariot,
    if (_ownsJustice) ElementTile.justice,
    if (_ownsHermit) ElementTile.hermit,
    if (_ownsWheel) ElementTile.wheel,
    if (_ownsStrength) ElementTile.strength,
  ];

  bool get _ownsFool => _completed.any((p) => p.awardsFool);
  bool get _ownsMagician => _completed.any((p) => p.awardsMagician);
  bool get _ownsPopess => _completed.any((p) => p.awardsPopess);
  bool get _ownsEmpress => _completed.any((p) => p.awardsEmpress);
  bool get _ownsJustice => _completed.any((p) => p.awardsJustice);
  bool get _ownsStrength => _completed.any((p) => p.awardsStrength);
  bool get _ownsWheel => _completed.any((p) => p.awardsWheel);
  bool get _ownsHermit => _completed.any((p) => p.awardsHermit);
  bool get _ownsChariot => _completed.any((p) => p.awardsChariot);
  bool get _ownsLovers => _completed.any((p) => p.awardsLovers);
  bool get _ownsPope => _completed.any((p) => p.awardsPope);
  bool get _ownsEmperor => _completed.any((p) => p.awardsEmperor);

  Widget _journeyButton(
    BuildContext context,
    AppLocalizations strings,
    DisplayCard card,
    Widget title,
  ) => HintBubble.tooltip(
    message: card == DisplayCard.fool
        ? strings.openFoolCard
        : card.localizedTitle(context)!,
    child: TextButton(
      key: const Key('view-fool-journey'),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () => showArcanaCard(context, card, widget.progress.value),
      child: SizedBox.expand(child: title),
    ),
  );

  static const _sideWidth = 204.0;

  Widget _pathHeader(
    BuildContext context,
    AppLocalizations strings, {
    required ChapterPalette? balanced,
    required double titleWidth,
    required Widget title,
  }) {
    Widget control(TrailArt art, String label, VoidCallback action) =>
        HintBubble.tooltip(
          message: label,
          child: IconButton(
            onPressed: action,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(48),
              padding: EdgeInsets.zero,
            ),
            icon: PaintedIcon(art, size: 34),
          ),
        );

    final home = control(
      TrailArt.home,
      strings.home,
      () => Navigator.of(context).pop(),
    );
    final settings = control(
      TrailArt.settings,
      strings.settings,
      () => SettingsScope.show(context),
    );
    final deck = control(
      TrailArt.deck,
      strings.deck,
      () => showTrumpAlbum(context, widget.progress.value),
    );
    final help = control(
      TrailArt.help,
      strings.howToPlay,
      () => _showHelp(context),
    );
    final lives = LivesIndicator(lives: widget.lives, onPath: true);
    final plaque = SizedBox(width: titleWidth, height: 84, child: title);
    if (balanced == null) {
      return SizedBox(
        width: titleWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            plaque,
            Row(
              children: [
                home,
                settings,
                Expanded(child: Center(child: lives)),
                deck,
                help,
              ],
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          top: 4,
          bottom: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: balanced.mist,
              border: Border.all(color: balanced.accent),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: _sideWidth,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [home, settings, deck, help],
              ),
            ),
            plaque,
            SizedBox(
              width: _sideWidth,
              child: Center(child: lives),
            ),
          ],
        ),
      ],
    );
  }

  void _showHelp(BuildContext context) {
    final puzzles = widget.catalog.puzzles;
    final current = puzzles[math.min(_unlockedIndex, puzzles.length - 1)];
    showElementHelp(
      context,
      widget.helpProgress.forLevel(
        current,
        reserve: widget.reserve == null ? const [] : _earnedArcana,
      ),
      widget.artwork,
      widget.catalog,
    );
  }

  FragmentReward? _fragmentReward(String id, {required bool firstClear}) {
    final level = int.parse(id);
    final chapter = ChapterPainting.forLevel(level);
    final series = FragmentSeries.byLevel[chapter?.first];
    if (series == null || level == series.reveal) return null;
    if (level > series.reveal) {
      final ownsCard = _completed.any((p) => int.parse(p.id) == series.reveal);
      return ownsCard ? FragmentReward.complete(series.card) : null;
    }
    if (!firstClear) return null;
    final earned = _earnedFragments(series);
    if (earned.length == FoolFragment.values.length) return null;
    final fragment = FragmentSeries.pieces[level];
    if (fragment != null) earned.add(fragment);
    return FragmentReward(series.card, fragment, earned);
  }

  MaterialPageRoute<void> _puzzleRoute(int phase, ActiveDeal active) {
    final puzzle = widget.catalog.puzzles[phase];
    final firstClear = !widget.progress.value.cleared(phase);
    final fragmentReward = _fragmentReward(puzzle.id, firstClear: firstClear);
    final award = firstClear && !puzzle.awardsFool
        ? FragmentSeries.byReveal[int.tryParse(puzzle.id)]
        : null;
    void cleared(int stars) => widget.onClear(puzzle, stars);
    return MaterialPageRoute(
      builder: (context) => _withChapter(
        puzzle,
        ElementPage(
          active: active,
          catalog: widget.catalog,
          puzzle: puzzle,
          helpProgress: widget.helpProgress,
          artwork: widget.artwork,
          lives: widget.lives,
          reserve: widget.reserve,
          earnedArcana: _earnedArcana,
          onClear: cleared,
          onSound: widget.audio?.playEffect,
          musicPosition: widget.audio?.musicPosition,
          fragmentReward: fragmentReward,
          reward: award == null
              ? null
              : (context) => showCardAward(context, award),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final puzzles = widget.catalog.puzzles;
    final hasWinter = puzzles.any((p) => p.scene.isWinter);
    final large = GameViewport.isLarge(MediaQuery.sizeOf(context));
    final safe = MediaQuery.paddingOf(context);
    final bottomInset = math.max(9.0, safe.bottom);
    final map = ValueListenableBuilder<CampaignProgress>(
      valueListenable: widget.progress,
      builder: (context, progress, _) => LayoutBuilder(
        builder: (context, view) =>
            _buildIllustratedMap(strings, puzzles, progress, view.biggest),
      ),
    );
    return Scaffold(
      key: const Key('campaign-path'),
      body: ListenableBuilder(
        listenable: _scroll,
        builder: (context, child) {
          final position = _position(_unlockedIndex);
          return _withChapter(
            puzzles[position.round()],
            child!,
            blend: PathBlend.at(puzzles, position),
          );
        },
        child: IllustratedWorld(
          landscape: StoryLandscape.journey,
          horizonAnimation: _scroll,
          horizonInViewport: (size) {
            if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) {
              return size.height * .24;
            }
            final position = _scroll.position;
            final remaining = position.maxScrollExtent - position.pixels;
            return size.height -
                bottomInset -
                position.viewportDimension +
                _mountainBand(position.viewportDimension, remaining);
          },
          child: SafeArea(
            minimum: EdgeInsets.fromLTRB(safe.left + 7, 5, safe.right + 7, 9),
            child: LayoutBuilder(
              builder: (context, frame) {
                final chapter = ChapterTheme.paletteOf(context);
                final balance =
                    large &&
                    chapter != null &&
                    frame.maxWidth >= 2 * _sideWidth + 210;
                final titleWidth = math.min(
                  frame.maxWidth - (balance ? 2 * _sideWidth : 0),
                  BoardStyle.headerWidth,
                );
                return ValueListenableBuilder<CampaignProgress>(
                  valueListenable: widget.progress,
                  child: map,
                  builder: (context, progress, child) => CustomPaint(
                    key: const Key('campaign-trail'),
                    painter: _TrailPainter(
                      chapter: chapter,
                      scroll: _scroll,
                      puzzles: puzzles,
                      progress: progress,
                    ),
                    child: Column(
                      children: [
                        _pathHeader(
                          context,
                          strings,
                          balanced: balance ? chapter : null,
                          titleWidth: titleWidth,
                          title: ListenableBuilder(
                            listenable: _scroll,
                            builder: (context, _) {
                              final index = _position(progress.unlockedIndex)
                                  .round();
                              final chapters = [
                                (
                                  DisplayCard.fool,
                                  strings.foolChapter,
                                  strings.foolPrologueSubtitle,
                                ),
                                if (hasWinter)
                                  (
                                    DisplayCard.magician,
                                    strings.winterMagician,
                                    strings.winterCity,
                                  ),
                                if (puzzles.any((p) => p.scene.isArchive))
                                  (
                                    DisplayCard.popess,
                                    DeckTradition.of(context).popess(strings),
                                    strings.archiveChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isOrchard))
                                  (
                                    DisplayCard.empress,
                                    strings.empressCard,
                                    strings.orchardChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isBridge))
                                  (
                                    DisplayCard.emperor,
                                    strings.emperorCard,
                                    strings.bridgeChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isFoundry))
                                  (
                                    DisplayCard.pope,
                                    DeckTradition.of(context).pope(strings),
                                    strings.foundryChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isLovers))
                                  (
                                    DisplayCard.lovers,
                                    strings.riderLoversCard,
                                    strings.loversChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isChariot))
                                  (
                                    DisplayCard.chariot,
                                    strings.chariotCard,
                                    strings.chariotChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isJustice))
                                  (
                                    DisplayCard.justice,
                                    strings.justiceCard,
                                    strings.justiceChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isHermit))
                                  (
                                    DisplayCard.hermit,
                                    strings.hermitCard,
                                    strings.hermitChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isWheel))
                                  (
                                    DisplayCard.wheelOfFortune,
                                    strings.wheelOfFortuneCard,
                                    strings.wheelChapter,
                                  ),
                                if (puzzles.any((p) => p.scene.isStrength))
                                  (
                                    DisplayCard.strength,
                                    strings.strengthCard,
                                    strings.strengthChapter,
                                  ),
                              ];
                              final scene = puzzles[index].scene;
                              final card = scene.isStrength
                                  ? DisplayCard.strength
                                  : scene.isWheel
                                  ? DisplayCard.wheelOfFortune
                                  : scene.isHermit
                                  ? DisplayCard.hermit
                                  : scene.isJustice
                                  ? DisplayCard.justice
                                  : scene.isChariot
                                  ? DisplayCard.chariot
                                  : scene.isLovers
                                  ? DisplayCard.lovers
                                  : scene.isFoundry
                                  ? DisplayCard.pope
                                  : scene.isBridge
                                  ? DisplayCard.emperor
                                  : scene.isOrchard
                                  ? DisplayCard.empress
                                  : scene.isArchive
                                  ? DisplayCard.popess
                                  : scene.isWinter
                                  ? DisplayCard.magician
                                  : DisplayCard.fool;
                              final selected = chapters.indexWhere(
                                (c) => c.$1 == card,
                              );
                              Widget plaque(
                                (DisplayCard, String, String) entry,
                              ) => StoryPlaque(
                                title: entry.$2,
                                titleColor: chapter?.ink,
                                singleLine: chapter != null,
                                borderColor: chapter?.accent,
                                horizontalPadding: 12,
                                topPadding: 5,
                                bottomPadding: 5,
                                subtitle: entry.$3,
                                subtitleStyle: _pathSubtitleStyle.copyWith(
                                  color:
                                      chapter?.ink ?? const Color(0xFF6A4930),
                                ),
                                leading: const PaintedIcon(
                                  TrailArt.arcana,
                                  size: _pathCardIconSize,
                                ),
                                titleSize: 30,
                                animateTitle: chapter != null,
                              );
                              return _journeyButton(
                                context,
                                strings,
                                card,
                                chapter == null
                                    ? IndexedStack(
                                        index: selected,
                                        sizing: StackFit.passthrough,
                                        children: chapters.map(plaque).toList(),
                                      )
                                    : plaque(chapters[selected]),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: _mapHeaderGap),
                        Expanded(child: child!),
                      ],
                    ),
                  ),
                );
              },
            ),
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
    final route = _IllustratedRoute(viewport, puzzles);
    _phaseSpacing = route.phaseSpacing;
    const foolClearance = CampaignStyle.medallionWidth / 2 + 14;
    final foolLeftLimit = route.stops.first.dx - foolClearance;
    const fool = Art.walkingFool;
    final foolWidth = math.min(
      math.min(route.width * .26, math.max(1.0, foolLeftLimit - 6)),
      viewport.height * .31 * fool.rasterSize.aspectRatio,
    );
    final foolHeight = foolWidth / fool.rasterSize.aspectRatio;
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
                child: FoolSprite(width: foolWidth, art: fool),
              ),
              for (final entrance in route.entrances.entries)
                _chapterEntrance(route, entrance.key, entrance.value),
              for (final (index, puzzle) in puzzles.indexed)
                _phase(
                  strings,
                  puzzle,
                  route.stops[index],
                  index,
                  progress,
                  route: route,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chapterEntrance(_IllustratedRoute route, int index, Art art) {
    final bend = route.bendAfter(index - 1);
    final height = math.min(
      route.phaseSpacing * .85,
      art == Art.walkingStrength ||
              art == Art.walkingWheel ||
              art == Art.walkingLovers ||
              art == Art.walkingHermit
          ? route.width * .27 / art.rasterSize.aspectRatio
          : route.width * .41,
    );
    return ListenableBuilder(
      listenable: _scroll,
      child: IgnorePointer(
        child: CustomPaint(
          painter: PathFootingPainter(art),
          child: Image.asset(art.path, excludeFromSemantics: true),
        ),
      ),
      builder: (context, child) {
        final visibleTop = route.visibleTop(_scroll);
        if ((bend.dy - visibleTop).abs() > route.viewport.height + height) {
          return const SizedBox.shrink();
        }
        final ground = route.project(bend, visibleTop);
        final depth = route.depthAt(bend.dy, visibleTop);
        final scale = height * depth / art.rasterSize.height;
        final besideTrail = ground.dx + route.width * .075 * depth;
        final width = art.rasterSize.width * scale;
        final stop = route.stops[index];
        final labelRight =
            route.project(stop, visibleTop).dx +
            _stopWidth * _stopScale(route.depthAt(stop.dy, visibleTop)) / 2;
        final horizon =
            visibleTop + _mountainBand(route.viewport.height, visibleTop);
        final opacity = ((ground.dy - horizon) / 32).clamp(0.0, 1.0);
        return Positioned(
          left: math.min(
            route.width - width,
            math.max(besideTrail, labelRight + 4),
          ),
          top: ground.dy - art.pivot.dy * scale,
          width: width,
          height: art.rasterSize.height * scale,
          child: Opacity(opacity: opacity, child: child),
        );
      },
    );
  }

  Widget _phase(
    AppLocalizations strings,
    PuzzleDefinition puzzle,
    Offset stop,
    int index,
    CampaignProgress progress, {
    required _IllustratedRoute route,
  }) {
    final title = puzzleWords(strings, puzzle.textKey).title;
    final chapter = ChapterPainting.forLevel(
      ChapterPainting.levelFor(puzzle) ?? 0,
    );
    const tapHeight = CampaignStyle.medallion + 22;
    const labelHeight = 29.0;
    const starTop = tapHeight - CampaignStars.height;
    const titleOverlap = 4.0;
    final locked = !_canPlay(index);
    final current = index == progress.unlockedIndex;
    final stars = progress.cleared(index) ? progress.stars[puzzle.id] : null;
    final open = locked ? null : () => _openPreview(index);

    return Positioned(
      left: stop.dx - _stopWidth / 2,
      top: stop.dy - tapHeight / 2,
      width: _stopWidth,
      height: tapHeight + labelHeight,
      child: ListenableBuilder(
        listenable: _scroll,
        builder: (context, child) {
          final visibleTop = route.visibleTop(_scroll);
          final point = route.project(stop, visibleTop);
          final depth = route.depthAt(stop.dy, visibleTop);
          final opacity = ((point.dy - visibleTop - 20) / 32).clamp(0.0, 1.0);
          return Transform.translate(
            offset: point - stop,
            child: IgnorePointer(
              ignoring: opacity == 0,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: _stopScale(depth),
                  transformHitTests: false,
                  origin: const Offset(0, -labelHeight / 2),
                  child: child,
                ),
              ),
            ),
          );
        },
        child: Semantics(
          sortKey: OrdinalSortKey(index.toDouble()),
          label: strings.labelWithDetail(
            levelBadgeLabel(
              strings,
              strings.phaseLabel(index + 1, title),
              puzzle.difficulty,
            ),
            puzzle.elements.goals.keys
                .map((tile) => elementGoalName(strings, tile))
                .join(', '),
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
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    SizedBox(
                      height: tapHeight,
                      child: Center(
                        child: _pin(
                          chapter: chapter,
                          puzzle: puzzle,
                          number: strings.puzzleIndex(index + 1),
                          locked: locked,
                          current: current,
                        ),
                      ),
                    ),
                    Positioned(
                      top: stars == null ? starTop : tapHeight - titleOverlap,
                      width: _stopWidth,
                      height: labelHeight,
                      child: FittedBox(
                        alignment: Alignment.topCenter,
                        fit: BoxFit.scaleDown,
                        child: BoardReadout(
                          borderColor: chapter?.accent,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              if (locked)
                                PaintedIcon(
                                  TrailArt.lock,
                                  size: 16,
                                  chapter: chapter,
                                ),
                              Text(
                                title,
                                style: headingType(
                                  16,
                                  color: chapter?.ink ?? ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (stars != null)
                      Positioned(
                        top: starTop,
                        child: CampaignStars(stars, chapter),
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
    required ChapterPainting? chapter,
    required PuzzleDefinition puzzle,
    required String number,
    required bool locked,
    required bool current,
  }) {
    final pin = StagePin(
      onPath: true,
      chapter: chapter,
      key: Key('phase-medallion-${puzzle.id}'),
      difficulty: puzzle.difficulty,
      number: number,
      locked: locked,
      current: current,
    );
    return current
        ? CustomPaint(
            painter: _CurrentStopRing(chapter),
            child: Padding(padding: _CurrentStopRing.padding, child: pin),
          )
        : pin;
  }
}
