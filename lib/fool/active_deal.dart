import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'arcana_reserve.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_deal.dart';

class ActiveDeal {
  ActiveDeal(this.puzzle, this.save)
    : elements = puzzle.elements == null ? null : ElementDeal(puzzle),
      ranked = puzzle.elements == null ? PuzzleDeal(puzzle) : null;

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
    Future<void> Function(String?)? save,
  ) {
    try {
      if (jsonDecode(source) case [1, String id, List actions]) {
        final phase = catalog.puzzles.indexWhere((p) => p.id == id);
        if (phase < 0 || phase > unlocked) return null;
        final active = ActiveDeal(catalog.puzzles[phase], save);
        for (final action in actions) {
          if (!active._replay(action)) return null;
          active._actions.add(action);
        }
        return active;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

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
    if (elements != null) elements = ElementDeal(puzzle);
    if (ranked != null) ranked = PuzzleDeal(puzzle);
    _actions.clear();
    checkpoint();
  }

  void checkpoint() => _write(jsonEncode([1, puzzle.id, _actions]));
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
