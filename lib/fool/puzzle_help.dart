import 'package:material_ui/material_ui.dart';

import '../artwork.dart';
import '../dialogs.dart';
import '../illustrated_chrome.dart';
import '../l10n/generated/app_localizations.dart';
import '../visuals.dart';
import 'help_progress.dart';
import 'puzzle_definition.dart';
import 'puzzle_presentation.dart';
import 'stroke.dart';
import 'tableau_art.dart';

enum _HelpTopic { trace, aim, shapes, links }

class PuzzleHelpButton extends StatelessWidget {
  const PuzzleHelpButton({
    required this.onPressed,
    required this.minimalist,
    super.key,
  });

  final VoidCallback onPressed;
  final bool minimalist;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.howToPlay,
    onPressed: onPressed,
    style: minimalist
        ? null
        : IconButton.styleFrom(
            fixedSize: const Size.square(BoardStyle.controlSize),
            padding: EdgeInsets.zero,
          ),
    icon: minimalist
        ? const Icon(Icons.help_outline_rounded)
        : const StoryCards(help: true, scale: 1.28),
  );
}

class PuzzleHelp extends StatefulWidget {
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

  @override
  State<PuzzleHelp> createState() => _PuzzleHelpState();
}

class _PuzzleHelpState extends State<PuzzleHelp> {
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

  final _body = GlobalKey();
  var _topic = _HelpTopic.trace;

  PuzzleDefinition get _puzzle => widget.puzzle;
  bool _knows(HelpMechanic mechanic) => widget.revealed.contains(mechanic);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final topics = [
      _HelpTopic.trace,
      if (_knows(HelpMechanic.aim)) _HelpTopic.aim,
      if (_knows(HelpMechanic.square) ||
          _knows(HelpMechanic.rectangle) ||
          _knows(HelpMechanic.diamond))
        _HelpTopic.shapes,
      if (_knows(HelpMechanic.links)) _HelpTopic.links,
    ];
    final minimalist = widget.artwork.isMinimalist;

