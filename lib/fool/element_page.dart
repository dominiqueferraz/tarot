import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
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
    ElementTile.fence => s.orchardFence,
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
  Offset? previousSample;
  final _touches = <int, TouchTrace>{};
  final _restingTouches = <int, Offset>{};
  bool withinTapSlop = false;
  late var deal = widget.active?.elements ?? ElementDeal(widget.puzzle);
  List<int> path = [];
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
    if (!_showSuggestions || deal.moves >= deal.level.suggestions.length) {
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
    _touches.clear();
    _restingTouches.clear();
    _otherTouch = null;
  }

  void _cancelPointer(String reason) {
    if (_wheelAnchor != null) {
      _closeWheel();
    } else if (pointer != null) {
      if (_touches[pointer] case final trace?) {
        widget.active?.cancelTouch(path, reason, trace.encode());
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
  Set<int> _pollinators = const {}, _newVines = const {}, _newWater = const {};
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
  bool get _ringing {
    final cell = deal.level.bellCell;
    return cell >= 0 &&
        !_falling &&
        firing?.resolutions[_wave].targets.contains(cell) == true &&
        (currentRefill?.board ?? deal.board)[cell] == ElementTile.bell;
  }

  Map<ElementTile, int> get _displayProgress {
    final earned = currentRefill?.progress ?? deal.progress;
    final action = _resolvingStroke;
    if (action != null &&
        deal.level.gilding &&
        deal.connectedGilding &&
        !deal.finished) {
      final gold = {
        ...deal.gilded,
        for (var i = 0; i < _wave; i++) ...deal.gildingWave(action, i),
      };
      return {
        ...earned,
        ElementTile.gilding: gold.length,
        if (_ringing) ElementTile.bell: (earned[ElementTile.bell] ?? 0) + 1,
      };
    }
    if (!_ringing) return earned;
    return {...earned, ElementTile.bell: (earned[ElementTile.bell] ?? 0) + 1};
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
    final stages = [
      if (level.saltEvery > 0 || level.opening.any((tile) => tile.grain)) ...[
        ElementTile.salt,
        ElementTile.semi,
        ElementTile.crystal,
      ],
      if (level.sulfurEvery > 0 || level.openingHasSulfur) ElementTile.sulfur,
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
      if (level.ironCells.isNotEmpty) ElementTile.warpedIron,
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

  Future<void> _travel({required bool arriving}) async {
    final steps = _running!.length - 1;
    final animal = deal.animal!;
    final escaping = _escaping;
    final duration = _CompanionTrail.duration(
      steps,
      arriving,
      animal,
      leaving: escaping,
    );
    final cues = CompanionSounds(animal, steps);
    evaporation.duration = GameMotion.durationOf(
      context,
      escaping
          ? duration * (1 / (1 - _CompanionTrail.walkOut.begin))
          : duration,
    );
    void play() {
      final t = escaping
          ? _CompanionTrail.walkOut.transform(evaporation.value)
          : evaporation.value;
      final fraction =
          t * duration.inMilliseconds / _CompanionTrail._walk(steps);
      if (cues.advance(fraction, arriving: arriving) case final note?) {
        widget.onSound?.call(note);
        if (note.layer == SoundLayer.animalCall) _feedback.event(note.sound);
      }
    }

    evaporation.addListener(play);
    try {
      await evaporation.forward(from: 0).orCancel;
    } finally {
      evaporation.removeListener(play);
    }
  }

  Future<void> commit({
    Duration? releasedAt,
    Map<String, Object>? touch,
    int? decisionMs,
    Stopwatch? stopwatch,
  }) async {
    if (resolving) return;
    final choices = deal.lionChoices(path);
    if (choices.isNotEmpty && deal.board[path.last] == ElementTile.lovers) {
      final s = AppLocalizations.of(context)!;
      final tradition = DeckTradition.of(context);
      final choice = await showDeckDialog<List<int>>(
        context: context,
        builder: (context) => PaperDialog(
          level: _phaseNumber,
          title: s.loversAttraction,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in choices)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, option),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 40,
                        child: ElementGlyph(
                          deal.board[option.last],
                          widget.artwork,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          s.labelWithDetail(
                            deal.size.cellLabel(option.last),
                            elementName(s, deal.board[option.last], tradition),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (choice == null) {
        setState(() => path = []);
        return;
      }
      path = choice;
    } else if ((path.length == 1 || choices.isNotEmpty) &&
        deal.board[path.last] == ElementTile.wheel) {
      final cell = path.last;
      final s = AppLocalizations.of(context)!;
      final chapter = ChapterTheme.of(context);
      final clockwise = await showDialog<bool>(
        context: context,
        barrierColor: const Color(0x22000000),
        builder: (context) => Center(
          child: Material(
            color: chapter.mist,
            elevation: 6,
            borderRadius: BorderRadius.circular(32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final right in [false, true])
                  HintBubble.tooltip(
                    message: right ? s.turnRight : s.turnLeft,
                    child: IconButton(
                      key: Key(right ? 'turn-right' : 'turn-left'),
                      iconSize: 38,
                      padding: const EdgeInsets.all(14),
                      color: chapter.ink,
                      icon: Icon(
                        right ? Icons.rotate_right : Icons.rotate_left,
                      ),
                      onPressed: () => Navigator.pop(context, right),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      if (!mounted) return;
      if (clockwise == null) {
        setState(() => path = []);
        return;
      }
      path = [...path, cell, if (!clockwise) cell];
    }
    final metrics = _metrics;
    final elapsed = metrics == null
        ? null
        : stopwatch ?? (Stopwatch()..start());
    final timing = metrics == null
        ? null
        : <String, Object>{
            'decisionMs': decisionMs ?? metrics.decision.elapsedMilliseconds,
          };
    _ready = false;
    _syncClock();
    try {
      await _resolveMove(releasedAt, touch, timing, elapsed);
    } finally {
      if (timing != null) timing['resolutionMs'] = elapsed!.elapsedMilliseconds;
      if (mounted && metrics == _metrics) {
        _ready = true;
        metrics?.decision.reset();
        _syncClock();
      }
    }
  }

  Future<void> _resolveMove(
    Duration? releasedAt,
    Map<String, Object>? touch,
    Map<String, Object>? timing,
    Stopwatch? elapsed,
  ) async {
    final route = [...path];
    final animate = !MediaQuery.disableAnimationsOf(context);
    final prepared = deal.prepareMove(route);
    final action = prepared?.stroke;
    final guided = deal.lesson != null && !deal.level.optionalGuide;
    final accepted =
        !deal.finished && action != null && deal.followsLesson(action);
    if (timing != null) timing['inputUs'] = elapsed!.elapsedMicroseconds;
    late final List<WaveAudio> sounds;
    if (accepted) {
      _flashAward = false;
      if (_awards.isEmpty) _clearNotice();
      _placedArcanaCell = null;
      _wheelLesson = null;
      if (_showSuggestions &&
          (deal.moves + 1 >= deal.level.suggestions.length ||
              !guided &&
                  !deal.teachesScroll &&
                  !listEquals(route, deal.suggestedStroke?.path))) {
        _showSuggestions = false;
      }
      sounds = _cascadeSounds.stroke(
        deal,
        action,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      if (!animate || action.lionLanding == null) {
        _playWave(animate ? sounds.first : reducedWave(sounds));
      }
      if (action.isShape) {
        _feedback.release(releasedAt, timing);
      } else {
        final first = sounds.first;
        _feedback.move(
          timing: timing,
          lead: first.lead.sound,
          detail: first.detail?.sound,
        );
      }
    } else if (!deal.finished && (route.length > 1 || action != null)) {
      _playSound(BoardSound.miss);
    }
    _feedback.update(null);
    final leading = accepted && deal.leadsCompanion(action);
    final travel = action?.lionLanding == null
        ? route
        : route.sublist(0, route.indexOf(action!.lionLanding!) + 1);
    final arriving = leading && deal.isDestination(travel.first, travel.last);
    if (animate && leading) {
      setState(() => _running = travel);
      try {
        await _travel(arriving: arriving);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      if (action.lionLanding != null) _playWave(sounds.first);
      _arrived = travel;
      _running = null;
    }
    if (accepted && action.resolutions.isNotEmpty) {
      if (!animate) {
        _feedback.reducedMotionCascade(
          sounds.skip(1).map((wave) => wave.detail?.sound),
        );
      }
      final completed = animate
          ? await _animateResolutions(action.effect, sounds)
          : await _showStillWaves(action.effect);
      if (!completed || !mounted) return;
    }
    final learned = HelpMechanic.elementLesson(deal, action);
    final askAboutSpeed =
        action != null &&
        action.cascades &&
        GameMotion.isFast(context) &&
        !widget.helpProgress.revealed.contains(HelpMechanic.elementCascade);
    if (!animate && arriving) {
      widget.onSound?.call(CompanionSounds.arrival(deal.animal!));
    }
    final ink = accepted ? inkBeforeFall(deal, action) : const <int>{};
    final turn = action?.clockwise == null
        ? null
        : BoardTurn(
            deal.size,
            clockwise: action!.clockwise!,
            legacyRotation: deal.legacyRotation,
          );
    Set<int> before(Set<int> cells) => cells.isEmpty
        ? const {}
        : turn == null
        ? {...cells}
        : cells.map(turn.cell).toSet();
    final previousInk = before(deal.stains);
    final panels = before(deal.openShutters);
    final scrolls = before(deal.halfOpenScrolls);
    final facing =
        turn?.directions(deal.facing, deal.board) ?? {...deal.facing};
    final blooms = before(deal.flowers);
    final branches = before(deal.vines);
    final canals = before(deal.filledCanalCells);
    final gold = before(deal.gilded);
    final marks = deal.level.hasMarks ? MarkSounds(deal) : null;
    final leadRows = remainingLeadRows(deal);
    final played =
        prepared != null && deal.playPrepared(prepared, showSpread: true);
    if (played) {
      _opened = deal.openShutters.difference(panels);
      _turned = {
        for (final entry in deal.facing.entries)
          if (facing[entry.key] != entry.value) entry.key,
      };
      _changedCells = {
        ...deal.flowers.difference(blooms),
        ...deal.vines.difference(branches),
        ...branches.difference(deal.vines),
        ...deal.filledCanalCells.difference(canals),
        ...deal.stains.difference(previousInk),
        ...previousInk.difference(deal.stains),
        ...deal.halfOpenScrolls.difference(scrolls),
        ...scrolls.difference(deal.halfOpenScrolls),
        ..._opened,
        ...panels.difference(deal.openShutters),
        ..._turned,
        if (!animate || action!.resolutions.isEmpty || deal.legacyGilding)
          ...deal.gilded.difference(gold),
        if (!animate)
          if (deal.lastSpread case final spread?) ...{
            ...spread.converted,
            ...spread.flames,
            ...spread.ironHits,
          },
      };
      _pollinators = animate && deal.flowers.length > blooms.length
          ? blooms
          : const {};
      _newVines = animate ? deal.vines.difference(branches) : const {};
      _newWater = animate ? deal.filledCanalCells.difference(canals) : const {};
      _newGold = animate && (action!.resolutions.isEmpty || deal.legacyGilding)
          ? deal.gilded.difference(gold).toList()
          : const [];
    }
    if (played &&
        deal.teachesScroll &&
        deal.reclosedScroll != null &&
        !_explainedScrollReturn &&
        !deal.finished) {
      _openingHintDismissed = false;
      _explainedScrollReturn = true;
    }
    if (played && marks != null) {
      for (final cue in marks.changes(deal)) {
        if (!sounds.any((wave) => wave.detail?.sound == cue)) {
          _playSound(cue);
        }
        _feedback.event(cue);
      }
    }
    final landing = played ? leadLanding(deal, leadRows) : null;
    final stain = played ? inkSound(ink, deal.stains) : null;
    BoardSound? settlement;
    BoardSound? reward;
    _arrived = null;
    _wanderPending = animate && played && deal.wander != null;
    if (played) {
      if (deal.finished && !deal.won) {
        _gaugeTimer?.cancel();
        _flashAward = false;
        _rolledChance = null;
        _wheelLesson = null;
        _clearNotice();
      } else {
        reward = _rollReserve(action!);
      }
      if (reward == null &&
          landing == null &&
          stain == null &&
          animate &&
          !deal.finished &&
          sounds.length == 1 &&
          sounds.first.detail == null &&
          deal.lastSpread == null) {
        settlement = settlementSound(deal);
        if (settlement != null) _playSound(settlement);
      }
      if (deal.finished) {
        if (deal.won) {
          widget.helpProgress.reveal(
            HelpMechanic.completedElements(widget.puzzle),
          );
          widget.onClear(deal.stars);
        } else {
          widget.lives.loseLife();
        }
      }
      widget.active?.move(
        route,
        kind: action!.kind.name,
        guided: guided,
        waves: action.resolutions.length,
        touch: touch,
        timing: timing,
      );
      widget.helpProgress.reveal(learned);
      _revealLesson();
    } else if (!deal.finished) {
      widget.active?.reject(
        route,
        guideMismatch: action != null,
        touch: touch,
        timing: timing,
      );
    }
    setState(() {
      firing = null;
      spreading = played && animate ? deal.lastSpread : null;
      settlingBeforeSpread = spreading != null;
      settling = spreading == null && played && animate;
      shuffled = action?.kind == ElementMove.renew;
      path = [];
      pointer = null;
    });
    final coverCue = _changedCells.isEmpty
        ? null
        : _holdCue(
            animate
                ? GameMotion.durationOf(context, BoardMotion.coverDuration)
                : _stillDuration,
          );
    if (spreading != null) {
      evaporation.duration = GameMotion.durationOf(
        context,
        _fallDuration(spreading!.falls),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => settlingBeforeSpread = false);
      if (_cascadeSounds.spread(
            spreading!,
            widget.musicPosition?.call() ?? Duration.zero,
          )
          case final note?) {
        widget.onSound?.call(note);
        _feedback.event(note.sound);
      }
      evaporation.duration = GameMotion.durationOf(
        context,
        const Duration(milliseconds: 440),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() {
        spreading = null;
        settling = deal.fallRows.values.any((rows) => rows > 0);
      });
    }
    if (settling) {
      try {
        final fall = deal.formedAt == null
            ? _fallDuration(deal.fallRows)
            : formationFall;
        final inSequence =
            action!.cascades ||
            action.burnouts.isNotEmpty ||
            action.kind == ElementMove.crackFire ||
            deal.lastSpread != null ||
            shuffled;
        evaporation.duration = inSequence
            ? GameMotion.durationOf(context, fall)
            : fall;
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => settling = false);
    }
    if (coverCue != null) {
      if (!await coverCue || !mounted) return;
      setState(() {
        _changedCells = _opened = _turned = const {};
        _pollinators = _newVines = _newWater = const {};
        _newGold = const [];
      });
    }
    if (stain != null) _playSound(stain);
    if (landing != null) _playSound(landing, layer: SoundLayer.landing);
    final impact =
        landing ??
        stain ??
        switch (settlement) {
          BoardSound.refill || BoardSound.ratchet || BoardSound.turn => null,
          _ => settlement,
        };
    if (animate && impact != null) _feedback.event(impact);
    if (_wanderPending) {
      setState(() {
        _wanderPending = false;
        _running = deal.wander!;
      });
      try {
        await _travel(arriving: false);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => _running = null);
    }
    if (!played) return;
    final extraWaves = <BoardSound?>[
      if (!animate) ...[
        if (arriving) CompanionSounds.arrival(deal.animal!).sound,
        ?reward,
        ?impact,
      ],
    ];
    if (deal.finishCascade() case final finale?) {
      shuffled = false;
      final sounds = _cascadeSounds.stroke(
        deal,
        finale,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      if (animate) {
        _feedback.pulse(sounds.first.detail?.sound);
      } else {
        _feedback.reducedMotionCascade([
          ...extraWaves,
          ...sounds.map((wave) => wave.detail?.sound),
        ]);
        extraWaves.clear();
      }
      _playWave(animate ? sounds.first : reducedWave(sounds));
      if (animate) {
        if (!await _animateResolutions(finale, sounds) || !mounted) return;
        setState(() {
          firing = null;
          settling = true;
        });
        evaporation.duration = GameMotion.durationOf(
          context,
          _fallDuration(deal.fallRows),
        );
        try {
          await evaporation.forward(from: 0).orCancel;
        } on TickerCanceled {
          return;
        }
        if (!mounted) return;
      } else if (!await _showStillWaves(finale) || !mounted) {
        return;
      }
      setState(() {
        settling = false;
        final reward = _rollReserve(finale, halfRate: true);
        if (!animate && reward != null) extraWaves.add(reward);
      });
    }
    if (!animate) _feedback.reducedMotionCascade(extraWaves);
    if (askAboutSpeed) {
      setState(() {
        _cascadeChoiceCell = action.resolutions.last.origin ?? route.first;
      });
    } else {
      _finishDeal();
    }
  }

  static const _stillDuration = Duration(milliseconds: 160);

  Future<bool> _holdCue(Duration duration) async {
    _cueClock.duration = duration;
    try {
      await _cueClock.forward(from: 0).orCancel;
      return mounted;
    } on TickerCanceled {
      return false;
    }
  }

  Future<bool> _showStillWaves(ElementStroke action) async {
    for (var index = 0; index < action.resolutions.length; index++) {
      setState(() {
        path = [];
        pointer = null;
        _stillStroke = action;
        _wave = index;
      });
      if (!await _holdCue(_stillDuration) || !mounted) return false;
    }
    setState(() => _stillStroke = null);
    return true;
  }

  Future<bool> _animateResolutions(
    ElementStroke action,
    List<WaveAudio> sounds,
  ) async {
    final hitDuration = GameMotion.durationOf(
      context,
      Duration(
        milliseconds: switch (action.kind) {
          ElementMove.trace => 320,
          ElementMove.elastic ||
          ElementMove.whirlwind ||
          ElementMove.renew => 620,
          _ => 460,
        },
      ),
    );
    final ringDuration = GameMotion.durationOf(
      context,
      const Duration(milliseconds: 640),
    );
    final refillDuration = GameMotion.durationOf(
      context,
      const Duration(milliseconds: 400),
    );
    setState(() {
      firing = action;
      path = [];
      pointer = null;
    });
    try {
      for (final (index, resolution) in action.resolutions.indexed) {
        if (resolution.refillBefore?.falls.isNotEmpty == true) {
          setState(() {
            _wave = index;
            _falling = true;
          });
          evaporation.duration = refillDuration;
          await evaporation.forward(from: 0).orCancel;
        }
        setState(() {
          _wave = index;
          _falling = false;
        });
        if (index > 0) {
          _feedback.pulse(sounds[index].detail?.sound);
          _playWave(sounds[index]);
        }
        final tiles = resolution.refillBefore?.board ?? deal.board;
        evaporation.duration =
            resolution.targets.any((cell) => tiles[cell] == ElementTile.bell)
            ? ringDuration
            : hitDuration;
        await evaporation.forward(from: 0).orCancel;
      }
    } on TickerCanceled {
      return false;
    }
    return true;
  }

  BoardSound? _rollReserve(ElementStroke action, {bool halfRate = false}) {
    if (!hasReserve) return null;
    final roll = widget.reserve!.resolve(
      action,
      widget.earnedArcana,
      halfRate: halfRate,
      firstFillLesson:
          !halfRate &&
          widget.puzzle.id == '034' &&
          deal.moves == 2 &&
          action.kind == ElementMove.tap,
    );
    if (roll == null) return null;
    final sound = roll.card == null ? BoardSound.charge : BoardSound.award;
    if (!MediaQuery.disableAnimationsOf(context)) _feedback.event(sound);
    _playSound(
      sound,
      layer: roll.card == null ? SoundLayer.motion : SoundLayer.detail,
    );
    if (halfRate &&
        roll.card == null &&
        (_notice != null || _wheelLesson != null)) {
      return sound;
    }
    _gaugeTimer?.cancel();
    _wheelLesson = roll.teachWheel ? roll.card : null;
    _rolledChance = roll.card == null ? null : roll.chance;
    final s = AppLocalizations.of(context)!;
    if (!_explainedChance &&
        roll.card == null &&
        !deal.finished &&
        widget.puzzle.id == ArcanaReserve.debut) {
      _showNotice(s.reserveMiss);
    }
    _explainedChance = true;
    if (roll.card case final card?) {
      _flashAward = true;
      _awards.add(_displayCard(card));
      _showNotice(s.reserveEarned(_awards.last.localizedTitle(context)!));
      _gaugeTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _rolledChance = null);
      });
    }
    return sound;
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
    final awards = List.of(_awards);
    _clearNotice();
    if (!deal.finished) {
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
              for (final award in awards)
                if (award != fragmentReward?.completedCard)
                  _awardSummary(s, award),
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
          _pollinators = _newVines = _newWater = const {};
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

  bool get _tracingLion =>
      path.isNotEmpty &&
      deal.animal == Companion.lion &&
      deal.isAnimal(path.first);

  bool get _tracingBand =>
      path.isNotEmpty && deal.board[path.first] == ElementTile.elastic;

  bool _visit(int cell, {Duration? sampledAt}) {
    if (deal.covered(cell) &&
        !_tracingBand &&
        !_tracingLion &&
        (path.length < 2 || deal.inspect([...path, cell]) == null)) {
      return false;
    }
    if (path.isEmpty) {
      _openingHintDismissed = true;
      if (deal.puzzle.id == '021') _showSuggestions = false;
      if (deal.practiceFoolArrived) _practiceFoolHintDismissed = true;
      _feedback.update(null);
      path.add(cell);
      return true;
    }
    final first = deal.board[path.first];
    if (first == ElementTile.lovers || first.numbered) {
      final target = deal.board[cell];
      final matches =
          (first.numbered ? target == ElementTile.lovers : target.numbered) &&
          !deal.enclosedByFence(path.first) &&
          !deal.enclosedByFence(cell);
      if (matches && path.last != cell) _feedback.card();
      path = [path.first, if (matches) cell];
      return true;
    }
    if (path.length > 1 && path[path.length - 2] == cell) {
      _feedback.update(null);
      _playSound(BoardSound.undo);
      path.removeLast();
      return true;
    }
    if (first == ElementTile.elastic) {
      if (!deal.canExtendElastic([...path, cell])) return false;
      path.add(cell);
      _feedback.card();
      return true;
    }
    if (_tracingLion) {
      if (!deal.canExtendLion([...path, cell])) return false;
      path.add(cell);
      if (deal.lionLandings.contains(cell)) _feedback.card();
      return true;
    }
    if (deal.board[path.last] == ElementTile.bell ||
        deal.covered(path.last) ||
        deal.isDestination(path.first, path.last)) {
      return false;
    }
    if (deal.animal == Companion.magpie && deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort([...path, cell])) return false;
      path.add(cell);
      return true;
    }
    final size = deal.size;
    if (path.length > 1 && path.last == path.first ||
        size.nextStrokeAxis(
              path,
              cell,
              allowsDiamonds: deal.puzzle.allowsDiamonds,
            ) ==
            null) {
      return false;
    }
    final segment = size.alignedSteps(path.last, cell).toList();
    final extended = [...path, ...segment];
    if (deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort(extended)) return false;
    } else if (segment.any(deal.occupied)) {
      return false;
    }
    ElementStroke? closed;
    for (final next in segment) {
      if (!path.contains(next)) continue;
      if (next != cell || next != path.first) return false;
      closed = deal.inspect(extended);
      if (closed == null) return false;
    }
    if (closed == null && !deal.canContinueElementStroke(extended)) {
      return false;
    }
    for (final next in segment) {
      if (next != path.first && !deal.occupied(next)) _feedback.card();
    }
    path.addAll(segment);
    if (closed != null && closed.isShape && deal.followsLesson(closed)) {
      _feedback.update(
        closed.kind == ElementMove.diamond
            ? StrokeShape.diamond
            : StrokeShape.rectangle,
        at: sampledAt,
      );
    }
    return true;
  }

  void accessibleVisit(int i) {
    if (deal.finished || resolving || pointer != null) return;
    if (_tracingLion) {
      if (deal.lionLandings.contains(i)) {
        setState(
          () => path = [path.first, ...deal.size.alignedSteps(path.first, i)],
        );
        commit();
      } else if (i == path.first) {
        setState(() => path = []);
      }
      return;
    }
    if (path.isNotEmpty && deal.isDestination(path.first, i)) {
      if (deal.canEnterHome(path)) {
        setState(() => _visit(i));
        commit();
      }
      return;
    }
    if (path.isEmpty &&
        (deal.board[i].numbered ||
            deal.board[i] == ElementTile.fool ||
            deal.board[i].popess ||
            deal.board[i] == ElementTile.empress ||
            deal.board[i] == ElementTile.justice ||
            deal.board[i] == ElementTile.hermit ||
            deal.board[i] == ElementTile.strength ||
            deal.board[i] == ElementTile.wheel ||
            deal.board[i] == ElementTile.antimony ||
            deal.board[i] == ElementTile.chariot ||
            deal.board[i] == ElementTile.emperor ||
            deal.board[i] == ElementTile.magician)) {
      setState(() => _visit(i));
      commit();
    } else if (path.isNotEmpty && i == path.last) {
      commit();
    } else {
      setState(() => _visit(i));
      if (path.isEmpty) return;
      if (deal.board[path.first] == ElementTile.elastic) {
        if (path.length > 1 && deal.board[path.last] == ElementTile.elastic) {
          commit();
        }
        return;
      }
      if (deal.board[path.last] == ElementTile.bell ||
          path.length >= 5 && path.last == path.first ||
          path.length == 2 && deal.board[path.first] == ElementTile.lovers) {
        commit();
      }
    }
  }

  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        deal.finished ||
        resolving ||
        pointer != null) {
      return KeyEventResult.ignored;
    }
    final pressed = event.logicalKey;
    final direction = {
      LogicalKeyboardKey.arrowUp: (0, -1),
      LogicalKeyboardKey.arrowDown: (0, 1),
      LogicalKeyboardKey.arrowLeft: (-1, 0),
      LogicalKeyboardKey.arrowRight: (1, 0),
    }[pressed];
    if (direction != null) {
      setState(
        () => keyboardCell =
            deal.size.cellAt(
              deal.size.columnOf(keyboardCell) + direction.$1,
              deal.size.rowOf(keyboardCell) + direction.$2,
            ) ??
            keyboardCell,
      );
    } else if (pressed == LogicalKeyboardKey.space) {
      accessibleVisit(keyboardCell);
    } else if (pressed == LogicalKeyboardKey.enter) {
      commit();
    } else if (pressed == LogicalKeyboardKey.escape) {
      setState(() {
        path = [];
      });
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  ({int cell, String text})? _openingHint(AppLocalizations s) {
    if (_openingHintDismissed ||
        deal.finished ||
        resolving ||
        path.isNotEmpty) {
      return null;
    }
    if (deal.animalCell case final cell?
        when deal.moves == 0 &&
            widget.helpProgress.introducesCompanion(widget.puzzle)) {
      return (
        cell: cell,
        text: deal.animal == Companion.squirrel && deal.legacySquirrel
            ? s.companionRule
            : deal.animal!.words(s).hint,
      );
    }
    if (deal.teachesScroll && deal.reclosedScroll != null) {
      return (cell: deal.reclosedScroll!, text: s.scrollReturnHint);
    }
    if (deal.moves != 0) return null;
    final (cell, text) = switch (deal.puzzle.id) {
      '021'
          when deal.gilded.isNotEmpty &&
              _showSuggestions &&
              _suggestion == null =>
        (deal.gilded.first, s.gildingHint),
      '029' => (deal.board.indexOf(ElementTile.stone), s.stoneHitHint),
      '057' => (deal.shutters.firstOrNull, s.shutterHint),
      '086' => (deal.board.indexWhere((tile) => tile.rank == 7), s.sevenHint),
      '169' => (deal.board.indexOf(ElementTile.shield), s.shieldHint),
      '192' => (deal.board.indexOf(ElementTile.mirror), s.mirrorHint),
      '212' => (deal.flowers.firstOrNull, s.flowerHint),
      _ => (null, ''),
    };
    return cell == null || cell < 0 ? null : (cell: cell, text: text);
  }

  String hint(
    AppLocalizations s,
    ElementStroke action,
  ) => switch (action.kind) {
    ElementMove.trace
        when widget.puzzle.id == '011' && deal.endsOnElement(action.path) =>
      s.elementStopHint,
    _ when deal.puzzle.id == '021' && deal.level.gilding => s.gildingHint,
    ElementMove.trace when deal.scrolls.contains(action.path.last) =>
      deal.halfOpenScrolls.contains(action.path.last)
          ? s.scrollReleaseHint
          : s.scrollOpenHint,
    ElementMove.whirlwind => s.whirlwindHint,
    ElementMove.elastic => s.elasticHint,
    _ when widget.puzzle.id == '242' => s.zincHint,
    ElementMove.revolution => s.wheelTurnHint,
    _ when deal.board[action.path.last] == ElementTile.bell =>
      s.foundryBellHint,
    _ when deal.puzzle.id == '072' => s.canalHint,
    _ when deal.puzzle.id == '192' =>
      deal.board.contains(ElementTile.mirror) ? s.mirrorHint : s.shieldHint,
    _
        when widget.puzzle.id == '169' &&
            deal.board.contains(ElementTile.shield) =>
      s.shieldHint,
    _ when deal.puzzle.id == '229' =>
      deal.moves == 0 ? s.cogwheelHint : s.cogwheelStrikeHint,
    _ when deal.board[action.path.first] == ElementTile.antimony =>
      s.antimonyHint,
    ElementMove.rectangle when widget.puzzle.id == '011' =>
      s.elementSaltEncloseHint,
    _ when widget.puzzle.id == '011' => [
      s.elementSaltHint,
      s.elementSaltAgeHint,
      s.elementSaltHalfHint,
    ][deal.moves],
    _ when deal.board[action.path.last].stamped => s.elementStampedHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.archive051 =>
      deal.moves == 0 ? s.archiveMercuryHint : s.archiveMercuryTrace,
    ElementMove.make when widget.puzzle.id == '043' => s.makeFiveHint,
    ElementMove.tap when widget.puzzle.id == '043' => s.fireFiveHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.orchard076 =>
      s.orchardCopperHint,
    _ when deal.puzzle.id == '092' && deal.level.vines.isNotEmpty =>
      deal.moves == 0 ? s.orchardVineHint : s.orchardVineOpen,
    _ when widget.puzzle.id == '092' =>
      deal.moves == 0 ? s.orchardFenceHint : s.orchardFenceOpen,
    ElementMove.make when widget.puzzle.id == '067' => s.makeSixHint,
    ElementMove.tap when widget.puzzle.id == '067' => s.fireSixHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.foundry121 => s.foundryTinHint,
    _ when widget.puzzle.id == '135' => s.foundryRiteHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.bridge101 =>
      deal.moves == 0 ? s.bridgeFirstHit : s.bridgeSecondHit,
    _ when widget.puzzle.id == '082' => s.orchardPressHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.lovers141 => s.loversSilverHint,
    _ when widget.puzzle.id == "152" => s.justiceInkHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.chariot161 => s.chariotLeadHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.justice181 => s.justiceGoldHint,
    ElementMove.equalize => s.justiceHint,
    _ when deal.puzzle.textKey == PuzzleTextKey.hermit201 => s.phosphorusHint,
    ElementMove.solitude => s.hermitHint,
    ElementMove.advance => s.chariotHint,
    ElementMove.attract => s.loversAttractionHint,
    ElementMove.order => s.emperorOrderHint,
    ElementMove.grow => s.orchardGrowHint,
    ElementMove.sweep => s.openBookHint,
    ElementMove.crackFire => s.crackedHint,
    ElementMove.transmute => s.elementMagicianHint,
    ElementMove.spark when deal.puzzle.textKey == PuzzleTextKey.firstEmber =>
      s.elementFirstSpark,
    ElementMove.trace when widget.puzzle.id == '004' => s.elementSlideHint,
    ElementMove.spark => s.elementSparkHint,
    ElementMove.make when widget.puzzle.id == '034' => s.elementMakeFour,
    ElementMove.tap when widget.puzzle.id == '034' => s.elementFour,
    ElementMove.tap when deal.puzzle.id == '109' => s.loversEightRule,
    ElementMove.tap when deal.puzzle.id == '149' => s.chariotNineRule,
    ElementMove.tap when deal.puzzle.id == '189' => s.justiceTenRule,
    ElementMove.tap
        when action.cells.any((i) => deal.board[i] == ElementTile.stone) =>
      s.elementStoneHint,
    ElementMove.trace when deal.board[action.path.first].isSulfur =>
      s.elementSulfurHint,
    ElementMove.trace when deal.puzzle.textKey == PuzzleTextKey.firstEmber =>
      switch (deal.moves) {
        1 => s.elementSulfurAgeHint,
        2 => s.elementSulfurKindledHint,
        _ => s.elementSulfurBurnoutHint,
      },
    ElementMove.rectangle when widget.puzzle.id == '005' =>
      s.elementFireYourTwo,
    ElementMove.rectangle =>
      widget.puzzle.id == '002'
          ? s.elementWaterRule
          : widget.puzzle.id == '001' && deal.moves == 2
          ? s.elementLargeRectangle
          : s.elementSquare,
    ElementMove.diamond when widget.puzzle.id == '016' =>
      s.elementSmallDiamondHint,
    ElementMove.diamond => s.elementDiamond,
    ElementMove.trace =>
      widget.puzzle.id == '001'
          ? s.elementTraceIntoSquare
          : '${s.elementTrace} ${s.elementTraceStop}',
    ElementMove.make when widget.puzzle.id == '005' && deal.moves == 5 =>
      s.elementFillForSquare,
    ElementMove.make =>
      widget.puzzle.id == '005'
          ? (action.path.length == 3
                ? (deal.moves == 2 ? s.elementPlaceTwo : s.elementFillTwo)
                : s.elementFillThree)
          : s.elementMake,
    ElementMove.renew when deal.practiceFoolArrived => s.practiceFoolHint,
    ElementMove.renew => s.elementRenew,
    ElementMove.tap when widget.puzzle.id == '005' && deal.moves == 1 =>
      s.elementAbsorbHint,
    ElementMove.tap when action.cascades =>
      widget.puzzle.id == '005' ? s.elementCascadeHint : s.elementCardChainHint,
    ElementMove.tap => switch (deal.board[action.path.first].rank) {
      2 => s.elementTwo,
      3 => s.elementThree,
      5 => s.archiveFiveRule,
      6 => s.orchardSixRule,
      7 => s.foundrySevenRule,
      8 => s.loversEightRule,
      10 => s.justiceTenRule,
      9 => s.chariotNineRule,
      _ => s.elementFour,
    },
  };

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
                  {...widget.helpProgress.revealed, ..._lessonTopics},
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

  HintPlacement _hintPlacement(
    List<int> cells,
    double pitch, {
    double inset = .15,
    Iterable<int> sideCards = const [],
  }) {
    final xs = cells.map(deal.size.columnOf),
        ys = cells.followedBy(sideCards).map(deal.size.rowOf);
    final columns = xs.followedBy(sideCards.map(deal.size.columnOf));
    final right = columns.reduce(math.max) + 1.0 - inset;
    final left = columns.reduce(math.min) + inset;
    final y = (ys.reduce(math.min) + ys.reduce(math.max) + 1) / 2;
    final bottom = ys.reduce(math.max) + 1.0 - inset,
        top = ys.reduce(math.min) + inset;
    final spaceRight = deal.size.columns - right;
    final side = math.max(left, spaceRight);
    final vertical = math.max(top, deal.size.rows - bottom);
    if (side >= 2.6 && (side * pitch >= 220 || vertical < 2.6)) {
      return spaceRight >= left
          ? (x: right, y: y, tail: HintTail.left)
          : (x: left, y: y, tail: HintTail.right);
    }
    final below = deal.size.rows - bottom >= top;
    return (
      x: (xs.reduce(math.min) + xs.reduce(math.max) + 1) / 2,
      y: below ? bottom : top,
      tail: below ? HintTail.top : HintTail.bottom,
    );
  }

  Widget _firingGlyph(
    int cell,
    double pitch,
    ElementStroke action,
    int? queued,
  ) {
    final resolution = action.resolutions[_wave];
    if (_wave == 0 && (_arrived?.contains(cell) ?? false)) {
      return const SizedBox.shrink();
    }
    if (_wave == 0 &&
        action.kind == ElementMove.attract &&
        action.path.contains(cell)) {
      return const SizedBox.shrink();
    }
    final refill = resolution.refillBefore;
    final tile =
        _wave == 0 &&
            action.kind == ElementMove.crackFire &&
            cell == action.path.last
        ? deal.board[action.path.first].filledCard(action.path.length - 1)
        : (refill?.board ?? deal.board)[cell];
    final phase = evaporation;
    final armed = refill?.armed.indexOf(cell) ?? -1;
    final firingNow = !_falling && resolution.origin == cell;
    Widget glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (action.cascades &&
        (armed >= 0 || queued != null || firingNow && tile.numbered)) {
      final initial = armed == 0 || firingNow
          ? 1.0
          : armed > 0
          ? .42
          : 0.0;
      final end = _falling
          ? initial
          : queued == 0
          ? 1.0
          : queued != null
          ? .42
          : 0.0;
      glyph = CustomPaint(
        key: ValueKey('charged-card-${deal.size.cellLabel(cell)}'),
        foregroundPainter: _CardCharge(phase, initial, end, firingNow),
        child: glyph,
      );
    }
    if (_falling) {
      final drop = refill!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(drop, phase.value / .85),
          child,
          key: armed >= 0
              ? ValueKey('armed-fall-${deal.size.cellLabel(cell)}')
              : null,
        ),
      );
    }
    if (_wave == action.resolutions.length - 1 &&
        action.burnouts.contains(cell)) {
      return AnimatedBuilder(
        key: ValueKey('sulfur-flame-${deal.size.cellLabel(cell)}'),
        animation: phase,
        builder: (_, _) => CustomPaint(painter: _SulfurFlame(phase.value)),
      );
    }
    if (_wave == 0 &&
        (action.kind == ElementMove.whirlwind && cell == action.path.first ||
            action.kind == ElementMove.elastic &&
                tile == ElementTile.elastic)) {
      return const SizedBox.shrink();
    }
    if (action.kind == ElementMove.make && _wave == 0 && !tile.isPhosphorus) {
      return glyph;
    }
    final transformed =
        resolution.absorbed[cell] ??
        (action.kind != ElementMove.renew && resolution.targets.contains(cell)
            ? tile.nextPhosphorus
            : null) ??
        (action.kind == ElementMove.grow && action.cells.contains(cell)
            ? tile.grown
            : null);
    if (transformed != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(opacity: ReverseAnimation(phase), child: glyph),
          FadeTransition(
            opacity: phase,
            child: ElementGlyph(transformed, widget.artwork),
          ),
        ],
      );
    }
    if (_wave == 0 &&
        action.kind == ElementMove.transmute &&
        resolution.targets.contains(cell) &&
        cell != action.path.first) {
      return AnimatedBuilder(
        animation: phase,
        child: ElementGlyph(ElementTile.wild, widget.artwork),
        builder: (_, ball) => Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: 1 - phase.value, child: glyph),
            FractionalTranslation(
              translation: Offset(
                0,
                -1.3 * (1 - Curves.easeOut.transform(phase.value)),
              ),
              child: Opacity(opacity: phase.value, child: ball),
            ),
          ],
        ),
      );
    }
    if (action.kind == ElementMove.renew &&
        cell != action.path.first &&
        resolution.targets.contains(cell)) {
      return FadeTransition(opacity: ReverseAnimation(phase), child: glyph);
    }
    if (tile.grain && resolution.targets.contains(cell)) {
      return _saltHit(
        cell,
        tile,
        phase,
        removed: resolution.disappearing.contains(cell),
      );
    }
    if (!resolution.disappearing.contains(cell)) return glyph;
    final card =
        tile.numbered ||
        tile == ElementTile.fool ||
        tile == ElementTile.empress ||
        tile == ElementTile.emperor ||
        tile == ElementTile.justice ||
        tile == ElementTile.hermit ||
        tile == ElementTile.wheel ||
        tile == ElementTile.antimony ||
        tile == ElementTile.chariot ||
        tile == ElementTile.lovers ||
        tile == ElementTile.pope ||
        tile.popess ||
        tile == ElementTile.magician;
    final dissolve = phase.drive(
      CurveTween(curve: Interval(card ? .26 : .36, .96)),
    );
    return FadeTransition(
      key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
      opacity: ReverseAnimation(dissolve),
      child: AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) {
          final t = phase.value, fade = dissolve.value;
          final lift = math.sin(math.pi * const Interval(0, .56).transform(t));
          final scale = 1 + (card ? .20 : .14) * lift - fade * .42;
          return FractionalTranslation(
            translation: Offset(0, -.07 * lift - fade * (card ? .38 : .24)),
            child: Transform.rotate(
              angle: card ? -.22 * fade : 0,
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
      ),
    );
  }

  Widget _saltHit(
    int cell,
    ElementTile tile,
    Animation<double> phase, {
    required bool removed,
  }) {
    final dissolve = phase.drive(CurveTween(curve: const Interval(.18, .92)));
    return CustomPaint(
      key: ValueKey('salt-vapour-${deal.size.cellLabel(cell)}'),
      foregroundPainter: _SaltVapour(dissolve, cell),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!removed)
            FadeTransition(opacity: dissolve, child: _SaltGlyph(tile.hits - 1)),
          FadeTransition(
            key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
            opacity: ReverseAnimation(dissolve),
            child: ElementGlyph(tile, widget.artwork),
          ),
        ],
      ),
    );
  }

  double get _normalFallEnd => deal.formedAt == null
      ? 1.0
      : _fallDuration(deal.fallRows).inMilliseconds /
            formationFall.inMilliseconds;

  Widget _settlingGlyph(int cell, double pitch, ElementTile tile) {
    final glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (_turned.contains(cell) && !MediaQuery.disableAnimationsOf(context)) {
      return TweenAnimationBuilder<double>(
        key: ValueKey(('quarter-turn', deal.moves, cell)),
        duration: GameMotion.durationOf(context, BoardMotion.coverDuration),
        tween: Tween(begin: -math.pi / 2, end: 0),
        curve: Curves.easeOutCubic,
        child: glyph,
        builder: (_, angle, child) =>
            Transform.rotate(angle: angle, child: child),
      );
    }
    if (settlingBeforeSpread) {
      final rows = spreading!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: evaporation,
        child: glyph,
        builder: (_, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(rows, evaporation.value),
          child,
        ),
      );
    }
    if (settling && shuffled) {
      return FadeTransition(opacity: evaporation, child: glyph);
    }
    final formed = deal.formedAt == cell;
    final distance = deal.fallRows[cell] ?? 0;
    if (!settling || (!formed && distance == 0)) return glyph;
    return AnimatedBuilder(
      animation: evaporation,
      child: glyph,
      builder: (context, child) {
        final t = 1 - evaporation.value;
        return fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(
            distance,
            formed
                ? const Interval(.22, .88).transform(evaporation.value)
                : evaporation.value / _normalFallEnd,
          ),
          formed
              ? Transform.rotate(
                  angle: -.16 * t,
                  child: Transform.scale(
                    scale:
                        1 -
                        .28 * t +
                        .15 * math.sin(math.pi * evaporation.value),
                    child: child,
                  ),
                )
              : child,
        );
      },
    );
  }

  Widget _bellCell(int cell, int marks) {
    final face = _BellFace(
      marks,
      active: !resolving,
      strike: _ringing ? evaporation : null,
    );
    if (!_ringing || marks != 1) return face;
    return FadeTransition(
      key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
      opacity: ReverseAnimation(
        evaporation.drive(CurveTween(curve: const Interval(.36, .96))),
      ),
      child: face,
    );
  }

  Widget _ironCell(int cell, List<ElementTile> tiles) {
    final label = deal.size.cellLabel(cell);
    Widget section(double bend, [int lostLinks = 0, double remaining = 0]) =>
        _ironSection(
          context,
          widget.artwork,
          tiles,
          cell,
          deal.size,
          key: ValueKey('iron-barrier-$label'),
          bend: bend,
          lostLinks: lostLinks,
          remaining: remaining,
        );
    final wave = firing?.resolutions[_wave];
    if (_falling || wave == null) return section(0);
    final hit = wave.targets.contains(cell);
    final breaks = wave.disappearing.contains(cell);
    final lostLinks = breaks
        ? 0
        : connectionMask(
            deal.size,
            cell,
            (i) => tiles[i].isIron && wave.disappearing.contains(i),
          );
    if (!hit && lostLinks == 0 && !breaks) return section(0);
    final remaining = ReverseAnimation(
      evaporation.drive(CurveTween(curve: const Interval(.36, .96))),
    );
    final bending = AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) => section(
        hit ? const Interval(.1, .65).transform(evaporation.value) : 0,
        lostLinks,
        remaining.value,
      ),
    );
    if (!breaks) return bending;
    return FadeTransition(
      key: ValueKey('evaporate-$label'),
      opacity: remaining,
      child: bending,
    );
  }

  Widget _wallCell(int cell, List<ElementTile> tiles, int remaining) {
    final action = firing;
    Widget wall(double phase) => _wallFace(
      key: ValueKey('stone-wall-${deal.size.cellLabel(cell)}'),
      painter: _StoneWall.at(
        widget.artwork,
        tiles,
        cell,
        deal.size.columns,
        strength: deal.level.stones[cell]!,
        remaining: remaining,
        action: _falling ? null : action,
        wave: _wave,
        phase: phase,
      ),
    );
    if (action == null ||
        _falling ||
        !action.resolutions[_wave].targets.contains(cell)) {
      return wall(0);
    }
    return AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) => wall(evaporation.value),
    );
  }

  Widget _board(double pitch, AppLocalizations s) {
    final size = deal.size;
    final tiles = spreading?.board ?? currentRefill?.board ?? deal.board;
    final bellMarks =
        3 - ((currentRefill?.progress ?? deal.progress)[ElementTile.bell] ?? 0);
    final w = pitch * size.columns, h = pitch * size.rows;
    _metrics?.data['cellDp'] = (pitch * 10).round() / 10;
    final tutorial = deal.tutorialStep;
    final guided = !deal.finished && !resolving && path.isEmpty
        ? (tutorial == null ? _suggestion : deal.inspect(tutorial))
        : null;
    final guidedText = guided == null
        ? null
        : _showSuggestions && widget.puzzle.id == ArcanaReserve.debut
        ? (deal.moves == 0 ? s.reserveSetup : s.reserveCascade)
        : hint(s, guided);
    final preview = path.isEmpty ? null : deal.inspect(path);
    final openingHint = guided == null ? _openingHint(s) : null;
    final displayed = guided ?? preview;
    final held = preview != null && deal.followsLesson(preview)
        ? preview
        : null;
    final start = (_running ?? _arrived ?? path).firstOrNull;
    final end = (_running ?? _arrived ?? path).lastOrNull;
    final home = _escaping
        ? deal.homeCell
        : deal.level.harnesses.contains(end)
        ? end
        : deal.destination(start);
    final traceOpacity = <int, Animation<double>>{};
    if (_running case final route? when deal.leadsCompanion(held)) {
      for (final (step, cell) in route.indexed.skip(1)) {
        if (cell == home ||
            deal.isFlight(cell) ||
            deal.animal == Companion.lion && cell != route.last) {
          continue;
        }
        traceOpacity[cell] = _CompanionTrail.traceOpacity(
          evaporation,
          step,
          route.length - 1,
          route.last == home,
          deal.animal!,
        );
      }
    }
    final animalCell = _leavingHome
        ? null
        : _wanderPending
        ? deal.wander!.first
        : _arrived != null
        ? (_arrived!.last == home ? null : _arrived!.last)
        : start != null && deal.isAnimal(start)
        ? start
        : deal.animalCell;
    final falls = _falling
        ? currentRefill?.falls
        : settlingBeforeSpread
        ? spreading?.falls
        : settling && !shuffled
        ? deal.fallRows
        : null;
    bool refillCrosses(int cell) {
      if (falls == null) return false;
      final row = size.rowOf(cell);
      return falls.entries.any((fall) {
        final end = size.rowOf(fall.key);
        return size.columnOf(fall.key) == size.columnOf(cell) &&
            end > row &&
            end - fall.value < row;
      });
    }

    final jumping = !resolving && _tracingLion;
    final landings = jumping ? deal.lionLandings : const <int>{};
    final tracingBand = !resolving && _tracingBand;
    final canEnter = jumping
        ? landings.contains(home)
        : deal.canEnterHome(path);
    bool canVisit(int cell) {
      if (resolving || deal.finished) return false;
      if (jumping) return cell == path.first || landings.contains(cell);
      if (tracingBand) {
        return cell == path.last ||
            path.length > 1 && path[path.length - 2] == cell ||
            deal.canExtendElastic([...path, cell]);
      }
      if (deal.covered(cell) ||
          tiles[cell] == ElementTile.bell ||
          tiles[cell].isIron) {
        return path.isNotEmpty && path.last == cell ||
            path.length >= 2 && deal.inspect([...path, cell]) != null;
      }
      if (path.isNotEmpty && deal.fenced(path.last, cell)) return false;
      return (deal.isFlight(cell) &&
              path.isNotEmpty &&
              deal.isAnimal(path.first)) ||
          (tiles[cell] != ElementTile.water ||
                  deal.isAnimal(cell) ||
                  canEnter && deal.isDestination(path.first, cell) ||
                  deal.level.harnesses.contains(cell) &&
                      path.isNotEmpty &&
                      deal.isAnimal(path.first) &&
                      deal.canExtendEscort([...path, cell])) &&
              tiles[cell] != ElementTile.stone &&
              !tiles[cell].directional;
    }

    final areaPreview =
        path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? {path.first}
        : held?.kind == ElementMove.renew
        ? held!.resolutions.first.disappearing.difference(held.burnouts)
        : held?.firstImpact ??
              (guided != null &&
                      guided.hasAreaEffect &&
                      deal.followsLesson(guided)
                  ? guided.firstImpact
                  : const <int>{});
    final saltSteps = <int, int>{};
    if (!resolving &&
        held?.kind == ElementMove.trace &&
        (tiles[path.first].grain || tiles[path.first].pip)) {
      for (final (step, cell) in path.indexed) {
        if (tiles[cell].grain) saltSteps[cell] = step;
      }
    }
    final orderedCards = displayed?.kind == ElementMove.order
        ? [
            for (final (i, tile) in tiles.indexed)
              if (tile.numbered) i,
          ]
        : const <int>[];
    final laterWaves = <int, List<int>>{};
    final firingWaves = <int, List<int>>{};
    if (held != null) {
      for (final (index, wave) in held.resolutions.indexed.skip(1)) {
        for (final i in {
          ...held.waveImpact(index),
          ?wave.origin,
          ?wave.echoOrigin,
        }) {
          (laterWaves[i] ??= []).add(index + 1);
        }
        if ((wave.echoOrigin ?? wave.origin) case final cell?) {
          (firingWaves[cell] ??= []).add(index + 1);
        }
      }
    }
    final shuffle = held?.kind == ElementMove.renew
        ? {
            for (final i in held!.resolutions.first.targets)
              if (tiles[i] != ElementTile.burning) i,
          }
        : const <int>{};
    final firstHitColor = held == null
        ? const Color(0x45F6CC61)
        : const Color(0x86E8B040);
    final lift =
        held?.hasAreaEffect == true && !MediaQuery.disableAnimationsOf(context);
    final still = _stillStroke;
    final wave = still?.resolutions[_wave];
    final sources = <int>{
      ?wave?.origin,
      ?wave?.echoOrigin,
      if (wave != null)
        for (final arc in wave.zincArcs) arc.first,
      if (still != null && _wave == 0 && wave?.origin == null) still.path.first,
    };
    final highlights = still != null
        ? {
            ...sources,
            ...still.waveImpact(_wave),
            ...wave!.pulse,
            if (_wave == still.resolutions.length - 1) ...still.burnouts,
          }
        : MediaQuery.disableAnimationsOf(context)
        ? _changedCells
        : const <int>{};
    final shot = firing?.resolutions[_wave];
    final origin = shot?.origin;
    final nextRefill = firing != null && _wave + 1 < firing!.resolutions.length
        ? firing!.resolutions[_wave + 1].refillBefore
        : null;
    final queued = <int, int>{
      if (nextRefill != null && !_falling)
        for (final (order, landed) in nextRefill.armed.indexed)
          deal.level.fallSource(landed, nextRefill.falls[landed] ?? 0): order,
    };
    final burst = switch (firing?.kind) {
      _ when shot != null && shot.zincArcs.isNotEmpty => null,
      ElementMove.whirlwind ||
      ElementMove.elastic => _wave == 0 ? null : 'numbered-card-burst',
      ElementMove.trace
          when _wave > 0 &&
              (deal.level.bellCell >= 0 ||
                  deal.level.hasZinc ||
                  deal.level.hasElastic ||
                  deal.animal == Companion.lion) =>
        'numbered-card-burst',
      ElementMove.rectangle ||
      ElementMove.diamond ||
      ElementMove.attract ||
      ElementMove.advance ||
      ElementMove.order ||
      ElementMove.sweep ||
      ElementMove.crackFire ||
      ElementMove.tap => 'numbered-card-burst',
      ElementMove.renew => 'fool-shuffle-burst',
      ElementMove.spark => 'sulfur-sparks',
      ElementMove.transmute => 'magician-drop',
      ElementMove.equalize => 'justice-equalize',
      ElementMove.revolution => null,
      ElementMove.solitude => 'hermit-solitude',
      ElementMove.grow => 'empress-grow',
      ElementMove.trace || ElementMove.make || null => null,
    };
    final watchedSulfur =
        guided != null && deal.puzzle.textKey == PuzzleTextKey.firstEmber
        ? {
            ...guided.burnouts,
            for (final (cell, tile) in tiles.indexed)
              if (deal.moves == 1 && tile == ElementTile.kindling ||
                  deal.moves == 2 && tile == ElementTile.kindled)
                cell,
          }
        : const <int>{};
    final sideCards = guided?.kind == ElementMove.rectangle
        ? guided!.cells.where((i) => deal.board[i].numbered)
        : const <int>[];
    final effectPlacement = guided == null
        ? null
        : _hintPlacement(
            (guided.kind == ElementMove.tap ||
                    guided.kind == ElementMove.whirlwind ||
                    guided.kind == ElementMove.sweep ||
                    guided.kind == ElementMove.advance ||
                    guided.kind == ElementMove.order ||
                    guided.kind == ElementMove.grow)
                ? [
                    guided.path.first,
                    ...guided.resolutions.first.footprint,
                    ...guided.resolutions.first.targets.where(
                      (i) => deal.board[i].grain,
                    ),
                  ]
                : [
                    ...guided.path,
                    if (guided.kind == ElementMove.trace) ...guided.cells,
                    if (guided.kind == ElementMove.trace) ...deal.facing.keys,
                    if (guided.kind == ElementMove.trace)
                      for (final cell in guided.path.where(
                        (i) => deal.board[i].grain,
                      ))
                        ...size
                            .neighbours(cell)
                            .where((i) => deal.board[i].grain),
                    ...?guided.resolutions.firstOrNull?.absorbed.keys,
                    ...watchedSulfur,
                  ],
            pitch,
            sideCards: sideCards,
          );
    Offset centerOf(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    final guidePlacement = guided == null
        ? null
        : GuideHint.clearPlacement(
            context,
            Size(w, h),
            pitch,
            guidedText!,
            guided.path.map(centerOf),
            effectPlacement!,
            _hintPlacement(guided.path, pitch),
            centerTail: sideCards.isNotEmpty,
          );
    final highlighted =
        !_falling &&
            (shot?.echoOrigin != null ||
                origin != null &&
                    (tiles[origin].numbered ||
                        tiles[origin] == ElementTile.tin ||
                        tiles[origin] == ElementTile.silver ||
                        tiles[origin] == ElementTile.antimony ||
                        tiles[origin].popess ||
                        firing?.kind == ElementMove.attract ||
                        firing?.kind == ElementMove.crackFire))
        ? shot!.footprint
        : !_falling && _wave == 0 && firing?.kind == ElementMove.whirlwind
        ? shot!.targets
        : deal.leadsCompanion(preview) && !jumping
        ? areaPreview.difference(path.toSet())
        : held != null ||
              displayed?.hasAreaEffect == true ||
              path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? areaPreview
        : preview?.cells ?? watchedSulfur;
    final filling =
        displayed?.kind == ElementMove.make ||
        displayed?.kind == ElementMove.crackFire;
    final aimed = filling || displayed?.kind == ElementMove.attract;
    final arrowEnds = aimed
        ? [displayed!.path.last]
        : preview?.kind == ElementMove.trace
        ? deal.cardDestinations(path).toList()
        : const <int>[];
    final fourGuide =
        guided?.kind == ElementMove.make && widget.puzzle.id == '034';
    final arrowStart = aimed
        ? displayed!.path[displayed.path.length - 2]
        : path.lastOrNull;
    Offset center(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    int wallStrengthAt(int i) =>
        currentRefill?.wallStrength[i] ?? deal.wallStrengthAt(i);
    ElementTile shapeAt(int i) =>
        tiles[i] == ElementTile.wild ? deal.inheritedTile(path, i) : tiles[i];
    final stains = currentRefill?.stains ?? deal.stains;
    final vines = currentRefill?.vines ?? deal.vines;
    final scrolls =
        spreading?.scrolls ?? currentRefill?.scrolls ?? deal.scrolls;
    final halfOpenScrolls =
        spreading?.halfOpenScrolls ??
        currentRefill?.halfOpenScrolls ??
        deal.halfOpenScrolls;
    final flowers =
        _resolvingStroke != null && _wave > 0 && deal.flowers.isNotEmpty
        ? deal.flowers.difference({
            for (final wave in _resolvingStroke!.resolutions.take(_wave))
              ...wave.vineHits,
          })
        : deal.flowers;
    Widget behindCover(int i, Widget card) {
      return (flowers.contains(i) ||
              scrolls.contains(i) && !halfOpenScrolls.contains(i) ||
              (deal.shutters.contains(i) && !deal.openShutters.contains(i)))
          ? const SizedBox.shrink()
          : scrolls.contains(i) ||
                vines.contains(i) ||
                deal.openShutters.contains(i)
          ? Opacity(opacity: _coveredOpacity, child: card)
          : card;
    }

    final presses = currentRefill?.presses ?? deal.presses;
    ElementTile? growthAt(int i) =>
        held?.resolutions.firstOrNull?.absorbed[i] == ElementTile.nugget
        ? ElementTile.nugget
        : preview?.kind == ElementMove.equalize
        ? preview!.resolutions.first.absorbed[i]
        : preview?.kind == ElementMove.grow && preview!.cells.contains(i)
        ? tiles[i].grown
        : null;
    final tradition = DeckTradition.of(context);
    String pieceName(int i) {
      if (deal.facing[i] case final side?) {
        return s.labelWithDetail(
          elementName(s, tiles[i], tradition),
          tiles[i] == ElementTile.mirror
              ? [
                  s.mirrorUpperLeft,
                  s.mirrorUpperRight,
                  s.mirrorLowerRight,
                  s.mirrorLowerLeft,
                ][side]
              : [
                  s.openingUp,
                  s.openingRight,
                  s.openingDown,
                  s.openingLeft,
                ][side],
        );
      }
      if (stains.contains(i)) return s.justiceInk;
      if (deal.level.triangles[i] case final direction?) {
        return direction < 0 ? s.elementSlideLeft : s.elementSlideRight;
      }
      if (deal.animal == Companion.foals) {
        if (deal.isAnimal(i)) {
          return i == deal.secondFoal || deal.partnerMoved
              ? s.blackFoal
              : s.whiteFoal;
        }
        if (i == deal.homeCell) return s.chariotCard;
        if (deal.level.harnesses.contains(i)) {
          return deal.harnessed.containsKey(i)
              ? s.labelWithDetail(
                  s.foalsHome,
                  deal.harnessed[i]! ? s.blackFoal : s.whiteFoal,
                )
              : s.foalsHome;
        }
      }
      if (i == deal.homeCell) {
        final words = deal.animal!.words(s);
        return deal.companionHome
            ? s.labelWithDetail(words.home, words.name)
            : deal.isAnimal(i)
            ? words.name
            : words.home;
      }
      if (i == deal.animalCell) return deal.animal!.words(s).name;
      if (growthAt(i) case final promoted?) {
        if (promoted == ElementTile.nugget) {
          return s.labelWithDetail(
            elementName(s, tiles[i], tradition),
            s.justiceNugget,
          );
        }
        final growth = s.labelWithDetail(
          s.orchardGrow,
          elementName(s, promoted),
        );
        return presses.contains(i)
            ? s.labelWithDetail(s.orchardClamped, growth)
            : growth;
      }
      if (presses.contains(i)) {
        if (tiles[i].numbered) {
          return s.labelWithDetail(
            s.orchardClamped,
            elementName(s, tiles[i], tradition),
          );
        }
        return arrowEnds.contains(i)
            ? s.labelWithDetail(s.orchardPress, s.elementDestination)
            : s.orchardPress;
      }
      if (firing case final action?
          when !_falling &&
              _wave == action.resolutions.length - 1 &&
              action.burnouts.contains(i)) {
        return s.elementSulfurFlame;
      }
      if (aimed && arrowEnds.contains(i)) {
        return tiles[i].stamped
            ? s.labelWithDetail(
                elementName(s, tiles[i], tradition),
                s.elementDestination,
              )
            : s.elementDestination;
      }
      if (tiles[i] == ElementTile.bell) {
        return s.bellRemaining(_ringing ? bellMarks - 1 : bellMarks);
      }
      if (tiles[i] == ElementTile.stone) {
        return s.elementStoneRemaining(wallStrengthAt(i));
      }
      final shape = shapeAt(i);
      if (tiles[i] == ElementTile.wild && shape != ElementTile.wild) {
        return s.elementWildShape(elementName(s, shape, tradition));
      }
      return elementName(s, shape, tradition);
    }

    String cellName(int i) {
      if (stains.contains(i)) return s.justiceInk;
      if (flowers.contains(i)) return s.boardFlower;
      var label = pieceName(i);
      if (deal.shutters.contains(i)) {
        return deal.openShutters.contains(i)
            ? s.labelWithDetail(label, s.openShutter)
            : s.boardShutter;
      }
      if (deal.level.canals.isNotEmpty) {
        if (deal.canalGates.contains(i)) {
          label = s.labelWithDetail(label, s.canalGate);
        } else if (deal.hasWater(i)) {
          label = s.labelWithDetail(label, s.canalWater);
        }
      }
      if (deal.gilded.contains(i)) {
        label = s.labelWithDetail(label, s.gildedCell);
      }
      if (scrolls.contains(i)) {
        return halfOpenScrolls.contains(i)
            ? s.labelWithDetail(label, s.halfOpenScroll)
            : s.boardScroll;
      }
      if (vines.contains(i)) return s.labelWithDetail(label, s.orchardVineHeld);
      if (deal.enclosedByFence(i)) {
        return s.labelWithDetail(label, s.orchardFenceHeld);
      }
      for (final (a, b) in deal.fences) {
        if (a == i || b == i) {
          label = s.labelWithDetail(
            label,
            s.orchardFenceSide(size.cellLabel(i == a ? b : a)),
          );
        }
      }
      return label;
    }

    double tapSlop(int cell) {
      final tile = deal.board[cell];
      return math.min(
        kTouchSlop,
        pitch * (tile.pip || tile.traceableElement ? .2 : .5),
      );
    }

    void startTrace(int id, int cell, Offset start) {
      setState(() {
        pointer = id;
        path = [];
        previousSample = start;
        withinTapSlop = true;
        _visit(cell);
      });
    }

    int? settledSuit(int cell, Offset at, Offset end) {
      if (!deal.board[cell].pip ||
          deal.isAnimal(cell) ||
          cell == deal.homeCell) {
        return null;
      }
      final x = at.dx.floor(), y = at.dy.floor();
      final target = size.cellAt(x, y);
      if (target == null ||
          !size.neighbours(cell).contains(target) ||
          !deal.board[target].pip ||
          deal.board[cell] == deal.board[target] ||
          deal.isAnimal(target) ||
          target == deal.homeCell) {
        return null;
      }
      final dx = x - size.columnOf(cell), dy = y - size.rowOf(cell);
      final boundary = Offset(x + .5 - dx * .5, y + .5 - dy * .5);
      double depth(Offset point) =>
          (point.dx - boundary.dx) * dx + (point.dy - boundary.dy) * dy;
      return depth(at) >= .08 && depth(end) >= 0 ? target : null;
    }

    void recordDown(PointerEvent event) {
      if (event.kind != ui.PointerDeviceKind.touch ||
          widget.active?.recording != true) {
        return;
      }
      _touches[event.pointer] =
          TouchTrace(
              event.timeStamp,
              pitch,
              decisionMs: _metrics?.decision.elapsedMilliseconds,
            )
            ..multiple = pointer != null
            ..add(event.timeStamp, event.localPosition);
    }

    void sampleTo(PointerEvent event) {
      final end = event.localPosition;
      final other = event.pointer != pointer ? _otherTouch : null;
      if (event.pointer != pointer && event.pointer != other?.pointer) return;
      _touches[event.pointer]?.add(event.timeStamp, end);
      var start = other?.start ?? previousSample!;
      if (withinTapSlop) {
        final first = other?.cell ?? path.first;
        if ((end - start).distance <= tapSlop(first)) {
          if (event.kind == ui.PointerDeviceKind.touch) {
            _restingTouches[event.pointer] = end;
          }
          return;
        }
        final resting = _restingTouches[event.pointer];
        final adjusted = resting == null
            ? null
            : settledSuit(first, resting / pitch, end / pitch);
        if (adjusted != null) start = resting!;
        if (other != null || adjusted != null) {
          startTrace(event.pointer, adjusted ?? first, start);
        }
        withinTapSlop = false;
        _otherTouch = null;
        _restingTouches.clear();
      }
      previousSample = end;
      if (path.isNotEmpty &&
          (deal.board[path.first] == ElementTile.lovers ||
              deal.board[path.first].numbered)) {
        final cell = size.cellAt(
          (end.dx / pitch).floor(),
          (end.dy / pitch).floor(),
        );
        setState(() => _visit(cell ?? path.first));
        return;
      }
      final tip = end / pitch;
      bool grazesInvalidCard(int cell) {
        if (event.kind != ui.PointerDeviceKind.touch ||
            path.length < 2 ||
            !deal.board[path.first].pip ||
            path.contains(cell)) {
          return false;
        }
        final last = path.last;
        if ((tip.dx - size.columnOf(last) - .5).abs() > .68 ||
            (tip.dy - size.rowOf(last) - .5).abs() > .68) {
          return false;
        }
        final current = deal.inspect(path);
        if (current == null || !deal.followsLesson(current)) return false;
        final extended = deal.inspect([...path, cell]);
        return extended == null || !deal.followsLesson(extended);
      }

      if (sweepStroke(
        size,
        path,
        start / pitch,
        tip,
        mixedAxes:
            deal.animal == Companion.magpie &&
            path.isNotEmpty &&
            deal.isAnimal(path.first),
        allowsDiamonds: deal.puzzle.allowsDiamonds,
        visit: (cell) =>
            !grazesInvalidCard(cell) &&
            _visit(cell, sampledAt: event.timeStamp),
      )) {
        setState(() {});
      }
    }

    return Listener(
      key: const Key('element-board'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        void ignored(String reason) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _metrics?.count('ignored', reason);
          }
        }

        if ((e.buttons & kPrimaryButton) == 0 || deal.finished || leaving) {
          return;
        }
        if (_wheelAnchor != null) return ignored('wheel');
        if (_inputBlock case final reason?) return ignored(reason);
        final at = e.localPosition;
        final cell = size.cellAt(
          (at.dx / pitch).floor(),
          (at.dy / pitch).floor(),
        );
        if (cell == null ||
            deal.shutters.contains(cell) ||
            deal.scrolls.contains(cell) ||
            deal.flowers.contains(cell) ||
            deal.vines.contains(cell) ||
            stains.contains(cell) ||
            deal.board[cell] == ElementTile.water && !deal.isAnimal(cell)) {
          return ignored('blocked');
        }
        if (pointer != null) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _touches[pointer]?.multiple = true;
          }
          if (withinTapSlop &&
              e.kind == ui.PointerDeviceKind.touch &&
              _otherTouch == null) {
            recordDown(e);
            _otherTouch = (pointer: e.pointer, cell: cell, start: at);
          } else {
            ignored('otherFinger');
          }
          return;
        }
        focus.requestFocus();
        recordDown(e);
        startTrace(e.pointer, cell, at);
        final tile = deal.board[cell];
        if (!deal.occupied(cell) &&
            (tile.pip ||
                tile.traceableElement ||
                tile.blankCard ||
                tile == ElementTile.wild ||
                tile == ElementTile.justice ||
                tile == ElementTile.hermit ||
                tile == ElementTile.elastic ||
                tile == ElementTile.strength ||
                tile == ElementTile.wheel ||
                tile == ElementTile.antimony ||
                tile == ElementTile.lovers)) {
          _feedback.card();
        }
      },
      onPointerMove: sampleTo,
      onPointerCancel: (e) {
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer == pointer) _cancelPointer('pointer');
        _touches.remove(e.pointer);
      },
      onPointerUp: (e) {
        final elapsed = _metrics == null ? null : (Stopwatch()..start());
        final before = _touches.containsKey(e.pointer) && pointer == e.pointer
            ? [...path]
            : null;
        sampleTo(e);
        final trace = _touches.remove(e.pointer);
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer != pointer) return;
        final touch = trace?.encode();
        if (!withinTapSlop && path.length == 1) {
          final at = e.localPosition / pitch;
          final x = at.dx.floor(), y = at.dy.floor();
          final cell = size.cellAt(x, y);
          if (cell != null &&
              (deal.isAnimal(path.first)
                      ? deal.flightSteps(path.first)
                      : size.neighbours(path.first))
                  .contains(cell) &&
              (at.dx - x - .5).abs() <= .4 &&
              (at.dy - y - .5).abs() <= .4) {
            _visit(cell, sampledAt: e.timeStamp);
          }
        }
        if (touch != null && before != null && !listEquals(before, path)) {
          touch['beforeUp'] = before.map(size.cellLabel).toList();
        }
        _endPointer();
        final release = e.localPosition / pitch;
        final missed =
            (_tracingBand || _tracingLion) &&
            size.cellAt(release.dx.floor(), release.dy.floor()) != path.last;
        if (missed ||
            path.length == 1 &&
                (!withinTapSlop ||
                    deal.board[path.first] == ElementTile.lovers)) {
          if (touch != null) {
            widget.active?.cancelTouch(path, 'unsubmitted', touch);
          }
          setState(() => path = []);
          return;
        }
        commit(
          releasedAt: e.timeStamp,
          touch: touch,
          decisionMs: trace?.decisionMs,
          stopwatch: elapsed,
        );
      },
      child: SizedBox(
        width: w,
        height: h,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: BoardFootprintPainter(
                    puzzle: deal.puzzle.oriented(deal.level, deal.masked),
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
              if (deal.level.gilding)
                Positioned.fill(
                  key: const ValueKey('board-gold'),
                  child: IgnorePointer(
                    child: _Gilding(
                      deal,
                      pitch,
                      newGold: _newGold,
                      firing: deal.finished || deal.legacyGilding
                          ? null
                          : _resolvingStroke,
                      wave: _wave,
                      falling: _falling,
                      motion: evaporation,
                    ),
                  ),
                ),
              if (deal.level.canals.isNotEmpty)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _newWater.isEmpty
                        ? CustomPaint(painter: _CanalBed(deal, pitch))
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(('canal-flow', deal.moves)),
                            tween: Tween(begin: 0, end: 1),
                            duration: GameMotion.durationOf(
                              context,
                              BoardMotion.coverDuration,
                            ),
                            builder: (_, t, _) => CustomPaint(
                              painter: _CanalBed(deal, pitch, _newWater, t),
                            ),
                          ),
                  ),
                ),
              for (var i = 0; i < deal.board.length; i++)
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: Semantics(
                    container:
                        scrolls.contains(i) ||
                        tiles[i] == ElementTile.bell ||
                        tiles[i] == ElementTile.stone ||
                        tiles[i].isIron ||
                        tiles[i].directional,
                    selected:
                        orderedCards.contains(i) ||
                            areaPreview.contains(i) ||
                            laterWaves.containsKey(i) ||
                            shuffle.contains(i)
                        ? true
                        : null,
                    value: held == null
                        ? null
                        : [
                            if (areaPreview.contains(i)) s.previewFirstHit,
                            if (laterWaves[i] case final waves?)
                              s.previewLaterHit(waves.join(', ')),
                            if (orderedCards.contains(i))
                              s.previewFires('${orderedCards.indexOf(i) + 1}')
                            else if (firingWaves[i] case final waves?)
                              s.previewFires(waves.join(', ')),
                            if (shuffle.contains(i)) s.previewShuffle,
                          ].join('. '),
                    button: canVisit(i),
                    label: s.labelWithDetail(size.cellLabel(i), cellName(i)),
                    hint: openingHint?.cell == i
                        ? openingHint!.text
                        : guided?.path.first == i
                        ? guidedText
                        : scrolls.contains(i)
                        ? null
                        : landings.contains(i)
                        ? s.lionLand
                        : deal.animal == Companion.lion && deal.isAnimal(i)
                        ? s.lionHint
                        : tiles[i] == ElementTile.elastic
                        ? s.elasticHint
                        : tiles[i] == ElementTile.strength
                        ? s.whirlwindHint
                        : null,
                    onTap: canVisit(i) ? () => accessibleVisit(i) : null,
                    child: DecoratedBox(
                      position: tiles[i] == ElementTile.stone || tiles[i].isIron
                          ? DecorationPosition.foreground
                          : DecorationPosition.background,
                      decoration: BoxDecoration(
                        color:
                            path.isEmpty && !resolving && _placedArcanaCell == i
                            ? paleGold
                            : highlighted.contains(i) ||
                                  watchedSulfur.contains(i)
                            ? areaPreview.contains(i) &&
                                      !watchedSulfur.contains(i)
                                  ? firstHitColor
                                  : const Color(0x70F6CC61)
                            : null,
                        border:
                            focus.hasFocus &&
                                FocusManager.instance.highlightMode ==
                                    FocusHighlightMode.traditional &&
                                keyboardCell == i
                            ? Border.all(color: rust, width: 2)
                            : null,
                      ),
                      child: deal.occupied(i)
                          ? const SizedBox.shrink()
                          : tiles[i] == ElementTile.bell
                          ? behindCover(i, _bellCell(i, bellMarks))
                          : tiles[i] == ElementTile.stone
                          ? behindCover(
                              i,
                              _wallCell(i, tiles, wallStrengthAt(i)),
                            )
                          : tiles[i].isIron
                          ? behindCover(i, _ironCell(i, tiles))
                          : CustomPaint(
                              foregroundPainter: presses.contains(i)
                                  ? const _PressJaws()
                                  : null,
                              child: _PieceInset(
                                pitch: pitch,
                                underScroll: scrolls.contains(i),
                                canal: deal.level.canalCells.contains(i),
                                child: behindCover(
                                  i,
                                  firing != null
                                      ? _firingGlyph(
                                          i,
                                          pitch,
                                          firing!,
                                          queued[i],
                                        )
                                      : traceOpacity[i] != null
                                      ? FadeTransition(
                                          key: ValueKey(
                                            'escort-${size.cellLabel(i)}',
                                          ),
                                          opacity: traceOpacity[i]!,
                                          child: ElementGlyph(
                                            shapeAt(i),
                                            widget.artwork,
                                            facing: deal.facing[i] ?? 0,
                                          ),
                                        )
                                      : orderedCards.contains(i)
                                      ? CustomPaint(
                                          key: ValueKey(
                                            'order-preview-${size.cellLabel(i)}',
                                          ),
                                          foregroundPainter: _CardCharge(
                                            const AlwaysStoppedAnimation(0),
                                            .85,
                                            .85,
                                            false,
                                          ),
                                          child: ElementGlyph(
                                            tiles[i],
                                            widget.artwork,
                                          ),
                                        )
                                      : growthAt(i) != null
                                      ? ElementGlyph(
                                          growthAt(i)!,
                                          widget.artwork,
                                          key: ValueKey(
                                            growthAt(i) == ElementTile.nugget
                                                ? 'nugget-preview-${size.cellLabel(i)}'
                                                : 'grow-preview-${size.cellLabel(i)}',
                                          ),
                                        )
                                      : lift && areaPreview.contains(i)
                                      ? TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 1, end: 1.12),
                                          duration: GameMotion.durationOf(
                                            context,
                                            const Duration(milliseconds: 220),
                                          ),
                                          curve: Curves.easeOutCubic,
                                          builder: (_, scale, child) =>
                                              Transform.scale(
                                                scale: scale,
                                                child: child,
                                              ),
                                          child: ElementGlyph(
                                            shapeAt(i),
                                            widget.artwork,
                                            facing: deal.facing[i] ?? 0,
                                          ),
                                        )
                                      : _settlingGlyph(i, pitch, shapeAt(i)),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              for (final MapEntry(key: i, value: step) in saltSteps.entries)
                if (tiles[i].grain)
                  Positioned(
                    key: ValueKey('salt-ripple-${size.cellLabel(i)}'),
                    left: pitch * size.columnOf(i),
                    top: pitch * size.rowOf(i),
                    width: pitch,
                    height: pitch,
                    child: IgnorePointer(child: _SaltRipple(step)),
                  ),
              if (_running == null && !tracingBand && !jumping)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _InkPath(
                        [
                          for (final i
                              in guided?.kind == ElementMove.revolution
                                  ? guided!.path.take(1)
                                  : guided?.path ?? path)
                            centerOf(i),
                        ],
                        guidePlacement?.tail,
                        guidePlacement == null
                            ? const []
                            : {
                                ...?guided?.path,
                                ...?guided?.cells,
                                ...?guided?.resolutions.firstOrNull?.footprint,
                                ...?guided
                                    ?.resolutions
                                    .firstOrNull
                                    ?.absorbed
                                    .keys,
                                ...highlighted,
                                ...watchedSulfur,
                              }.map(centerOf).toList(),
                        aimed && !fourGuide,
                        pitch,
                        widget.artwork,
                      ),
                    ),
                  ),
                ),
              for (final i in {...laterWaves.keys, ...shuffle})
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: _CascadeMark(
                        pitch: pitch,
                        laterHit:
                            laterWaves.containsKey(i) || shuffle.contains(i),
                        firingWaves: firingWaves[i] ?? const [],
                      ),
                    ),
                  ),
                ),
              if (spreading case final spread? when !settlingBeforeSpread)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('mercury-spread'),
                      painter: _MercuryReaction(
                        widget.artwork,
                        spread,
                        evaporation,
                        pitch,
                        size.columns,
                        _ElementSign.forTile(context, ElementTile.mercury),
                      ),
                    ),
                  ),
                ),
              if (firing case final action?
                  when _wave == 0 && action.kind == ElementMove.attract)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: evaporation,
                      child: ElementGlyph(
                        deal.board[action.attractedCard],
                        widget.artwork,
                      ),
                      builder: (_, child) {
                        final t = evaporation.value;
                        final at = Offset.lerp(
                          center(action.attractedCard),
                          center(action.attractionHeart),
                          const Interval(
                            0,
                            .25,
                            curve: Curves.easeOut,
                          ).transform(t),
                        )!;
                        return Stack(
                          children: [
                            Positioned.fromRect(
                              rect: Rect.fromCenter(
                                center: at,
                                width: pitch * .8,
                                height: pitch * .8,
                              ),
                              child: Opacity(
                                key: const Key('attracted-card'),
                                opacity:
                                    1 - const Interval(.46, .84).transform(t),
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              if (!jumping && !tracingBand && _running == null)
                Positioned.fill(child: TraceHalo(path, size, pitch)),
              if (firing case final action? when !_falling && burst != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: Key(burst),
                      painter: _CardBurst(
                        action,
                        _wave,
                        evaporation,
                        pitch,
                        size.columns,
                        tiles,
                      ),
                    ),
                  ),
                ),
              if (tracingBand && path.length > 1 ||
                  !_falling &&
                      _wave == 0 &&
                      firing?.kind == ElementMove.elastic)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('elastic-route'),
                      painter: _ElasticRoute(
                        (tracingBand ? path : firing!.path)
                            .map(centerOf)
                            .toList(),
                        pitch,
                        tracingBand ? null : evaporation,
                      ),
                    ),
                  ),
                ),
              if (!_falling && shot != null && shot.zincArcs.isNotEmpty)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('zinc-arcs'),
                      painter: _ZincArcs(
                        [
                          for (final arc in shot.zincArcs)
                            (centerOf(arc.first), centerOf(arc.last)),
                        ],
                        pitch,
                        evaporation,
                      ),
                    ),
                  ),
                ),
              if (!_falling &&
                  _wave == 0 &&
                  firing?.kind == ElementMove.whirlwind)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _Whirlwind(
                      centerOf(firing!.path.first),
                      pitch,
                      evaporation,
                    ),
                  ),
                ),
              if (_ringing && shot != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('bell-echo'),
                      painter: _EchoPulse(
                        evaporation,
                        pitch,
                        centerOf(deal.level.bellCell),
                        shot.pulse.map(centerOf).toList(),
                      ),
                    ),
                  ),
                ),
              if (!_falling)
                for (final reflection
                    in (shot ?? displayed?.resolutions.firstOrNull)
                            ?.reflections
                            .entries ??
                        const <MapEntry<int, int>>[])
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey(
                          'reflection-${size.cellLabel(reflection.key)}',
                        ),
                        painter: _Reflection(
                          center(reflection.key),
                          center(reflection.value),
                          pitch,
                          shot == null ? null : evaporation,
                        ),
                      ),
                    ),
                  ),
              if (deal.level.hasMarks)
                Positioned.fill(
                  key: const ValueKey('board-marks'),
                  child: IgnorePointer(
                    child: _BoardMarks(
                      deal,
                      pitch,
                      _pollinators,
                      flowers,
                      opened: _opened,
                      scrolls: scrolls,
                      halfOpenScrolls: halfOpenScrolls,
                      release: _falling ? null : evaporation,
                      hits: shot?.vineHits ?? const {},
                      fall:
                          falls == null ||
                              !scrolls.any((i) => (falls[i] ?? 0) != 0)
                          ? null
                          : (i, child) => AnimatedBuilder(
                              animation: evaporation,
                              child: child,
                              builder: (_, sprite) => fallingPiece(
                                deal.level,
                                i,
                                pitch,
                                -BoardMotion.refillOffset(
                                  falls[i] ?? 0,
                                  evaporation.value /
                                      (_falling
                                          ? .85
                                          : settlingBeforeSpread
                                          ? 1
                                          : _normalFallEnd),
                                ),
                                sprite,
                                key: ValueKey(
                                  'scroll-fall-${size.cellLabel(i)}',
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              if (stains.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-ink'),
                  child: IgnorePointer(
                    child: FlowingInk(InkPool(size, stains), pitch),
                  ),
                ),
              if (deal.level.vines.isNotEmpty || vines.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-vines'),
                  child: IgnorePointer(
                    child: ConnectedLayer(
                      widget.artwork,
                      size,
                      vines,
                      pitch,
                      growing: _newVines,
                    ),
                  ),
                ),
              if (deal.fences.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-fence'),
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _OrchardFence(size, deal.fences, pitch, tiles),
                    ),
                  ),
                ),
              if (!fourGuide && arrowStart != null)
                for (final end in arrowEnds)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey('card-arrow-${size.cellLabel(end)}'),
                        painter: _CardArrow(
                          center(arrowStart),
                          center(end),
                          pitch,
                        ),
                      ),
                    ),
                  ),
              if (deal.escapeTile case final tile?
                  when _wanderPending || _escaping)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.animalCell!),
                    width: pitch * .8,
                    height: pitch * .8,
                  ),
                  child: IgnorePointer(
                    child: _wanderPending
                        ? _settlingGlyph(deal.animalCell!, pitch, tile)
                        : FadeTransition(
                            opacity: ReverseAnimation(
                              evaporation.drive(
                                CurveTween(curve: const Interval(.6, .9)),
                              ),
                            ),
                            child: ElementGlyph(tile, widget.artwork),
                          ),
                  ),
                ),
              if (deal.animal == Companion.foals) ...[
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.homeCell!),
                    width: pitch * .95,
                    height: pitch * .95,
                  ),
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CompanionGoal(
                        _CompanionSprite.carriage,
                        widget.artwork.image(Art.foalTeam),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TeamPainter(
                        widget.artwork.image(Art.foals),
                        pitch,
                        centerOf,
                        deal,
                        _running ?? path,
                        _running == null ? null : evaporation,
                      ),
                    ),
                  ),
                ),
              ] else if (home != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: animalCell == null
                          ? const Key('puppy-home')
                          : ValueKey('puppy-${size.cellLabel(animalCell)}'),
                      painter: _CompanionTrail(
                        widget.artwork.image(switch (deal.animal) {
                          Companion.lion => Art.lion,
                          Companion.magpie => Art.magpie,
                          _ => Art.companions,
                        }),
                        widget.artwork.image(switch (deal.animal) {
                          Companion.lion => Art.lion,
                          Companion.magpie => Art.magpie,
                          _ => Art.companionMotion,
                        }),
                        ChapterTheme.of(context),
                        pitch,
                        centerOf(home),
                        [
                          for (final i
                              in _running ??
                                  (animalCell == null
                                      ? <int>[]
                                      : path.firstOrNull == animalCell
                                      ? path
                                      : [animalCell]))
                            centerOf(i),
                        ],
                        _running == null ? null : evaporation,
                        animal: deal.animal!,
                        reverse: (home == deal.animalCell) != deal.partnerMoved,
                        canEnter: canEnter,
                        persistent: deal.persistentHome,
                        paintBase: !deal.level.gilding,
                        selected:
                            animalCell != null &&
                            _running == null &&
                            path.firstOrNull == animalCell,
                      ),
                    ),
                  ),
                ),
              for (final cell in landings)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(cell),
                    width: pitch * .92,
                    height: pitch * .92,
                  ),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: ValueKey('lion-landing-${size.cellLabel(cell)}'),
                      decoration: BoxDecoration(
                        color: const Color(0x29FFBE43),
                        borderRadius: BorderRadius.circular(pitch * .18),
                        border: Border.all(
                          color: const Color(0xFFD88020),
                          width: pitch * .055,
                        ),
                      ),
                    ),
                  ),
                ),
              if (home != null && _running == null && path.isEmpty)
                for (final (cell, key) in [
                  if (animalCell != null) (animalCell, 'puppy-halo'),
                  (home, 'kennel-halo'),
                ])
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: centerOf(cell),
                      width: pitch,
                      height: pitch,
                    ),
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        key: Key(key),
                        opacity: refillCrosses(cell) ? 1 : 0,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : Duration(milliseconds: resolving ? 60 : 380),
                        curve: Curves.easeOut,
                        child: const CustomPaint(painter: _ProtectionHalo()),
                      ),
                    ),
                  ),
              if (still != null || highlights.isNotEmpty)
                Positioned.fill(
                  key: still == null
                      ? const Key('still-changes')
                      : ValueKey(('still-wave', _wave)),
                  child: IgnorePointer(
                    child: Stack(
                      children: [
                        for (final i in highlights)
                          Positioned.fromRect(
                            key: ValueKey('still-hit-${size.cellLabel(i)}'),
                            rect: Rect.fromCenter(
                              center: centerOf(i),
                              width: pitch * .94,
                              height: pitch * .94,
                            ),
                            child: _StillImpact(
                              pitch,
                              sources.contains(i),
                              size.cellLabel(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (openingHint != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: _hintPlacement(
                      [openingHint.cell],
                      pitch,
                      inset: 0,
                    ),
                    explanation: openingHint.text,
                  ),
                ),
              if (guided != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: guidePlacement!,
                    centerTail:
                        sideCards.isNotEmpty &&
                        guidePlacement == effectPlacement,
                    explanation: guidedText!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
