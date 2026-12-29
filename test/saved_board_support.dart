import 'saved_puzzles.dart';

import 'package:flutter_test/flutter_test.dart';

import 'historical_deal.dart';

import 'package:tarot_squared/fool/puzzle_definition.dart';

bool supportsBoard(
  PuzzleCatalog catalog,
  PuzzleDefinition puzzle,
  int version,
) {
  try {
    catalog.savedDealPuzzle(puzzle, version);
    return true;
  } on FormatException catch (error) {
    expect(error.message, startsWith('Unknown element tile:'));
    expect(version, lessThan(82));
    final id = puzzle.id;
    final checkpoint = '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]';
    expect(
      HistoricalDeal.restore(checkpoint, catalog, int.parse(id) - 1, null),
      isNull,
    );
    return false;
  }
}
