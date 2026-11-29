import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_difficulty_debt.dart';
import 'campaign_players.dart';
import 'campaign_profile.dart';
import 'marks_replays.dart';

const _practice = <String, Set<RankedMechanic>>{
  '002': {RankedMechanic.waterLeap},
  '004': {RankedMechanic.waterLeap, RankedMechanic.mixedSuitRectangle},
  '006': {RankedMechanic.switchingRequest, RankedMechanic.waterLeap},
  '010': {RankedMechanic.targetLeap, RankedMechanic.mixedSuitRectangle},
  '011': {RankedMechanic.diamond},
  '012': {RankedMechanic.switchingRequest},
  '014': {RankedMechanic.diamond, RankedMechanic.waterLeap},
  '016': {RankedMechanic.cane},
  '017': {
    RankedMechanic.fool,
    RankedMechanic.cane,
    RankedMechanic.switchingRequest,
  },
  '018': {RankedMechanic.diamond, RankedMechanic.waterLeap},
  '019': {RankedMechanic.diamond, RankedMechanic.fool, RankedMechanic.cane},
  '021': {RankedMechanic.movingTarget},
  '022': {RankedMechanic.diamond, RankedMechanic.movingTarget},
  '023': {RankedMechanic.movingTarget, RankedMechanic.switchingRequest},
  '024': {
    RankedMechanic.movingTarget,
    RankedMechanic.fool,
    RankedMechanic.cane,
  },
};

void main() {
  final source = File('assets/puzzles/marks.json').readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final profiles = <String, Future<LevelProfile>>{};

  List<List<String>> savedRoutes(String id) => [
    marksReplays[id]!.clear,
    marksReplays[id]!.alternate,
    marksReplays[id]!.recover,
  ].map((route) => route.split('/')).toList();

  Future<LevelProfile> profile(String id) =>
      profiles[id] ??= profileLevel(source, id, savedRoutes: savedRoutes(id));

  test('ranked levels reprise learned mechanics in free-play clears', () {
    final puzzles = {for (final puzzle in catalog.puzzles) puzzle.id: puzzle};
    for (final MapEntry(key: id, value: mechanics) in _practice.entries) {
      final puzzle = puzzles[id]!;
      final table = CampaignTable(puzzle);
      final clears = savedRoutes(id).take(2).map(table.replay);
      expect(
        clears.any(
          (run) =>
              run.clearedWithin(puzzle.par) &&
              run.freePlayMechanics.containsAll(mechanics),
        ),
        isTrue,
        reason:
            '$id needs a par clear using ${mechanics.map((mechanic) => mechanic.name).join(', ')} in free play.',
      );
    }
  });

  for (final puzzle in catalog.puzzles) {
    test('ranked difficulty ${puzzle.id}', () async {
      final result = await profile(puzzle.id);
      final witness = result.midgameWitness;
      expect(witness, isNotNull, reason: result.summary);
      final table = CampaignTable(puzzle);
      final replay = table.replay(witness!.route);
      expect(witness.missedMove, greaterThan(puzzle.guide.length + 3));
      expect(
        replay.progress[witness.missedMove - puzzle.guide.length - 1],
        isEmpty,
      );
      expect(replay.clearedWithin(puzzle.limit), isTrue);
      final scoringAlternative = table.replay([
        ...witness.route.take(witness.missedMove - 1),
        witness.skippedScore,
      ]);
      expect(scoringAlternative.progress.last, isNotEmpty);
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
          if (result.fastest case final fastest?)
            'Fastest clear: ${fastest.join(' | ')}',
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
          if (level.fastest case final fastest?)
            '  Fastest clear: ${fastest.join(' | ')}',
          if (level.midgameWitness case final witness?)
            '  Recovery after move ${witness.missedMove} (skipped ${witness.skippedScore}): ${witness.route.join(' | ')}',
          '  Free-play use among simulated clears: ${level.rankedMechanicUse.entries.where((entry) => entry.value > 0).map((entry) => '${entry.key.name} ${(entry.value * 100).round()}%').join(', ')}',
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
