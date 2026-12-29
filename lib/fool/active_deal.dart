import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../diagnostics/board_metrics.dart';
import '../diagnostics/playthrough_log.dart';
import 'arcana_reserve.dart';
import 'campaign_pace.dart';
import 'campaign_progress.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';

class ActiveDeal {
  static const _currentBoardVersion = PuzzleCatalog.boardVersion;

  ActiveDeal(this.puzzle, this.save, {this.refillRandom, this.history})
    : _legacyPowerMoves = 0,
      _boardVersion = _currentBoardVersion {
    _startElements();
  }

  ActiveDeal.fromReplay(
    this.puzzle,
    this.save,
    this.elements,
    List<Object> actions, {
    required this.refillRandom,
    required this.history,
    int version = _currentBoardVersion,
    int powerMoves = 0,
    this._adaptiveTargets = true,
    this._resumeId,
    List<String>? balance,
  }) : _boardVersion = version,
       _legacyPowerMoves = powerMoves,
       _savedBalance = balance {
    _actions.addAll(actions);
  }

  final CampaignPace? history;
  final Random? refillRandom;

  bool _adaptiveTargets = true;

  void _startElements() {
    _boardVersion = _currentBoardVersion;
    _adaptiveTargets = true;
    final random = refillRandom;
    final seed = random == null
        ? null
        : puzzle.elements.chooseRefillSeed(random);
    _legacyPowerMoves = 0;
    final pace = history?.paceFor(puzzle) ?? RefillPace.standard;
    elements = ElementDeal(
      pace.targets(puzzle),
      refillSeed: seed,
      pace: pace,
      practicedShapes: history?.practicedShapes ?? false,
    );
  }

  int _boardVersion;
  int _legacyPowerMoves;
  final PuzzleDefinition puzzle;
  final Future<void> Function(String?)? save;
  late ElementDeal elements;
  final _actions = <Object>[];
  Future<void> pending = Future.value();
  PlaythroughLog? _log;
  Playthrough? _playthrough;
  String? _resumeId;
  bool _locked = false;
  bool _previouslyCleared = false;
  ArcanaReserve? _reserve;
  List<String>? _savedBalance;

  void beginReserve(ArcanaReserve reserve) {
    _reserve = reserve;
    reserve.beginDeal(resumed: _savedBalance);
    _savedBalance = null;
  }

  Future<void> recordWith(
    PlaythroughLog log, {
    required bool resumed,
    required bool locked,
    required bool previouslyCleared,
    ArcanaReserve? reserve,
  }) async {
    _log = log;
    _locked = locked;
    _previouslyCleared = previouslyCleared;
    if (reserve != null) beginReserve(reserve);
    if (resumed && _resumeId != null) {
      _playthrough = await log.resume(
        _resumeId!,
        jsonEncode(_checkpoint),
        _diagnosticState(),
      );
      if (_playthrough != null) return;
    }
    _startRecording(
      resumed
          ? 'resume'
          : previouslyCleared
          ? 'replay'
          : 'start',
    );
  }

  void _startRecording(String entry) {
    final log = _log;
    if (log == null) return;
    final deal = elements;
    final board = deal.puzzle;
    _playthrough = log.begin(
      entry: entry,
      checkpoint: jsonEncode(_checkpoint),
      level: {
        'id': board.id,
        'columns': board.size.columns,
        'rows': board.size.rows,
        'difficulty': board.difficulty.name,
        'moveLimit': board.limit,
        'par': board.par,
        'twoStarMoves': board.twoStarMoves,
        'boardVersion': _boardVersion,
        'locked': _locked,
        'previouslyCleared': _previouslyCleared,
        'masked': board.masked.map(board.size.cellLabel).toList(),
        'layoutSeed': deal.level.seed,
        'refillSeed': deal.refillSeed,
        'refillPace': deal.pace.name,
        'practicedShapes': deal.practicedShapes,
        'legacyPace': deal.legacyPace,
        'legacyPowerMoves': _legacyPowerMoves,
        'legacyShapeMoves': deal.legacyShapeMoves,
        'legacySaltMoves': deal.legacySaltMoves,
        'legacySquareMoves': deal.legacySquareMoves,
        'legacySparkMoves': deal.legacySparkMoves,
        'legacyStoneMoves': deal.legacyStoneMoves,
        'legacyFireMoves': deal.legacyFireMoves,
        'legacyDiamondMoves': deal.legacyDiamondMoves,
        'legacyFollowUpMoves': deal.legacyFollowUpMoves,
        'goals': {
          for (final goal in deal.level.goals.entries)
            goal.key.name: goal.value,
        },
      },
      state: _diagnosticState(),
    );
  }

