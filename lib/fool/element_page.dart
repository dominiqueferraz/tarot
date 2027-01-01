import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart'
    show PointerEvent, kPrimaryButton, kTouchSlop;
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../campaign/cascade_audio.dart';
import '../campaign/fool_journey.dart' show FragmentReward;
import '../diagnostics/board_metrics.dart';
import '../diagnostics/touch_trace.dart';
import '../dialogs.dart';
import '../display_card.dart';
import '../hint_bubble.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../lives_indicator.dart';
import '../visuals.dart';
import 'arcana_reserve.dart';
import 'board_footprint.dart';
import 'chapter_painting.dart';
import 'companion_motion.dart';
import 'connected_art.dart';
import 'element_audio.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'element_wheel_art.dart';
import 'guide_hint.dart';
import 'ink_art.dart';
import 'active_deal.dart';
import 'help_progress.dart';
import 'mechanic_pages.dart';
import 'illustrated_board_layout.dart';
import 'hatch_slide.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'shape_feedback.dart';
import 'stroke.dart' show BoardSize, StrokeShape;
import 'stroke_input.dart';
import 'suit_art.dart';
import 'trace_halo.dart';

part 'element_page_input.dart';
part 'element_page_hints.dart';
part 'element_page_playback.dart';
part 'element_page_drawing.dart';
part 'element_effects.dart';
part 'element_bell_art.dart';
part 'element_goals.dart';
part 'element_mark_art.dart';
part 'element_lessons.dart';

part 'companion_trail.dart';
part 'companion_art.dart';
part 'arcana_wheel.dart';
part 'element_help.dart';
part 'element_reserve_bar.dart';
part 'element_archive_art.dart';
part 'element_orchard_art.dart';
part 'element_magician_art.dart';
part 'element_iron_art.dart';
part 'element_hermit_art.dart';
part 'element_strength_art.dart';

String elementName(
  AppLocalizations s,
  ElementTile tile, [
  DeckTradition tradition = DeckTradition.marseille,
]) {
  if (tile.pip) return suitName(s, Suit.read(tile.symbol));
  if (tile.stamped) {
    return s.labelWithDetail(s.elementStamped, elementName(s, tile.cardSuit!));
  }
  if (tile.cardSuit case final suit?) {
    return rankedPieceName(s, Suit.read(suit.symbol), tile.rank);
  }
  if (tile.grain) {
    return switch (tile.hits) {
      3 => s.elementCrystal,
      2 => s.elementHalf,
      _ => s.elementFresh,
    };
  }
  if (tile.isSulfur) {
    return tile == ElementTile.sulfur || tile == ElementTile.kindling
        ? s.elementSulfurFresh
        : s.elementSulfurKindled;
  }
  return switch (tile) {
    ElementTile.copperOre => s.orchardOre,
    ElementTile.moltenCopper => s.orchardMolten,
    ElementTile.copperIngot => s.orchardIngot,
    ElementTile.gold => s.justiceGold,
    ElementTile.nugget => s.justiceNugget,
    ElementTile.lead => s.chariotLead,
    ElementTile.justice => s.justiceCard,
    ElementTile.zinc => s.zinc,
    ElementTile.elastic => s.elasticBand,
    ElementTile.strength => s.strengthCard,
    ElementTile.wheel => s.wheelOfFortuneCard,
    ElementTile.antimony => s.antimony,
    ElementTile.bell => s.foundryBell,
    ElementTile.scroll => s.boardScroll,
    ElementTile.shutter => s.boardShutter,
    ElementTile.canal => s.boardCanal,
    ElementTile.gilding => s.boardGilding,
    ElementTile.flower => s.boardFlower,
    ElementTile.vine => s.orchardVine,
    ElementTile.ink => s.justiceInk,
    ElementTile.shield => s.shield,
    ElementTile.mirror => s.mirror,
    ElementTile.cogwheel => s.cogwheel,
    ElementTile.hermit => s.hermitCard,
    ElementTile.phosphorus => s.phosphorusWhite,
    ElementTile.phosphorusRed => s.phosphorusRed,
    ElementTile.phosphorusViolet => s.phosphorusViolet,
    ElementTile.phosphorusBlack => s.phosphorusBlack,
    ElementTile.chariot => s.chariotCard,
    ElementTile.silver => s.loversSilver,
    ElementTile.lovers => s.riderLoversCard,
    ElementTile.tin => s.foundryTin,
    ElementTile.pope => tradition.pope(s),
    ElementTile.emperor => s.emperorCard,
    ElementTile.empress => s.empressCard,
    ElementTile.press => s.orchardPress,
    ElementTile.mercury => s.archiveMercury,
    ElementTile.cracked => s.archiveCracked,
    ElementTile.popessRow => s.archiveBookRow(tradition.shortPopess(s)),
    ElementTile.popessColumn => s.archiveBookColumn(tradition.shortPopess(s)),
    ElementTile.iron => s.bridgeIron,
    ElementTile.warpedIron => s.bridgeWarpedIron,
    ElementTile.stone => s.elementStone,
    ElementTile.wild => s.elementWild,
    ElementTile.magician => s.winterMagician,
    ElementTile.blank => s.elementBlank,
    ElementTile.water => s.elementWater,
    ElementTile.fool => s.foolChapter,
    _ => tile.symbol,
  };
}