    return DefaultTabController(
      length: topics.length,
      child: PaperDialog(
        title: strings.howToPlay,
        pinHeader: true,
        bodyHeight: 300,
        headerExtra: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 10),
          labelStyle: minimalist ? labelType : boardValueType(15),
          labelColor: ink,
          unselectedLabelColor: mutedInk,
          dividerColor: rule,
          indicator: const BoxDecoration(
            color: parchment,
            border: Border(bottom: BorderSide(color: rust, width: 2)),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          onTap: (index) {
            final bodyContext = _body.currentContext;
            if (bodyContext != null) {
              Scrollable.maybeOf(bodyContext)?.position.jumpTo(0);
            }
            setState(() => _topic = topics[index]);
          },
          tabs: [
            for (final topic in topics)
              Tab(
                text: switch (topic) {
                  _HelpTopic.trace => strings.helpTraceTab,
                  _HelpTopic.aim => strings.helpAimTab,
                  _HelpTopic.shapes => strings.helpShapesTab,
                  _HelpTopic.links => strings.linkPower,
                },
              ),
          ],
        ),
        content: KeyedSubtree(
          key: _body,
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            child: switch (_topic) {
              _HelpTopic.trace => _trace(strings),
              _HelpTopic.aim => _aim(strings),
              _HelpTopic.shapes => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (_knows(HelpMechanic.square) ||
                      _knows(HelpMechanic.rectangle))
                    _shapes(strings),
                  if (_knows(HelpMechanic.diamond)) _diamonds(strings),
                ],
              ),
              _HelpTopic.links => _links(strings),
            },
          ),
        ),
      ),
    );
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
        strings.helpTraceBody,
        if (_knows(HelpMechanic.refill)) strings.helpRefillBody,
        if (_knows(HelpMechanic.blockers)) strings.helpBlockersBody,
        strings.helpMovesBody,
      ],
    );
  }

  Widget _aim(AppLocalizations strings) {
    final target = _puzzle.targets.values.firstWhere(
      (target) => target.aimDirection != null,
      orElse: () => _puzzle.targets.values.first,
    );
    final direction = target.aimDirection ?? BoardDirection.east;
    int cellAtStep(int step) =>
        _wideBoard.cellAt(2 + direction.dx * step, 1 + direction.dy * step)!;
    final goal = cellAtStep(1);
    final route = [cellAtStep(-1), cellAtStep(0)];
    final suit = suitName(strings, target.suit);
    return _lesson(
      _diagram(
        strings.helpAimDiagram(suit),
        _wideBoard,
        _pieces(_wideBoard, target.suit, route.toSet(), skip: {goal}),
        route,
        targets: {goal: target},
        gains: {goal: '+${strings.puzzleIndex(route.length)}'},
      ),
      [
        strings.helpAimBody(suit),
        if (_puzzle.movingMarkers.length > 1) strings.helpSharedBerthBody,
        if (_knows(HelpMechanic.directional) && target.aimDirection != null)
          strings.helpDirectionBody,
        if (_knows(HelpMechanic.fading) &&
            _puzzle.targets.values.any((target) => target.fading > 0))
          strings.helpFadeBody,
      ],
    );
  }

  Widget _shapes(AppLocalizations strings) {
    final rectangle = _knows(HelpMechanic.rectangle);
    final areaScoring = _knows(HelpMechanic.areaScoring);
    final wildCorners = _knows(HelpMechanic.wildCorners);
    final right = rectangle ? 3 : 2;
    final bottomRight = 10 + right;
    final route = [0, right, bottomRight, 10, 0];
    final matching = {0, right, 10, if (!wildCorners) bottomRight};
    final targets = {
      if (areaScoring) 6: _marker,
      if (wildCorners) bottomRight: _inlet,
    };
    final rules = _puzzle.rules;
    final points =
        matching.length * rules.cornerProgressPerPiece + rules.shapeProgress;
    return _lesson(
      _diagram(
        rectangle ? strings.helpRectangleDiagram : strings.helpSquareDiagram,
        _wideBoard,
        _pieces(_wideBoard, Suit.wand, matching, skip: targets.keys.toSet()),
        route,
        targets: targets,
        gains: {if (areaScoring) 6: '+${strings.puzzleIndex(points)}'},
      ),
      [
        rectangle ? strings.helpRectangleBody : strings.helpSquareBody,
        if (wildCorners) strings.helpWildCornersBody,
        if (areaScoring)
          strings.helpAreaProgressBody(
            rules.cornerProgressPerPiece,
            rules.shapeProgress,
          ),
      ],
    );
  }

  Widget _diamonds(AppLocalizations strings) {
    const path = [2, 8, 12, 6, 2];
    final points =
        4 * _puzzle.rules.cornerProgressPerPiece + _puzzle.rules.shapeProgress;
    return _lesson(
      _diagram(
        strings.helpDiamondDiagram,
        _wideBoard,
        _pieces(_wideBoard, Suit.wand, {0, ...path}, skip: {7}),
        path,
        targets: const {7: _marker},
        gains: {7: '+${strings.puzzleIndex(points)}'},
      ),
      [
        strings.helpDiamondBody,
        strings.helpDiamondScore(_puzzle.rules.shapeProgress),
      ],
    );
  }

  Widget _links(AppLocalizations strings) {
    const targets = {1: _marker, 11: _inlet};
    final linkedAim = _knows(HelpMechanic.linkedAim);
    final two = '+${strings.puzzleIndex(2)}';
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
        strings.helpLinkAimDiagram,
        _linkBoard,
        _pieces(_linkBoard, Suit.wand, {5, 9}, skip: targets.keys.toSet()),
        const [9, 5],
        targets: targets,
        gains: {1: two, 11: two},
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
        if (linkedAim) strings.helpLinkedHitBody,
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
          child: CustomPaint(
            painter: HelpBoardPainter(
              artwork: widget.artwork,
              board: board,
              pieces: pieces,
              path: path,
              targets: targets,
              gains: gains,
              linked: linked,
              skipped: skipped,
            ),
          ),
        ),
      ),
    ),
  );
}
