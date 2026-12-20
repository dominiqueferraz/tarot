import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'arcana_reserve.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_deal.dart';

class ActiveDeal {
  ActiveDeal(this.puzzle, this.save, {this.refillRandom})
    : _legacyPowerMoves = 0,
      _boardVersion = puzzle.elements == null ? 1 : 5,
      ranked = puzzle.elements == null ? PuzzleDeal(puzzle) : null {
    if (puzzle.elements != null) _startElements();
  }

  ActiveDeal._restore(
    this.puzzle,
    this.save,
    this._boardVersion,
    PuzzleDefinition board,
    this.refillRandom, {
    int? refillSeed,
    required int legacyPowerMoves,
  }) : _legacyPowerMoves = legacyPowerMoves,
       elements = board.elements == null
           ? null
           : ElementDeal(
               board,
               legacyRefills: _boardVersion == 1,
               legacyPowerMoves: legacyPowerMoves,
               refillSeed: refillSeed,
             ),
       ranked = board.elements == null ? PuzzleDeal(board) : null;

  final Random? refillRandom;

  void _startElements() {
    final random = refillRandom;
    final seed = random == null
        ? null
        : puzzle.elements!.chooseRefillSeed(random);
    _boardVersion = 5;
    _legacyPowerMoves = 0;
    elements = ElementDeal(puzzle, refillSeed: seed);
  }

  int _boardVersion;
  int _legacyPowerMoves;
  final PuzzleDefinition puzzle;
  final Future<void> Function(String?)? save;
  ElementDeal? elements;
  PuzzleDeal? ranked;
  final _actions = <Object>[];
  Future<void> pending = Future.value();

  static ActiveDeal? restore(
    String source,
    PuzzleCatalog catalog,
    int unlocked,
    Future<void> Function(String?)? save, {
    Random? refillRandom,
  }) {
    try {
      final (
        version,
        id,
        actions,
        refillSeed,
        legacyMoves,
      ) = switch (jsonDecode(source)) {
        [int version, String id, List actions]
            when version >= 1 && version <= 3 =>
          (version, id, actions, null, _paidMoves(actions)),
        [4, String id, List actions, int seed] when _validSeed(seed) => (
          4,
          id,
          actions,
          seed,
          _paidMoves(actions),
        ),
        [5, String id, List actions, int? seed, int version, int moves]
            when (seed == null || _validSeed(seed)) &&
                version >= 1 &&
                version <= 5 &&
                moves >= 0 &&
                moves <= _paidMoves(actions) =>
          (version, id, actions, seed, moves),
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
        refillSeed: refillSeed,
        legacyPowerMoves: legacyMoves,
      );
      for (final action in actions) {
        if (!active._replay(action)) return null;
        active._actions.add(action);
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

  void move(List<int> path, {bool link = false, bool rank = false}) {
    if (elements?.finished ?? ranked!.finished) {
      clear();
      return;
    }
    _actions.add([path, link, rank]);
    checkpoint();
  }

  void place(ElementTile card, int cell) {
    _actions.add([card.name, cell]);
    checkpoint();
  }

  void restart() {
    if (elements != null) {
      _startElements();
    }
    if (ranked != null) ranked = PuzzleDeal(puzzle);
    _actions.clear();
    checkpoint();
  }

  void checkpoint() => _write(
    jsonEncode([
      elements == null ? _boardVersion : 5,
      puzzle.id,
      _actions,
      if (elements case final deal?) ...[
        deal.refillSeed,
        _boardVersion,
        _legacyPowerMoves,
      ],
    ]),
  );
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
