import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../display_card.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../lives.dart';
import '../lives_indicator.dart';
import '../visuals.dart';
import 'board_footprint.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'fool_fragments.dart';
import 'guide_hint.dart';
import 'help_progress.dart';
import 'mechanic_pages.dart';
import 'illustrated_board_layout.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'tableau_art.dart';

part 'element_help.dart';

String elementName(AppLocalizations s, ElementTile tile) {
  if (tile.pip) return suitName(s, Suit.read(tile.symbol));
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
  return switch (tile) {
    ElementTile.blank => s.elementBlank,
    ElementTile.water => s.elementWater,
    ElementTile.fool => s.foolChapter,
    _ => tile.symbol,
  };
}

String elementObjective(AppLocalizations s, PuzzleDefinition puzzle) {
  final goals = puzzle.elements!.goals;
  if (!goals.containsKey(ElementTile.salt)) return s.elementSuitGoal;
  return goals.length == 1 ? s.elementSaltGoal : s.elementSaltAndSuitsGoal;
}

void showElementHelp(
  BuildContext context,
  Set<HelpMechanic> revealed,
  Artwork artwork,
  PuzzleCatalog catalog,
) {
  final s = AppLocalizations.of(context)!;
  final rules = <(HelpMechanic?, String, String)>[
    (null, s.helpTraceTab, s.elementTrace),
    if (revealed.contains(HelpMechanic.elementShapes))
      (
        HelpMechanic.elementShapes,
        s.helpRectanglesTitle,
        s.elementRectangleRule,
      ),
    if (revealed.contains(HelpMechanic.elementWater))
      (HelpMechanic.elementWater, s.elementWater, s.elementWaterRule),
    if (revealed.contains(HelpMechanic.elementBlank))
      (HelpMechanic.elementBlank, s.elementBlank, s.elementCardRule),
    if (revealed.contains(HelpMechanic.elementTwo))
      (HelpMechanic.elementTwo, s.helpTwoTitle, s.elementTwo),
    if (revealed.contains(HelpMechanic.elementThree))
      (HelpMechanic.elementThree, s.helpThreeTitle, s.elementThree),
    if (revealed.contains(HelpMechanic.elementCascade))
      (HelpMechanic.elementCascade, s.helpCascadesTitle, s.elementCascadeRule),
    if (revealed.contains(HelpMechanic.elementDiamond))
      (
        HelpMechanic.elementDiamond,
        s.helpDiamondsTitle,
        '${s.elementDiamond} ${s.elementStrokeDirection}',
      ),
    if (revealed.contains(HelpMechanic.elementSalt))
      (HelpMechanic.elementSalt, s.elementSalt, s.elementSaltRule),
    if (revealed.contains(HelpMechanic.elementSaltShapes))
      (
        HelpMechanic.elementSaltShapes,
        s.helpSaltShapesTitle,
        s.elementSaltShapeRule,
      ),
    if (revealed.contains(HelpMechanic.elementFool))
      (HelpMechanic.elementFool, s.foolChapter, s.elementRenew),
    if (revealed.contains(HelpMechanic.elementFour))
      (HelpMechanic.elementFour, s.helpFourTitle, s.elementFour),
  ];
  final examples = _HelpMove.examples(catalog);
  showDialog<void>(
    context: context,
    builder: (context) => MechanicPages([
      for (final (topic, title, caption) in rules)
        (
          title,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (examples[topic] case final example?)
                _ElementDemo(example, artwork),
              Text(caption),
              if (topic == HelpMechanic.elementSalt) const SaltStages(),
            ],
          ),
        ),
    ]),
  );
}

