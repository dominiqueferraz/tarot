import 'dart:math' as math;

import 'puzzle_definition.dart';

class CampaignProgress {
  CampaignProgress(this.catalog, this.unlockedIndex, Map<String, int> stars)
    : stars = Map.unmodifiable(stars);

  final PuzzleCatalog catalog;
  final int unlockedIndex;
  final Map<String, int> stars;

  bool cleared(int phase) =>
      phase < unlockedIndex ||
      phase > unlockedIndex && stars.containsKey(catalog.puzzles[phase].id);

  bool unlocked(int phase) =>
      phase <= unlockedIndex || cleared(phase) || cleared(phase - 1);

  Iterable<PuzzleDefinition> get completed sync* {
    for (final (phase, puzzle) in catalog.puzzles.indexed) {
      if (cleared(phase)) yield puzzle;
    }
  }

  int nextUncleared(int phase) {
    while (phase < catalog.puzzles.length && cleared(phase)) {
      phase++;
    }
    return phase;
  }

  String get checkpoint => unlockedIndex < catalog.puzzles.length
      ? catalog.puzzles[unlockedIndex].id
      : catalog.progressAfter(catalog.puzzles.last);

  CampaignProgress record(PuzzleDefinition puzzle, int rating) {
    final phase = catalog.puzzles.indexOf(puzzle);
    final previous = stars[puzzle.id] ?? 0;
    if (phase < 0 || cleared(phase) && rating <= previous) return this;
    return CampaignProgress(
      catalog,
      phase == unlockedIndex ? nextUncleared(phase + 1) : unlockedIndex,
      {...stars, puzzle.id: math.max(previous, rating)},
    );
  }
}
