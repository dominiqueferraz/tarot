import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import 'mechanic_pages.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'help_progress.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'stroke.dart';
import 'tableau_art.dart';

class PuzzleHelpButton extends StatelessWidget {
  const PuzzleHelpButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.howToPlay,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(BoardStyle.controlSize),
      padding: EdgeInsets.zero,
    ),
    icon: const StoryCards(help: true, scale: 1.28),
  );
}

class PuzzleHelp extends StatelessWidget {
  const PuzzleHelp({
    required this.puzzle,
    required this.artwork,
    required this.revealed,
    super.key,
  });

  final PuzzleDefinition puzzle;
  final Artwork artwork;
  final Set<HelpMechanic> revealed;

  static Future<void> show(
    BuildContext context, {
    required PuzzleDefinition puzzle,
    required Artwork artwork,
    required HelpProgress progress,
  }) => showDialog<void>(
    context: context,
    builder: (context) => PuzzleHelp(
      puzzle: puzzle,
      artwork: artwork,
      revealed: progress.revealed,
    ),
  );

  static const _wideBoard = BoardSize(5, 3);
  static const _linkBoard = BoardSize(4, 3);
  static const _marker = PuzzleTarget(
    Suit.wand,
    12,
    0,
    TargetLabel.trailMarker,
    TargetKind.marker,
  );
  static const _inlet = PuzzleTarget(
    Suit.cup,
    12,
    0,
    TargetLabel.drawbridgeInlet,
    TargetKind.inlet,
  );

