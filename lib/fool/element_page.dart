import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
import 'illustrated_board_layout.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'tableau_art.dart';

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

void showElementHelp(BuildContext context, PuzzleDefinition puzzle) {
  final s = AppLocalizations.of(context)!;
  final level = puzzle.elements!;
  showDialog<void>(
    context: context,
    builder: (context) => PaperDialog(
      title: s.howToPlay,
      pinHeader: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          for (final rule in [
            s.elementTrace,
            s.elementRectangleRule,
            if (puzzle.id.compareTo('002') >= 0) s.elementWaterRule,
            if (level.maxRank > 0) ...[
              s.elementCardRule,
              s.elementTwo,
              s.elementThree,
              s.elementCascadeRule,
            ],
            if (puzzle.allowsDiamonds) ...[
              s.elementDiamond,
              s.elementStrokeDirection,
            ],
            if (level.saltEvery > 0) ...[
              s.elementSaltRule,
              s.elementSaltShapeRule,
            ],
            if (puzzle.id.compareTo('021') >= 0) s.elementRenew,
            if (level.maxRank >= 4) s.elementFour,
          ])
            Text(rule),
          if (level.saltEvery > 0) const SaltStages(),
        ],
      ),
    ),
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
                SizedBox.square(
                  dimension: 36,
                  child: CustomPaint(painter: _SaltGlyph(tile.hits)),
                ),
                Text(elementName(s, tile), textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
    );
  }
}

