import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../diagnostics/playthrough_log.dart';
import 'arcana_reserve.dart';
import 'campaign_pace.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_deal.dart';

class ActiveDeal {
  ActiveDeal(this.puzzle, this.save, {this.refillRandom, this.history})
    : _legacyPowerMoves = 0,
      _boardVersion = puzzle.elements == null ? 1 : 12,
      ranked = puzzle.elements == null ? PuzzleDeal(puzzle) : null {
    if (puzzle.elements != null) _startElements();
  }

  ActiveDeal._restore(
    this.puzzle,
    this.save,
    this._boardVersion,
    PuzzleDefinition board,
    this.refillRandom, {
    required this.history,
    required RefillPace pace,
    int? refillSeed,
    required int legacyPowerMoves,
    required int legacyShapeMoves,
    required int legacySaltMoves,
    required int legacySquareMoves,
    required int legacySparkMoves,
  }) : _legacyPowerMoves = legacyPowerMoves,
       elements = board.elements == null
           ? null
           : ElementDeal(
               board,
               pace: pace,
               legacyRefills: _boardVersion == 1,
               legacyPowerMoves: legacyPowerMoves,
               legacyShapeMoves: legacyShapeMoves,
               legacySaltMoves: legacySaltMoves,
               legacySquareMoves: legacySquareMoves,
               legacySparkMoves: legacySparkMoves,
               refillSeed: refillSeed,
             ),
       ranked = board.elements == null ? PuzzleDeal(board) : null;

  final CampaignPace? history;
  final Random? refillRandom;

  void _startElements() {
    final random = refillRandom;
    final seed = random == null
        ? null
        : puzzle.elements!.chooseRefillSeed(random);
    _boardVersion = 12;
    _legacyPowerMoves = 0;
    elements = ElementDeal(
      puzzle,
      refillSeed: seed,
      pace: history?.forPuzzle(puzzle) ?? RefillPace.standard,
    );
  }

