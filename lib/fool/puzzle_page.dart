import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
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
import '../tarot_card_face.dart';
import '../visuals.dart';
import 'fool_fragments.dart';
import 'guide_hint.dart';
import 'help_progress.dart';
import 'painted_puzzle_scene.dart';
import 'power_deck.dart';
import 'puzzle_deal.dart';
import 'puzzle_help.dart';
import 'puzzle_presentation.dart';
import 'stroke.dart';
import 'tableau_art.dart';
import 'target_counter.dart';

part 'minimalist_puzzle.dart';

typedef _TraceStep = ({
  int cell,
  List<int> path,
  List<int> outline,
  bool drawingRectangle,
  Stroke? preview,
  int? skippedVisit,
});

class PuzzlePage extends StatefulWidget {
  const PuzzlePage({
    required this.puzzle,
    required this.phaseNumber,
    required this.artwork,
    required this.lives,
    required this.helpProgress,
    this.onClear,
    this.fragmentReward,
    this.onWinReward,
    super.key,
  });

  final PuzzleDefinition puzzle;
  final int phaseNumber;
  final Artwork artwork;
  final LifePool lives;
  final HelpProgress helpProgress;
  final ValueChanged<int>? onClear;
  final FoolFragment? fragmentReward;
  final Future<void> Function(BuildContext)? onWinReward;

  @override
  State<PuzzlePage> createState() => _PuzzlePageState();
}

class _PuzzlePageState extends State<PuzzlePage> with TickerProviderStateMixin {
  late var _deal = PuzzleDeal(widget.puzzle);
  PuzzleDefinition get _puzzle => widget.puzzle;
  BoardSize get _size => _puzzle.size;
  bool get _animatesClear => _puzzle.scene != PuzzleScene.quay;
  Turn? _turn;
  Stroke? _demonstration;
  List<int> _path = [];
  List<int> _outline = [];
  bool _drawingRectangle = false;
  Stroke? _preview;
  int? _rankSource;
  Offset? _tapOrigin;
  int? _activePointer;
  Offset? _lastPoint;
  final _traceSteps = <_TraceStep>[];
  int? _skippedVisit;
  int? _keyboardCell;
  bool _rejected = false;
  bool _reducedMotion = false;
  bool _ready = false;
  bool _confirmingExit = false;
  bool _linkArmed = false;
  bool _rewardPresented = false;
  Timer? _rejectTimer;
  final _artAnchor = GlobalKey();
  final _titleAnchor = GlobalKey();
  final _trayAnchor = GlobalKey();
  late final _sceneFrames = Listenable.merge([_sceneMotion, _fallMotion]);