String elementGoalName(AppLocalizations s, ElementTile tile) {
  if (tile.grain) return s.elementSalt;
  if (tile.isPhosphorus) return s.hermitPhosphorus;
  if (tile.isSulfur) return s.elementSulfur;
  return switch (tile) {
    ElementTile.copperOre => s.orchardCopper,
    _ => elementName(s, tile),
  };
}

String elementObjective(AppLocalizations strings, PuzzleDefinition puzzle) =>
    switch (puzzle.textKey) {
      PuzzleTextKey.foolsStep => strings.foolsStepErrand,
      PuzzleTextKey.lamplighter => strings.lamplighterErrand,
      PuzzleTextKey.highWater => strings.highWaterErrand,
      PuzzleTextKey.quayCord => strings.quayCordErrand,
      PuzzleTextKey.ferrymansFare => strings.ferrymansFareErrand,
      PuzzleTextKey.fairFare => strings.fairFareErrand,
      PuzzleTextKey.quayAtDusk => strings.quayAtDuskErrand,
      PuzzleTextKey.brokenJetty => strings.brokenJettyErrand,
      PuzzleTextKey.nightFishing => strings.nightFishingErrand,
      PuzzleTextKey.marketDay => strings.marketDayErrand,
      PuzzleTextKey.theCrossing => strings.theCrossingErrand,
      PuzzleTextKey.ferryBell => strings.ferryBellErrand,
      PuzzleTextKey.upperBasin => strings.upperBasinErrand,
      PuzzleTextKey.nightCord => strings.nightCordErrand,
      PuzzleTextKey.bankPath => strings.bankPathErrand,
      PuzzleTextKey.drawbridge => strings.drawbridgeErrand,
      PuzzleTextKey.brokenRoad => strings.brokenRoadErrand,
      PuzzleTextKey.acrossTheChannel => strings.acrossTheChannelErrand,
      PuzzleTextKey.lampAndLine => strings.lampAndLineErrand,
      PuzzleTextKey.mooring => strings.mooringErrand,
      PuzzleTextKey.landingLight => strings.landingLightErrand,
      PuzzleTextKey.slackWater => strings.slackWaterErrand,
      PuzzleTextKey.landingTable => strings.landingTableErrand,
      PuzzleTextKey.gatedCrossing => strings.gatedCrossingErrand,
      _ => puzzleWords(strings, puzzle.textKey).objective,
    };

extension CompanionWords on Companion {
  ({String name, String home, String hint}) words(
    AppLocalizations s,
  ) => switch (this) {
    Companion.puppy => (name: s.puppy, home: s.kennel, hint: s.puppyHint),
    Companion.kitten => (
      name: s.kittenName,
      home: s.kittenHome,
      hint: s.kittenHint,
    ),
    Companion.owlet => (
      name: s.owletName,
      home: s.owletHome,
      hint: s.owletHint,
    ),
    Companion.eaglet => (
      name: s.eagletName,
      home: s.eagletHome,
      hint: s.eagletHint,
    ),
    Companion.ram => (name: s.ramName, home: s.ramHome, hint: s.ramHint),
    Companion.elephant => (
      name: s.elephantName,
      home: s.elephantHome,
      hint: s.elephantHint,
    ),
    Companion.lion => (name: s.lionName, home: s.lionHome, hint: s.lionHint),
    Companion.squirrel => (
      name: s.squirrelName,
      home: s.squirrelHome,
      hint: s.squirrelHint,
    ),
    Companion.moth => (name: s.mothName, home: s.mothHome, hint: s.mothHint),
    Companion.magpie => (
      name: s.magpieName,
      home: s.magpieHome,
      hint: s.magpieHint,
    ),
    Companion.foals => (
      name: s.foalsName,
      home: s.foalsHome,
      hint: s.foalsHint,
    ),
    Companion.serpents => (
      name: s.serpentsName,
      home: s.serpentsHome,
      hint: s.serpentsHint,
    ),
  };
}