  int _boardVersion;
  int _legacyPowerMoves;
  final PuzzleDefinition puzzle;
  final Future<void> Function(String?)? save;
  ElementDeal? elements;
  PuzzleDeal? ranked;
  final _actions = <Object>[];
  Future<void> pending = Future.value();
  PlaythroughLog? _log;
  Playthrough? _playthrough;
  String? _resumeId;
  bool _locked = false;
  bool _previouslyCleared = false;
  ArcanaReserve? _reserve;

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
    _reserve = reserve;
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
    final board = deal?.puzzle ?? ranked!.puzzle;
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
        if (deal != null) ...{
          'layoutSeed': deal.level.seed,
          'refillSeed': deal.refillSeed,
          'refillPace': deal.pace.name,
          'legacyPowerMoves': _legacyPowerMoves,
          'legacyShapeMoves': deal.legacyShapeMoves,
          'legacySaltMoves': deal.legacySaltMoves,
          'legacySquareMoves': deal.legacySquareMoves,
          'legacySparkMoves': deal.legacySparkMoves,
          'goals': {
            for (final goal in deal.level.goals.entries)
              goal.key.name: goal.value,
          },
        } else
          'goals': {
            for (final target in board.targets.entries)
              board.size.cellLabel(target.key): target.value.quota,
          },
      },
      state: _diagnosticState(),
    );
  }

  PlaythroughState _diagnosticState() {
    final deal = elements;
    final reserve = _reserve;
    if (deal != null) {
      return {
        'moves': deal.moves,
        'stars': deal.stars,
        'progress': {
          for (final goal in deal.level.goals.keys)
            goal.name: deal.progress[goal] ?? 0,
        },
        'board': [for (final tile in deal.board) tile.name],
        'arrivals': deal.arrivals,
        'walls': {
          for (var cell = 0; cell < deal.board.length; cell++)
            if (deal.wallStrengthAt(cell) > 0)
              deal.size.cellLabel(cell): deal.wallStrengthAt(cell),
        },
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
    final rankedDeal = ranked!;
    final board = rankedDeal.puzzle;
    return {
      'moves': rankedDeal.moves,
      'stars': rankedDeal.stars,
      'progress': {
        for (final cell in board.targets.keys)
          board.size.cellLabel(cell): rankedDeal.progressAt(cell),
      },
      'board': [for (final suit in rankedDeal.board) suit?.name],
      'ranks': {
        for (final rank in rankedDeal.values.entries)
          board.size.cellLabel(rank.key): rank.value,
      },
      'powers': {
        for (final power in rankedDeal.powers.entries)
          board.size.cellLabel(power.key): power.value.name,
      },
      'markers': {
        for (final marker in rankedDeal.markerCells.entries)
          board.size.cellLabel(marker.key): board.size.cellLabel(marker.value),
      },
    };
  }

  void reject(List<int> path, {required bool guideMismatch}) {
    if (path.isEmpty) return;
    _playthrough?.event(
      'rejected',
      details: {
        'path': _labels(path),
        'reason': guideMismatch ? 'guideMismatch' : 'invalid',
      },
    );
  }

  void leaveRecording() => _playthrough?.event('leave', outcome: 'left');

  List<String> _labels(List<int> path) =>
      path.map((elements?.size ?? ranked!.puzzle.size).cellLabel).toList();

  static ActiveDeal? restore(
    String source,
    PuzzleCatalog catalog,
    int unlocked,
    Future<void> Function(String?)? save, {
    Random? refillRandom,
    CampaignPace? history,
  }) {
    try {
      final decoded = jsonDecode(source);
      final (data, resumeId) = switch (decoded) {
        {'deal': final List data, 'playthrough': final String id} => (data, id),
        _ => (decoded, null),
      };
      final (checkpoint, pace) = switch (data) {
        [10, ...final fields, String name]
            when fields.length == 9 &&
                RefillPace.values.asNameMap().containsKey(name) =>
          ([9, ...fields], RefillPace.values.byName(name)),
        _ => (data, RefillPace.standard),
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
                version <= 12 &&
                moves >= 0 &&
                moves <= shapes &&
                shapes <= salt &&
                salt <= squares &&
                squares <= sparks &&
                sparks <= _paidMoves(actions) =>
          (version, id, actions, seed, moves, shapes, salt, squares, sparks),
        _ => throw const FormatException('Invalid deal checkpoint.'),
      };
      final phase = catalog.puzzles.indexWhere((p) => p.id == id);
      if (phase < 0 || phase > unlocked) return null;
      final puzzle = catalog.puzzles[phase];
      if (version >= 4 && puzzle.elements == null) return null;
      final active = ActiveDeal._restore(
        puzzle,
        save,
        version,
        catalog.savedDealPuzzle(puzzle, version),
        refillRandom,
        history: phase == unlocked ? history : null,
        pace: pace,
        refillSeed: refillSeed,
        legacyPowerMoves: legacyMoves,
        legacyShapeMoves: shapeMoves,
        legacySaltMoves: saltMoves,
        legacySquareMoves: squareMoves,
        legacySparkMoves: sparkMoves,
      );
      for (final action in actions) {
        if (!active._replay(action)) return null;
        active._actions.add(action);
      }
      active._resumeId = resumeId;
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
    if (action case [String name, int cell]) {
      if (deal == null || !deal.canPlaceArcana(cell)) return false;
      final card = ArcanaReserve.cards.where((c) => c.name == name).firstOrNull;
      if (card == null) return false;
      deal.board[cell] = card;
      return true;
    }
    if (action case [List cells, bool link, bool rank]) {
      final length = deal?.board.length ?? ranked!.board.length;
      if (cells.isEmpty ||
          cells.any((i) => i is! int || i < 0 || i >= length)) {
        return false;
      }
      final path = cells.cast<int>();
      if (deal != null) {
        return !link && !rank && deal.play(path) && !deal.finished;
      }
      return ranked!.play(path, armLink: link, rankUp: rank) != null &&
          !ranked!.finished;
    }
    return false;
  }

  void move(
    List<int> path, {
    bool link = false,
    bool rank = false,
    String? kind,
    bool guided = false,
    int? waves,
  }) {
    final finished = elements?.finished ?? ranked!.finished;
    final won = elements?.won ?? ranked!.won;
    _actions.add([path, link, rank]);
    _playthrough?.event(
      'move',
      details: {
        'path': _labels(path),
        'kind': kind ?? 'trace',
        'guided': guided,
        if (link) 'armedLink': true,
        'waves': ?waves,
      },
      state: _diagnosticState(),
      checkpoint: jsonEncode(_checkpoint),
      outcome: finished ? (won ? 'won' : 'lost') : null,
    );
    if (finished) {
      if (elements case final deal?) {
        history?.record(deal.puzzle, deal.moves, won: won);
      }
      clear();
    } else {
      checkpoint();
    }
  }

  void place(ElementTile card, int cell) {
    _actions.add([card.name, cell]);
    _playthrough?.event(
      'reserve',
      details: {'card': card.name, 'cell': elements!.size.cellLabel(cell)},
      state: _diagnosticState(),
      checkpoint: jsonEncode(_checkpoint),
    );
    checkpoint();
  }

  void restart() {
    _playthrough = null;
    _resumeId = null;
    if (elements != null) {
      _startElements();
    }
    if (ranked != null) ranked = PuzzleDeal(puzzle);
    _actions.clear();
    _startRecording('retry');
    checkpoint();
  }

  List<Object?> get _checkpoint => [
    elements == null
        ? _boardVersion
        : elements!.pace == RefillPace.standard
        ? 9
        : 10,
    puzzle.id,
    _actions,
    if (elements case final deal?) ...[
      deal.refillSeed,
      _boardVersion,
      _legacyPowerMoves,
      deal.legacyShapeMoves,
      deal.legacySaltMoves,
      deal.legacySquareMoves,
      deal.legacySparkMoves,
      if (deal.pace != RefillPace.standard) deal.pace.name,
    ],
  ];

  void checkpoint() {
    final data = _checkpoint;
    final id = _playthrough?.id;
    _write(jsonEncode(id == null ? data : {'deal': data, 'playthrough': id}));
  }

  void clear() => _write(null);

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
