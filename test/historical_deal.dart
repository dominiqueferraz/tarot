import 'dart:convert';
import 'dart:math';

import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/campaign_progress.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'replay_deal.dart';
import 'saved_puzzles.dart';

class HistoricalDeal {
  final PuzzleDefinition puzzle;
  final Future<void> Function(String?)? save;
  int _boardVersion;
  final int _legacyPowerMoves;
  final ElementDeal elements;
  final Random? refillRandom;
  final CampaignPace? history;
  final _actions = <Object>[];
  static const _singleSuitBoardVersion = 27;
  static const _previousBoardVersion = 29;
  static const _straightSquirrelVersion = 57;
  static const _currentBoardVersion = PuzzleCatalog.boardVersion;

  HistoricalDeal._restore(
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
       elements = ReplayDeal(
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
         legacyRefillChoices: _boardVersion < 110,
         legacySpreadRecovery: _boardVersion < 119,
         legacyLion: _boardVersion < 110,
         legacyBands: _boardVersion < 115,
         legacyShapeInterior: _boardVersion < 116,
         legacyBell: _boardVersion < 110,
         legacyCardSupply: _boardVersion < 106,
         legacyShapeRefill: _boardVersion < 100,
         legacyGilding: _boardVersion <= 90,
         connectedGilding: _boardVersion >= 98,
         contactGilding: _boardVersion >= 108,
         fixedScrolls: _boardVersion <= 93,
         plainScrolls: _boardVersion < 109,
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
    if (ActiveDeal.isCurrentCheckpoint(source)) {
      return ActiveDeal.restore(
        source,
        catalog,
        unlocked,
        save,
        savedStars: savedStars,
        allowLockedLevels: allowLockedLevels,
        refillRandom: refillRandom,
        history: history,
      );
    }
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
      HistoricalDeal? replay(PuzzleDefinition board) {
        final active = HistoricalDeal._restore(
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
      late final trial = catalog.savedDealPuzzle(puzzle, 17);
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
      return ActiveDeal.fromReplay(
        active.puzzle,
        active.save,
        active.elements,
        active._actions,
        version: active._boardVersion,
        powerMoves: active._legacyPowerMoves,
        adaptiveTargets: adaptiveTargets,
        refillRandom: active.refillRandom,
        history: active.history,
        resumeId: resumeId,
        balance: decoded is Map && decoded['balance'] is List
            ? (decoded['balance'] as List).whereType<String>().toList()
            : null,
      );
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
}