  late final _guideMotion = AnimationController(vsync: this);
  late final _fallMotion =
      AnimationController(vsync: this, duration: BoardMotion.fall)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) _settled();
        });
  late final _sceneMotion =
      AnimationController(vsync: this, duration: BoardMotion.scene)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() {});
            _presentReward();
          }
        });

  @override
  void initState() {
    super.initState();
    widget.helpProgress.reveal(HelpMechanic.visibleOn(_puzzle));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (!_ready || reduced != _reducedMotion) {
      _ready = true;
      _reducedMotion = reduced;
      if (reduced && _turn != null) {
        _fallMotion.stop();
        _settled();
      }
      _animateGuide(_demonstration ?? _currentGuide);
    }
  }

  @override
  void dispose() {
    _rejectTimer?.cancel();
    _guideMotion.dispose();
    _fallMotion.dispose();
    _sceneMotion.dispose();
    super.dispose();
  }

  double get _releaseFraction =>
      BoardMotion.releaseFraction(_turn?.stroke.hasCaneMotion ?? false);

  TargetLink? get _visibleLink {
    final turn = _turn;
    if (turn == null ||
        (turn.stroke.linkedTargets.isNotEmpty &&
            _fallMotion.value >= _releaseFraction)) {
      return _deal.link;
    }
    return turn.linkBefore;
  }

  bool get _acceptsInput =>
      _turn == null && !_deal.finished && !_confirmingExit;
  int _displayProgress(int cell) =>
      _turn?.progressBefore[cell] ??
      (_turn == null ? _deal.progressAt(cell) : 0);

  double get _fadeProgress =>
      _turn == null || _deal.faded.isEmpty || _reducedMotion
      ? 1
      : (_fallMotion.value / BoardMotion.fadeCueFraction).clamp(0.0, 1.0);

  double _fixtureProgress(int cell) {
    final fade = _turn == null ? 0 : _deal.faded[cell] ?? 0;
    return (_displayProgress(cell) -
            fade * Curves.easeOut.transform(_fadeProgress)) /
        _puzzle.targets[cell]!.quota;
  }

  double _sceneProgress(int cell) {
    final before = _displayProgress(cell);
    final after = _deal.progressAt(cell);
    if (_turn == null || after <= before) return _fixtureProgress(cell);
    final arrival = Interval(_releaseFraction, 1, curve: Curves.easeOut);
    final progress = arrival.transform(_fallMotion.value);
    return (before + (after - before) * progress) /
        _puzzle.targets[cell]!.quota;
  }

  double _paintedPulse(int cell) {
    if (_reducedMotion) return 0;
    if (_sceneMotion.isAnimating) {
      return math.sin(math.pi * _sceneMotion.value) * .75;
    }
    if (_turn == null || _deal.progressAt(cell) <= _displayProgress(cell)) {
      return 0;
    }
    final arrival = Interval(_releaseFraction, 1);
    return math.sin(math.pi * arrival.transform(_fallMotion.value));
  }

  Map<TargetLabel, PaintedTargetFeedback> _paintedFeedback() => {
    for (final MapEntry(key: cell, value: target) in _puzzle.targets.entries)
      target.label: (
        kind: target.kind,
        progress: _sceneProgress(cell),
        pulse: _paintedPulse(cell),
      ),
  };

  Stroke? get _currentGuide => _deal.demonstration;

  Offset _cellPosition(int cell) =>
      Offset(_size.columnOf(cell).toDouble(), _size.rowOf(cell).toDouble());

  Offset _markerPosition(int target) {
    final current = _deal.markerCells[target]!;
    final turn = _turn;
    if (turn == null) return _cellPosition(current);
    final swap = turn.markerSwaps.indexWhere((swap) => swap.target == target);
    if (swap < 0) return _cellPosition(current);
    return Offset.lerp(
      _cellPosition(turn.markerSwaps[swap].from),
      _cellPosition(current),
      BoardMotion.markerSwapProgress(
        _fallMotion.value,
        swap,
        turn.markerSwaps.length,
        release: _releaseFraction,
      ),
    )!;
  }

  Map<int, Offset> get _markerPositions => {
    for (final target in _deal.markerCells.keys)
      target: _markerPosition(target),
  };

  double get _lanternTravel {
    final drift = _puzzle.movingMarkers.values.firstOrNull;
    if (drift is! MarkerDrift) return 0;
    double berth(int? cell) => cell == drift.eddy
        ? 2
        : cell == drift.shelter
        ? 1
        : 0;
    final end = berth(_deal.markerCells[drift.start]);
    final start = berth(
      _turn?.markersBefore[drift.start] ?? _deal.markerCells[drift.start],
    );
    return start +
        (end - start) *
            BoardMotion.markerSwapProgress(
              _fallMotion.value,
              0,
              1,
              release: _releaseFraction,
            );
  }

  double _guideCycle(Stroke clue) =>
      BoardMotion.guidePause + BoardMotion.guideStep * (clue.path.length - 1);

  void _animateGuide(Stroke? clue) {
    _guideMotion.stop();
    _demonstration = clue;
    if (clue != null) {
      final lesson = _deal.guide;
      if (lesson != null) {
        widget.helpProgress.reveal(HelpMechanic.forCue(lesson.cue));
      }
    }
    if (clue != null && !_reducedMotion) {
      _guideMotion.duration = Duration(
        milliseconds: (_guideCycle(clue) * 2000).round(),
      );
      _guideMotion.forward(from: 0);
    }
  }

  void _settled() {
    final turn = _turn;
    if (turn != null) {
      widget.helpProgress.played(
        _puzzle,
        turn.stroke,
        faded: _deal.faded.isNotEmpty,
      );
    }
    setState(() {
      _turn = null;
      _animateGuide(_currentGuide);
      if (_deal.won && _animatesClear && !_reducedMotion) {
        _sceneMotion.forward(from: 0);
      }
    });
    if (!_animatesClear || _reducedMotion) _presentReward();
  }

  void _presentReward() {
    final present = widget.onWinReward;
    if (!_deal.won || _rewardPresented || present == null) return;
    _rewardPresented = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(present(context));
      }
    });
  }

  void _restart() {
    if (!_deal.lost || widget.lives.remaining == 0) return;
    _rejectTimer?.cancel();
    _fallMotion.stop();
    _sceneMotion.reset();
    setState(() {
      _deal = PuzzleDeal(_puzzle);
      _linkArmed = false;
      _turn = null;
      _keyboardCell = null;
      _clearGesture();
      _animateGuide(_deal.demonstration);
    });
  }

  Future<void> _returnToPath() async {
    if (_confirmingExit) return;
    final navigator = Navigator.of(context);
    if (_deal.finished) {
      navigator.pop();
      return;
    }
    _confirmingExit = true;
    final strings = AppLocalizations.of(context)!;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => PaperDialog(
        title: strings.leavePuzzleTitle,
        titleLeading: _levelPin(strings, 38),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            LifeStatus(lives: widget.lives, inDialog: true),
            Text(strings.leavePuzzleWarning),
          ],
        ),
        actions: [
          DialogAction(
            label: strings.keepPlaying,
            kind: DialogActionKind.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          DialogAction(
            label: strings.returnToPath,
            kind: DialogActionKind.destructive,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    _confirmingExit = false;
    if (leave == true && mounted) navigator.pop();
  }

  void _clearGesture() {
    _path = [];
    _outline = [];
    _drawingRectangle = false;
    _preview = null;
    _rankSource = null;
    _tapOrigin = null;
    _activePointer = null;
    _lastPoint = null;
    _traceSteps.clear();
    _skippedVisit = null;
    _rejected = false;
  }

  void _commit({bool rankUp = false}) {
    if (!_acceptsInput || _path.isEmpty) return;
    final turn = _preview == null
        ? null
        : _deal.play(_path, armLink: _linkArmed, rankUp: rankUp);
    if (turn == null && _path.length > 1) {
      _rejectTimer?.cancel();
      setState(() => _rejected = true);
      _rejectTimer = Timer(BoardMotion.rejected, () {
        setState(() {
          _clearGesture();
          if (_deal.guide != null) _animateGuide(_deal.demonstration);
        });
      });
    } else {
      setState(() {
        _clearGesture();
        if (turn != null) {
          _animateGuide(null);
          if (turn.stroke.linkedTargets.isNotEmpty) _linkArmed = false;
        }
        _turn = turn;
      });
      if (turn != null) {
        if (_deal.won) {
          widget.onClear?.call(_deal.stars);
        } else if (_deal.lost) {
          widget.lives.loseLife();
        }
        if (_reducedMotion) {
          _settled();
        } else {
          _fallMotion.duration = turn.stroke.hasCaneMotion
              ? BoardMotion.caneFall
              : BoardMotion.fall;
          _fallMotion.forward(from: 0);
        }
      }
    }
  }

  void _visit(int cell, {bool tracing = false}) {
    _skippedVisit = null;
    if (_path.isEmpty) {
      _path = [cell];
      _outline = [cell];
      return;
    }
    if (_path.last == cell) return;

    final axis = _size.strokeAxis(_path.last, cell);
    if (axis == null ||
        axis == StrokeAxis.diagonal && !_puzzle.allowsDiamonds ||
        _path.length > 1 && axis != _size.strokeAxis(_path[0], _path[1])) {
      return;
    }

    final steppingBack = _path.length > 1 && _path[_path.length - 2] == cell;
    if (_path.length > 1 && _path.first == _path.last && !steppingBack) return;
    final rankedLine =
        _puzzle.rankLimit != null && axis == StrokeAxis.orthogonal;
    if (rankedLine && _visitRectangle(cell)) return;

    if (tracing &&
        rankedLine &&
        (steppingBack || _path.first == cell) &&
        _deal.canJumpPast(_path, cell)) {
      _skippedVisit = cell;
      return;
    }
    if (steppingBack) {
      _path = _path.sublist(0, _path.length - 1);
    } else if (_path.first == cell) {
      final loop = [..._path, cell];
      _path = _deal.inspect(loop, armLink: _linkArmed) == null ? [cell] : loop;
    } else if (!_path.contains(cell)) {
      _path = [..._path, cell];
      if (rankedLine && _path.length > 2) {
        _path = _deal.traceCells(_path) ?? _path;
      }
    }
    if (_path.length == 1) {
      _outline = [_path.single];
      _drawingRectangle = false;
    }
    _preview = _deal.inspect(_path, armLink: _linkArmed);
  }

  bool _visitRectangle(int cell) {
    if (_outline.last != cell) {
      if (_outline.length > 1 && _outline[_outline.length - 2] == cell) {
        _outline = _outline.sublist(0, _outline.length - 1);
      } else if (!_outline.contains(cell)) {
        _outline = [..._outline, cell];
      }
    }

    final closes = _outline.length > 1 && _outline.first == cell;
    final outline = closes ? [..._outline, cell] : _outline;
    if (!closes &&
        outline.last == cell &&
        (_puzzle.hasFixedTarget(cell) ||
            _deal.markerCells.containsValue(cell))) {
      final delivery = _deal.inspect(outline);
      if (delivery != null && delivery.delivery != null) {
        _drawingRectangle = false;
        _path = List.of(delivery.path);
        _preview = delivery;
        return true;
      }
    }
    final Stroke? shape;
    if (closes) {
      shape = _deal.inspect(outline, armLink: _linkArmed);
      if (shape?.isRectangle != true) {
        final corners = _size.rectangleCorners(outline);
        if (corners == null ||
            !_puzzle.masked.any(
              (cell) => _size.onRectanglePerimeter(corners, cell),
            )) {
          return false;
        }
      }
    } else {
      shape = null;
      if (outline.last != cell) return false;
      if (_demonstration?.isRectangle != true &&
          (!_canCloseRectangle(outline) ||
              !_drawingRectangle &&
                  _deal.traceCells([..._path, cell]) != null)) {
        _drawingRectangle = false;
        return false;
      }
    }

    if (closes) _outline = outline;
    _drawingRectangle = true;
    _path = List.of(outline);
    _preview = shape;
    return true;
  }

  bool _canCloseRectangle(List<int> outline) {
    if (outline.length < 4) return false;
    var bends = 0;
    var horizontal = _size.rowOf(outline[0]) == _size.rowOf(outline[1]);
    for (var i = 2; i < outline.length; i++) {
      final next = _size.rowOf(outline[i - 1]) == _size.rowOf(outline[i]);
      if (horizontal != next) bends++;
      horizontal = next;
    }
    if (bends < 2) return false;

    final start = outline.first;
    final end = outline.last;
    final corners = [
      _size.cellAt(_size.columnOf(start), _size.rowOf(end))!,
      _size.cellAt(_size.columnOf(end), _size.rowOf(start))!,
    ];
    return corners.any((corner) {
      final closed = [
        ...outline,
        if (corner != end && corner != start) corner,
        start,
      ];
      return _deal.inspect(closed, armLink: _linkArmed)?.isRectangle ?? false;
    });
  }

  int? _hit(
    Offset point,
    double pitch, {
    bool centered = true,
    int? backtrackCell,
  }) {
    final column = (point.dx / pitch).floor();
    final row = (point.dy / pitch).floor();
    final cell = _size.cellAt(column, row);
    if (cell == null || !centered || cell == backtrackCell) return cell;
    final delta = Offset(
      point.dx / pitch - column - .5,
      point.dy / pitch - row - .5,
    );
    return delta.distanceSquared <= BoardStyle.hitRadius * BoardStyle.hitRadius
        ? cell
        : null;
  }

  void _traceCell(int cell) {
    if (_traceSteps.lastOrNull?.cell == cell) return;
    if (_traceSteps.length > 1) {
      final previous = _traceSteps[_traceSteps.length - 2];
      if (previous.cell == cell) {
        _traceSteps.removeLast();
        _path = previous.path;
        _outline = previous.outline;
        _drawingRectangle = previous.drawingRectangle;
        _preview = previous.preview;
        _skippedVisit = previous.skippedVisit;
        return;
      }
      if (_betweenTraceCells(cell, previous.cell, _traceSteps.last.cell)) {
        return;
      }
    }

    _visit(cell, tracing: true);
    _traceSteps.add((
      cell: cell,
      path: _path,
      outline: _outline,
      drawingRectangle: _drawingRectangle,
      preview: _preview,
      skippedVisit: _skippedVisit,
    ));
  }

  bool _betweenTraceCells(int cell, int start, int end) {
    final dx = _size.columnOf(cell) - _size.columnOf(start);
    final dy = _size.rowOf(cell) - _size.rowOf(start);
    final endX = _size.columnOf(end) - _size.columnOf(start);
    final endY = _size.rowOf(end) - _size.rowOf(start);
    return dx * endY == dy * endX && dx * (endX - dx) + dy * (endY - dy) > 0;
  }

  void _pointerDown(PointerDownEvent event, double pitch) {
    if (!_acceptsInput ||
        _activePointer != null ||
        (event.buttons & kPrimaryButton) == 0) {
      return;
    }
    final cell = _hit(event.localPosition, pitch, centered: false);
    if (cell == null || _puzzle.masked.contains(cell)) return;
    _rejectTimer?.cancel();
    setState(() {
      final rankSource = _rankSource;
      _clearGesture();
      _rankSource = rankSource;
      _keyboardCell = null;
      _activePointer = event.pointer;
      _tapOrigin = event.localPosition;
      _lastPoint = event.localPosition;
      _traceCell(cell);
    });
  }

  void _pointerMove(PointerEvent event, double pitch) {
    if (event.pointer != _activePointer || _lastPoint == null) return;
    final start = _lastPoint!;
    final end = event.localPosition;
    if (_tapOrigin case final origin?
        when (end - origin).distance > kTouchSlop) {
      _tapOrigin = null;
    }
    final steps = ((end - start).distance / (pitch / 6)).ceil().clamp(
      1,
      math.max(128, 6 * math.max(_size.columns, _size.rows)),
    );
    setState(() {
      for (var step = 1; step <= steps; step++) {
        final cell = _hit(
          Offset.lerp(start, end, step / steps)!,
          pitch,
          backtrackCell: _traceSteps.length > 1
              ? _traceSteps[_traceSteps.length - 2].cell
              : null,
        );
        if (cell != null) _traceCell(cell);
      }
      _lastPoint = end;
    });
  }

  void _pointerUp(PointerUpEvent event, double pitch) {
    if (event.pointer != _activePointer) return;
    _pointerMove(event, pitch);
    if (_skippedVisit case final cell?) _visit(cell);
    _activePointer = null;
    _lastPoint = null;
    _traceSteps.clear();
    if (_puzzle.rankLimit != null && _tapOrigin != null && _path.length == 1) {
      final cell = _path.single;
      final source = _rankSource;
      _tapOrigin = null;
      if (source == cell || _deal.board[cell] == null) {
        setState(_clearGesture);
        return;
      }
      if (source != null) {
        final pair = [source, cell];
        if (_deal.inspect(pair, rankUp: true) case final ranked?) {
          _path = pair;
          _preview = ranked;
          _commit(rankUp: true);
          return;
        }
      }
      setState(() => _rankSource = cell);
      return;
    }
    _commit();
  }

  void _markCell(int cell) {
    if (!_acceptsInput ||
        _activePointer != null ||
        _puzzle.masked.contains(cell) &&
            (_path.isEmpty || !_deal.aimableMarkerCells().containsKey(cell))) {
      return;
    }
    _rejectTimer?.cancel();
    setState(() {
      if (_rejected) _clearGesture();
      _keyboardCell = cell;
      _visit(cell);
    });
  }

  void _commitRankUp() {
    if (!_acceptsInput) return;
    final ranked = _deal.inspect(_path, rankUp: true);
    if (ranked == null) return;
    _preview = ranked;
    _commit(rankUp: true);
  }

  void _cancel() {
    _rejectTimer?.cancel();
    if (mounted) setState(_clearGesture);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if ((event is! KeyDownEvent && event is! KeyRepeatEvent) ||
        !_acceptsInput) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final current = _keyboardCell;
    final cell =
        current ??
        _demonstration?.path.first ??
        _deal.board.indexWhere((piece) => piece != null);
    final (dx, dy) = switch (key) {
      LogicalKeyboardKey.arrowLeft => (-1, 0),
      LogicalKeyboardKey.arrowRight => (1, 0),
      LogicalKeyboardKey.arrowUp => (0, -1),
      LogicalKeyboardKey.arrowDown => (0, 1),
      _ => (0, 0),
    };
    if (dx != 0 || dy != 0) {
      final neighbour = _size.cellAt(
        _size.columnOf(cell) + dx,
        _size.rowOf(cell) + dy,
      );
      setState(() {
        _keyboardCell =
            current == null ||
                neighbour == null ||
                _puzzle.masked.contains(neighbour) &&
                    !_deal.aimableMarkerCells().containsKey(neighbour)
            ? cell
            : neighbour;
      });
      return KeyEventResult.handled;
    }
    switch (key) {
      case LogicalKeyboardKey.keyL:
        if (!_deal.linkAvailable) return KeyEventResult.ignored;
        _toggleLink();
      case LogicalKeyboardKey.space:
        _markCell(cell);
      case LogicalKeyboardKey.keyR:
        if (_puzzle.rankLimit == null) return KeyEventResult.ignored;
        _commitRankUp();
      case LogicalKeyboardKey.enter:
        _commit();
      case LogicalKeyboardKey.escape:
        if (_path.isEmpty) return KeyEventResult.ignored;
        _cancel();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  bool get _showResult =>
      _deal.finished &&
      _turn == null &&
      (!_deal.won ||
          !_animatesClear ||
          _reducedMotion ||
          _sceneMotion.isCompleted);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final words = puzzleWords(strings, _puzzle.textKey);
    final leadingBleed = StoryEdgeControl.insetOf(context, leading: true);
    final trailingBleed = StoryEdgeControl.insetOf(context, leading: false);
    final screen = MediaQuery.sizeOf(context);
    final composition = GameplayComposition.forScene(_puzzle.scene);
    final page = widget.artwork.isMinimalist
        ? _minimalistPuzzle(strings)
        : Scaffold(
            body: GameplayPainting(
              scene: _puzzle.scene,
              artwork: widget.artwork,
              artAnchor: _artAnchor,
              titleAnchor: _titleAnchor,
              trayAnchor: _trayAnchor,
              feedback: _paintedFeedback,
              animation: _sceneFrames,
              child: SafeArea(
                minimum: const EdgeInsets.fromLTRB(7, 5, 7, 9),
                child: LayoutBuilder(
                  builder: (context, viewport) {
                    const diameter = 60.0;
                    const plaqueTop = diameter - 9;
                    final compactTitle = viewport.maxWidth < 330;
                    final insetFromHeaderWidth = math.max(
                      0.0,
                      (viewport.maxWidth - BoardStyle.headerWidth) / 2,
                    );
                    final heading = Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: plaqueTop),
                          child: SizedBox(
                            width: double.infinity,
                            child: StoryPlaque(
                              key: _titleAnchor,
                              title: words.title,
                              subtitle: words.objective,
                              titleSize: compactTitle ? 19 : 25,
                              horizontalPadding: compactTitle ? 9 : 15,
                              subtitleStyle: compactTitle
                                  ? labelType.copyWith(
                                      color: const Color(0xFF6A4930),
                                      fontSize: 13,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        _levelPin(
                          strings,
                          diameter,
                          key: const Key('puzzle-phase-number'),
                        ),
                      ],
                    );
                    return Column(
                      children: [
                        _navigation(
                          strings,
                          heading: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: compactTitle ? 6 : BoardStyle.spacing,
                            ),
                            child: heading,
                          ),
                          plaqueTop: plaqueTop,
                          leadingBleed: leadingBleed + insetFromHeaderWidth,
                          trailingBleed: trailingBleed + insetFromHeaderWidth,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3, bottom: 7),
                            child: LayoutBuilder(
                              builder: (context, box) {
                                const inset = BoardStyle.trayInset;
                                final maxBoardWidth = box.maxWidth - 2 * inset;
                                final vertical = math.max(
                                  2.0,
                                  box.maxHeight -
                                      _statusHeight -
                                      BoardStyle.sceneGap -
                                      2 * inset,
                                );
                                final portraitGap = composition.portraitGapFor(
                                  screen.width,
                                  _puzzle.targets.values.map(
                                    (target) => target.label,
                                  ),
                                );
                                const targetPitch =
                                    BoardStyle.portraitTargetCellPitch;
                                final canFitTargetPitch =
                                    maxBoardWidth >=
                                    _size.columns * targetPitch;
                                const sceneChromeHeight =
                                    BoardStyle.headingStatusHeight +
                                    BoardStyle.sceneGap;
                                final minimumSceneReserve =
                                    (composition.portraitGapFor(
                                              screen.width,
                                              const [],
                                            ) -
                                            sceneChromeHeight)
                                        .clamp(vertical * .20, vertical * .56);
                                final maximumSceneReserve =
                                    (canFitTargetPitch
                                            ? vertical -
                                                  _size.rows * targetPitch
                                            : vertical)
                                        .clamp(
                                          minimumSceneReserve,
                                          vertical * .56,
                                        );
                                final sceneReserve =
                                    (portraitGap - sceneChromeHeight).clamp(
                                      minimumSceneReserve,
                                      maximumSceneReserve,
                                    );
                                final boardWidth = math.max(
                                  1.0,
                                  math.min(
                                    maxBoardWidth,
                                    (vertical - sceneReserve) *
                                        _size.aspectRatio,
                                  ),
                                );
                                final boardHeight =
                                    boardWidth / _size.aspectRatio;
                                final sceneHeight = vertical - boardHeight;
                                final resultOnBoard =
                                    boardHeight >= BoardStyle.resultMinHeight &&
                                    boardWidth >= BoardStyle.resultMinWidth;
                                final board = _tableau(
                                  strings,
                                  math.max(1.0, sceneHeight),
                                  boardWidth,
                                  showResult: _showResult && resultOnBoard,
                                );
                                final content = Align(
                                  alignment: Alignment.topCenter,
                                  child: board,
                                );
                                return _showResult && !resultOnBoard
                                    ? Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          content,
                                          BlockSemantics(
                                            child: _result(strings),
                                          ),
                                        ],
                                      )
                                    : content;
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
    return PopScope<void>(
      canPop: _deal.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          if (!_deal.finished) widget.lives.loseLife();
        } else {
          _returnToPath();
        }
      },
      child: page,
    );
  }

  bool _jumps(Stroke stroke) => stroke.path.indexed
      .skip(1)
      .any(
        (step) => !_size.neighbours(stroke.path[step.$1 - 1]).contains(step.$2),
      );

  String _guideExplanation(
    AppLocalizations strings,
    GuideCue cue,
    Stroke stroke,
  ) {
    final suit = suitName(strings, stroke.suit);
    final ranked = _puzzle.rankLimit != null;
    final instruction = switch (cue) {
      GuideCue.match => strings.guideMatch,
      GuideCue.square =>
        ranked ? strings.guideSuitCorners : strings.guideSquare,
      GuideCue.rectangle => strings.guideRectangle,
      GuideCue.diamond =>
        ranked ? strings.guideMarkDiamond : strings.guideDiamond(suit),
      GuideCue.enclose =>
        ranked
            ? strings.guideSuitCorners
            : strings.guideEnclose(suit, _puzzle.rules.shapeProgress),
      GuideCue.aim when ranked => strings.guideDeliver,
      GuideCue.aim => strings.guideAim(suit),
      GuideCue.merge =>
        (ranked ? strings.guideAdjacentRankUp : strings.guideRankedMerge)(
          rankedPieceName(strings, stroke.suit, stroke.merge!.value),
        ),
      GuideCue.suitAim => strings.guideSuitRequest(suit),
      GuideCue.exactAim => strings.guideRankedAim(
        rankedPieceName(
          strings,
          stroke.suit,
          stroke.card ?? _deal.valueAt(stroke.path.last),
        ),
      ),
      GuideCue.exactSquare => strings.guideExactSquare,
      GuideCue.rankCorners => strings.guideRankCorners,
      GuideCue.fool => strings.guideFoolPower,
      GuideCue.cane => strings.guideCanePower,
      GuideCue.moving => strings.guideMovingTarget,
      GuideCue.jump => strings.guideJump,
      GuideCue.pivot => strings.guidePivot,
      GuideCue.power => switch (stroke.suit) {
        Suit.wand => strings.guideKindle,
        Suit.cup => strings.guideFlow,
        Suit.sword => strings.guideCut,
        Suit.coin => strings.guideWeigh,
      },
      GuideCue.wildcard => strings.guideWildcard,
      GuideCue.waterRoute =>
        ranked && _jumps(stroke)
            ? strings.guideWaterJump
            : strings.guideWaterRoute(suit),
      GuideCue.waterEnclose => strings.guideWaterEnclose,
      GuideCue.linkSquare =>
        _linkArmed
            ? strings.guideLinkSquare(stroke.linkedTargets.length)
            : strings.guideArmLink,
      GuideCue.linkedAim => strings.guideLinkedAim(
        suit,
        stroke.gains.values.first,
      ),
    };
    if (ranked ||
        (cue != GuideCue.aim && cue != GuideCue.enclose) ||
        stroke.gains.isEmpty) {
      return instruction;
    }
    final gains = stroke.gains.entries.map((entry) {
      final target = _puzzle.targets[entry.key]!;
      return strings.targetGain(
        targetName(strings, target.label),
        targetAmount(strings, target.kind, entry.value),
      );
    });
    return strings.guideWithGains(
      instruction,
      gains.reduce(strings.labelWithDetail),
    );
  }

  void _toggleLink() {
    if (!_acceptsInput || !_deal.linkAvailable || _path.isNotEmpty) return;
    setState(() {
      _linkArmed = !_linkArmed;
    });
  }

  void _showHelp() => PuzzleHelp.show(
    context,
    puzzle: _puzzle,
    artwork: widget.artwork,
    progress: widget.helpProgress,
  );

  Widget _levelPin(AppLocalizations strings, double diameter, {Key? key}) =>
      StagePin(
        key: key,
        number: strings.puzzleIndex(widget.phaseNumber),
        label: strings.puzzleNumber(widget.phaseNumber),
        diameter: diameter,
        current: true,
      );

  Widget _navigation(
    AppLocalizations strings, {
    required Widget heading,
    required double plaqueTop,
    required double leadingBleed,
    required double trailingBleed,
  }) {
    final link = _visibleLink;
    final status = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: BoardStyle.headingStatusHeight,
      ),
      child: _headerStatus(strings, link),
    );
    final back = StoryEdgeControl(
      leading: true,
      bleed: leadingBleed,
      child: TrailButton(
        tooltip: strings.returnToPath,
        onPressed: _returnToPath,
        diameter: BoardStyle.controlSize - 6,
        icon: const Icon(Icons.route_outlined, size: 30),
      ),
    );
    final help = StoryEdgeControl(
      leading: false,
      bleed: trailingBleed,
      child: PuzzleHelpButton(onPressed: _showHelp, minimalist: false),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: BoardStyle.headerWidth),
        child: Column(
          children: [
            Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: plaqueTop),
                  child: back,
                ),
                Expanded(child: heading),
                Padding(
                  padding: EdgeInsets.only(top: plaqueTop),
                  child: help,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: status,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerStatus(AppLocalizations strings, TargetLink? link) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      children: [
        if (link != null)
          _headerTag(
            Text(
              strings.linkMovesRemaining(link.movesLeft),
              style: labelType.copyWith(color: blue),
            ),
          ),
        if (_deal.guide != null)
          _headerTag(
            Semantics(
              label: strings.guideStepProgress(
                _deal.moves + 1,
                _deal.guideLength,
              ),
              child: Wrap(
                spacing: 5,
                children: [
                  for (var i = 0; i < _deal.guideLength; i++)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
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
      ],
    ),
  );

  Widget _headerTag(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: paper,
      border: Border.all(color: const Color(0xFF99774D)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      child: child,
    ),
  );

  Widget _powerDeck(AppLocalizations strings) => PowerDeck(
    key: const Key('open-power-deck'),
    label: strings.powerDeck,
    powers: [
      DeckPower(
        key: const Key('arm-link'),
        command: strings.linkPower,
        symbol: const LinkSymbol(),
        card: TarotCardFace(
          key: const Key('deck-fool-card'),
          title: strings.foolChapter,
          illustration: widget.artwork.isMinimalist
              ? SvgPicture.asset(
                  AppAssets.foolCard,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                )
              : const DisplayCardArt(card: DisplayCard.fool),
        ),
        selected: _linkArmed,
        onSelected: _toggleLink,
      ),
    ],
  );

  double get _statusHeight => _puzzle.linkHand == null
      ? BoardStyle.compactStatusHeight
      : BoardStyle.statusHeight;

  Widget _statusRail(AppLocalizations strings) {
    final showDeck = _turn == null && _deal.linkAvailable;
    final height = _statusHeight;
    const moveGap = 6.0;
    const suitInset = 12.0;
    const deckGap =
        ScoringSuits.symbolGap -
        (BoardStyle.statusHeight - PowerDeck.faceWidth) / 2;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final movesWidth = math.min(width * .45, 88.0);
            final deckWidth = showDeck ? height + deckGap : 0.0;
            final suitsWidth = math.max(
              0.0,
              width - movesWidth - deckWidth - moveGap - 2 * suitInset,
            );
            return Row(
              children: [
                BoardReadout(
                  key: const Key('board-suits-background'),
                  minimalist: widget.artwork.isMinimalist,
                  padding: const EdgeInsets.symmetric(
                    horizontal: suitInset - 1,
                  ),
                  child: ScoringSuits(
                    artwork: widget.artwork,
                    suits: {
                      for (final entry in _puzzle.targets.entries)
                        if (!entry.value.isExact)
                          entry.value.suitAt(_displayProgress(entry.key)) ??
                              entry.value.requestSuits.last,
                    },
                    rankedCards: {
                      for (final target in _puzzle.targets.values)
                        if (target.isExact)
                          (
                            suit: target.suit,
                            rank: target.requirements.values.single,
                          ),
                    },
                    strings: strings,
                    size: 26,
                    maxWidth: suitsWidth,
                  ),
                ),
                if (showDeck) ...[
                  const SizedBox(width: deckGap),
                  SizedBox.square(
                    dimension: height,
                    child: _powerDeck(strings),
                  ),
                ],
                const SizedBox(width: moveGap),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: _movesCounter(strings),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _movesCounter(AppLocalizations strings) {
    final remaining = _deal.movesLeft;
    final urgent = remaining < 5;
    final minimalist = widget.artwork.isMinimalist;
    final color = urgent ? rust : (minimalist ? ink : const Color(0xFF51311F));
    return Semantics(
      label: strings.movesRemaining(remaining),
      excludeSemantics: true,
      child: BoardReadout(
        key: const Key('board-moves-background'),
        minimalist: minimalist,
        urgent: urgent,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          strings.puzzleIndex(remaining),
          style: boardCounterType(20, color: color),
          key: const Key('board-moves'),
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }

  Widget _tableau(
    AppLocalizations strings,
    double sceneHeight,
    double boardWidth, {
    required bool showResult,
  }) {
    return SizedBox(
      width: boardWidth + 2 * BoardStyle.trayInset,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _scene(boardWidth, sceneHeight),
          const SizedBox(height: BoardStyle.sceneGap),
          StoryPaper(
            key: const Key('puzzle-board-tray'),
            child: Padding(
              key: _trayAnchor,
              padding: const EdgeInsets.all(BoardStyle.trayInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _statusRail(strings),
                  _boardSurface(strings, boardWidth, showResult: showResult),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scene(double width, double sceneHeight) {
    return SizedBox(
      key: ValueKey(switch (_puzzle.scene) {
        PuzzleScene.ridge => 'fool-ridge',
        PuzzleScene.breadStall => 'bread-stall-scene',
        PuzzleScene.lampPath => 'lamp-path-scene',
        PuzzleScene.fishingLanding => 'fishing-landing-scene',
        PuzzleScene.nightFishing => 'night-fishing-scene',
        PuzzleScene.brokenRoad => 'broken-road-scene',
        PuzzleScene.landingLight => 'landing-light-scene',
        PuzzleScene.acrossTheWeir => 'weir-scene',
        PuzzleScene.farBank => 'far-bank-scene',
        final scene => '${scene.name}-scene',
      }),
      width: width,
      height: sceneHeight,
      child: widget.artwork.isMinimalist
          ? AnimatedBuilder(
              animation: _sceneFrames,
              builder: (context, child) => PuzzleIllustration(
                artwork: widget.artwork,
                puzzle: _puzzle,
                progress: {
                  for (final cell in _puzzle.targets.keys)
                    cell: _sceneProgress(cell),
                },
                motion: _deal.won && _reducedMotion ? 1.0 : _sceneMotion.value,
                lanternTravel: _lanternTravel,
                markerPositions: _markerPositions,
              ),
            )
          : SizedBox.expand(key: _artAnchor),
    );
  }

  Widget _boardSurface(
    AppLocalizations strings,
    double boardWidth, {
    required bool showResult,
  }) {
    final boardHeight = boardWidth / _size.aspectRatio;
    final pitch = boardWidth / _size.columns;
    final placements = boardTargetPlacements(context, strings, _puzzle, pitch);
    final guide = _demonstration;
    final lesson = _deal.guide;
    final faded = _deal.faded.entries.firstOrNull;
    final spilled = _deal.spilledCell;
    final hintCell = spilled ?? faded?.key;
    return SizedBox(
      width: boardWidth,
      height: boardHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: Listener(
              key: const Key('fool-grid'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) => _pointerDown(event, pitch),
              onPointerMove: (event) => _pointerMove(event, pitch),
              onPointerUp: (event) => _pointerUp(event, pitch),
              onPointerCancel: (event) {
                if (event.pointer == _activePointer) _cancel();
              },
              child: AnimatedBuilder(
                animation: Listenable.merge([_guideMotion, _fallMotion]),
                child: _accessibilityGrid(strings, pitch),
                builder: (context, child) {
                  final demonstration = _demonstration;
                  final cycle = demonstration == null
                      ? 1.0
                      : _guideCycle(demonstration);
                  return CustomPaint(
                    painter: TableauPainter(
                      board: _deal.board,
                      values: _deal.values,
                      powers: _deal.powers,
                      artwork: widget.artwork,
                      puzzle: _puzzle,
                      targetPlacements: placements,
                      progress: {
                        for (final cell in _puzzle.targets.keys)
                          cell: _puzzle.movingMarkers.isNotEmpty
                              ? _sceneProgress(cell)
                              : _fixtureProgress(cell),
                      },
                      markerPositions: _markerPositions,
                      fadeProgress: _fadeProgress,
                      fadedCells: _deal.faded.keys,
                      path: _path,
                      preview: _preview,
                      demonstration: demonstration,
                      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                      guideTime: (_guideMotion.value * cycle * 2) % cycle,
                      turn: _turn,
                      link: _visibleLink,
                      turnProgress: _fallMotion.value,
                      keyboardCell: _keyboardCell,
                      reducedMotion: _reducedMotion,
                      rejected: _rejected,
                    ),
                    child: child,
                  );
                },
              ),
            ),
          ),
          for (final cell in _puzzle.targets.keys)
            if (_puzzle.movingMarkers.containsKey(cell))
              AnimatedBuilder(
                animation: _fallMotion,
                builder: (context, child) => _targetOverlay(
                  strings,
                  cell,
                  pitch,
                  placements[cell]!,
                  position: _markerPosition(cell),
                ),
              )
            else
              _targetOverlay(strings, cell, pitch, placements[cell]!),
          if (guide != null && lesson != null && _path.isEmpty)
            Positioned.fill(
              child: GuideHint(
                pitch: pitch,
                placement: lesson.hint,
                explanation: _guideExplanation(strings, lesson.cue, guide),
              ),
            ),
          if (_turn == null &&
              hintCell != null &&
              _path.isEmpty &&
              !_showResult)
            Positioned.fill(
              child: GuideHint(
                pitch: pitch,
                placement: _targetHintPlacement(hintCell),
                explanation: spilled != null
                    ? strings.fillTogetherHint
                    : _fadingHint(strings, _puzzle.targets[hintCell]!),
              ),
            ),
          if (showResult) BlockSemantics(child: _result(strings)),
        ],
      ),
    );
  }

  int _previewPips(int cell) =>
      _preview?.delivery?.target == cell && !_puzzle.targets[cell]!.switchesSuit
      ? _preview!.gains[cell]!
      : 0;

  Widget _targetOverlay(
    AppLocalizations strings,
    int cell,
    double pitch,
    BoardTargetPlacement placement, {
    Offset? position,
  }) {
    final target = _puzzle.targets[cell]!;
    final progress = _displayProgress(cell);
    final pending = _previewPips(cell);
    final suit = target.suitAt(progress);
    final label = _size.cellLabel(cell);
    final visualProgress = _puzzle.movingMarkers.isEmpty
        ? _fixtureProgress(cell)
        : _sceneProgress(cell);
    final complete = visualProgress >= 1;
    final highlighted = !complete && _preview?.gains.containsKey(cell) == true;
    return Positioned(
      left: (position?.dx ?? _size.columnOf(cell)) * pitch,
      top: (position?.dy ?? _size.rowOf(cell)) * pitch,
      width: pitch,
      height: pitch,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Stack(
            children: [
              if (suit != null)
                Positioned.fromRect(
                  rect: targetCellRect(placement.suitBounds, pitch),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: highlighted ? Border.all(color: gold) : null,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: CustomPaint(
                      key: Key('target-suit-$label'),
                      painter: RankedPipsPainter(
                        widget.artwork,
                        suit,
                        target.rank,
                        opacity: complete ? .55 : 1,
                      ),
                    ),
                  ),
                ),
              Positioned.fromRect(
                rect: targetCellRect(placement.counterBounds, pitch),
                child: BoardTargetCounter(
                  key: Key('target-counter-$label'),
                  valueKey: Key('target-value-$label'),
                  value: strings.targetProgress(
                    progress + pending,
                    target.quota,
                  ),
                  previewing: pending > 0,
                  pitch: pitch,
                  placement: placement,
                  abstractStyle: widget.artwork.isMinimalist,
                  onWater: _puzzle.isWaterGap(cell),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fadingHint(AppLocalizations strings, PuzzleTarget target) =>
      strings.targetFadingHint(
        targetName(strings, target.label),
        targetAmount(strings, target.kind, target.fading),
      );

  HintPlacement _targetHintPlacement(int cell) {
    final row = _size.rowOf(cell);
    return row < _size.rows - 2
        ? (x: _size.columnOf(cell) + .5, y: row + 1.04, tail: HintTail.top)
        : (x: _size.columnOf(cell) + .5, y: row + .10, tail: HintTail.bottom);
  }

  Widget _accessibilityGrid(AppLocalizations strings, double pitch) {
    final turn = _turn;
    final board = turn?.before ?? _deal.board;
    final values = turn?.valuesBefore ?? _deal.values;
    final powers = turn?.powersBefore ?? _deal.powers;
    final labels = {
      Suit.wand: strings.wand,
      Suit.cup: strings.cup,
      Suit.sword: strings.sword,
      Suit.coin: strings.coin,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _demonstration == null
          ? strings.board
          : strings.labelWithDetail(strings.board, strings.gestureGuide),
      child: Stack(
        children: List.generate(_size.cellCount, (cell) {
          final occupied = (turn?.markersBefore ?? _deal.markerCells)
              .containsValue(cell);
          final blocked = _puzzle.masked.contains(cell) && !occupied;
          final suit = board[cell];
          final value = values[cell] ?? 1;
          final piece = switch (powers[cell]) {
            BoardPower.fool => strings.foolPowerPiece,
            BoardPower.cane => strings.canePowerPiece,
            null when suit == null => null,
            null when value == 1 && !_puzzle.showsRanks => labels[suit]!,
            null => rankedPieceName(strings, suit!, value),
          };
          return Positioned(
            left: _size.columnOf(cell) * pitch,
            top: _size.rowOf(cell) * pitch,
            width: pitch,
            height: pitch,
            child: Semantics(
              sortKey: OrdinalSortKey(cell.toDouble()),
              label: strings.labelWithDetail(
                _size.cellLabel(cell),
                blocked
                    ? (_puzzle.isWaterGap(cell)
                          ? strings.roadGap
                          : strings.wall)
                    : piece ?? _targetLabel(strings, cell),
              ),
              selected: blocked ? null : _path.contains(cell),
              onTap:
                  _acceptsInput &&
                      !blocked &&
                      (!_puzzle.isWaterGap(cell) ||
                          _deal.aimableMarkerCells().containsKey(cell))
                  ? () => _markCell(cell)
                  : null,
              customSemanticsActions: blocked || _path.isEmpty
                  ? null
                  : {
                      CustomSemanticsAction(label: strings.commit): _commit,
                      if (_puzzle.rankLimit != null && _path.length == 2)
                        CustomSemanticsAction(label: strings.helpRankUpTab):
                            _commitRankUp,
                      CustomSemanticsAction(label: strings.cancel): _cancel,
                    },
              child: const SizedBox.expand(),
            ),
          );
        }),
      ),
    );
  }

  String _targetLabel(AppLocalizations strings, int cell) {
    final markers = _turn?.markersBefore ?? _deal.markerCells;
    final key =
        markers.entries
            .where((entry) => entry.value == cell)
            .firstOrNull
            ?.key ??
        cell;
    final target = _puzzle.targets[key]!;
    final label = _puzzle.requestsCard(target)
        ? strings.labelWithDetail(
            targetName(strings, target.label),
            markerRequestLabel(
              strings,
              target,
              progress: _displayProgress(key),
            ),
          )
        : strings.namedTargetProgress(
            targetName(strings, target.label),
            strings.targetProgress(
              _displayProgress(key) + _previewPips(key),
              target.quota,
            ),
          );
    final loss = _turn == null ? _deal.faded[cell] : null;
    return [
      label,
      if (!_puzzle.requestsCard(target)) suitName(strings, target.suit),
      if (target.aimDirection case final direction?)
        aimDirectionName(strings, direction),
      if (loss != null)
        strings.targetLostProgress(targetAmount(strings, target.kind, loss)),
    ].reduce(strings.labelWithDetail);
  }

  String _lossProgress(AppLocalizations strings) {
    final nameTargets = _puzzle.targets.length > 1;
    return _puzzle.targets.entries
        .where((entry) => _deal.progressAt(entry.key) < entry.value.quota)
        .map((entry) {
          final progress = entry.value.isExact || entry.value.switchesSuit
              ? markerRequestLabel(
                  strings,
                  entry.value,
                  progress: _deal.progressAt(entry.key),
                )
              : strings.targetProgress(
                  _deal.progressAt(entry.key),
                  entry.value.quota,
                );
          return nameTargets
              ? strings.namedTargetProgress(
                  targetName(strings, entry.value.label),
                  progress,
                )
              : progress;
        })
        .join('\n');
  }

  Widget _winResult(AppLocalizations strings) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      if (widget.fragmentReward case final reward?)
        Semantics(
          container: true,
          label: strings.journeyFragmentFound,
          excludeSemantics: true,
          child: StoryPaper(
            key: const Key('fragment-reward-box'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                SizedBox(
                  width: 52,
                  height: 44,
                  child: CustomPaint(
                    painter: _FragmentRewardPainter(
                      widget.artwork,
                      reward,
                      source: CardEditionScope.of(context).journeyArt,
                    ),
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

  Widget _result(AppLocalizations strings) {
    final minimalist = widget.artwork.isMinimalist;
    final title = _deal.won
        ? puzzleWords(strings, _puzzle.textKey).title
        : strings.movesRemaining(0);
    final heading = minimalist
        ? Text(title, style: _minimalistObjectiveStyle)
        : StoryPlaque(
            title: title,
            titleSize: 25,
            leading: _levelPin(strings, 38),
          );
    return ColoredBox(
      color: const Color(0x55402A22),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: DialogPanel(
            header: _deal.won
                ? (minimalist ? null : heading)
                : Row(
                    spacing: 6,
                    children: [
                      Expanded(child: heading),
                      DialogCloseButton(onPressed: _returnToPath),
                    ],
                  ),
            content: _deal.won
                ? (widget.artwork.isMinimalist
                      ? _minimalistWinResult(strings)
                      : _winResult(strings))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (widget.artwork.isMinimalist)
                        Text(
                          _lossProgress(strings),
                          style: displayType(27),
                          textAlign: TextAlign.center,
                        )
                      else
                        StoryReadout(
                          child: Text(
                            _lossProgress(strings),
                            style: boardValueType(25),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      LifeStatus(
                        lives: widget.lives,
                        showDepletedLabel: true,
                        inDialog: true,
                      ),
                    ],
                  ),
            actions: [
              if (_deal.won)
                DialogAction(
                  label: strings.returnToPath,
                  onPressed: _returnToPath,
                )
              else
                ListenableBuilder(
                  listenable: widget.lives,
                  builder: (context, child) => widget.lives.remaining > 0
                      ? DialogAction(label: strings.retry, onPressed: _restart)
                      : DialogAction(
                          label: strings.returnToPath,
                          onPressed: _returnToPath,
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FragmentRewardPainter extends CustomPainter {
  _FragmentRewardPainter(
    this.artwork,
    this.fragment, {
    this.source = Art.foolJourney,
  }) : shape = fragment.path;

  final Artwork artwork;
  final FoolFragment fragment;
  final Path shape;
  final Art source;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = shape.getBounds();
    final scale = math.min(
      (size.width - 6) / bounds.width,
      (size.height - 6) / bounds.height,
    );
    final origin = size.center(Offset.zero) - bounds.center * scale;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
    canvas.drawPath(
      shape.shift(Offset(1 / scale, 2 / scale)),
      Paint()..color = ink,
    );
    paintFoolFragment(canvas, artwork, shape, source: source);
    canvas.drawPath(
      shape,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2 / scale,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FragmentRewardPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      fragment != oldDelegate.fragment ||
      source != oldDelegate.source;
}
