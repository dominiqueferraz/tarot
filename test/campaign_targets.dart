import 'dart:math';

import 'package:tarot_squared/fool/puzzle_definition.dart';

const calibrationAttempts = 256;
const calibrationSeeds = [0, 10000];

(double, double) clearInterval(int wins, int attempts) {
  final p = wins / attempts, z = 1.96;
  final correction = z * z / attempts;
  final center = (p + correction / 2) / (1 + correction);
  final margin =
      z *
      sqrt(p * (1 - p) / attempts + correction / (4 * attempts)) /
      (1 + correction);
  return (center - margin, center + margin);
}

enum CampaignTarget {
  tutorial(.99, .99, 1),
  normal(.80, .75, .85),
  hard(.50, .45, .55),
  extraHard(.25, .20, .30);

  const CampaignTarget(this.rate, this.lower, this.upper);
  final double rate, lower, upper;

  String status(double observed) => observed < lower
      ? 'low'
      : observed > upper
      ? 'high'
      : 'in range';

  bool confirmedMiss(int first, int holdout, int attempts) {
    final a = clearInterval(first, attempts);
    final b = clearInterval(holdout, attempts);
    return a.$2 < lower && b.$2 < lower || a.$1 > upper && b.$1 > upper;
  }

  static CampaignTarget forPuzzle(PuzzleDefinition puzzle) {
    if (int.parse(puzzle.id) <= 11 || puzzle.compulsoryMoves > 0) {
      return tutorial;
    }
    return switch (puzzle.difficulty) {
      PuzzleDifficulty.normal => normal,
      PuzzleDifficulty.hard => hard,
      PuzzleDifficulty.superHard => extraHard,
    };
  }
}

(int, int) elementMoveBand(PuzzleDifficulty tier) => switch (tier) {
  PuzzleDifficulty.normal => (24, 36),
  PuzzleDifficulty.hard => (16, 24),
  PuzzleDifficulty.superHard => (1, 15),
};
