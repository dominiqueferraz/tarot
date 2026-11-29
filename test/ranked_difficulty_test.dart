import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_difficulty_debt.dart';
import 'campaign_players.dart';
import 'campaign_profile.dart';
import 'marks_replays.dart';

void main() {
  final source = File('assets/puzzles/marks.json').readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final profiles = <String, Future<LevelProfile>>{};

  Future<LevelProfile> profile(String id) => profiles[id] ??= profileLevel(
    source,
    id,
    savedRoutes: [
      marksReplays[id]!.clear,
      marksReplays[id]!.alternate,
      marksReplays[id]!.recover,
    ].map((route) => route.split('/')).toList(),
  );

  for (final puzzle in catalog.puzzles) {
    test('ranked difficulty ${puzzle.id}', () async {
      final result = await profile(puzzle.id);
      final witness = result.midgameWitness;
      expect(witness, isNotNull, reason: result.summary);
      final replay = CampaignTable(puzzle).replay(witness!.route);
      expect(witness.missedMove, greaterThan(puzzle.guide.length + 3));
      expect(
        replay.progress[witness.missedMove - puzzle.guide.length - 1],
        isEmpty,
      );
      expect(replay.clearedWithin(puzzle.limit), isTrue);
      expect(puzzle.limit, switch (puzzle.difficulty) {
        PuzzleDifficulty.normal => inInclusiveRange(24, 36),
        PuzzleDifficulty.hard => inInclusiveRange(16, 24),
        PuzzleDifficulty.superHard => inInclusiveRange(1, 15),
      });
      final problems = debtProblems(
        puzzle.id,
        puzzle.difficulty,
        result.measures,
        rankedDifficultyDebt[puzzle.id] ?? const {},
      );
      expect(
        problems,
        isEmpty,
        reason: [
          result.summary,
          ...problems,
          debtEntry(puzzle.id, result.failures),
        ].join('\n'),
      );
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('ranked campaign difficulty curve', () async {
    final levels = [
      for (final puzzle in catalog.puzzles) await profile(puzzle.id),
    ];
    final curve = campaignCurve(levels);
    for (final ledger in [rankedDifficultyDebt, rankedCurveDebt]) {
      expect(ledger.keys, everyElement(isIn(curve.keys)));
    }
    final report = File('build/ranked-difficulty.txt')
      ..createSync(recursive: true);
    report.writeAsStringSync(
      [
        for (final level in levels) ...[
          level.summary,
          if (level.midgameWitness case final witness?)
            '  Recovery after move ${witness.missedMove}: ${witness.route.join(' | ')}',
        ],
        '',
      ].join('\n'),
    );
    final problems = [
      for (final level in levels)
        ...debtProblems(
          level.id,
          level.difficulty,
          curve[level.id]!,
          rankedCurveDebt[level.id] ?? const {},
        ),
    ];
    expect(
      problems,
      isEmpty,
      reason: [
        ...problems,
        for (final level in levels)
          debtEntry(
            level.id,
            difficultyFailures(level.difficulty, curve[level.id]!),
          ),
      ].where((line) => line.isNotEmpty).join('\n'),
    );
  }, timeout: const Timeout(Duration(minutes: 10)));
}