  PlaythroughState _diagnosticState() {
    final deal = elements;
    final reserve = _reserve;
    return {
      'moves': deal.moves,
      'stars': deal.stars,
      'progress': {
        for (final goal in deal.level.goals.keys)
          goal.name: deal.progress[goal] ?? 0,
      },
      'board': [for (final tile in deal.board) tile.name],
      if (deal.quarterTurns != 0) ...{
        'quarterTurns': deal.quarterTurns,
        'columns': deal.size.columns,
        'rows': deal.size.rows,
        'masked': deal.masked.map(deal.size.cellLabel).toList(),
      },
      if (deal.facing.isNotEmpty)
        'facing': {
          for (final e in deal.facing.entries)
            deal.size.cellLabel(e.key): e.value,
        },
      if (deal.animalCell case final cell?)
        deal.animal!.name: deal.size.cellLabel(cell),
      'arrivals': deal.arrivals,
      'walls': {
        for (var cell = 0; cell < deal.board.length; cell++)
          if (deal.wallStrengthAt(cell) > 0)
            deal.size.cellLabel(cell): deal.wallStrengthAt(cell),
      },
      if (deal.stains.isNotEmpty)
        'ink': deal.stains.map(deal.size.cellLabel).toList(),
      if (deal.vines.isNotEmpty)
        'vines': deal.vines.map(deal.size.cellLabel).toList(),
      if (deal.fences.isNotEmpty)
        'fences': [
          for (final (a, b) in deal.fences)
            [deal.size.cellLabel(a), deal.size.cellLabel(b)],
        ],
      'presses': deal.presses.map(deal.size.cellLabel).toList(),
      if (reserve != null)
        'reserve': {
          'charge': reserve.chance,
          'cards': {
            for (final card in ArcanaReserve.cards)
              card.name: reserve.count(card),
          },
        },
    };
  }

  bool get recording => _playthrough != null;
  BoardMetrics? get metrics => _playthrough?.metrics;

  void cancelTouch(List<int> path, String reason, Map<String, Object> touch) {
    _playthrough?.event(
      'cancelled',
      details: {'path': _labels(path), 'reason': reason, 'touch': touch},
    );
  }

  void reject(
    List<int> path, {
    required bool guideMismatch,
    Map<String, Object>? touch,
    Map<String, Object>? timing,
  }) {
    if (path.isEmpty) return;
    _playthrough?.event(
      'rejected',
      details: {
        'path': _labels(path),
        'touch': ?touch,
        'timing': ?timing,
        'reason': guideMismatch ? 'guideMismatch' : 'invalid',
      },
    );
  }

  void leaveRecording() {
    _playthrough?.event('leave', outcome: 'left');
    _playthrough?.detach();
  }

  List<String> _labels(List<int> path) =>
      path.map(elements.size.cellLabel).toList();

  static bool isCurrentCheckpoint(String source) {
    try {
      final decoded = jsonDecode(source);
      final data = decoded is Map ? decoded['deal'] : decoded;
      return switch (data) {
        [15 || 18, _, _, _, _currentBoardVersion, ...] => true,
        _ => false,
      };
    } on FormatException {
      return false;
    }
  }

