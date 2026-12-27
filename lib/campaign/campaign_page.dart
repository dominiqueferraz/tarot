import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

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
        await showFoolJourney(
          context,
          _earnedFragments(FragmentSeries.fool),
          foolAcquired: true,
          acquiring: true,
        );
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

  bool get _ownsFool => _completed.any((p) => p.awardsFool);
  bool get _ownsMagician => _completed.any((p) => p.awardsMagician);
  bool get _ownsPopess => _completed.any((p) => p.awardsPopess);
  bool get _ownsEmpress => _completed.any((p) => p.awardsEmpress);
  bool get _ownsJustice => _completed.any((p) => p.awardsJustice);
  bool get _ownsWheel => _completed.any((p) => p.awardsWheel);
  bool get _ownsHermit => _completed.any((p) => p.awardsHermit);
  bool get _ownsChariot => _completed.any((p) => p.awardsChariot);
  bool get _ownsLovers => _completed.any((p) => p.awardsLovers);
  bool get _ownsPope => _completed.any((p) => p.awardsPope);
  bool get _ownsEmperor => _completed.any((p) => p.awardsEmperor);

  void _showJourney(BuildContext context) {
    showFoolJourney(
      context,
      _earnedFragments(FragmentSeries.fool),
      hasMagician: _ownsMagician,
      hasPopess: _ownsPopess,
      hasEmpress: _ownsEmpress,
      hasEmperor: _ownsEmperor,
      hasPope: _ownsPope,
      hasJustice: _ownsJustice,
      hasHermit: _ownsHermit,
      hasWheel: _ownsWheel,
      hasChariot: _ownsChariot,
      hasLovers: _ownsLovers,
      foolAcquired: _ownsFool,
    );
  }

  Widget _journeyButton(
    BuildContext context,
    AppLocalizations strings,
    DisplayCard card,
    Widget title,
  ) {
    final preview = switch (card) {
      DisplayCard.magician => !_ownsMagician,
      DisplayCard.popess => !_ownsPopess,
      DisplayCard.empress => !_ownsEmpress,
      DisplayCard.emperor => !_ownsEmperor,
      DisplayCard.pope => !_ownsPope,
      DisplayCard.justice => !_ownsJustice,
      DisplayCard.hermit => !_ownsHermit,
      DisplayCard.wheelOfFortune => !_ownsWheel,
      DisplayCard.chariot => !_ownsChariot,
      DisplayCard.lovers => !_ownsLovers,
      _ => false,
    };
    return Tooltip(
      message: preview
          ? card.localizedTitle(context)
          : _ownsMagician
          ? strings.trumpAlbum
          : strings.openFoolCard,
      child: TextButton(
        key: const Key('view-fool-journey'),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => preview
            ? showArcanaPuzzle(
                context,
                card,
                _earnedFragments(FragmentSeries.byCard[card]!),
              )
            : _showJourney(context),
        child: SizedBox.expand(child: title),
      ),
    );
  }

  static const _navigationWidth = 3 * 48.0;

  Widget _pathNavigation(
    BuildContext context,
    AppLocalizations strings, {
    required bool stacked,
  }) {
    Widget control(TrailArt art, String label, VoidCallback action) =>
        IconButton(
          tooltip: label,
          onPressed: action,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(48),
            padding: EdgeInsets.only(
              left: art == TrailArt.home ? 6 : 0,
              top: stacked ? 8 : 0,
              right: art == TrailArt.help ? 6 : 0,
            ),
          ),
          icon: PaintedIcon(art, size: 40),
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        control(TrailArt.home, strings.home, () => Navigator.of(context).pop()),
        control(
          TrailArt.settings,
          strings.settings,
          () => SettingsScope.show(context),
        ),
        control(TrailArt.help, strings.howToPlay, () => _showHelp(context)),
      ],
    );
  }

  Widget _pathHeader(
    BuildContext context,
    AppLocalizations strings, {
    required ChapterPalette? balanced,
    required EdgeInsetsDirectional padding,
    required double bleed,
    required double titleWidth,
    required Widget title,
  }) {
    final navigation = _pathNavigation(
      context,
      strings,
      stacked: balanced == null,
    );
    final lives = LivesIndicator(lives: widget.lives, onPath: true);
    final plaque = SizedBox(width: titleWidth, child: title);
    if (balanced != null) {
      Widget side(Widget child) => SizedBox(
        width: _navigationWidth + padding.horizontal,
        child: Center(child: child),
      );
      return IntrinsicHeight(
        child: Stack(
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [side(navigation), plaque, side(lives)],
            ),
          ],
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _navigationWidth + padding.horizontal,
            child: StoryEdgeControl(
              paperPanel: true,
              leading: true,
              bleed: bleed,
              padding: padding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [navigation, lives],
              ),
            ),
          ),
          const Spacer(),
          plaque,
        ],
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showElementHelp(
      context,
      widget.helpProgress.revealed,
      widget.artwork,
      widget.catalog,
    );
  }

  Widget? _fragmentReward(String id) {
    final level = int.tryParse(id);
    final series = FragmentSeries.byLevel[level];
    if (series == null) return null;
    final earned = _earnedFragments(series);
    if (earned.length == FoolFragment.values.length) return null;
    final fragment = FragmentSeries.pieces[level];
    if (fragment != null) earned.add(fragment);
    return FragmentReward(series.card, fragment, earned);
  }

  MaterialPageRoute<void> _puzzleRoute(int phase, ActiveDeal active) {
    final puzzle = widget.catalog.puzzles[phase];
    final firstClear = !widget.progress.value.cleared(phase);
    final fragmentReward = firstClear ? _fragmentReward(puzzle.id) : null;
    final earnsMagician = firstClear && puzzle.awardsMagician;
    final Future<void> Function(BuildContext)? reward =
        firstClear && puzzle.awardsJustice
        ? showJusticeAward
        : firstClear && puzzle.awardsWheel
        ? showWheelAward
        : firstClear && puzzle.awardsHermit
        ? showHermitAward
        : firstClear && puzzle.awardsChariot
        ? showChariotAward
        : firstClear && puzzle.awardsLovers
        ? showLoversAward
        : firstClear && puzzle.awardsPope
        ? showPopeAward
        : firstClear && puzzle.awardsEmperor
        ? (context) => showEmperorAward(context)
        : firstClear && puzzle.awardsEmpress
        ? (context) => showEmpressAward(context)
        : firstClear && puzzle.awardsPopess
        ? (context) => showPopessAward(context)
        : earnsMagician
        ? (context) => showMagicianAward(context)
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
          earnedArcana: [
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
          ],
          onClear: cleared,
          onSound: widget.audio?.playEffect,
          musicPosition: widget.audio?.musicPosition,
          fragmentReward: fragmentReward,
          reward: reward,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final puzzles = widget.catalog.puzzles;
    final hasWinter = puzzles.any((p) => p.scene.isWinter);
    final leadingBleed = StoryEdgeControl.insetOf(context, leading: true);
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
                final controlsPadding = chapter == null
                    ? const EdgeInsetsDirectional.fromSTEB(3, 10, 15, 2)
                    : const EdgeInsetsDirectional.fromSTEB(6, 9, 6, 4);
                final gap = chapter == null ? 12.0 : 0.0;
                final controlsWidth =
                    _navigationWidth + controlsPadding.horizontal;
                final titleInset = controlsWidth + gap;
                final balance =
                    large &&
                    chapter != null &&
                    frame.maxWidth >= 2 * titleInset + 240;
                final titleWidth = balance
                    ? math.min(
                        frame.maxWidth - 2 * titleInset,
                        BoardStyle.headerWidth,
                      )
                    : frame.maxWidth - titleInset;
                final titleCenter = balance
                    ? frame.maxWidth / 2
                    : titleWidth / 2 +
                          (Directionality.of(context) == TextDirection.ltr
                              ? titleInset
                              : 0);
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
                      titleCenter: titleCenter,
                    ),
                    child: Column(
                      children: [
                        _pathHeader(
                          context,
                          strings,
                          balanced: balance ? chapter : null,
                          padding: controlsPadding,
                          bleed: leadingBleed,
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
                              ];
                              final scene = puzzles[index].scene;
                              final card = scene.isWheel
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
                                horizontalPadding: chapter == null ? 15 : 8,
                                subtitle: entry.$3,
                                subtitleStyle: _pathSubtitleStyle.copyWith(
                                  color:
                                      chapter?.ink ?? const Color(0xFF6A4930),
                                ),
                                leading: const PaintedIcon(
                                  TrailArt.cards,
                                  size: _pathCardIconSize,
                                ),
                                titleSize: (titleWidth * .16).clamp(23.0, 34.0),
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
            strings.phaseLabel(index + 1, title),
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
                          phaseId: puzzle.id,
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
    required String phaseId,
    required String number,
    required bool locked,
    required bool current,
  }) {
    final pin = StagePin(
      onPath: true,
      chapter: chapter,
      key: Key('phase-medallion-$phaseId'),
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

class _CurrentStopRing extends CustomPainter {
  const _CurrentStopRing(this.chapter);
  final ChapterPainting? chapter;

  static const padding = EdgeInsets.all(10);

  @override
  void paint(Canvas canvas, Size size) {
    final rim = padding.deflateRect(Offset.zero & size).inflate(3.2);
    final ink = Paint()
      ..color = chapter?.accent ?? const Color(0xBB98532F)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.3;
    if (chapter != null) {
      canvas.drawOval(rim, ink);
      return;
    }
    canvas.drawArc(rim, .27, 3.8, false, ink);
    canvas.drawArc(rim.deflate(.6), 4.38, 1.72, false, ink);
  }

  @override
  bool shouldRepaint(_CurrentStopRing oldDelegate) =>
      oldDelegate.chapter != chapter;
}

const _pathCardIconSize = 34.0;
final _pathSubtitleStyle = labelType.copyWith(
  fontSize: 21,
  height: 1.12,
  letterSpacing: .15,
);
const _mapHeaderGap = 12.0;
const _trailFadeDepth = 34.0;

double _mountainBand(double viewportHeight, double remaining) =>
    math.min(48.0, viewportHeight * .075) *
    (remaining / _trailFadeDepth).clamp(0.0, 1.0);

class _IllustratedRoute {
  static const _pathPoses = {
    PuzzleScene.winter025: Art.walkingMagician,
    PuzzleScene.archive051: Art.walkingPopess,
    PuzzleScene.orchard076: Art.walkingEmpress,
    PuzzleScene.bridge101: Art.walkingEmperor,
    PuzzleScene.foundry121: Art.walkingPope,
    PuzzleScene.justice181: Art.walkingJustice,
    PuzzleScene.hermit201: Art.walkingHermit,
    PuzzleScene.wheel221: Art.walkingWheel,
    PuzzleScene.chariot161: Art.walkingChariot,
    PuzzleScene.lovers141: Art.walkingLovers,
  };

  _IllustratedRoute(this.viewport, List<PuzzleDefinition> puzzles)
    : entrances = {
        for (final (index, puzzle) in puzzles.indexed)
          if (index > 0 && _pathPoses[puzzle.scene] != null)
            index: _pathPoses[puzzle.scene]!,
      },
      width = math.min(viewport.width, CampaignStyle.maxWidth),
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
          phaseSpacing * (puzzles.length - 1),
    );
    const landmarks = [.46, .68, .45];
    stops = [
      for (var index = 0; index < puzzles.length; index++)
        Offset(
          index < landmarks.length
              ? width * landmarks[index]
              : width / 2 +
                    math.sin(index * 1.55 - .33) * math.min(width * .13, 64),
          height - lowerMargin - index * phaseSpacing,
        ),
    ];
  }

  final Size viewport;
  final Map<int, Art> entrances;

  double visibleTop(ScrollController scroll) =>
      height - viewport.height - (scroll.hasClients ? scroll.offset : 0);

  Offset bendAfter(int index) {
    final midpoint = Offset.lerp(stops[index], stops[index + 1], .48)!;
    if (entrances.containsKey(index + 1)) {
      return Offset(
        math.min(midpoint.dx + width * .20, width * .64),
        midpoint.dy,
      );
    }
    return midpoint + Offset(width * (index.isEven ? .095 : -.078), 0);
  }

  double depthAt(double y, double visibleTop) =>
      ((y - visibleTop) / (viewport.height - lowerMargin)).clamp(0.0, 1.0);

  Offset project(Offset point, double visibleTop) {
    final depth = depthAt(point.dy, visibleTop);
    final rise = .13 * (viewport.height - lowerMargin) * depth * (1 - depth);
    final band = _mountainBand(viewport.height, visibleTop);
    final groundDepth =
        ((point.dy - visibleTop - band) /
                math.max(1.0, viewport.height - lowerMargin - band))
            .clamp(0.0, 1.0);
    final center = width * .50;
    return Offset(center + (point.dx - center) * groundDepth, point.dy - rise);
  }

  final double width;
  final double phaseSpacing;
  final double lowerMargin;
  late final double height;
  late final List<Offset> stops;
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.chapter,
    required this.scroll,
    required this.puzzles,
    required this.progress,
    required this.titleCenter,
  }) : super(repaint: scroll);

  final ChapterPalette? chapter;
  final ScrollController scroll;
  final List<PuzzleDefinition> puzzles;
  final CampaignProgress progress;
  final double titleCenter;

  @override
  void paint(Canvas canvas, Size size) {
    if (!scroll.hasClients || !scroll.position.hasContentDimensions) return;
    final viewportHeight = scroll.position.viewportDimension;
    if (viewportHeight <= 0) return;
    final route = _IllustratedRoute(Size(size.width, viewportHeight), puzzles);
    final viewportTop = size.height - viewportHeight;
    final mapInset = (size.width - route.width) / 2;
    final visibleTop = scroll.position.maxScrollExtent - scroll.offset;
    final visibleBottom = visibleTop + viewportHeight;
    final title = Offset(titleCenter - mapInset, -_mapHeaderGap - 12);
    final titleReveal = (1 - visibleTop / _trailFadeDepth).clamp(0.0, 1.0);
    final fadeTop =
        visibleTop +
        _mountainBand(viewportHeight, visibleTop) -
        titleReveal * (_mapHeaderGap + _trailFadeDepth + 24);
    final first = route.stops.first;
    final points = [
      Offset(route.width * .075, first.dy + route.lowerMargin * .32),
      for (final (i, stop) in route.stops.indexed) ...[
        route.project(stop, visibleTop),
        if (i + 1 < route.stops.length)
          route.project(route.bendAfter(i), visibleTop),
      ],
      Offset(title.dx, title.dy + 38),
    ];

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, viewportTop + title.dy, size.width, size.height),
    );
    canvas.translate(mapInset, viewportTop - visibleTop);
    for (var i = 0; i < points.length - 1; i++) {
      final from = points[i];
      final to = points[i + 1];
      if (to.dy > visibleBottom + 22) continue;
      if (from.dy < fadeTop - 14) break;
      final last = i == points.length - 2;
      final span = (to - from).distance / 3;
      Offset handle(Offset direction) =>
          direction * (span / math.max(1.0, direction.distance));
      final incoming = i == 0 ? Offset(to.dx - from.dx, 0) : to - points[i - 1];
      final outgoing = last ? const Offset(0, -1) : points[i + 2] - from;
      final c1 = from + handle(incoming);
      final c2 = to - handle(outgoing);
      final segment = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, to.dx, to.dy);
      if (last) segment.lineTo(title.dx, title.dy);
      _drawTrail(
        canvas,
        segment,
        chapter: chapter,
        bottom: visibleBottom,
        cleared: i > 0 && progress.cleared((i - 1) ~/ 2),
        leadIn: i == 0,
        fadeTop: fadeTop,
        depthAt: (y) => route.depthAt(y, visibleTop),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.chapter != chapter ||
      oldDelegate.progress != progress ||
      oldDelegate.titleCenter != titleCenter ||
      oldDelegate.puzzles != puzzles ||
      oldDelegate.scroll != scroll;
}

