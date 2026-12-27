import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart' show Companion;
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'adaptive_calibration.dart';
import 'blind_calibration.dart';
import 'blind_player.dart';
import 'rank_opportunities.dart';

View line(
  List<Tile> tiles, {
  int moves = 5,
  int rank = 7,
  Map<Tile, int> goals = const {Tile.two: 1},
  List<int>? hint,
}) => (
  size: VisibleSize(tiles.length, 1),
  board: tiles,
  goals: goals,
  moves: moves,
  hint: hint,
  optional: false,
  rank: rank,
  diamonds: false,
  sparks: false,
  anchored: <int>{},
);

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  const c = Tile.cup, b = Tile.blank, w = Tile.wild;
  test(
    'a legal fill needs an unlocked length, matched pips and a real start',
    () {
      expect(canBuildRank(line([c, w, b]), 2), isTrue);
      expect(canBuildRank(line([c, w, Tile.stampedCup]), 2), isTrue);
      expect(canBuildRank(line([c, w, Tile.stampedWand]), 2), isFalse);
      expect(
        canBuildRank(line([c, c, c, c, c, c, c, c, b], rank: 8), 8),
        isTrue,
      );
      expect(canBuildRank(line([w, c, b]), 2), isFalse);
      expect(canBuildRank(line([c, Tile.water, c, b]), 2), isFalse);
      expect(canBuildRank(line([c, Tile.wand, w, b]), 3), isFalse);
      expect(canBuildRank(line([c, c, b]), 3), isFalse);
      expect(canBuildRank(line([c, c, c, b], rank: 2), 3), isFalse);
      expect(canBuildRank(line([c, c, c, c, c, c, c, Tile.press]), 7), isTrue);
    },
  );
  test('only cracked blanks can immediately score on the last move', () {
    expect(canBuildRank(line([c, c, b], moves: 1), 2), isFalse);
    expect(canBuildRank(line([c, c, Tile.press], moves: 1), 2), isFalse);
    expect(canBuildRank(line([c, c, Tile.cracked], moves: 1), 2), isTrue);
  });
  test(
    'guided turns are excluded and two ranks are evaluated independently',
    () {
      expect(opportunities(line([c, c, b], hint: [0, 1])), isEmpty);
      final options = opportunities(
        line([Tile.cup2, c, c, c, b], goals: {Tile.two: 1, Tile.three: 2}),
      );
      expect(options.first.ready, isTrue);
      expect(options.first.buildable, isFalse);
      expect(options.last.ready, isFalse);
      expect(options.last.buildable, isTrue);
      final both = opportunities(
        line([Tile.cup2, c, c, b], goals: {Tile.two: 2}),
      ).single;
      expect(both.ready, isTrue);
      expect(both.buildable, isTrue);
    },
  );
  test('shortage and other progress do not lower proficiency', () {
    final e = RankEvidence();
    e.record(possible: false, advanced: false, otherProgress: false);
    expect(e.drought, 1);
    e.record(possible: true, advanced: false, otherProgress: true);
    expect(e.drought, 0);
    expect(e.missed, 0);
    expect(e.difficulty, isNull);
    final h = History(System.personalised);
    h.record(.75, 0, {Tile.two: 3}, {Tile.two: 3}, evidence: {Tile.two: e});
    expect(h.skill, isEmpty);
  });
  test('the detector credits another goal and the actual rank of a build', () {
    final view = line([c, c, c, b], goals: {Tile.two: 1, Tile.three: 2});
    final trial = TrialDeal(puzzles[48], History(System.adaptive), 0);
    trial.assess(
      opportunities(view),
      view,
      [0, 1, 2, 3],
      view.goals,
      false,
      true,
    );
    expect(trial.taken, 1);
    expect(trial.deferred, 1);
    expect(trial.missed, 0);
    expect(trial.evidence[Tile.three]!.used, 1);
    trial.assess(
      opportunities(view),
      view,
      [0, 1],
      {Tile.three: 2},
      true,
      false,
    );
    expect(trial.evidence[Tile.two]!.used, 1);
  });
  test('repeated misses never create a guide', () {
    for (final system in System.values) {
      final deal = TrialDeal(puzzles[48], History(system)..support = 2, 2);
      for (final goal in deal.level.goals.keys.where((g) => g.numbered)) {
        deal.evidence[goal.visibleTile] = RankEvidence()..missed = 5;
      }
      var freeTurns = 0;
      deal.run(
        BlindPlayer(Persona.beginner, 37),
        onView: (view) {
          expect(view.hint, deal.lesson);
          if (view.hint == null) freeTurns++;
        },
      );
      expect(freeTurns, greaterThan(0));
    }
  });
  test(
    'independent scan agrees with engine paths throughout representative deals',
    () {
      for (final index in [18, 23, 32, 41, 48, 66, 85, 125, 139, 145, 159]) {
        final d = ElementDeal(puzzles[index]);
        final player = BlindPlayer(Persona.average, index);
        while (!d.finished) {
          final view = visible(d);
          final options = opportunities(view);
          final available = <int>{};
          if (options.isNotEmpty) {
            for (final s in d.options(
              traceDepth: view.rank,
              includeShapes: false,
            )) {
              if (s.kind == ElementMove.crackFire ||
                  s.kind == ElementMove.make && view.moves > 1) {
                available.add(s.path.length - 1);
              }
            }
          }
          for (final o in options) {
            final stocked = view.board
                .where((t) => t.rank == o.goal.rank)
                .length;
            expect(
              o.buildable,
              stocked < view.goals[o.goal]! && available.contains(o.goal.rank),
            );
            expect(o.ready, stocked > 0);
          }
          final rejected = <List<int>>[];
          while (true) {
            final path = player.choose(
              view,
              escort: visibleEscort(d),
              magpie: d.animal == Companion.magpie,
              moth: d.animal == Companion.moth,
              squirrel: d.animal == Companion.squirrel,
              lion: d.animal == Companion.lion,
              rejected: rejected,
            )!;
            if (d.play(path)) break;
            rejected.add(path);
          }
          player.observe(remaining(d));
        }
      }
    },
  );
}