  static ActiveDeal? restore(
    String source,
    PuzzleCatalog catalog,
    int unlocked,
    Future<void> Function(String?)? save, {
    Map<String, int> savedStars = const {},
    bool allowLockedLevels = false,
    Random? refillRandom,
    CampaignPace? history,
  }) {
    try {
      final decoded = jsonDecode(source);
      final data = decoded is Map ? decoded['deal'] : decoded;
      if (data case [
        15 || 18,
        String id,
        List actions,
        int? seed,
        _currentBoardVersion,
        0,
        0,
        0,
        0,
        0,
        String paceName,
        0,
        0,
        0,
        bool practiced,
        ...final tail,
      ]) {
        if (seed != null && (seed < 0 || seed >= 0x100000000)) return null;
        if (data.first == 18
            ? tail.length != 1 || tail.first != 0
            : tail.isNotEmpty) {
          return null;
        }
        final pace = RefillPace.values.asNameMap()[paceName];
        final phase = catalog.puzzles.indexWhere((p) => p.id == id);
        final progress = CampaignProgress(catalog, unlocked, savedStars);
        if (pace == null ||
            phase < 0 ||
            !allowLockedLevels && !progress.unlocked(phase)) {
          return null;
        }
        final puzzle = catalog.puzzles[phase];
        final elements = ElementDeal(
          pace.targets(puzzle),
          pace: pace,
          practicedShapes: practiced,
          refillSeed: seed,
        );
        final active = ActiveDeal.fromReplay(
          puzzle,
          save,
          elements,
          const [],
          refillRandom: refillRandom,
          history: progress.cleared(phase) ? null : history,
          resumeId: decoded is Map && decoded['playthrough'] is String
              ? decoded['playthrough']
              : null,
          balance: decoded is Map && decoded['balance'] is List
              ? (decoded['balance'] as List).whereType<String>().toList()
              : null,
        );
        for (final action in actions) {
          if (!active._replay(action)) return null;
          active._actions.add(action);
        }
        return active;
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  bool _replay(Object? action) {
    final deal = elements;
    if (action case [String name, int cell]) {
      if (!deal.canPlaceArcana(cell)) return false;
      final card = ArcanaReserve.cards.where((c) => c.name == name).firstOrNull;
      if (card == null) return false;
      deal.board[cell] = card;
      return true;
    }
    if (action case [List cells, bool link, bool rank]) {
      final length = deal.board.length;
      if (cells.isEmpty ||
          cells.any((i) => i is! int || i < 0 || i >= length)) {
        return false;
      }
      final path = cells.cast<int>();
      return !link &&
          !rank &&
          deal.play(path, landingVersion: _boardVersion) &&
          !deal.finished;
    }
    return false;
  }

  void move(
    List<int> path, {
    String? kind,
    bool guided = false,
    int? waves,
    Map<String, Object>? touch,
    Map<String, Object>? timing,
  }) {
    final finished = elements.finished;
    final won = elements.won;
    _actions.add([path, false, false]);
    final lionTurn =
        elements.animal == Companion.lion &&
        path.length >= 5 &&
        path.last == path[path.length - 2];
    final revolution = BoardTurn.isChoice(path) || lionTurn;
    final size = elements.size;
    final before = revolution ? BoardSize(size.rows, size.columns) : size;
    _playthrough?.event(
      'move',
      details: {
        'path': path.map(before.cellLabel).toList(),
        if (revolution)
          'clockwise': lionTurn
              ? path[path.length - 3] != path.last
              : path.length == 2,
        'kind': revolution ? ElementMove.revolution.name : kind ?? 'trace',
        'guided': guided,
        'waves': ?waves,
        'touch': ?touch,
        'timing': ?timing,
      },
      state: _diagnosticState(),
      checkpoint: jsonEncode(_checkpoint),
      outcome: finished ? (won ? 'won' : 'lost') : null,
    );
    if (finished) {
      history?.record(
        elements.puzzle,
        elements.moves,
        won: won,
        outstanding: elements.outstanding,
        combinations: elements.combinations,
      );
      _reserve?.endDeal(won: won);
      _write(null);
    } else {
      checkpoint();
    }
  }

  void place(ElementTile card, int cell) {
    _actions.add([card.name, cell]);
    _playthrough?.event(
      'reserve',
      details: {'card': card.name, 'cell': elements.size.cellLabel(cell)},
      state: _diagnosticState(),
      checkpoint: jsonEncode(_checkpoint),
    );
    checkpoint();
  }

  void restart() {
    _playthrough?.detach();
    _playthrough = null;
    _resumeId = null;
    _reserve?.beginDeal();
    _startElements();
    _actions.clear();
    _startRecording('retry');
    checkpoint();
  }

  List<Object?> get _checkpoint {
    final format = !_adaptiveTargets
        ? 13
        : elements.legacyPace
        ? 14
        : 15;
    final opening = puzzle.id.compareTo('010') <= 0;
    return [
      opening ? format + 3 : format,
      puzzle.id,
      _actions,
      elements.refillSeed,
      _boardVersion,
      _legacyPowerMoves,
      elements.legacyShapeMoves,
      elements.legacySaltMoves,
      elements.legacySquareMoves,
      elements.legacySparkMoves,
      elements.pace.name,
      elements.legacyStoneMoves,
      elements.legacyFireMoves,
      elements.legacyDiamondMoves,
      if (!elements.legacyPace) elements.practicedShapes,
      if (opening) elements.legacyFollowUpMoves,
    ];
  }

  void checkpoint() {
    final data = _checkpoint;
    final id = _playthrough?.id;
    final balance = _reserve?.balance ?? _savedBalance;
    final value = id == null && balance == null
        ? data
        : {'deal': data, 'playthrough': ?id, 'balance': ?balance};
    _write(jsonEncode(value));
  }

  void clear() {
    _reserve?.endDeal(won: false);
    _write(null);
  }

  void _write(String? value) {
    pending = pending.then((_) async {
      try {
        await save?.call(value);
      } on PlatformException catch (error) {
        debugPrint('Could not save active deal: ${error.code}');
      }
    });
  }
}