void _drawTrail(
  Canvas canvas,
  Path segment, {
  required ChapterPalette? chapter,
  required bool cleared,
  required bool leadIn,
  required double fadeTop,
  required double bottom,
  required double Function(double) depthAt,
}) {
  Paint wash(Color color) {
    final clear = color.withValues(alpha: 0);
    final span = math.max(bottom - fadeTop, 1.0);
    return Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, fadeTop),
        Offset(0, fadeTop + span),
        [clear, color, color, chapter == null ? color : clear],
        [0, math.min(10 / span, .25), 1 - math.min(60 / span, .25), 1],
      );
  }

  final soil = wash(
    chapter != null
        ? Color.lerp(chapter.mist, chapter.accent, cleared ? .48 : .23)!
        : cleared
        ? const Color(0xB5BE9668)
        : const Color(0xAADEC399),
  );
  final shoulder =
      wash(chapter?.accent.withValues(alpha: .52) ?? const Color(0x555F533D))
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.1;
  final paleInk = wash(chapter?.mist ?? const Color(0xB4F9EACB))
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final grain = wash(const Color(0xA48D734F))
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  for (final metric in segment.computeMetrics()) {
    final left = <Offset>[];
    final right = <Offset>[];
    final edgeMarks = Path();
    final flecks = Path();
    final wornGround = Path();
    final count = (metric.length / 3.5).ceil();
    for (var i = 0; i <= count; i++) {
      final tangent = metric.getTangentForOffset(metric.length * i / count)!;
      final p = tangent.position;
      final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
      final depth = depthAt(p.dy);
      final emergence = leadIn
          ? (metric.length * i / count / 27).clamp(0.0, 1.0)
          : 1.0;
      final width = (.72 + 13 * depth * depth) * emergence;
      final edge = chapter != null
          ? 0.0
          : width *
                (.07 * math.sin(p.dy * .18) +
                    .045 * math.sin(p.dx * .53 + p.dy * .31));
      left.add(p - normal * (width + edge));
      right.add(p + normal * (width - edge * .6));
      if (i == 0) continue;
      if (chapter != null) {
        if (i == 1) {
          edgeMarks.moveTo(right.first.dx, right.first.dy);
          final start = Offset.lerp(left.first, right.first, .16)!;
          wornGround.moveTo(start.dx, start.dy);
        }
        edgeMarks.lineTo(right[i].dx, right[i].dy);
        final stripe = Offset.lerp(left[i], right[i], .16)!;
        wornGround.lineTo(stripe.dx, stripe.dy);
        continue;
      }
      if (math.sin(p.dy * .12) + math.cos(p.dx * .21) > -.15) {
        edgeMarks.moveTo(right[i - 1].dx, right[i - 1].dy);
        edgeMarks.lineTo(right[i].dx, right[i].dy);
      }
      final past = Offset.lerp(left[i - 1], right[i - 1], .24)!;
      final here = Offset.lerp(left[i], right[i], .24)!;
      if (depth > .18 && math.sin(p.dy * .057 + p.dx * .034) > -.25) {
        wornGround.moveTo(past.dx, past.dy);
        wornGround.lineTo(here.dx, here.dy);
      }
      if (depth > .25 && i % 3 == 1) {
        final side = math.sin(p.dy * .81 + p.dx * .27);
        final start = p + normal * (width * side);
        final end = start + tangent.vector * depth * (1.1 + side.abs() * 2.4);
        flecks.moveTo(start.dx, start.dy);
        flecks.lineTo(end.dx, end.dy);
      }
    }
    canvas.drawPath(
      Path()..addPolygon([...left, ...right.reversed], true),
      soil,
    );
    canvas.drawPath(edgeMarks, shoulder);
    canvas.drawPath(wornGround, paleInk);
    canvas.drawPath(flecks, grain);
  }
}