class ElementGoals extends StatelessWidget {
  const ElementGoals(
    this.puzzle,
    this.artwork, {
    this.progress,
    this.hideCompleted = false,
    super.key,
  });
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Map<ElementTile, int>? progress;
  final bool hideCompleted;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final goals = puzzle.elements!.goals.entries.where(
      (goal) => !hideCompleted || (progress?[goal.key] ?? 0) < goal.value,
    );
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
    required this.helpPuzzle,
    this.reward,
    this.fragment,
    super.key,
  });
  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final LifePool lives;
  final PuzzleDefinition helpPuzzle;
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
                content: Text(s.leavePuzzleWarning),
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
    if (animate) {
      final action = deal.inspect(route);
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
    final played = deal.play(route);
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
            spacing: 10,
            children: [
              if (!deal.won)
                ElementGoals(
                  widget.puzzle,
                  widget.artwork,
                  progress: currentRefill?.progress ?? deal.progress,
                  hideCompleted: true,
                ),
              if (deal.won)
                Semantics(
                  label: s.starRating(deal.stars),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < deal.stars ? Icons.star : Icons.star_border,
                          color: rust,
                        ),
                    ],
                  ),
                ),
              if (deal.won && widget.fragment != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 44,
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
      child: !widget.artwork.isMinimalist
          ? IllustratedBoardLayout(
              puzzle: puzzle,
              artwork: widget.artwork,
              phase: int.parse(puzzle.id),
              title: puzzleWords(s, puzzle.textKey).title,
              objective: elementObjective(s, puzzle),
              onBack: leave,
              onHelp: () => showElementHelp(context, widget.helpPuzzle),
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
                            minimalist: false,
                            child: ElementGoals(
                              puzzle,
                              widget.artwork,
                              progress:
                                  currentRefill?.progress ?? deal.progress,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    BoardMovesCounter(
                      remaining: deal.remaining,
                      minimalist: false,
                    ),
                  ],
                ),
              ),
              board: (width, _) => Focus(
                focusNode: focus,
                onKeyEvent: key,
                child: _board(width / deal.size.columns, s),
              ),
            )
          : Scaffold(
              body: PaperSurface(
                child: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: s.returnToPath,
                              onPressed: leave,
                              icon: const Icon(Icons.arrow_back),
                            ),
                            Expanded(
                              child: StoryPlaque(
                                title: puzzleWords(s, puzzle.textKey).title,
                                titleSize: 22,
                                leading: StagePin(
                                  number: s.puzzleIndex(int.parse(puzzle.id)),
                                  label: s.puzzleNumber(int.parse(puzzle.id)),
                                  diameter: 32,
                                  current: true,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: s.howToPlay,
                              onPressed: () =>
                                  showElementHelp(context, widget.helpPuzzle),
                              icon: const Icon(Icons.help_outline),
                            ),
                          ],
                        ),
                      ),
                      Text(elementObjective(s, puzzle), style: labelType),
                      ElementGoals(
                        puzzle,
                        widget.artwork,
                        progress: currentRefill?.progress ?? deal.progress,
                      ),
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final pitch = math.min(
                                box.maxWidth / deal.size.columns,
                                box.maxHeight / deal.size.rows,
                              );
                              return Center(
                                child: Focus(
                                  focusNode: focus,
                                  onKeyEvent: key,
                                  child: _board(pitch, s),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          s.movesRemaining(deal.remaining),
                          style: boardValueType(19),
                        ),
                      ),
                    ],
                  ),
                ),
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
            FadeTransition(
              opacity: dissolve,
              child: CustomPaint(painter: _SaltGlyph(tile.hits - 1)),
            ),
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
                    puzzle: widget.puzzle,
                    abstractStyle: widget.artwork.isMinimalist,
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
    if (tile.grain) return CustomPaint(painter: _SaltGlyph(tile.hits));
    if (tile == ElementTile.fool) {
      return SvgPicture.asset(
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

class _SaltGlyph extends CustomPainter {
  const _SaltGlyph(this.hits);
  final int hits;
  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 48);
    final fill = Paint();
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.55
      ..color = const Color(0xFF665B4F);

    canvas.drawOval(
      const Rect.fromLTWH(3, 31, 42, 8),
      fill..color = const Color(0x44665039),
    );
    final mound = Path()
      ..moveTo(3, 32)
      ..quadraticBezierTo(5, 29, 9, 28)
      ..lineTo(15, 22)
      ..quadraticBezierTo(18, 21, 19, 18)
      ..quadraticBezierTo(22, 15, 25, 18)
      ..quadraticBezierTo(28, 18, 30, 22)
      ..lineTo(36, 27)
      ..quadraticBezierTo(42, 29, 44, 33)
      ..quadraticBezierTo(41, 37, 30, 37)
      ..quadraticBezierTo(13, 39, 4, 35)
      ..close();
    canvas.drawPath(mound, fill..color = const Color(0xFFFFFDF1));
    final shade = Path()
      ..moveTo(24, 18)
      ..lineTo(30, 22)
      ..lineTo(36, 27)
      ..quadraticBezierTo(42, 29, 44, 33)
      ..quadraticBezierTo(41, 37, 30, 37)
      ..quadraticBezierTo(19, 38, 13, 37)
      ..lineTo(21, 33)
      ..lineTo(27, 31)
      ..lineTo(24, 29)
      ..lineTo(29, 27)
      ..close();
    canvas.drawPath(shade, fill..color = const Color(0xFFD0CCC0));
    canvas.drawPath(mound, outline);

    fill.color = const Color(0xFF978F80);
    for (final grain in const [
      Offset(10, 31),
      Offset(16, 28),
      Offset(19, 24),
      Offset(19, 33),
      Offset(23, 30),
      Offset(32, 32),
      Offset(36, 30),
    ]) {
      canvas.drawRect(
        Rect.fromCenter(center: grain, width: 1.8, height: 1.4),
        fill,
      );
    }
    for (final grain in const [Offset(6, 38), Offset(10, 39), Offset(41, 37)]) {
      canvas.drawCircle(grain, 1, fill);
    }
    if (hits >= 2) _crystal(canvas, const Offset(11, 17), hits == 3 ? 12 : 9);
    if (hits == 3) {
      _crystal(canvas, const Offset(21, 6), 14);
      _crystal(canvas, const Offset(30, 21), 9);
    }

    const sign = Offset(40, 8), radius = 5.6;
    canvas.drawCircle(sign, radius, fill..color = const Color(0xFFFCF3DA));
    outline
      ..color = ink
      ..strokeWidth = 2.1;
    canvas.drawCircle(sign, radius, outline);
    canvas.drawLine(
      sign - const Offset(radius, 0),
      sign + const Offset(radius, 0),
      outline,
    );
    canvas.restore();
  }

  void _crystal(Canvas canvas, Offset top, double width) {
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.scale(width);
    const apex = Offset.zero,
        left = Offset(-.5, .22),
        right = Offset(.5, .22),
        middle = Offset(0, .47),
        bottom = Offset(0, 1);
    final outline = Path()
      ..addPolygon(const [
        apex,
        right,
        Offset(.5, .75),
        bottom,
        Offset(-.5, .75),
        left,
      ], true);
    final fill = Paint()..color = const Color(0xFFFFFEF5);
    canvas.drawPath(outline, fill);
    canvas.drawPath(
      Path()..addPolygon(const [middle, right, Offset(.5, .75), bottom], true),
      fill..color = const Color(0xFFA5B5B7),
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.25 / width
      ..color = const Color(0xFF586265);
    canvas.drawPath(outline, pen);
    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(middle.dx, middle.dy)
        ..lineTo(right.dx, right.dy)
        ..moveTo(middle.dx, middle.dy)
        ..lineTo(bottom.dx, bottom.dy),
      pen,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SaltGlyph old) => old.hits != hits;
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