class SaltStages extends StatelessWidget {
  const SaltStages({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tile in [
          ElementTile.salt,
          ElementTile.semi,
          ElementTile.crystal,
        ])
          Expanded(
            child: Column(
              children: [
                SizedBox.square(dimension: 36, child: _SaltGlyph(tile.hits)),
                Text(elementName(s, tile), textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
    );
  }
}

class ElementGoals extends StatelessWidget {
  const ElementGoals(this.puzzle, this.artwork, {this.progress, super.key});
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Map<ElementTile, int>? progress;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final goals = puzzle.elements!.goals.entries;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      children: goals.map((goal) {
        final remaining = (goal.value - (progress?[goal.key] ?? 0)).clamp(
          0,
          goal.value,
        );
        final name = goal.key.grain ? s.elementSalt : elementName(s, goal.key);
        return Semantics(
          label: s.elementGoalRemaining(name, remaining),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 30,
                child: ElementGlyph(goal.key, artwork),
              ),
              Text(s.puzzleIndex(remaining), style: boardValueType(19)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class ElementPage extends StatefulWidget {
  const ElementPage({
    required this.puzzle,
    required this.artwork,
    required this.lives,
    required this.onClear,
    required this.helpProgress,
    required this.catalog,
    this.reward,
    this.fragment,
    super.key,
  });
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final LifePool lives;
  final HelpProgress helpProgress;
  final PuzzleCatalog catalog;
  final ValueChanged<int> onClear;
  final Future<void> Function(BuildContext)? reward;
  final FoolFragment? fragment;
  @override
  State<ElementPage> createState() => _ElementPageState();
}

typedef _FiringBeat = ({int wave, bool falling, int start, int end});

class _ElementPageState extends State<ElementPage>
    with SingleTickerProviderStateMixin {
  Offset? previousSample;
  late var deal = ElementDeal(widget.puzzle);
  List<int> path = [];
  int? pointer;
  var keyboardCell = 0;
  bool leaving = false, allowPop = false;
  final focus = FocusNode();
  ElementStroke? firing;
  bool settling = false;
  bool get resolving => firing != null || settling;
  ElementRefill? get currentRefill =>
      firing?.resolutions[_beat.wave].refillBefore;
  static const normalFall = Duration(milliseconds: 220);
  static const formationFall = Duration(milliseconds: 440);
  final _beats = <_FiringBeat>[];
  int _beatIndex = 0;
  late final evaporation = AnimationController(vsync: this)
    ..addListener(_advanceBeat);
  _FiringBeat get _beat => _beats[_beatIndex];

  @override
  void initState() {
    super.initState();
    _revealLesson();
  }

  void _revealLesson() {
    final lesson = deal.lesson;
    widget.helpProgress.reveal(
      HelpMechanic.elementLesson(
        deal,
        lesson == null ? null : deal.inspect(lesson),
      ),
    );
  }

  void _advanceBeat() {
    if (firing == null) return;
    final elapsed = evaporation.value * _beats.last.end;
    var next = _beatIndex;
    while (next + 1 < _beats.length && elapsed >= _beats[next].end) {
      next++;
    }
    if (next != _beatIndex) setState(() => _beatIndex = next);
  }

  Animation<double> get _beatProgress => evaporation.drive(
    CurveTween(
      curve: Interval(
        _beat.start / _beats.last.end,
        _beat.end / _beats.last.end,
      ),
    ),
  );

  @override
  void dispose() {
    evaporation.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> leave() async {
    if (leaving || resolving) return;
    leaving = true;
    final s = AppLocalizations.of(context)!;
    final go =
        deal.finished ||
        await showDialog<bool>(
              context: context,
              builder: (c) => PaperDialog(
                title: s.leavePuzzleTitle,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    LifeStatus(lives: widget.lives, inDialog: true),
                    Text(s.leavePuzzleWarning),
                  ],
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

    if (!deal.finished) widget.lives.loseLife();
    setState(() => allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> commit() async {
    if (resolving) return;
    final route = [...path];
    final animate = !MediaQuery.disableAnimationsOf(context);
    final action = deal.inspect(route);
    if (animate) {
      if (action != null &&
          action.resolutions.isNotEmpty &&
          deal.followsLesson(action)) {
        _beats.clear();
        var elapsed = 0;
        final hitDuration = switch (action.kind) {
          ElementMove.trace => 320,
          ElementMove.renew => 620,
          _ => 460,
        };
        for (var i = 0; i < action.resolutions.length; i++) {
          if (action.resolutions[i].refillBefore != null) {
            _beats.add((
              wave: i,
              falling: true,
              start: elapsed,
              end: elapsed + 400,
            ));
            elapsed += 400;
          }
          _beats.add((
            wave: i,
            falling: false,
            start: elapsed,
            end: elapsed + hitDuration,
          ));
          elapsed += hitDuration;
        }
        _beatIndex = 0;
        setState(() {
          firing = action;
          path = [];
          pointer = null;
        });
        try {
          evaporation.duration = GameMotion.durationOf(
            context,
            Duration(milliseconds: elapsed),
          );
          await evaporation.forward(from: 0).orCancel;
        } on TickerCanceled {
          return;
        }
        if (!mounted) return;
      }
    }
    final learned = HelpMechanic.elementLesson(deal, action);
    final played = deal.play(route);
    if (played) {
      widget.helpProgress.reveal(learned);
      _revealLesson();
    }
    setState(() {
      firing = null;
      settling = played && animate;
      path = [];
      pointer = null;
    });
    if (settling) {
      try {
        evaporation.duration = GameMotion.durationOf(
          context,
          deal.formedAt == null ? normalFall : formationFall,
        );
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      setState(() => settling = false);
    }
    if (!played || !deal.finished) return;
    if (deal.won) {
      widget.onClear(deal.stars);
    } else {
      widget.lives.loseLife();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final s = AppLocalizations.of(context)!;
      if (deal.won && widget.reward != null) await widget.reward!(context);
      if (!mounted) return;
      final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (c) => PaperDialog(
          closeEnabled: false,
          title: deal.won
              ? puzzleWords(s, widget.puzzle.textKey).title
              : s.movesRemaining(0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 13,
            children: [
              if (deal.won)
                ResultStars(
                  deal.stars,
                  followedByFragment: widget.fragment != null,
                ),
              if (deal.won && widget.fragment != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 34,
                      height: 27,
                      child: CustomPaint(
                        painter: FragmentRewardPainter(
                          widget.artwork,
                          widget.fragment!,
                          source: CardEditionScope.of(context).journeyArt,
                        ),
                      ),
                    ),
                    Flexible(child: Text(s.journeyFragmentFound)),
                  ],
                ),
              if (!deal.won) LifeStatus(lives: widget.lives, inDialog: true),
            ],
          ),
          actions: [
            if (!deal.won)
              ListenableBuilder(
                listenable: widget.lives,
                builder: (_, _) => widget.lives.remaining > 0
                    ? DialogAction(
                        label: s.retry,
                        onPressed: () => Navigator.pop(c, true),
                      )
                    : const SizedBox.shrink(),
              ),
            DialogAction(
              label: s.returnToPath,
              onPressed: () => Navigator.pop(c, false),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (retry == true) {
        setState(() => deal = ElementDeal(widget.puzzle));
      } else {
        await leave();
      }
    });
  }

  void visit(int i) {
    if (path.isNotEmpty &&
        deal.size.nextStrokeAxis(
              path,
              i,
              allowsDiamonds: deal.puzzle.allowsDiamonds,
            ) ==
            null) {
      return;
    }
    setState(() {
      if (path.length >= 2 && path[path.length - 2] == i) {
        path.removeLast();
      } else if (!path.contains(i) || i == path.first) {
        path.add(i);
      }
    });
  }

  void accessibleVisit(int i) {
    if (deal.finished || resolving) return;
    if (path.isEmpty &&
        (deal.board[i].numbered || deal.board[i] == ElementTile.fool)) {
      visit(i);
      commit();
    } else if (path.isNotEmpty && i == path.last) {
      commit();
    } else {
      visit(i);
      if (path.length >= 5 && path.last == path.first) commit();
    }
  }

  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || deal.finished || resolving) {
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
      setState(() => path = []);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String hint(
    AppLocalizations s,
    ElementStroke action,
  ) => switch (action.kind) {
    _ when widget.puzzle.id == '016' => [
      s.elementSaltHint,
      s.elementSaltAgeHint,
      s.elementSaltHalfHint,
      s.elementSaltClearCardHint,
      s.elementSaltCrystalHint,
      s.elementSaltSoftenCardHint,
      s.elementSaltEncloseHint,
      s.elementSaltDiamondHint,
    ][deal.moves],
    ElementMove.trace when widget.puzzle.id == '021' => s.elementSaltAgeHint,
    ElementMove.rectangle when widget.puzzle.id == '005' =>
      deal.moves == 7 ? s.elementSquareCardHint : s.elementFireYourTwo,
    ElementMove.rectangle =>
      widget.puzzle.id == '002'
          ? s.elementWaterRule
          : widget.puzzle.id == '001' && deal.moves == 2
          ? s.elementLargeRectangle
          : s.elementSquare,
    ElementMove.diamond when widget.puzzle.id == '011' => switch (deal.moves) {
      0 => s.elementSmallDiamondHint,
      1 => s.elementLargeDiamondHint,
      _ => s.elementDiamondCascadeHint,
    },
    ElementMove.diamond => s.elementDiamond,
    ElementMove.trace =>
      widget.puzzle.id == '001' ? s.elementTraceIntoSquare : s.elementTrace,
    ElementMove.make when widget.puzzle.id == '005' && deal.moves == 5 =>
      s.elementFillForSquare,
    ElementMove.make =>
      widget.puzzle.id == '005'
          ? (action.path.length == 3
                ? (deal.moves == 2 ? s.elementPlaceTwo : s.elementFillTwo)
                : s.elementFillThree)
          : s.elementMake,
    ElementMove.renew => s.elementRenew,
    ElementMove.tap when action.cascades =>
      widget.puzzle.id == '005' ? s.elementCascadeHint : s.elementCardChainHint,
    ElementMove.tap => switch (deal.board[action.path.first].rank) {
      2 => s.elementTwo,
      3 => s.elementThree,
      _ => s.elementFour,
    },
  };

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final puzzle = widget.puzzle;
    return PopScope(
      canPop: allowPop,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) leave();
      },
      child: IllustratedBoardLayout(
        puzzle: puzzle,
        artwork: widget.artwork,
        phase: int.parse(puzzle.id),
        title: puzzleWords(s, puzzle.textKey).title,
        objective: elementObjective(s, puzzle),
        onBack: leave,
        onHelp: () => showElementHelp(
          context,
          widget.helpProgress.revealed,
          widget.artwork,
          widget.catalog,
        ),
        rail: SizedBox(
          height: BoardStyle.compactStatusHeight,
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: BoardReadout(
                      key: const Key('board-suits-background'),
                      child: ElementGoals(
                        puzzle,
                        widget.artwork,
                        progress: currentRefill?.progress ?? deal.progress,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              BoardMovesCounter(remaining: deal.remaining),
            ],
          ),
        ),
        board: (width, _) => Focus(
          focusNode: focus,
          onKeyEvent: key,
          child: _board(width / deal.size.columns, s),
        ),
      ),
    );
  }

  HintPlacement _hintPlacement(List<int> cells) {
    final xs = cells.map(deal.size.columnOf), ys = cells.map(deal.size.rowOf);
    final right = xs.reduce(math.max) + .85;
    final left = xs.reduce(math.min) + .15;
    final y = (ys.reduce(math.min) + ys.reduce(math.max) + 1) / 2;
    if (deal.size.columns - right >= 2.6) {
      return (x: right, y: y, tail: HintTail.left);
    }
    if (left >= 2.6) return (x: left, y: y, tail: HintTail.right);
    final bottom = ys.reduce(math.max) + .85, top = ys.reduce(math.min) + .15;
    final below = deal.size.rows - bottom >= top;
    return (
      x: (left + right) / 2,
      y: below ? bottom : top,
      tail: below ? HintTail.top : HintTail.bottom,
    );
  }

  Widget _firingGlyph(int cell, double pitch, ElementStroke action) {
    final resolution = action.resolutions[_beat.wave];
    final refill = resolution.refillBefore;
    final tile = (refill?.board ?? deal.board)[cell];
    final glyph = ElementGlyph(tile, widget.artwork);
    final phase = _beatProgress;
    if (_beat.falling) {
      final drop = refill!.falls[cell] ?? 0;
      final armed = refill.armed.contains(cell);
      return AnimatedBuilder(
        animation: phase,
        child: armed
            ? DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(pitch * .12),
                  border: Border.all(color: const Color(0xFF176B76), width: 2),
                ),
                child: glyph,
              )
            : glyph,
        builder: (context, child) => Transform.translate(
          key: armed
              ? ValueKey('armed-fall-${deal.size.cellLabel(cell)}')
              : null,
          offset: Offset(
            0,
            -pitch *
                drop *
                (1 -
                    const Interval(
                      0,
                      .85,
                      curve: Curves.easeInOut,
                    ).transform(phase.value)),
          ),
          child: child,
        ),
      );
    }
    if (tile.grain && resolution.targets.contains(cell)) {
      if (action.kind == ElementMove.renew) {
        if (tile.hits == 1) return glyph;
        if (tile.hits == 3) {
          final first = phase.drive(CurveTween(curve: const Interval(0, .5)));
          final second = phase.drive(CurveTween(curve: const Interval(.5, 1)));
          return AnimatedBuilder(
            animation: phase,
            builder: (_, _) => phase.value < .5
                ? _saltHit(cell, tile, first)
                : _saltHit(cell, ElementTile.semi, second),
          );
        }
      }
      return _saltHit(cell, tile, phase);
    }
    if (!resolution.disappearing.contains(cell)) return glyph;
    final card = tile.numbered || tile == ElementTile.fool;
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
          final scale =
              1 + (card ? .20 : .10) * math.sin(t * math.pi) - fade * .42;
          return FractionalTranslation(
            translation: Offset(0, -fade * (card ? .38 : .24)),
            child: Transform.rotate(
              angle: card ? -.22 * fade : 0,
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
      ),
    );
  }

  Widget _saltHit(int cell, ElementTile tile, Animation<double> phase) {
    final dissolve = phase.drive(CurveTween(curve: const Interval(.18, .92)));
    return CustomPaint(
      key: ValueKey('salt-vapour-${deal.size.cellLabel(cell)}'),
      foregroundPainter: _SaltVapour(dissolve, cell),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (tile.hits > 1)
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

  Widget _board(double pitch, AppLocalizations s) {
    final size = deal.size;
    final tiles = currentRefill?.board ?? deal.board;
    final w = pitch * size.columns, h = pitch * size.rows;
    final guided = !resolving && path.isEmpty && deal.lesson != null
        ? deal.inspect(deal.lesson!)
        : null;
    final preview = path.isEmpty ? null : deal.inspect(path);
    final displayed = guided ?? preview;
    final guidedSweep =
        guided?.kind == ElementMove.diamond && !guided!.cascades;
    final highlighted =
        preview?.cells ??
        (guided?.kind == ElementMove.tap || guidedSweep
            ? guided!.cells
            : guided != null && guided.cascades
            ? guided.cells.where((cell) => deal.board[cell].numbered).toSet()
            : const <int>{});
    final filling = displayed?.kind == ElementMove.make;
    final arrowEnds = filling
        ? [displayed!.path.last]
        : preview?.kind == ElementMove.trace
        ? deal.cardDestinations(path).toList()
        : const <int>[];
    final arrowStart = filling
        ? displayed!.path[displayed.path.length - 2]
        : path.lastOrNull;
    Offset center(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    void sample(Offset at, {bool exact = false}) {
      final x = at.dx / pitch, y = at.dy / pitch;
      if (!exact &&
          ((x - x.floor() - .5).abs() > .38 ||
              (y - y.floor() - .5).abs() > .38)) {
        return;
      }
      final i = size.cellAt(x.floor(), y.floor());
      if (i != null) visit(i);
    }

    return Listener(
      key: const Key('element-board'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (deal.finished || resolving || pointer != null) return;
        focus.requestFocus();
        pointer = e.pointer;
        path = [];
        previousSample = e.localPosition;
        sample(e.localPosition, exact: true);
      },
      onPointerMove: (e) {
        if (e.pointer != pointer) return;
        final start = previousSample ?? e.localPosition,
            delta = e.localPosition - start;
        final steps = math.max(1, (delta.distance / (pitch * .25)).ceil());
        for (var i = 1; i <= steps; i++) {
          sample(start + delta * (i / steps));
        }
        previousSample = e.localPosition;
      },
      onPointerCancel: (e) {
        if (e.pointer == pointer) {
          setState(() {
            pointer = null;
            path = [];
          });
        }
      },
      onPointerUp: (e) {
        if (e.pointer != pointer) return;
        sample(e.localPosition, exact: true);
        commit();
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
                    artwork: widget.artwork,
                    puzzle: widget.puzzle,
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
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
                    button: tiles[i] != ElementTile.water,
                    label: s.labelWithDetail(
                      size.cellLabel(i),
                      arrowEnds.contains(i)
                          ? s.elementDestination
                          : elementName(s, tiles[i]),
                    ),
                    onTap: tiles[i] == ElementTile.water
                        ? null
                        : () => accessibleVisit(i),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: highlighted.contains(i)
                            ? const Color(0x70F6CC61)
                            : null,
                        border:
                            focus.hasFocus &&
                                FocusManager.instance.highlightMode ==
                                    FocusHighlightMode.traditional &&
                                keyboardCell == i
                            ? Border.all(color: rust, width: 2)
                            : null,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(pitch * .10),
                        child: firing != null
                            ? _firingGlyph(i, pitch, firing!)
                            : TweenAnimationBuilder<double>(
                                key: ValueKey((deal.moves, i)),
                                tween: Tween(begin: 1.0, end: 0.0),
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : GameMotion.durationOf(
                                        context,
                                        deal.formedAt == i
                                            ? formationFall
                                            : normalFall,
                                      ),
                                curve: deal.formedAt == i
                                    ? Curves.linear
                                    : Curves.easeOut,
                                builder: (context, t, child) {
                                  final formed = deal.formedAt == i;
                                  final distance = deal.fallRows[i] ?? 0;
                                  final elapsed = 1 - t;
                                  final fall = formed
                                      ? const Interval(
                                          .22,
                                          .88,
                                          curve: Curves.easeInOut,
                                        ).transform(elapsed)
                                      : elapsed;
                                  return Transform.translate(
                                    offset: Offset(
                                      0,
                                      -(1 - fall) * distance * pitch,
                                    ),
                                    child: formed
                                        ? Transform.rotate(
                                            angle: -.16 * t,
                                            child: Transform.scale(
                                              scale:
                                                  1 -
                                                  .28 * t +
                                                  .15 *
                                                      math.sin(
                                                        math.pi * elapsed,
                                                      ),
                                              child: child,
                                            ),
                                          )
                                        : child,
                                  );
                                },
                                child: ElementGlyph(
                                  deal.board[i],
                                  widget.artwork,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _InkPath(
                      [
                        for (final i in guided?.path ?? path)
                          Offset(
                            (size.columnOf(i) + .5) * pitch,
                            (size.rowOf(i) + .5) * pitch,
                          ),
                      ],
                      guided != null,
                      filling,
                      pitch,
                      widget.artwork,
                    ),
                  ),
                ),
              ),
              if (firing case final action?
                  when !_beat.falling && action.kind != ElementMove.trace)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: Key(
                        action.kind == ElementMove.renew
                            ? 'fool-reset-burst'
                            : 'numbered-card-burst',
                      ),
                      painter: _CardBurst(
                        action,
                        _beat.wave,
                        _beatProgress,
                        pitch,
                        size.columns,
                      ),
                    ),
                  ),
                ),
              if (arrowStart != null)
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
              if (guided != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: _hintPlacement(
                      guided.kind == ElementMove.tap
                          ? [guided.path.first, ...guided.cells]
                          : guided.path,
                    ),
                    explanation: hint(s, guided),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElementGlyph extends StatelessWidget {
  const ElementGlyph(this.tile, this.artwork, {super.key});
  final ElementTile tile;
  final Artwork artwork;
  @override
  Widget build(BuildContext context) {
    if (tile == ElementTile.water) return const SizedBox.shrink();
    if (tile.pip) {
      return CustomPaint(
        painter: SuitPainter(artwork, {Suit.read(tile.symbol)}),
      );
    }
    if (tile.grain) return _SaltGlyph(tile.hits);
    if (tile == ElementTile.fool) {
      return Image.asset(
        AppAssets.foolBoard,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
    }
    return Center(
      child: AspectRatio(
        aspectRatio: .73,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: rule, width: 1.5),
          ),
          child: tile.cardSuit != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: CustomPaint(
                    painter: RankedPipsPainter(
                      artwork,
                      Suit.read(tile.cardSuit!.symbol),
                      tile.rank,
                    ),
                  ),
                )
              : tile.numbered
              ? FittedBox(child: Text(tile.symbol, style: boardValueType(28)))
              : null,
        ),
      ),
    );
  }
}

class _CardBurst extends CustomPainter {
  _CardBurst(this.action, this.index, this.progress, this.pitch, this.columns)
    : super(repaint: progress);
  final ElementStroke action;
  final int index;
  final Animation<double> progress;
  final double pitch;
  final int columns;

  Offset center(int cell) =>
      Offset((cell % columns + .5) * pitch, (cell ~/ columns + .5) * pitch);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final travel = const Interval(
      .12,
      .64,
      curve: Curves.easeOutCubic,
    ).transform(t);
    final fade = 1 - const Interval(.66, 1).transform(t);
    final ink = index.isEven
        ? const Color(0xFFA24B20)
        : const Color(0xFF176B76);
    final core = index.isEven
        ? const Color(0xFFFFE0A0)
        : const Color(0xFFB9F4E5);
    final brush = Paint()..strokeCap = StrokeCap.round;
    final resolution = action.resolutions[index];
    if (resolution.origin == null) {
      final outline = Path()
        ..addPolygon(action.path.map(center).toList(), true);
      canvas.drawPath(
        outline,
        Paint()..color = ink.withValues(alpha: .20 * fade),
      );
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .065
        ..strokeJoin = StrokeJoin.round
        ..color = ink.withValues(alpha: fade);
      canvas.drawPath(outline, brush);
    }
    if (resolution.origin case final origin?) {
      final from = center(origin);
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .045
        ..color = ink.withValues(alpha: .92 * fade);
      canvas.drawCircle(from, pitch * (.18 + .40 * t), brush);
      if (action.kind == ElementMove.renew) return;
      for (final cell in resolution.targets) {
        final target = center(cell), delta = target - from;
        final tip = from + delta * travel;
        final tail = from + delta * (travel * t * .82);
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = pitch * .105
          ..color = ink.withValues(alpha: .85 * fade);
        canvas.drawLine(tail, tip, brush);
        brush
          ..strokeWidth = pitch * .041
          ..color = core.withValues(alpha: fade);
        canvas.drawLine(tail, tip, brush);
        if (travel > .82) {
          final radius = pitch * (.07 + .17 * t);
          brush
            ..strokeWidth = pitch * .033
            ..color = ink.withValues(alpha: fade);
          for (var k = 0; k < 4; k++) {
            final angle = math.pi * (.25 + k * .5);
            final dir = Offset(math.cos(angle), math.sin(angle));
            canvas.drawLine(
              target + dir * radius,
              target + dir * (radius + pitch * .09),
              brush,
            );
          }
        }
      }
    }
    if (index + 1 < action.resolutions.length && t > .5) {
      final pulse = (t - .5) * 2;
      final halo = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = pitch * .055
        ..color =
            (index.isEven ? const Color(0xFF176B76) : const Color(0xFFA24B20))
                .withValues(alpha: pulse);
      final refill = action.resolutions[index + 1].refillBefore!;
      for (final next in refill.armed) {
        final drop = refill.falls[next] ?? 0;
        canvas.drawCircle(
          center(next - drop * columns),
          pitch * (.54 - .28 * pulse),
          halo,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CardBurst old) =>
      old.action != action ||
      old.index != index ||
      old.pitch != pitch ||
      old.columns != columns ||
      old.progress != progress;
}

class _SaltVapour extends CustomPainter {
  _SaltVapour(this.progress, this.cell) : super(repaint: progress);

  final Animation<double> progress;
  final int cell;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final brush = Paint();
    final side = size.shortestSide;
    for (var i = 0; i < 8; i++) {
      final lift = ((t - (i % 3) * .08) / .84).clamp(0.0, 1.0);
      final opacity = math.sin(math.pi * lift);
      final drift = math.sin(cell + i * 2.4 + lift * 2);
      final point = Offset(
        size.width / 2 + side * ((i - 3.5) * .068 + drift * lift * .12),
        size.height / 2 + side * (.15 - lift * (.44 + (i % 3) * .08)),
      );
      final radius = side * (.022 + .02 * lift);
      brush.color = const Color(0xFF82796B).withValues(alpha: .7 * opacity);
      canvas.drawCircle(point, radius, brush);
      brush.color = const Color(0xFFFFFAEB).withValues(alpha: opacity);
      canvas.drawCircle(point, radius * .72, brush);
    }
  }

  @override
  bool shouldRepaint(_SaltVapour old) =>
      old.progress != progress || old.cell != cell;
}

class _SaltGlyph extends StatelessWidget {
  const _SaltGlyph(this.hits);
  final int hits;

  @override
  Widget build(BuildContext context) => Image.asset(
    AppAssets.salt(hits),
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

class _CardArrow extends CustomPainter {
  const _CardArrow(this.start, this.end, this.pitch);
  final Offset start, end;
  final double pitch;
  @override
  void paint(Canvas canvas, Size size) {
    final direction = (end - start) / (end - start).distance;
    final across = Offset(-direction.dy, direction.dx);
    final tip = end;
    final neck = tip - direction * (pitch * .28);
    final tail = start + direction * (pitch * .30);
    final arrow = Path()
      ..addPolygon([
        tail - across * (pitch * .045),
        neck - across * (pitch * .045),
        neck - across * (pitch * .145),
        tip,
        neck + across * (pitch * .145),
        neck + across * (pitch * .045),
        tail + across * (pitch * .045),
      ], true);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = paper
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = pitch * .065,
    );
    canvas.drawPath(arrow, Paint()..color = rust);
  }

  @override
  bool shouldRepaint(_CardArrow old) =>
      start != old.start || end != old.end || pitch != old.pitch;
}

class _InkPath extends CustomPainter {
  const _InkPath(
    this.points,
    this.guide,
    this.filling,
    this.pitch,
    this.artwork,
  );
  final List<Offset> points;
  final bool guide, filling;
  final Artwork artwork;
  final double pitch;
  @override
  void paint(Canvas c, Size s) {
    if (points.isEmpty) return;
    final pen = Paint()
      ..color = guide ? rust.withValues(alpha: .72) : ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = guide ? 2.8 : 4;
    if (points.length > 1) {
      final line = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        final end = filling && i == points.length - 1
            ? Offset.lerp(points[i - 1], points[i], .36)!
            : points[i];
        line.lineTo(end.dx, end.dy);
      }
      c.drawPath(line, pen);
    }
    final guidedTap = guide && points.length == 1;
    c.drawCircle(points.first, pitch * (guidedTap ? .41 : .23), pen);
    if (guide) {
      artwork.paint(
        c,
        Art.hand,
        origin:
            points.first +
            (guidedTap
                ? Offset(pitch * .23, pitch * .29)
                : Offset(pitch * .10, pitch * .13)),
        scale: pitch / 100,
      );
    }
    if (guide && !filling && points.length > 1) {
      final a = points.first, b = points[1], delta = b - a;
      final dir = delta / delta.distance,
          mid = a + delta * .52,
          perp = Offset(-dir.dy, dir.dx);
      c.drawLine(mid, mid - dir * 9 + perp * 5, pen);
      c.drawLine(mid, mid - dir * 9 - perp * 5, pen);
    }
  }

  @override
  bool shouldRepaint(_InkPath old) => true;
}