class ElementPage extends StatefulWidget {
  const ElementPage({
    this.active,
    required this.puzzle,
    required this.artwork,
    required this.lives,
    required this.onClear,
    this.onSound,
    this.musicPosition,
    required this.helpProgress,
    required this.catalog,
    this.reward,
    this.fragmentReward,
    this.reserve,
    this.earnedArcana = const [],
    super.key,
  });
  final ActiveDeal? active;
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final LifePool lives;
  final HelpProgress helpProgress;
  final PuzzleCatalog catalog;
  final ValueChanged<int> onClear;
  final ValueChanged<BoardNote>? onSound;
  final Duration Function()? musicPosition;
  final Future<void> Function(BuildContext)? reward;
  final FragmentReward? fragmentReward;
  final ArcanaReserve? reserve;
  final List<ElementTile> earnedArcana;
  @override
  State<ElementPage> createState() => _ElementPageState();
}

class _BoardRotation extends InheritedWidget {
  const _BoardRotation(this.angle, {required super.child});
  final double angle;

  @override
  bool updateShouldNotify(_BoardRotation old) => old.angle != angle;

  static Widget upright(BuildContext context, Widget child) {
    final rotation = context
        .dependOnInheritedWidgetOfExactType<_BoardRotation>();
    return rotation == null
        ? child
        : Transform.rotate(angle: -rotation.angle, child: child);
  }
}

Widget _turnBoard(
  Widget board,
  BoardSize size,
  List<int> path,
  double progress,
) {
  final angle = math.pi / 2 * Curves.easeInOut.transform(progress);
  final rotation = path.length == 2 ? angle : -angle;
  final aspect = size.columns / size.rows;
  final scale =
      1 / (math.cos(angle) + math.sin(angle) * math.max(aspect, 1 / aspect));
  return Transform.scale(
    scale: scale,
    child: Transform.rotate(
      angle: rotation,
      child: _BoardRotation(rotation, child: board),
    ),
  );
}