  PuzzleDefinition get _puzzle => puzzle;
  int? get _limit => puzzle.rankLimit;
  bool _knows(HelpMechanic mechanic) => revealed.contains(mechanic);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final sections = <(String, Widget)>[
      (strings.helpTraceTab, _trace(strings)),
      if (_knows(HelpMechanic.aim)) (strings.helpAimTab, _aim(strings)),
      if (_knows(HelpMechanic.square) || _knows(HelpMechanic.rectangle))
        (strings.helpShapesTab, _shapes(strings)),
      if (_limit == null && _knows(HelpMechanic.exactSquare))
        (strings.helpMixedSquaresTitle, _mixedSquare(strings)),
      if (_knows(HelpMechanic.diamond))
        (strings.helpDiamondsTitle, _diamonds(strings)),
      if (_knows(HelpMechanic.merge))
        (
          _limit == null ? strings.helpMergeTab : strings.helpRankUpTab,
          _merge(strings),
        ),
      if (_knows(HelpMechanic.links)) (strings.linkPower, _links(strings)),
    ];
    return MechanicPages(sections);
  }

  Widget _trace(AppLocalizations strings) {
    const route = [10, 11, 6, 7];
    return _lesson(
      _diagram(
        strings.helpTraceDiagram,
        _wideBoard,
        _pieces(_wideBoard, Suit.wand, route.toSet()),
        route,
      ),
      [
        _limit == null ? strings.helpTraceBody : strings.helpRankedTraceBody,
        if (_puzzle.pivots) strings.guidePivot,
        if (_knows(HelpMechanic.fool)) strings.helpFoolPower,
        if (_knows(HelpMechanic.cane)) strings.guideCanePower,
        if (_knows(HelpMechanic.refill)) strings.helpRefillBody,
        if (_knows(HelpMechanic.blockers)) strings.helpBlockersBody,
        strings.helpMovesBody,
      ],
    );
  }

  Widget _aim(AppLocalizations strings) {
    final target = _puzzle.targets.values.firstWhere(
      (target) => target.aimDirection != null && !target.switchesSuit,
      orElse: () => _puzzle.targets.values.firstWhere(
        (target) => !target.isExact && !target.switchesSuit,
        orElse: () => _marker,
      ),
    );
    final direction = target.aimDirection ?? BoardDirection.east;
    int cellAtStep(int step) =>
        _wideBoard.cellAt(2 + direction.dx * step, 1 + direction.dy * step)!;
    final goal = cellAtStep(1);
    final route = [cellAtStep(-1), cellAtStep(0)];
    final suit = suitName(strings, target.suit);
    return _lesson(
      _diagram(
        _limit == null
            ? strings.helpAimDiagram(suit)
            : strings.helpDeliverDiagram(suit),
        _wideBoard,
        _pieces(_wideBoard, target.suit, route.toSet(), skip: {goal}),
        _limit == null ? route : [...route, goal],
        targets: {goal: target},
        ranks: {if (target.rank > 1 && _limit == null) route.last: target.rank},
        gains: {
          goal:
              '+${strings.puzzleIndex(_puzzle.groupsTraces ? 1 : route.length)}',
        },
      ),
      [
        if (_limit != null) ...[
          strings.helpDeliverBody,
          strings.helpJumpBody,
          if (_knows(HelpMechanic.exactAim)) strings.helpSuitRequestBody,
          if (_puzzle.markerPowers) ...[
            strings.guideKindle,
            strings.guideFlow,
            strings.guideCut,
            strings.guideWeigh,
          ],
        ] else if (_puzzle.groupsTraces)
          strings.helpExactAim
        else
          strings.helpAimBody(suit),
        if (_puzzle.movingMarkers.length > 1)
          strings.helpSharedBerthBody
        else if (_puzzle.targets.values.any(
          (target) => target.kind == TargetKind.skiff,
        ))
          strings.helpSkiffBerths
        else if (_limit != null && _puzzle.movingMarkers.isNotEmpty)
          strings.helpMovingTargets,
        if (_knows(HelpMechanic.directional) && target.aimDirection != null)
          strings.helpDirectionBody,
        if (_knows(HelpMechanic.fading) &&
            _puzzle.targets.values.any((target) => target.fading > 0))
          strings.helpFadeBody,
      ],
    );
  }

  Widget _merge(AppLocalizations strings) => _lesson(
    Row(
      spacing: 8,
      children: [
        Expanded(
          child: _diagram(
            _limit == null
                ? strings.helpMergeBody
                : strings.helpRankUpBody(_limit!),
            const BoardSize(2, 1),
            const {0: Suit.coin, 1: Suit.coin},
            const [0, 1],
          ),
        ),
        const Icon(Icons.arrow_forward_rounded, size: 20, color: ink),
        Expanded(
          child: _diagram(
            rankedPieceName(strings, Suit.coin, 2),
            const BoardSize(2, 1),
            const {0: Suit.cup, 1: Suit.coin},
            const [],
            ranks: const {1: 2},
          ),
        ),
      ],
    ),
    [
      _limit == null ? strings.helpMergeBody : strings.helpRankUpBody(_limit!),
      if (_knows(HelpMechanic.exactAim))
        _limit == null ? strings.helpExactAim : strings.helpSuitRequestBody,
      if (_knows(HelpMechanic.exactSquare)) strings.helpExactSquare,
    ],
  );

  Widget _shapes(AppLocalizations strings) {
    final rectangle = _knows(HelpMechanic.rectangle);
    final areaScoring = _limit == null && _knows(HelpMechanic.areaScoring);
    final wildCorners = _limit == null && _knows(HelpMechanic.wildCorners);
    final shapeDiagram = rectangle
        ? strings.helpRectangleDiagram
        : strings.helpSquareDiagram;
    final right = rectangle ? 3 : 2;
    final bottomRight = 10 + right;
    final route = [0, right, bottomRight, 10, 0];
    final matching = {0, right, 10, if (!wildCorners) bottomRight};
    final targets = {
      if (areaScoring) 6: _marker,
      if (wildCorners) bottomRight: _inlet,
    };
    final rules = _puzzle.rules;
    final points = _limit != null
        ? 0
        : _puzzle.groupsTraces
        ? matching.length
        : matching.length * rules.cornerProgressPerPiece + rules.shapeProgress;
    return _lesson(
      _diagram(
        wildCorners ? strings.helpWildCornersDiagram : shapeDiagram,
        _wideBoard,
        {
          ..._pieces(
            _wideBoard,
            Suit.wand,
            matching,
            skip: targets.keys.toSet(),
          ),
          if (_limit != null) ...{
            right: Suit.cup,
            bottomRight: Suit.sword,
            10: Suit.coin,
          },
        },
        route,
        targets: targets,
        ranks: _limit == null ? const {} : {right: 2, bottomRight: 3, 10: 2},
        gains: {if (areaScoring) 6: '+${strings.puzzleIndex(points)}'},
      ),
      [
        if (_limit != null)
          strings.helpCornersBody
        else
          rectangle ? strings.helpRectangleBody : strings.helpSquareBody,
        if (wildCorners) strings.helpWildCornersBody,
        if (areaScoring && _puzzle.groupsTraces)
          strings.helpCardAreaProgress
        else if (areaScoring)
          strings.helpAreaProgressBody(
            rules.cornerProgressPerPiece,
            rules.shapeProgress,
          ),
      ],
    );
  }

  Widget _mixedSquare(AppLocalizations strings) {
    const pan = PuzzleTarget(
      Suit.coin,
      1,
      0,
      TargetLabel.paymentPan,
      TargetKind.pan,
      requirements: {Suit.coin: 2},
    );
    return _lesson(
      _diagram(
        strings.helpMixedSquareDiagram,
        const BoardSize(3, 3),
        const {
          1: Suit.coin,
          2: Suit.wand,
          3: Suit.cup,
          5: Suit.wand,
          6: Suit.sword,
          7: Suit.coin,
          8: Suit.cup,
        },
        const [0, 2, 8, 6, 0],
        targets: const {0: _marker, 4: pan},
        ranks: const {1: 2},
        delivered: const {4},
      ),
      [strings.helpMixedSquareBody, strings.helpExactSquare],
    );
  }

  Widget _diamonds(AppLocalizations strings) {
    const path = [2, 8, 12, 6, 2];
    const marker = PuzzleTarget(
      Suit.wand,
      1,
      0,
      TargetLabel.trailMarker,
      TargetKind.marker,
      requirements: {Suit.wand: 2},
    );
    if (_limit != null) {
      return _lesson(
        _diagram(
          strings.helpMarkDiamondDiagram,
          _wideBoard,
          _pieces(_wideBoard, Suit.wand, {0, ...path}),
          path,
          ranks: const {0: 2, 8: 2, 12: 3, 6: 2},
        ),
        [strings.guideMarkDiamond, strings.helpCornersTips],
      );
    }
    return _lesson(
      _diagram(
        strings.helpDiamondDiagram,
        _wideBoard,
        _pieces(_wideBoard, Suit.wand, {0, ...path}, skip: {7}),
        path,
        targets: const {7: marker},
        ranks: const {0: 2, 6: 2},
        delivered: const {7},
      ),
      [
        strings.helpDiamondBody,
        if (_puzzle.groupsTraces)
          strings.helpCardAreaProgress
        else
          strings.helpDiamondScore(_puzzle.rules.shapeProgress),
      ],
    );
  }

  Widget _links(AppLocalizations strings) {
    const targets = {1: _marker, 11: _inlet};
    final linkedAim = _knows(HelpMechanic.linkedAim);
    final grouped = _puzzle.groupsTraces;
    final points = '+${strings.puzzleIndex(grouped ? 1 : 2)}';
    final create = _linkStep(
      strings.helpLinkSquare,
      _diagram(
        strings.helpLinkSquareDiagram,
        _linkBoard,
        _pieces(_linkBoard, Suit.wand, {3, 9}, skip: targets.keys.toSet()),
        const [1, 3, 11, 9, 1],
        targets: targets,
      ),
    );
    final score = _linkStep(
      strings.helpLinkAim,
      _diagram(
        grouped ? strings.helpLinkedCardBody : strings.helpLinkAimDiagram,
        _linkBoard,
        _pieces(_linkBoard, Suit.wand, {5, 9}, skip: targets.keys.toSet()),
        const [9, 5],
        targets: targets,
        gains: {1: points, if (!grouped) 11: points},
        linked: const [1, 11],
      ),
    );
    return _lesson(
      linkedAim
          ? LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 236) {
                  return Column(spacing: 10, children: [create, score]);
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Expanded(child: create),
                    Expanded(child: score),
                  ],
                );
              },
            )
          : create,
      [
        strings.helpLinkBody,
        strings.linkUsesPerAttempt,
        if (linkedAim)
          grouped ? strings.helpLinkedCardBody : strings.helpLinkedHitBody,
        if (_knows(HelpMechanic.together) && _puzzle.fillTogether)
          strings.helpTogetherBody,
      ],
    );
  }

  Map<int, Suit> _pieces(
    BoardSize board,
    Suit suit,
    Set<int> matching, {
    Set<int> skip = const {},
  }) {
    final otherSuits = Suit.values.where((other) => other != suit).toList();
    return {
      for (var cell = 0; cell < board.cellCount; cell++)
        if (!skip.contains(cell))
          cell: matching.contains(cell)
              ? suit
              : otherSuits[(board.rowOf(cell) + cell) % otherSuits.length],
    };
  }

  Widget _lesson(Widget illustration, List<String> captions) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 9,
    children: [illustration, for (final caption in captions) Text(caption)],
  );

  Widget _linkStep(String heading, Widget diagram) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 5,
    children: [
      Text(heading, style: boardValueType(15)),
      diagram,
    ],
  );

  Widget _diagram(
    String label,
    BoardSize board,
    Map<int, Suit> pieces,
    List<int> path, {
    Map<int, PuzzleTarget> targets = const {},
    Map<int, String> gains = const {},
    Map<int, int> ranks = const {},
    Set<int> delivered = const {},
    List<int> linked = const [],
    int? skipped,
  }) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Semantics(
        image: true,
        label: label,
        child: AspectRatio(
          aspectRatio: board.aspectRatio,
          child: Builder(
            builder: (context) {
              final time = LessonMotion.of(context);
              final reach = ((time - .08) / .40).clamp(0.0, 1.0);
              final visible = path
                  .take(
                    path.isEmpty ? 0 : 1 + ((path.length - 1) * reach).floor(),
                  )
                  .toList();
              return CustomPaint(
                painter: HelpBoardPainter(
                  artwork: artwork,
                  board: board,
                  pieces: path.isEmpty && ranks.isNotEmpty && time < .48
                      ? const {}
                      : pieces,
                  path: visible,
                  targets: targets,
                  gains: time >= .48 ? gains : const {},
                  ranks: ranks,
                  delivered: time >= .48 ? delivered : const {},
                  linked: linked,
                  skipped: skipped,
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
