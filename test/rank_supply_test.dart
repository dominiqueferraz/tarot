import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';

import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'numbered_ranks.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  test('005 keeps the compulsory Cups square after a chain reaches C1', () {
    final puzzle = puzzles.singleWhere((p) => p.id == '005');
    final deal = ElementDeal(puzzle, refillSeed: 3475964917);
    for (final path in puzzle.elements.guide) {
      expect(deal.play(path), isTrue, reason: 'Move ${deal.moves + 1}');
    }
    expect(deal.moves, 7);
    expect(deal.lesson, isNull);
  });

  test(
    'opening budget includes demonstrations and counts every starting card',
    () {
      final enabled = puzzles.where((p) => p.elements.maxRank > 0);
      var openings = 0;
      final multiple = <String, int>{};
      for (final puzzle in puzzles) {
        final ranks = ElementDeal(puzzle).board.where((t) => t.numbered);
        if (ranks.isNotEmpty) openings++;
        if (ranks.length > 1) multiple[puzzle.id] = ranks.length;
        for (final tile in ranks) {
          expect(
            tile.rank,
            inInclusiveRange(2, puzzle.elements.maxRank),
            reason: puzzle.id,
          );
        }
      }
      expect(openings, lessThanOrEqualTo((enabled.length * .1).round()));
      expect(multiple, {'020': 2, '102': 2});
    },
  );

  test('unlocked blanks share one draw with locked slots returning ordinary blanks', () {
    for (final phase in [5, 38, 39, 61, 62, 81, 82, 260]) {
      final slots = [
        for (var slot = 2; slot < 29; slot++)
          RankSupply.blank(phase, slot, ElementTile.cup),
      ];
      expect(
        slots.where((t) => t == ElementTile.stampedCup),
        hasLength(phase >= 39 ? 4 : 0),
      );
      expect(
        slots.where((t) => t == ElementTile.cracked),
        hasLength(phase >= 62 ? 2 : 0),
      );
      expect(
        slots.where((t) => t == ElementTile.press),
        hasLength(phase >= 82 ? 1 : 0),
      );
      expect(slots.every((t) => t.blankCard), isTrue);
    }
  });

  test(
    'fresh arrivals respect unlocks and anchor presses through cascade falls',
    () {
      final seen = <ElementTile>{};
      final random = Random(1122);
      final player = BlindPlayer(Persona.average, 5);
      for (final p in puzzles) {
        final phase = int.parse(p.id);
        final deal = ElementDeal(
          p,
          refillSeed: p.elements.chooseRefillSeed(random),
        );
        void check(
          List<ElementTile> board,
          Map<int, int> falls,
          Set<int> presses,
        ) {
          for (final e in falls.entries) {
            final tile = board[e.key];
            if (e.value <= deal.size.rowOf(e.key) ||
                !tile.blankCard && !tile.numbered) {
              continue;
            }
            if (tile.numbered) {
              expect(tile.rank, inInclusiveRange(2, p.dropRank), reason: p.id);
            } else {
              expect(deal.level.maxRank, greaterThan(0), reason: p.id);
            }
            if (tile == ElementTile.press) {
              expect(phase, greaterThanOrEqualTo(82));
              expect(presses, contains(e.key), reason: p.id);
            }
            if (tile.stamped) expect(phase, greaterThanOrEqualTo(39));
            if (tile == ElementTile.cracked) {
              expect(phase, greaterThanOrEqualTo(62));
            }
            if (!p.elements.opening.contains(tile)) seen.add(tile);
          }
        }

        player.beginDeal(5);
        playBlind(
          p,
          player,
          startingDeal: deal,
          recordChoices: false,
          onTurn: (_, s, _, _) {
            for (final wave in s.resolutions) {
              if (wave.refillBefore case final f?) {
                check(f.board, f.falls, f.presses);
              }
            }
            check(deal.board, deal.fallRows, deal.presses);
          },
        );
      }
      expect(
        seen,
        containsAll([
          ElementTile.press,
          ElementTile.cracked,
          ElementTile.stampedCup,
          ElementTile.stampedWand,
          ElementTile.stampedSword,
          ElementTile.stampedCoin,
        ]),
      );
    },
  );

  test('every higher eligible rank has fewer ready-made draws', () {
    for (var mask = 1; mask < (1 << numberedRanks.length); mask++) {
      final ranks = [
        for (final (index, rank) in numberedRanks.indexed)
          if (mask & (1 << index) != 0) rank,
      ];
      final supply = RankSupply(ranks);
      final counts = {for (final rank in ranks) rank: 0};
      for (var roll = 0; roll < supply.total; roll++) {
        final rank = supply.draw(roll);
        counts[rank] = counts[rank]! + 1;
      }
      var previous = supply.total + 1;
      for (final count in counts.values) {
        expect(count, inInclusiveRange(1, previous - 1));
        previous = count;
      }
      if (ranks.length == numberedRanks.length) {
        expect(counts[10]! / supply.total, lessThan(.01));
        expect(counts[2]! + counts[3]!, greaterThan(supply.total / 2));
      }
    }
  });
}
