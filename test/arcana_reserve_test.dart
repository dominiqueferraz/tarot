import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_campaign_probe.dart';

class _HighestRoll extends Fake implements Random {
  @override
  int nextInt(int max) => max - 1;
}

class _CardDraw extends Fake implements Random {
  _CardDraw(this.chapter, {this.poolSize = 1, this.index = 0});
  final bool chapter;
  final int poolSize, index;
  @override
  bool nextBool() => chapter;
  @override
  int nextInt(int max) {
    expect(max, poolSize);
    return index;
  }
}

void main() {
  final catalog = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  );
  final foundry = catalog.puzzles.firstWhere(
    (p) => p.id == ArcanaReserve.debut,
  );
  ElementStroke chain(String opening, String followup) {
    final deal = ElementDeal(foundry);
    List<int> path(String s) => s.split(' ').map(deal.size.parseCell).toList();
    expect(deal.play(path(opening)), isTrue);
    return deal.inspect(path(followup))!;
  }

  test('the other half is a uniform draw that excludes the chapter card', () {
    const earned = ['Fool', 'Magician', 'High Priestess', 'Empress'];
    const current = 'Magician';
    final others = [
      for (var i = 0; i < 3; i++)
        ArcanaReserve.drawCard(
          earned,
          current,
          _CardDraw(false, poolSize: 3, index: i),
        ),
    ];
    expect(others, ['Fool', 'High Priestess', 'Empress']);
    expect(ArcanaReserve.drawCard(earned, current, _CardDraw(true)), current);
    for (var i = 0; i < earned.length; i++) {
      expect(
        ArcanaReserve.drawCard(
          earned,
          'Emperor',
          _CardDraw(false, poolSize: 4, index: i),
        ),
        earned[i],
      );
    }
  });

  test(
    'the chapter half follows the played level across the chapter boundary',
    () {
      final stroke = chain('F1 F2', 'F1 F2');
      const earned = [ElementTile.fool, ElementTile.magician];
      for (final (id, chapter, other) in [
        ('024', ElementTile.fool, ElementTile.magician),
        ('025', ElementTile.magician, ElementTile.fool),
        ('050', ElementTile.magician, ElementTile.fool),
      ]) {
        final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
        expect(puzzle.chapterArcana, chapter);
        for (final chapterWins in [true, false]) {
          final reserve = ArcanaReserve(
            saved: ['80', '0', '0'],
            random: _CardDraw(chapterWins),
          );
          expect(
            reserve
                .resolve(stroke, earned, chapterCard: puzzle.chapterArcana)!
                .card,
            chapterWins ? chapter : other,
          );
        }
      }
    },
  );

  test(
    'a small cascade can award either unlocked trump before the gauge fills',
    () {
      final stroke = chain('F1 F2', 'F1 F2');
      final awards = <ElementTile>{};
      var misses = 0;
      for (var seed = 0; seed < 128; seed++) {
        final reserve = ArcanaReserve(random: Random(seed));
        final roll = reserve.resolve(stroke, [
          ElementTile.fool,
          ElementTile.magician,
        ], chapterCard: foundry.chapterArcana)!;
        expect(roll.chance, 20);
        if (roll.card case final card?) {
          awards.add(card);
          expect(reserve.count(card), 1);
          expect(reserve.chance, 0);
        } else {
          misses++;
          expect(reserve.chance, 20);
        }
      }
      expect(awards, {ElementTile.fool, ElementTile.magician});
      expect(misses, greaterThan(0));
    },
  );

  test(
    'both stock cards have a winning placement on every unlocked replay',
    () {
      for (final puzzle in catalog.puzzles) {
        for (final card in [ElementTile.fool, ElementTile.magician]) {
          var won = false;
          for (var seed = 0; seed < 32 && !won; seed++) {
            final deal = ElementDeal(puzzle);
            for (final guide in deal.level.guide) {
              expect(deal.play(guide), isTrue);
            }
            final pips = [
              for (final (i, tile) in deal.board.indexed)
                if (tile.pip) i,
            ];
            final cell = pips[seed % pips.length];
            final reserve = ArcanaReserve(saved: ['0', '1', '1']);
            expect(reserve.place(deal, cell, card), isTrue, reason: puzzle.id);
            expect(deal.play([cell]), isTrue);
            won = probeElementLevel(puzzle, seed, startingDeal: deal).won;
          }
          expect(won, isTrue, reason: '${puzzle.id}: ${card.name}');
        }
      }
    },
  );
  test(
    'the suggested opening chains, stronger cascades charge the reserve faster',
    () {
      final setup = chain('F1 F2', 'F1 F2');
      final strong = chain('D4 D5 E5', 'D1 F1 F6 D6 D1');
      expect(setup.kind, ElementMove.spark);
      expect(ArcanaReserve.gain(setup), 20);
      expect(
        ArcanaReserve.gain(strong),
        greaterThan(ArcanaReserve.gain(setup)),
      );
    },
  );

  test('misses survive restoration and guarantee an unlocked card on the fifth small cascade', () async {
    final stroke = chain('F1 F2', 'F1 F2');
    var saved = <String>[];
    ArcanaReserve restore() => ArcanaReserve(
      saved: saved,
      random: _HighestRoll(),
      save: (state) async => saved = state,
    );
    final reserve = restore();
    final simple = ElementDeal(foundry);
    final path = ['F1', 'F2'].map(simple.size.parseCell).toList();
    expect(
      reserve.resolve(simple.inspect(path)!, [
        ElementTile.fool,
      ], chapterCard: foundry.chapterArcana),
      isNull,
    );
    expect(
      reserve.resolve(stroke, [], chapterCard: foundry.chapterArcana),
      isNull,
    );
    for (var n = 1; n <= 4; n++) {
      expect(
        reserve.resolve(stroke, [
          ElementTile.fool,
        ], chapterCard: foundry.chapterArcana)!.card,
        isNull,
      );
      expect(reserve.chance, 20 * n);
    }
    await reserve.pendingSave;
    final restored = restore();
    expect(restored.chance, 80);
    expect(
      restored.resolve(stroke, [
        ElementTile.fool,
      ], chapterCard: foundry.chapterArcana),
      (chance: 100, card: ElementTile.fool),
    );
    expect(restored.chance, 0);
    await restored.pendingSave;
    final stock = restore();
    expect(stock.count(ElementTile.fool), 1);
    expect(stock.count(ElementTile.magician), 0);
    final introductory = ElementDeal(catalog.puzzles.first);
    expect(stock.place(introductory, 0, ElementTile.fool), isFalse);
    for (final (i, tile) in simple.board.indexed.where(
      (entry) => !entry.$2.pip,
    )) {
      expect(
        stock.place(simple, i, ElementTile.fool),
        isFalse,
        reason: tile.name,
      );
    }
    final pip = simple.board.indexWhere((t) => t.pip);
    expect(stock.place(simple, pip, ElementTile.fool), isTrue);
    expect(simple.moves, 0);
    expect(simple.board[pip], ElementTile.fool);
    expect(stock.place(simple, pip + 1, ElementTile.fool), isFalse);
    await stock.pendingSave;
    expect(restore().count(ElementTile.fool), 0);
  });
}