class _ElementPageState extends State<ElementPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  void _updateBoard(VoidCallback change) => setState(change);

  Offset? previousSample;
  Offset? _strokeStart;
  int? _pendingNeighbor;
  bool _cancelOnRelease = false;
  final _touches = <int, TouchTrace>{};
  final _restingTouches = <int, Offset>{};
  bool withinTapSlop = false;
  late var deal = widget.active?.elements ?? ElementDeal(widget.puzzle);
  List<int> path = [];
  List<int> get _previewPath =>
      _pendingNeighbor == null ? path : [...path, _pendingNeighbor!];
  bool _openingHintDismissed = false;
  bool _explainedScrollReturn = false;
  bool _practiceFoolHintDismissed = false;
  late final _cascadeSounds = CascadeSounds(
    int.tryParse(widget.puzzle.id) ?? 0,
  );
  late final _feedback = BoardFeedback(
    (sound) => _playSound(sound, layer: SoundLayer.closure),
  );
  int? pointer;
  ({int pointer, int cell, Offset start})? _otherTouch;
  var keyboardCell = 0;
  bool leaving = false, allowPop = false;
  final focus = FocusNode();
  ElementStroke? firing;
  ElementStroke? _stillStroke;
  Set<int> _changedCells = const {};
  Set<int> _turned = const {};
  Set<int> _opened = const {};
  late final _cueClock = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  ElementStroke? get _resolvingStroke => firing ?? _stillStroke;
  MercurySpread? spreading;
  bool settlingBeforeSpread = false;
  bool settling = false;
  bool shuffled = false;
  int? _cascadeChoiceCell;
  ElementTile? _wheelLesson;
  String? _notice;
  final _awards = <DisplayCard>[];
  int? _placedArcanaCell;
  double? _rolledChance;
  Timer? _gaugeTimer, _awardTimer;
  final _awardTooltip = OverlayPortalController();
  bool _showSuggestions = false;
  bool _explainedChance = false;
  bool _flashAward = false;
  bool get hasReserve =>
      widget.reserve != null && widget.earnedArcana.isNotEmpty;

  bool get _canSuggest =>
      deal.level.suggestions.isNotEmpty &&
      (widget.puzzle.id != ArcanaReserve.debut || hasReserve);

  ElementStroke? get _suggestion {
    if (deal.practiceFoolArrived && !_practiceFoolHintDismissed) {
      final cap = deal.board.indexOf(ElementTile.fool);
      if (cap >= 0) return deal.inspect([cap]);
    }
    if (!_showSuggestions || deal.moves >= deal.level.suggestionCount) {
      return null;
    }
    final stroke = deal.suggestedStroke;
    if (deal.puzzle.id == '229' &&
        deal.moves == 1 &&
        (stroke == null ||
            stroke.kind != ElementMove.tap ||
            deal.board[stroke.path.first].rank != 2 ||
            !stroke.cells.any((i) => deal.board[i] == ElementTile.cogwheel))) {
      return null;
    }
    return stroke;
  }

  final _surfaceKey = GlobalKey();
  Rect? _wheelAnchor;

  void _playSound(BoardSound sound, {SoundLayer layer = SoundLayer.motion}) {
    widget.onSound?.call(
      _cascadeSounds.effect(
        sound,
        widget.musicPosition?.call() ?? Duration.zero,
        layer: layer,
      ),
    );
  }

  void _playEvent(BoardSound sound) {
    _playSound(sound);
    _feedback.event(sound);
  }

  void _playWave(WaveAudio wave) {
    widget.onSound?.call(wave.lead);
    if (wave.detail case final detail?) widget.onSound?.call(detail);
  }

  void _openWheel(Rect globalAnchor) {
    _playEvent(BoardSound.wheel);
    final box = _surfaceKey.currentContext!.findRenderObject() as RenderBox;
    setState(() {
      _wheelAnchor =
          box.globalToLocal(globalAnchor.topLeft) & globalAnchor.size;
      _flashAward = false;
      _clearNotice();
      path = [];
    });
  }

  void _closeWheel() {
    if (_wheelAnchor == null) return;
    setState(() {
      _wheelAnchor = null;
      path = [];
      _endPointer();
    });
    focus.requestFocus();
  }

  void _chooseArcana(DisplayCard card) {
    final tile = widget.earnedArcana.firstWhere(
      (tile) => _displayCard(tile) == card,
    );
    _closeWheel();
    if (resolving) return;
    final cell = widget.reserve!.placeRandomly(deal, tile);
    if (cell == null) return;
    widget.active?.place(tile, cell);
    _feedback.move();
    _playSound(BoardSound.place, layer: SoundLayer.lead);
    setState(() {
      _placedArcanaCell = cell;
      _wheelLesson = null;
      _showSuggestions = false;
      _showNotice(
        AppLocalizations.of(context)!.reserveLanded(
          card.localizedTitle(context)!,
          deal.size.cellLabel(cell),
        ),
      );
    });
  }

  void _endPointer() {
    pointer = null;
    previousSample = null;
    _strokeStart = null;
    _pendingNeighbor = null;
    _cancelOnRelease = false;
    _touches.clear();
    _restingTouches.clear();
    _otherTouch = null;
  }

  void _cancelPointer(String reason) {
    if (_wheelAnchor != null) {
      _closeWheel();
    } else if (pointer != null) {
      if (_touches[pointer] case final trace?) {
        widget.active?.cancelTouch(_previewPath, reason, trace.encode());
      }
      _feedback.update(null);
      setState(() {
        _endPointer();
        path = [];
      });
    }
  }

  @override
  void didChangeMetrics() => _cancelPointer('metrics');

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncClock();
    if (state != AppLifecycleState.resumed) _cancelPointer('lifecycle');
  }

  List<int>? _running;
  bool _wanderPending = false;
  Set<int> _newVines = const {}, _newWater = const {};
  List<int> _newGold = const [];
  bool get _escaping =>
      _running != null &&
      identical(_running, deal.wander) &&
      deal.escapeTile != null;
  bool get _leavingHome => _wanderPending && deal.escapeTile != null;
  List<int>? _arrived;
  String? get _inputBlock {
    if (_wanderPending || _running != null) return 'companion';
    if (_resolvingStroke != null) return 'wave';
    if (spreading != null) return 'spread';
    if (settling || _changedCells.isNotEmpty) return 'refill';
    if (_cascadeChoiceCell != null) return 'prompt';
    return null;
  }

  bool get resolving => _inputBlock != null;
  int get _phaseNumber => widget.catalog.puzzles.indexOf(widget.puzzle) + 1;
  ElementRefill? get currentRefill =>
      _resolvingStroke?.resolutions[_wave].refillBefore;
  Map<int, Set<int>> get _rings =>
      _falling ? const {} : firing?.resolutions[_wave].echoes ?? const {};
  bool get _ringing => _rings.isNotEmpty;

  Map<ElementTile, int> get _displayProgress {
    final earned = currentRefill?.progress ?? deal.progress;
    final action = _resolvingStroke;
    if (action != null && deal.level.gilding && !deal.finished) {
      final gold = {
        ...deal.gilded,
        for (var i = 0; i < _wave; i++) ...deal.gildingWave(action, i),
      };
      return {
        ...earned,
        ElementTile.gilding: gold.length,
        if (_ringing)
          ElementTile.bell: (earned[ElementTile.bell] ?? 0) + firing!.resolutions[_wave].bellCredit,
      };
    }
    if (!_ringing) return earned;
    return {
      ...earned,
      ElementTile.bell: (earned[ElementTile.bell] ?? 0) + firing!.resolutions[_wave].bellCredit,
    };
  }

  Duration _fallDuration(Map<int, int> falls) => deal.level.crossesHatch(falls)
      ? const Duration(milliseconds: 440)
      : normalFall;
  static const normalFall = Duration(milliseconds: 260);
  static const formationFall = Duration(milliseconds: 440);
  int _wave = 0;
  bool _falling = false;
  late final evaporation = AnimationController(vsync: this);

  BoardMetrics? get _metrics => widget.active?.metrics;
  bool _foreground = true;
  bool _visible = false;
  bool _ready = false;

  void _syncClock() {
    final clock = _metrics?.decision;
    if (clock == null) return;
    if (_visible &&
        _foreground &&
        _ready &&
        _cascadeChoiceCell == null &&
        !deal.finished) {
      clock.start();
    } else {
      clock.stop();
    }
  }

  void _startMetrics() {
    final metrics = _metrics;
    if (metrics == null) return;
    _feedback.report = metrics.count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || metrics != _metrics) return;
      _ready = true;
      _syncClock();
    });
  }

  void _frameTimes(List<ui.FrameTiming> frames) {
    if (_visible && _foreground && !deal.finished) _metrics?.frames(frames);
  }

  void _precacheStages() {
    final level = deal.level;
    final hasSalt =
        level.saltEvery > 0 || level.opening.any((tile) => tile.grain);
    final stages = [
      if (hasSalt) ...[ElementTile.salt, ElementTile.semi, ElementTile.crystal],
      if (level.sulfurEvery > 0 || level.openingHasSulfur) ...[
        ElementTile.sulfur,
        ElementTile.kindled,
      ],
      if (level.copperEvery > 0 ||
          level.opening.any((tile) => tile.isCopper)) ...[
        ElementTile.copperOre,
        ElementTile.moltenCopper,
        ElementTile.copperIngot,
      ],
      if (level.hasPhosphorus) ...[
        ElementTile.phosphorus,
        ElementTile.phosphorusRed,
        ElementTile.phosphorusViolet,
        ElementTile.phosphorusBlack,
      ],
      if (level.hasZinc) ElementTile.zinc,
      if (level.hasElastic) ElementTile.elastic,
      if (level.hasGold) ElementTile.nugget,
    ];
    for (final tile in stages) {
      unawaited(precacheImage(AssetImage(AppAssets.board(tile)), context));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheStages();
    _visible = ModalRoute.isCurrentOf(context) ?? true;
    _syncClock();
    _feedback.enabled = SettingsScope.maybeOf(context)?.hapticsEnabled ?? true;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_metrics != null) {
      WidgetsBinding.instance.addTimingsCallback(_frameTimes);
    }
    _startMetrics();
    _showSuggestions = _canSuggest;
    if (hasReserve) widget.helpProgress.reveal({HelpMechanic.arcanaReserve});
    _revealLesson();
    _scheduleOpening();
  }

  void _scheduleOpening() {
    final opening = deal.openingStroke;
    if (opening == null || deal.moves != 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || resolving || deal.moves != 0) return;
      final sounds = _cascadeSounds.stroke(
        deal,
        opening,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      final animate = !MediaQuery.disableAnimationsOf(context);
      _playWave(animate ? sounds.first : reducedWave(sounds));
      _feedback.pulse(sounds.first.detail?.sound);
      if (animate) {
        if (!await _animateResolutions(opening, sounds) || !mounted) return;
        setState(() => firing = null);
      } else {
        _feedback.reducedMotionCascade(
          sounds.skip(1).map((wave) => wave.detail?.sound),
        );
        await _showStillWaves(opening);
      }
    });
  }

  Set<HelpMechanic> get _lessonTopics {
    final lesson = deal.tutorialStep;
    if (lesson != null) {
      return HelpMechanic.elementLesson(deal, deal.inspect(lesson));
    }
    return HelpMechanic.elementLesson(
      deal,
      deal.puzzle.id == '011' ? _suggestion : null,
    );
  }

  void _revealLesson() => widget.helpProgress.reveal(
    _lessonTopics..remove(HelpMechanic.elementCascade),
  );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_metrics != null) {
      WidgetsBinding.instance.removeTimingsCallback(_frameTimes);
    }
    _gaugeTimer?.cancel();
    _awardTimer?.cancel();
    _feedback.dispose();
    _cueClock.dispose();
    evaporation.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> leave() async {
    if (_wheelAnchor != null) {
      _closeWheel();
      return;
    }
    if (leaving || resolving) return;
    _cancelPointer('leave');
    leaving = true;
    final s = AppLocalizations.of(context)!;
    final go =
        deal.finished ||
        await showDialog<bool>(
              context: context,
              builder: (c) => PaperDialog(
                level: _phaseNumber,
                title: s.leavePuzzleTitle,
                content: LifeDialogContent(
                  lives: widget.lives,
                  message: s.leavePuzzleWarning,
                ),
                actions: [
                  DialogAction(
                    label: s.keepPlaying,
                    onPressed: () => Navigator.pop(c, false),
                  ),
                  DialogAction(
                    label: s.returnToPath,
                    onPressed: () => Navigator.pop(c, true),
                  ),
                ],
              ),
            ) ==
            true;
    if (!mounted) return;
    if (!go) {
      leaving = false;
      return;
    }

    if (!deal.finished) {
      widget.active?.clear();
      widget.lives.loseLife();
    }
    setState(() => allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  void _clearNotice() {
    _awardTimer?.cancel();
    if (_awardTooltip.isShowing) _awardTooltip.hide();
    _awards.clear();
    _notice = null;
  }

  void _showNotice(String message) {
    _notice = message;
    _awardTooltip.show();
    _awardTimer?.cancel();
    _awardTimer = null;
    if (_awards.isEmpty) _expireNotice(const Duration(milliseconds: 2400));
  }

  void _expireNotice(Duration duration) {
    _awardTimer = Timer(duration, () {
      if (mounted) setState(_clearNotice);
    });
  }

  void _answerSlowMode(bool slow) {
    if (slow) GameMotion.of(context).onFastModeChanged(false);
    setState(() => _cascadeChoiceCell = null);
    _syncClock();
    if (!deal.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focus.requestFocus();
      });
    }
    _finishDeal();
  }

  void _finishDeal() {
    final card = _wheelLesson;
    final showLesson =
        card != null &&
        (!ArcanaReserve.supports(deal, card) ||
            !deal.board.asMap().keys.any(deal.canPlaceArcana));
    if (!deal.finished && !showLesson) {
      if (_awards.isNotEmpty && _awardTimer == null) {
        _expireNotice(const Duration(seconds: 4));
      }
      return;
    }
    if (!deal.finished) {
      final awards = List.of(_awards);
      _clearNotice();
      if (card != null) {
        _wheelLesson = null;
        final s = AppLocalizations.of(context)!;
        showDialog<void>(
          context: context,
          builder: (_) => PaperDialog(
            level: _phaseNumber,
            title: s.reservePlacementTitle,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final award in awards) _awardSummary(s, award),
                _awardLesson(s, card),
              ],
            ),
          ),
        );
      }
      return;
    }
    _clearNotice();
    _feedback.finish(won: deal.won);
    widget.onSound?.call(
      _cascadeSounds.effect(
        deal.won ? BoardSound.clear : BoardSound.fail,
        widget.musicPosition?.call() ?? Duration.zero,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final s = AppLocalizations.of(context)!;
      if (deal.won && widget.reward != null) await widget.reward!(context);
      if (!mounted) return;
      final fragmentReward = deal.won ? widget.fragmentReward : null;
      final chapter = ChapterTheme.of(context);
      final retry = await showDeckDialog<bool>(
        context: context,
        chapter: chapter,
        barrierDismissible: false,
        builder: (c) => PaperDialog(
          level: _phaseNumber,
          backdrop: DialogDeck(chapter, sideways: !deal.won),
          showCloseButton: false,
          title: deal.won
              ? puzzleWords(s, widget.puzzle.textKey).title
              : deal.takenOver
              ? (deal.level.stains.isNotEmpty ? s.inkTakeover : s.vineTakeover)
              : s.movesRemaining(0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 13,
            children: [
              if (deal.won) ResultStars(deal.stars, points: deal.points),
              if (deal.won && widget.puzzle.scene == PuzzleScene.archive075)
                Image.asset(
                  'assets/art/orchard-road.webp',
                  semanticLabel: s.archiveRoadFound,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.orchard100)
                Image.asset(
                  'assets/art/orchard-lamp.webp',
                  semanticLabel: s.orchardLampLit,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.foundry140)
                Image.asset(
                  'assets/art/foundry-bells.webp',
                  semanticLabel: s.foundryBells,
                ),
              if (deal.won && widget.puzzle.scene == PuzzleScene.bridge120)
                Image.asset(
                  'assets/art/bridge-crossing.webp',
                  semanticLabel: s.bridgeCartCrossed,
                ),
              ?fragmentReward,
              if (!deal.won) LifeStatus(lives: widget.lives, inDialog: true),
            ],
          ),
          actions: [
            ListenableBuilder(
              listenable: widget.lives,
              child: DialogAction(
                label: s.returnToPath,
                onPressed: () => Navigator.pop(c, false),
              ),
              builder: (context, back) {
                if (deal.won || widget.lives.remaining == 0) return back!;
                final retry = DialogAction(
                  label: s.retry,
                  onPressed: () => Navigator.pop(c, true),
                );
                return LayoutBuilder(
                  builder: (context, box) {
                    if (box.maxWidth <
                        MediaQuery.textScalerOf(context).scale(260)) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [retry, back!],
                      );
                    }
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Expanded(child: retry),
                          Expanded(child: back!),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (retry == true) {
        _gaugeTimer?.cancel();
        _playSound(BoardSound.shuffle, layer: SoundLayer.lead);
        setState(() {
          widget.active?.restart();
          _startMetrics();
          _openingHintDismissed = false;
          _explainedScrollReturn = false;
          _newVines = _newWater = const {};
          _newGold = const [];
          _practiceFoolHintDismissed = false;
          deal = widget.active?.elements ?? ElementDeal(widget.puzzle);
          _scheduleOpening();
          _flashAward = false;
          _wheelLesson = null;
          _clearNotice();
          _placedArcanaCell = null;
          _rolledChance = null;
          _showSuggestions = _canSuggest;
        });
      } else {
        await leave();
      }
    });
  }

  Widget _awardSummary(AppLocalizations s, DisplayCard card) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 8,
    children: [
      SizedBox.square(dimension: 36, child: ArcanaSymbol(card)),
      Flexible(child: Text(s.reserveEarned(card.localizedTitle(context)!))),
    ],
  );

  Widget _awardLesson(AppLocalizations s, ElementTile card) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LessonMotion(
        active: true,
        child: _ReservePlacementDemo(widget.artwork, card: card),
      ),
      Text(s.reserveAward),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final puzzle = deal.puzzle.oriented(deal.level, deal.masked);
    final chapter =
        ChapterPainting.forLevel(int.parse(puzzle.id)) ?? ChapterPainting.fool;
    return PopScope(
      canPop: allowPop,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) leave();
      },
      child: Stack(
        key: _surfaceKey,
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            excluding: _wheelAnchor != null,
            child: ExcludeFocus(
              excluding: _wheelAnchor != null,
              child: IllustratedBoardLayout(
                puzzle: puzzle,
                phase: int.parse(puzzle.id),
                title: puzzleWords(s, puzzle.textKey).title,
                objective: elementObjective(s, puzzle),
                onBack: leave,
                onHelp: () => showElementHelp(
                  context,
                  widget.helpProgress.forLevel(
                    widget.puzzle,
                    live: _lessonTopics,
                    reserve: hasReserve ? widget.earnedArcana : const [],
                  ),
                  widget.artwork,
                  widget.catalog,
                  deal.animal,
                  _metrics,
                  deal.legacySquirrel,
                ),
                remaining:
                    deal.remaining -
                    (_resolvingStroke != null && !deal.finished ? 1 : 0),
                goals: ElementGoals(
                  puzzle,
                  widget.artwork,
                  companionHome: deal.companionHome || _leavingHome,
                  attachedFoals: deal.harnessed.values.toSet(),
                  escape: _escaping ? evaporation : null,
                  progress: _displayProgress,
                ),
                control: hasReserve
                    ? (height) => _ReserveGaugeButton(
                        height: height,
                        chapter: chapter,
                        chance: _rolledChance ?? widget.reserve!.chance,
                        awardTooltip: _awardTooltip,
                        ready: widget.earnedArcana.any(
                          (tile) => widget.reserve!.count(tile) > 0,
                        ),
                        flash: _flashAward,
                        award: _notice,
                        card: _awards.lastOrNull,
                        onOpen: (anchor) {
                          if (!resolving && pointer == null && path.isEmpty) {
                            _openWheel(anchor);
                          }
                        },
                      )
                    : null,
                board: (width, _) {
                  final pitch = width / deal.size.columns;
                  return Stack(
                    children: [
                      Focus(
                        focusNode: focus,
                        canRequestFocus: _cascadeChoiceCell == null,
                        onKeyEvent: key,
                        child: firing?.kind == ElementMove.revolution
                            ? AnimatedBuilder(
                                animation: evaporation,
                                child: _board(pitch, s),
                                builder: (_, child) => _turnBoard(
                                  child!,
                                  deal.size,
                                  firing!.path,
                                  evaporation.value,
                                ),
                              )
                            : _board(pitch, s),
                      ),
                      if (_cascadeChoiceCell case final cell?) ...[
                        const Positioned.fill(
                          child: ModalBarrier(dismissible: false),
                        ),
                        if (!settling)
                          Positioned.fill(
                            child: GuideHint(
                              placement: (
                                x: deal.size.columnOf(cell) + .5,
                                y: deal.size.rowOf(cell) + .15,
                                tail: HintTail.bottom,
                              ),
                              pitch: pitch,
                              explanation: s.slowModeQuestion,
                              actions: [
                                DialogAction(
                                  label: s.fastSpeed,
                                  kind: DialogActionKind.secondary,
                                  onPressed: () => _answerSlowMode(false),
                                ),
                                DialogAction(
                                  label: s.slowSpeed,
                                  onPressed: () => _answerSlowMode(true),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          if (_wheelAnchor case final anchor?)
            Positioned.fill(
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): _closeWheel,
                },
                child: Focus(
                  autofocus: true,
                  child: ArcanaWheel(
                    anchor: anchor,
                    lessonCard: _wheelLesson == null
                        ? null
                        : _displayCard(_wheelLesson!),
                    stock: {
                      for (final tile in widget.earnedArcana)
                        _displayCard(tile): widget.reserve!.count(tile),
                    },
                    unavailable: {
                      for (final tile in widget.earnedArcana)
                        if (!ArcanaReserve.supports(deal, tile))
                          _displayCard(tile),
                    },
                    canPlace:
                        !resolving &&
                        deal.board.asMap().keys.any(deal.canPlaceArcana),
                    powerFor: (card) => switch (card) {
                      DisplayCard.fool => s.reserveFoolPower,
                      DisplayCard.magician => s.reserveMagicianPower,
                      DisplayCard.popess => s.reservePopessPower,
                      DisplayCard.justice => s.justiceEqualizeRule,
                      DisplayCard.hermit => s.hermitSolitudeRule,
                      DisplayCard.strength => s.whirlwindRule,
                      DisplayCard.wheelOfFortune => s.revolutionRule,
                      DisplayCard.chariot => s.chariotAdvanceRule,
                      DisplayCard.lovers => s.loversAttractionRule,
                      DisplayCard.pope => s.foundryRiteRule,
                      DisplayCard.emperor => s.emperorOrderRule,
                      DisplayCard.empress => s.reserveEmpressPower,
                      _ => throw StateError(
                        'Missing reserve power for ${card.name}',
                      ),
                    },
                    onFocusCard: () => _playEvent(BoardSound.select),
                    onChoose: _chooseArcana,
                    onCancel: _closeWheel,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
