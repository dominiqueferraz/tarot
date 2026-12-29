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
  static const _singleSuitBoardVersion = 27;
  static const _previousBoardVersion = 29;
  static const _straightSquirrelVersion = 57;
  static const _currentBoardVersion = PuzzleCatalog.boardVersion;

  ActiveDeal(this.puzzle, this.save, {this.refillRandom, this.history})
    : _legacyPowerMoves = 0,
      _boardVersion = _currentBoardVersion {
    _startElements();
  }

  ActiveDeal._restore(
    this.puzzle,
    this.save,
    this._boardVersion,
    PuzzleDefinition board,
    this.refillRandom, {
    required this.history,
    required RefillPace pace,
    required bool legacyPace,
    required bool practicedShapes,
    int? refillSeed,
    required int legacyPowerMoves,
    required int legacyShapeMoves,
    required int legacySaltMoves,
    required int legacySquareMoves,
    required int legacySparkMoves,
    required int legacyStoneMoves,
    required int legacyFireMoves,
    required int legacyDiamondMoves,
    required int legacyFollowUpMoves,
  }) : _legacyPowerMoves = legacyPowerMoves,
       elements = ElementDeal(
         board,
         pace: pace,
         legacyPace: legacyPace,
         practicedShapes: practicedShapes,
         elementCooldown: _boardVersion >= 33,
         legacyRefills: _boardVersion == 1,
         adaptiveRecovery: _boardVersion > _previousBoardVersion,
         persistentHome: _boardVersion >= 15,
         puppyOnlyEscape: _boardVersion < 24,
         legacyKennel:
             board.elements.hasCompanion &&
             (_boardVersion == 11 || _boardVersion == 12),
         legacyMercury: _boardVersion < 13,
         legacyInteractions: _boardVersion < 51,
         legacySquirrel: _boardVersion < _straightSquirrelVersion,
         legacyConnectedSalt: _boardVersion < 49,
         legacyOpeningRules: _boardVersion < 74,
         legacyAdjacency: _boardVersion < 80,
         legacyObstacleHits: _boardVersion < 82,
         legacyGoalSupply: _boardVersion < 86,
         legacyRotation: _boardVersion < 88,
         legacyIntervals: _boardVersion < 89,
         legacySupply: _boardVersion < 95,
         legacyCardSupply: _boardVersion < 106,
         legacyShapeRefill: _boardVersion < 100,
         legacyGilding: _boardVersion <= 90,
         connectedGilding: _boardVersion >= 98,
         fixedScrolls: _boardVersion <= 93,
         legacyPowerMoves: legacyPowerMoves,
         legacyShapeMoves: legacyShapeMoves,
         legacySaltMoves: legacySaltMoves,
         legacySquareMoves: legacySquareMoves,
         legacySparkMoves: legacySparkMoves,
         legacyStoneMoves: legacyStoneMoves,
         legacyFireMoves: legacyFireMoves,
         legacyDiamondMoves: legacyDiamondMoves,
         legacyFollowUpMoves: legacyFollowUpMoves,
         refillSeed: refillSeed,
       );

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
      'roots': deal.rooted.map(deal.size.cellLabel).toList(),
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
      final (saved, resumeId) = switch (decoded) {
        {'deal': final List data, 'playthrough': final String id} => (data, id),
        {'deal': final List data, 'balance': List()} => (data, null),
        _ => (decoded, null),
      };
      final (payload, followUpMoves) = switch (saved) {
        [int format, ...final fields, int count]
            when format >= 16 && format <= 18 =>
          ([format - 3, ...fields], count),
        _ => (saved, null),
      };
      final (data, practicedShapes) = switch (payload) {
        [15, ...final fields, bool practiced] => ([14, ...fields], practiced),
        _ => (payload, null),
      };
      final (
        checkpoint,
        pace,
        stoneMoves,
        fireMoves,
        diamondMoves,
      ) = switch (data) {
        [
          13 || 14,
          ...final fields,
          String name,
          int stone,
          int fire,
          int diamonds,
        ]
            when fields.length == 9 &&
                RefillPace.values.asNameMap().containsKey(name) =>
          (
            [9, ...fields],
            RefillPace.values.byName(name),
            stone,
            fire,
            diamonds,
          ),
        [12, ...final fields, String name, int stone, int fire]
            when fields.length == 9 &&
                RefillPace.values.asNameMap().containsKey(name) =>
          ([9, ...fields], RefillPace.values.byName(name), stone, fire, null),
        [11, ...final fields, String name, int stone]
            when fields.length == 9 &&
                RefillPace.values.asNameMap().containsKey(name) =>
          ([9, ...fields], RefillPace.values.byName(name), stone, null, null),
        [10, ...final fields, String name]
            when fields.length == 9 &&
                RefillPace.values.asNameMap().containsKey(name) =>
          ([9, ...fields], RefillPace.values.byName(name), null, null, null),
        _ => (data, RefillPace.standard, null, null, null),
      };
      final (
        version,
        id,
        actions,
        refillSeed,
        legacyMoves,
        shapeMoves,
        saltMoves,
        squareMoves,
        sparkMoves,
      ) = switch (checkpoint) {
        [int version, String id, List actions]
            when version >= 1 && version <= 3 =>
          (
            version,
            id,
            actions,
            null,
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
          ),
        [4, String id, List actions, int seed] when _validSeed(seed) => (
          4,
          id,
          actions,
          seed,
          _paidMoves(actions),
          _paidMoves(actions),
          _paidMoves(actions),
          _paidMoves(actions),
          _paidMoves(actions),
        ),
        [5, String id, List actions, int? seed, int version, int moves]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= 5 &&
                moves >= 0 &&
                moves <= _paidMoves(actions) =>
          (
            version,
            id,
            actions,
            seed,
            moves,
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
          ),
        [
          6,
          String id,
          List actions,
          int? seed,
          int version,
          int moves,
          int shapes,
        ]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= 6 &&
                moves >= 0 &&
                moves <= shapes &&
                shapes <= _paidMoves(actions) =>
          (
            version,
            id,
            actions,
            seed,
            moves,
            shapes,
            _paidMoves(actions),
            _paidMoves(actions),
            _paidMoves(actions),
          ),
        [
          7,
          String id,
          List actions,
          int? seed,
          int version,
          int moves,
          int shapes,
          int salt,
        ]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= 8 &&
                moves >= 0 &&
                moves <= shapes &&
                shapes <= salt &&
                salt <= _paidMoves(actions) =>
          (
            version,
            id,
            actions,
            seed,
            moves,
            shapes,
            salt,
            _paidMoves(actions),
            _paidMoves(actions),
          ),
        [
          8,
          String id,
          List actions,
          int? seed,
          int version,
          int moves,
          int shapes,
          int salt,
          int squares,
        ]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= 9 &&
                moves >= 0 &&
                moves <= shapes &&
                shapes <= salt &&
                salt <= squares &&
                squares <= _paidMoves(actions) =>
          (
            version,
            id,
            actions,
            seed,
            moves,
            shapes,
            salt,
            squares,
            _paidMoves(actions),
          ),
        [
          9,
          String id,
          List actions,
          int? seed,
          int version,
          int moves,
          int shapes,
          int salt,
          int squares,
          int sparks,
        ]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= _currentBoardVersion &&
                moves >= 0 &&
                moves <= shapes &&
                shapes <= salt &&
                salt <= squares &&
                squares <= sparks &&
                sparks <= _paidMoves(actions) =>
          (version, id, actions, seed, moves, shapes, salt, squares, sparks),
        _ => throw const FormatException('Invalid deal checkpoint.'),
      };
      final stone = stoneMoves ?? _paidMoves(actions);
      if (stone < sparkMoves || stone > _paidMoves(actions)) return null;
      final fire = fireMoves ?? _paidMoves(actions);
      if (fire < stone || fire > _paidMoves(actions)) return null;
      if (version == 91 || version == 92 || version == 97 || version == 99) {
        return null;
      }
      if (version >= 20 && stoneMoves == null) return null;
      if (version >= 22 && fireMoves == null) return null;
      final diamonds = diamondMoves ?? _paidMoves(actions);
      if (diamonds < fire || diamonds > _paidMoves(actions)) return null;
      final followUps = followUpMoves ?? _paidMoves(actions);
      if (followUps < diamonds || followUps > _paidMoves(actions)) return null;
      final phase = catalog.puzzles.indexWhere((p) => p.id == id);
      final progress = CampaignProgress(catalog, unlocked, savedStars);
      if (phase < 0 || !allowLockedLevels && !progress.unlocked(phase)) {
        return null;
      }
      final puzzle = catalog.puzzles[phase];
      if (version >= 16 &&
          version != 20 &&
          version != 22 &&
          version != 25 &&
          version != _singleSuitBoardVersion &&
          version != _previousBoardVersion &&
          version != 31 &&
          version != 32 &&
          version != 34 &&
          version != 36 &&
          version != 38 &&
          version != 40 &&
          version != 42 &&
          version != 44 &&
          version != 46 &&
          version != 48 &&
          version != 50 &&
          version != 52 &&
          version != 54 &&
          version != 56 &&
          version != 58 &&
          version != 60 &&
          version != 62 &&
          version != 64 &&
          version != 66 &&
          version != 68 &&
          version != 70 &&
          version != 72 &&
          version != 74 &&
          version != 76 &&
          version != 78 &&
          version != 80 &&
          version != 81 &&
          version != 82 &&
          version != 83 &&
          version != 84 &&
          version != 85 &&
          version != 86 &&
          version != 87 &&
          version != 88 &&
          version != 89 &&
          version != 90 &&
          version != 93 &&
          version != 94 &&
          version != 95 &&
          version != 96 &&
          version != 98 &&
          version != 100 &&
          version != 101 &&
          version != 102 &&
          version != 103 &&
          version != 104 &&
          version != 105 &&
          version != _currentBoardVersion &&
          !catalog.savedDealPuzzle(puzzle, version).elements.hasCompanion) {
        return null;
      }
      if (version == 16 && id != '003') return null;
      final adaptiveTargets = data is List && data.first == 14;
      ActiveDeal? replay(PuzzleDefinition board) {
        final active = ActiveDeal._restore(
          puzzle,
          save,
          version,
          adaptiveTargets
              ? pace.targets(board, legacy: practicedShapes == null)
              : board,
          refillRandom,
          history: progress.cleared(phase) ? null : history,
          pace: pace,
          practicedShapes: practicedShapes ?? false,
          legacyPace: practicedShapes == null,
          refillSeed: refillSeed,
          legacyPowerMoves: legacyMoves,
          legacyShapeMoves: shapeMoves,
          legacySaltMoves: saltMoves,
          legacySquareMoves: squareMoves,
          legacySparkMoves: sparkMoves,
          legacyStoneMoves: stone,
          legacyFireMoves: fire,
          legacyDiamondMoves: diamonds,
          legacyFollowUpMoves: followUps,
        );
        for (final action in actions) {
          final copy = switch (action) {
            [List cells, bool link, bool rank] => [
              [...cells],
              link,
              rank,
            ],
            _ => action,
          };
          if (!active._replay(copy)) return null;
          active._actions.add(copy);
        }
        return active;
      }

      final original = catalog.savedDealPuzzle(puzzle, version);
      final trial = catalog.savedDealPuzzle(puzzle, 17);
      final sharedVersion =
          version >= 11 &&
          version <= 15 &&
          id == '003' &&
          puzzle.elements.hasCompanion;
      final active = !sharedVersion
          ? replay(version == 16 ? trial : original)
          : version >= 14
          ? replay(original) ?? replay(trial)
          : replay(trial) ?? replay(original);
      if (active == null) return null;
      final oldTrial = sharedVersion && active.elements.level.hasCompanion;
      if (active.elements.level.hasCompanion &&
          (version == 15 || version == 16) &&
          active.elements.beforeEscapeThreshold) {
        active._boardVersion = 17;
      }
      if (oldTrial && version == 13) active._boardVersion = 14;
      if (oldTrial && (version == 11 || version == 12)) {
        final deal = active.elements;
        if (!deal.companionHome) {
          deal.releaseLegacyKennel();
          active._boardVersion = 14;
        } else {
          active._boardVersion = 12;
          if (deal.releaseLegacyKennel()) active._actions.add(['refillKennel']);
        }
      }
      active._adaptiveTargets = adaptiveTargets;
      active._resumeId = resumeId;
      if (decoded case {'balance': final List balance}) {
        active._savedBalance = balance.whereType<String>().toList();
      }
      return active;
    } on FormatException {
      return null;
    }
  }

  static bool _validSeed(int seed) => seed >= 0 && seed < 0x100000000;

  static int _paidMoves(List actions) =>
      actions.where((action) => action is List && action.length == 3).length;

  bool _replay(Object? action) {
    final deal = elements;
    if (action case ['refillKennel']) {
      return _boardVersion == 12 &&
          deal.companionHome &&
          deal.releaseLegacyKennel();
    }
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
      if (deal.animalCell case final dog?
          when _boardVersion < 14 && path.first != dog) {
        if (deal.leadsCompanion(deal.inspect([dog, ...path]))) {
          path.insert(0, dog);
        }
      }
      if (_boardVersion == 11 && deal.canReachHome(deal.inspect(path))) {
        path.add(deal.level.homeCell!);
      }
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
