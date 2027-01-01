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
  onboarding(.99, .75, 1),
  normal(.80, .75, .85),
  hard(.50, .45, .55),
  extraHard(.25, .20, .30);

  const CampaignTarget(this.rate, this.lower, this.upper);
  final double rate, lower, upper;

  bool _below(double value) =>
      this == onboarding ? value <= lower : value < lower;

  String status(double observed) => _below(observed)
      ? 'low'
      : observed > upper
      ? 'high'
      : 'in range';

  bool confirmedMiss(int first, int holdout, int attempts) {
    final a = clearInterval(first, attempts);
    final b = clearInterval(holdout, attempts);
    return _below(a.$2) && _below(b.$2) || a.$1 > upper && b.$1 > upper;
  }

  static CampaignTarget forPuzzle(PuzzleDefinition puzzle) {
    final number = int.parse(puzzle.id);
    if (number <= 10) return onboarding;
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

class TargetReport {
  final low = <String>[], high = <String>[], confirmed = <String>[];
  int inRange = 0;

  void record(String level, String status, bool miss) {
    switch (status) {
      case 'in range':
        inRange++;
      case 'low':
        low.add(level);
      case 'high':
        high.add(level);
      default:
        throw FormatException('Unknown target status $status');
    }
    if (miss) confirmed.add(level);
  }

  @override
  String toString() => [
    '$inRange in range, ${low.length + high.length} outside the target bands, ${confirmed.length} confirmed by both groups.',
    if (low.isNotEmpty) 'Below target (${low.length}) ${low.join(", ")}',
    if (high.isNotEmpty) 'Above target (${high.length}) ${high.join(", ")}',
    if (confirmed.isNotEmpty)
      'Confirmed misses (${confirmed.length}) ${confirmed.join(", ")}',
  ].join('\n');
}
