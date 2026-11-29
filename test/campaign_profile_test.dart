@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_players.dart';
import 'campaign_profile.dart';

const _openField = ['SWOCWC', 'WCLWOS', 'OWSCWC', 'CSWOLW', 'WOCWCS', 'CCWSOW'];

String _catalog({
  List<String> board = _openField,
  int wands = 60,
  int cups = 50,
  int moves = 33,
  bool stockRefill = true,
  int samples = 16,
  String difficulty = 'normal',
  Map<String, Object?> refill = const {
    'type': 'guided',
    'seed': 7,
    'weights': {'W': 2, 'C': 2, 'S': 1, 'O': 1},
  },
}) => jsonEncode({
  'version': 2,
  'rules': {
    'stockRefill': stockRefill,
    'shapeProgress': 4,
    'cornerProgressPerPiece': 1,
    'refillSamples': samples,
    'refillLowerRow': 4,
    'refillLowerPairWeight': 2,
    'refillOtherPairWeight': 1,
    'refillAimWeight': 3,
  },
  'puzzles': [
    {
      'id': '001',
      'scene': 'ridge',
      'textKey': 'foolsStep',
      'difficulty': difficulty,
      'board': board,
      'targets': [
        {'cell': 'C2', 'suit': 'W', 'quota': wands, 'label': 'trailMarker'},
        {'cell': 'E4', 'suit': 'C', 'quota': cups, 'label': 'millInlet'},
      ],
      'moves': moves,
      'par': moves,
      'refill': refill,
    },
  ],
});

const _loopingRibbons = {
  'type': 'ribbons',
  'columns': ['W', 'WC', 'WC', 'WC', 'WC', 'C'],
};

Future<LevelProfile> _profile(String catalog) => profileLevel(catalog, '001');

final _openProfile = _profile(_catalog());

void main() {
  test('an open field with several routes passes the outcome checks', () async {
    final profile = await _openProfile;
    expect(
      profile.failures.keys,
      isNot(
        anyElement(
          isIn([
            DifficultyCheck.clears,
            DifficultyCheck.pacing,
            DifficultyCheck.recovery,
            DifficultyCheck.approaches,
            DifficultyCheck.loopShare,
            DifficultyCheck.drought,
          ]),
        ),
      ),
      reason: profile.summary,
    );
  });

  test('the same deal always produces the same profile', () async {
    final first = await _openProfile;
    final second = await _profile(_catalog());
    expect(second.measures, first.measures);
    expect(second.fastest, first.fastest);
    expect(second.siblingPacing, first.siblingPacing);
  });

  test('short looping ribbons are reported as repeated play', () async {
    final profile = await _profile(
      _catalog(refill: _loopingRibbons, stockRefill: false),
    );
    expect(
      profile.failures.keys,
      contains(DifficultyCheck.recurrence),
      reason: profile.summary,
    );
  });

  test(
    'a goal beyond the move limit fails clears, pacing and recovery',
    () async {
      final profile = await _profile(_catalog(wands: 400, cups: 400));
      expect(
        profile.failures.keys,
        containsAll([
          DifficultyCheck.clears,
          DifficultyCheck.pacing,
          DifficultyCheck.recovery,
          DifficultyCheck.approaches,
        ]),
      );
      expect(profile.fastest, isNull);
    },
  );

  test('a Hard level that every planner clears is too easy', () async {
    final profile = await _profile(
      _catalog(wands: 20, cups: 20, moves: 24, difficulty: 'hard'),
    );
    final failures = profile.failures;
    expect(failures[DifficultyCheck.clears], greaterThan(.9));
    expect(failures[DifficultyCheck.pacing], lessThan(.8));
  });

  test('players choose from visible pieces before any refill', () {
    PuzzleDefinition deal(int seed) => PuzzleCatalog.parse(
      _catalog(
        refill: {
          'type': 'guided',
          'seed': seed,
          'weights': {'W': 1, 'C': 1, 'S': 1, 'O': 1},
        },
      ),
    ).puzzles.single;
    final near = CampaignTable(deal(1));
    final far = CampaignTable(deal(2));
    for (final style in PlayerStyle.values) {
      for (var seed = 0; seed < 4; seed++) {
        expect(
          near.play(style, seed, stopAt: 1).route,
          far.play(style, seed, stopAt: 1).route,
          reason: style.name,
        );
      }
    }
  });

  test('simulated clears replay through a fresh deal', () async {
    final profile = await _openProfile;
    final table = CampaignTable(PuzzleCatalog.parse(_catalog()).puzzles.single);
    final replay = table.replay(profile.fastest!);
    expect(replay.won, isTrue);
    expect(replay.moves, profile.fastest!.length);
  });

  test('tracers and shapers stay within their scoring method', () {
    final table = CampaignTable(PuzzleCatalog.parse(_catalog()).puzzles.single);
    for (var seed = 0; seed < 4; seed++) {
      final traced = table.play(PlayerStyle.tracer, seed, stopAt: 30);
      final shaped = table.play(PlayerStyle.shaper, seed, stopAt: 30);
      expect(
        traced.methods.values.expand((earned) => earned.keys),
        everyElement(ScoringMethod.aim),
      );
      expect(
        shaped.methods.values.expand((earned) => earned.keys),
        everyElement(ScoringMethod.area),
      );
    }
  });

  test('the supply effect ignores differences explained by play', () {
    expect(
      supplyEffect([
        [.7, .9, .8],
        [.9, .7, .8],
        [.8, .7, .9],
      ]),
      0,
    );
    expect(
      supplyEffect([
        [.5, .5, .5],
        [1, 1, 1],
      ]),
      closeTo(.354, .001),
    );
  });

  test('debt holds at its record and expires once fixed', () {
    List<String> problems(num measured, [num? recorded]) => debtProblems(
      '001',
      PuzzleDifficulty.normal,
      {DifficultyCheck.clears: measured},
      {DifficultyCheck.clears: ?recorded},
    );
    expect(problems(.9), isEmpty);
    expect(problems(.5), [contains('review it as new debt')]);
    expect(problems(.5, .5), isEmpty);
    expect(problems(.4, .5), [contains('Fix the level')]);
    expect(problems(.6, .5), [contains('Record the better value')]);
    expect(problems(.9, .5), [contains('Remove its recorded debt')]);
  });

  test('the curve compares tiers and neighbouring levels', () {
    LevelProfile level(String id, PuzzleDifficulty difficulty, double pacing) =>
        LevelProfile(
          id: id,
          difficulty: difficulty,
          limit: 24,
          measures: {DifficultyCheck.pacing: pacing},
          clearRates: const {},
          medians: const {},
          fastest: null,
          siblingPacing: const [],
          choiceShare: 0,
          supply: '',
        );
    final curve = campaignCurve([
      level('001', PuzzleDifficulty.normal, .7),
      level('002', PuzzleDifficulty.normal, 1.1),
      level('003', PuzzleDifficulty.hard, .8),
    ]);
    expect(curve['001'], isEmpty);
    expect(curve['002']![DifficultyCheck.pacingStep], closeTo(.4, .001));
    expect(curve['003']![DifficultyCheck.tierGap], closeTo(.3, .001));
  });
}
