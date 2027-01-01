import 'mechanics_board.dart';

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

class _HighestRoll extends Fake implements Random {
  @override
  int nextInt(int max) => max - 1;
}

class _GaugeRoll extends Fake implements Random {
  _GaugeRoll(this.roll, this.size);
  final int roll, size;
  int calls = 0;

  @override
  int nextInt(int max) {
    if (calls++ == 0) {
      expect(max, anyOf(100, 800));
      return roll * max ~/ 800;
    }
    expect(max, size);
    return size - 1;
  }
}

class _CardDraw extends Fake implements Random {
  _CardDraw(this.poolSize, this.index);
  final int poolSize, index;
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
  final foundry = catalog.puzzles.firstWhere((p) => p.id == '041');
  final mooring = catalog.puzzles.firstWhere(
    (p) => p.id == ArcanaReserve.debut,
  );
  final slackWater = openMechanicsBoard();
  ElementStroke strongCascade() {
    final deal = ElementDeal(slackWater);
    for (final cell in ['A1', 'B1', 'C1', 'D1']) {
      deal.board[deal.size.parseCell(cell)] = ElementTile.cup2;
    }
    return deal.inspect([deal.size.parseCell('A1')])!;
  }

  ElementStroke smallCascade() {
    final d = ElementDeal(slackWater);
    d.board[d.size.parseCell('A1')] = ElementTile.cup2;
    d.board[d.size.parseCell('B1')] = ElementTile.cup2;
    return d.inspect([d.size.parseCell('A1')])!;
  }

  ElementStroke suggestedCascade({int? seed}) {
    final deal = ElementDeal(mooring, refillSeed: seed);
    final routes = deal.level.suggestions;
    expect(deal.play(routes.first), isTrue);
    expect(deal.board[routes.last.first], ElementTile.wand);
    return deal.inspect(routes.last)!;
  }

  test('the deal after the Fool teaches a charge on every refill', () {
    final fool = catalog.puzzles.singleWhere((p) => p.awardsFool);
    expect(catalog.next(fool), mooring);
    expect(mooring.elements.guide, isEmpty);
    final routes = mooring.elements.suggestions;
    expect(routes, hasLength(2));
    final opening = ElementDeal(mooring).inspect(routes.first)!;
    expect(opening.kind, ElementMove.trace);
    expect(ArcanaReserve.gain(opening), 0);
    for (final seed in [null, ...List.generate(64, (i) => i)]) {
      final stroke = suggestedCascade(seed: seed);
      expect(stroke.kind, ElementMove.rectangle);
      expect(stroke.cascades, isTrue);
      expect(ArcanaReserve.gain(stroke), 9, reason: 'seed $seed');
    }
  });

  test('only winning commits charge and new stock across deals', () async {
    var saved = ['27', '1', '0'];
    final reserve = ArcanaReserve(
      saved: saved,
      random: _HighestRoll(),
      save: (value) async => saved = value,
    );
    for (final win in [false, true]) {
      reserve.beginDeal();
      reserve.resolve(suggestedCascade(), [ElementTile.fool]);
      expect(reserve.chance, 36);
      for (var i = 0; i < 8; i++) {
        reserve.resolve(suggestedCascade(), [ElementTile.fool]);
      }
      expect(reserve.count(ElementTile.fool), 2);
      await reserve.pendingSave;
      expect(saved.take(2), ['27', '1']);
      reserve.endDeal(won: win);
      await reserve.pendingSave;
      expect(reserve.chance, win ? 0 : 27);
      expect(reserve.count(ElementTile.fool), win ? 2 : 1);
      expect(ArcanaReserve(saved: saved).balance, reserve.balance);
    }
  });

  test('a random replacement uses only eligible cells and costs no move', () {
    final locked = ElementDeal(catalog.puzzles.first);
    final stock = ArcanaReserve(saved: ['0', '1', '0']);
    expect(stock.placeRandomly(locked, ElementTile.fool), isNull);
    expect(stock.count(ElementTile.fool), 1);
    final opening = ElementDeal(catalog.puzzles[92]);
    final eligible = opening.board
        .asMap()
        .keys
        .where(opening.canPlaceArcana)
        .toSet();
    final destinations = <int>{};
    for (var seed = 0; seed < 80; seed++) {
      final reserve = ArcanaReserve(
        saved: ['0', '1', '0'],
        random: Random(seed),
      );
      final deal = ElementDeal(catalog.puzzles[92]);
      final before = [...deal.board];
      final cell = reserve.placeRandomly(deal, ElementTile.fool)!;
      destinations.add(cell);
      expect(eligible, contains(cell));
      before[cell] = ElementTile.fool;
      expect(deal.board, before);
      expect(deal.moves, 0);
      expect(reserve.placeRandomly(deal, ElementTile.fool), isNull);
    }
    expect(destinations.length, greaterThan(1));
  });

  test('the Four fills the gauge once even after earlier awards', () async {
    var saved = ['0', '0', '0', 'wheel=2'];
    final reserve = ArcanaReserve(
      saved: saved,
      save: (s) async => saved = s,
      random: _HighestRoll(),
    );
    final deal = ElementDeal(catalog.puzzles[33]);
    deal.play(deal.lesson!);
    final tap = deal.inspect(deal.lesson!)!;
    expect(
      reserve.resolve(tap, [ElementTile.fool], firstFillLesson: true)?.chance,
      100,
    );
    await reserve.pendingSave;
    final restored = ArcanaReserve(saved: saved, random: _HighestRoll());
    expect(
      restored.resolve(tap, [ElementTile.fool], firstFillLesson: true)?.chance,
      ArcanaReserve.gain(tap),
    );
  });

  test('a reserve book turns after each paid move on an earlier replay', () {
    final deal = ElementDeal(foundry);
    final at = deal.size.parseCell;
    final reserve = ArcanaReserve(saved: ['0', '0', '0', '1', '0']);
    expect(reserve.place(deal, at('C1'), ElementTile.popessRow), isTrue);
    final stroke = [at('A3'), at('A4')];
    for (final cell in stroke) {
      deal.board[cell] = ElementTile.cup;
    }
    expect(deal.play(stroke), isTrue);
    expect(deal.board[at('C1')], ElementTile.popessColumn);
    final sweep = deal.inspect([at('C1')])!;
    expect(sweep.firstImpact, contains(at('C6')));
    expect(sweep.firstImpact, isNot(contains(at('D1'))));
  });

  test('orchard saves unlock the bridge without granting the Emperor', () {
    final progress = catalog.unlockedIndex('cleared:100');
    expect(catalog.puzzles[progress].id, '101');
    expect(catalog.puzzles.take(progress).any((p) => p.awardsEmperor), isFalse);
    final reserve = ArcanaReserve(saved: ['30', '1', '2', '3', '4', 'wheel=2']);
    expect(reserve.count(ElementTile.empress), 4);
    expect(reserve.count(ElementTile.emperor), 0);
    expect(reserve.chance, 30);
  });

  test('an optional opening allows reserve placement and counts for stars', () {
    ElementDeal level(String id) =>
        ElementDeal(catalog.puzzles.firstWhere((p) => p.id == id));
    final orchard = level('095');
    final reserve = ArcanaReserve(saved: ['0', '0', '0', '1', '0']);
    final at = orchard.size.parseCell;
    expect(reserve.place(orchard, at('A4'), ElementTile.popessRow), isTrue);
    expect(orchard.moves, 0);
    expect(orchard.play([at('A4')]), isTrue);
    expect(orchard.freeMoves, 1);

    final nursery = level('092');
    final pip = nursery.board.indexWhere((tile) => tile.pip);
    expect(nursery.canPlaceArcana(pip), isFalse);
    expect(nursery.play(nursery.lesson!), isTrue);
    expect(nursery.freeMoves, 0);
  });

  test('gauge odds stay fixed through all 22 unlocks', () {
    final deal = ElementDeal(slackWater);
    deal.board.fillRange(0, deal.board.length, ElementTile.wand);
    final shape = deal.inspect(
      'B2 C2 C3 B3 B2'.split(' ').map(deal.size.parseCell).toList(),
    )!;
    final slots = {
      ...ArcanaReserve.cards,
      ...ElementTile.values,
    }.take(22).toList();
    final cases = [
      (shape, 2.25),
      (smallCascade(), 4.5),
      (suggestedCascade(), 9.0),
      (strongCascade(), 11.25),
    ];
    for (var size = 1; size <= slots.length; size++) {
      final pool = slots.take(size).toList();
      for (var index = 0; index < size; index++) {
        expect(
          ArcanaReserve.drawCard([...pool, pool.last], _CardDraw(size, index)),
          pool[index],
        );
      }
      for (final (stroke, gain) in cases) {
        for (final half in [false, true]) {
          final chance = 12.375 + gain * (half ? .5 : 1);
          var awarded = 0;
          for (var roll = 0; roll < 800; roll++) {
            final reserve = ArcanaReserve(
              saved: ['12.375', '0', '0'],
              random: _GaugeRoll(roll, size),
            );
            final result = reserve.resolve(stroke, pool, halfRate: half)!;
            if (result.card != null) awarded++;
            if (result.chance != chance ||
                reserve.chance != (result.card == null ? chance : 0)) {
              fail(
                'Incorrect gauge state with $size unlocked cards at roll $roll',
              );
            }
          }
          expect(
            awarded,
            chance * 8,
            reason: '$size unlocked, gain $gain, half $half',
          );
        }
      }
    }
  });

  test('every earned Arcana has one equal slot at every unlock', () {
    for (var n = 1; n <= ArcanaReserve.cards.length; n++) {
      final earned = ArcanaReserve.cards.take(n).toList();
      for (var i = 0; i < n; i++) {
        final reserve = ArcanaReserve(
          saved: ['96', '0', '0'],
          random: _CardDraw(n, i),
        );
        expect(
          reserve.resolve(suggestedCascade(), [...earned, earned.last])!.card,
          earned[i],
        );
      }
    }
  });

  test('legacy stock upgrades and earned chapter awards persist', () async {
    final stroke = suggestedCascade();
    var saved = ['96', '2', '3'];
    final earned = [
      ElementTile.fool,
      ElementTile.magician,
      ElementTile.popessRow,
      ElementTile.empress,
      ElementTile.emperor,
      ElementTile.pope,
      ElementTile.lovers,
      ElementTile.chariot,
      ElementTile.justice,
      ElementTile.hermit,
      ElementTile.wheel,
      ElementTile.strength,
    ];
    for (final (index, chapter) in [
      (3, ElementTile.popessRow),
      (4, ElementTile.empress),
      (5, ElementTile.emperor),
      (6, ElementTile.pope),
      (7, ElementTile.lovers),
      (8, ElementTile.chariot),
      (9, ElementTile.justice),
      (10, ElementTile.hermit),
      (11, ElementTile.wheel),
      (12, ElementTile.strength),
    ]) {
      final reserve = ArcanaReserve(
        saved: saved,
        random: _CardDraw(earned.length, index - 1),
        save: (state) async => saved = state,
      );
      expect(reserve.count(chapter), 0);
      expect(reserve.resolve(stroke, earned)?.card, chapter);
      await reserve.pendingSave;
      expect(saved[index], '1');
      expect(saved.take(3), ['0', '2', '3']);
      expect(ArcanaReserve(saved: saved).count(chapter), 1);
      saved[0] = '96';
    }
    expect(saved, [
      '96',
      '2',
      '3',
      '1',
      '1',
      '1',
      '1',
      '1',
      '1',
      '1',
      '1',
      '1',
      '1',
      'wheel=2',
    ]);
  });

  test(
    'wheel lessons count wins across placements, restarts and reset',
    () async {
      final stroke = smallCascade();
      var saved = <String>[];
      ArcanaReserve restore() => ArcanaReserve(
        saved: saved,
        random: _HighestRoll(),
        save: (snapshot) async => saved = snapshot,
      );
      Future<void> award(ArcanaReserve reserve, {required bool teaches}) async {
        for (var roll = 1; roll <= 23; roll++) {
          final result = reserve.resolve(stroke, [ElementTile.fool])!;
          expect(result.card, roll == 23 ? ElementTile.fool : null);
          expect(result.teachWheel, roll == 23 && teaches);
        }
        final deal = ElementDeal(foundry);
        expect(
          reserve.place(
            deal,
            deal.board.asMap().keys.firstWhere(deal.canPlaceArcana),
            ElementTile.fool,
          ),
          isTrue,
        );
        await reserve.pendingSave;
      }

      await award(restore(), teaches: true);
      await award(restore(), teaches: true);
      await award(restore(), teaches: false);
      await award(restore()..reset(), teaches: true);
    },
  );

  test(
    'a small cascade can award either unlocked trump before the gauge fills',
    () {
      final stroke = smallCascade();
      final awards = <ElementTile>{};
      var misses = 0;
      for (var seed = 0; seed < 512; seed++) {
        final reserve = ArcanaReserve(random: Random(seed));
        final roll = reserve.resolve(stroke, [
          ElementTile.fool,
          ElementTile.magician,
        ])!;
        expect(roll.chance, 4.5);
        if (roll.card case final card?) {
          awards.add(card);
          expect(reserve.count(card), 1);
          expect(reserve.chance, 0);
        } else {
          misses++;
          expect(reserve.chance, 4.5);
        }
      }
      expect(awards, {ElementTile.fool, ElementTile.magician});
      expect(misses, greaterThan(0));
    },
  );

  for (final puzzle in catalog.puzzles) {
    test(
      '${puzzle.id} can use each supported stock card and keeps the others',
      () {
        for (final card in [
          ElementTile.fool,
          ElementTile.magician,
          ElementTile.popessRow,
          ElementTile.empress,
          ElementTile.emperor,
          ElementTile.pope,
          ElementTile.lovers,
          if (int.parse(puzzle.id) >= 175) ElementTile.chariot,
          if (int.parse(puzzle.id) >= 195) ElementTile.justice,
          if (int.parse(puzzle.id) >= 215) ElementTile.hermit,
          if (int.parse(puzzle.id) >= 235) ElementTile.wheel,
          if (int.parse(puzzle.id) >= 255) ElementTile.strength,
        ]) {
          final opening = ElementDeal(puzzle);
          if (!ArcanaReserve.supports(opening, card)) {
            final reserve = ArcanaReserve(
              saved: ['0', for (final _ in ArcanaReserve.cards) '1'],
            );
            expect(reserve.placeRandomly(opening, card), isNull);
            expect(reserve.count(card), 1);
            continue;
          }
          var used = false;
          for (var seed = 0; seed < 48 && !used; seed++) {
            final deal = ElementDeal(puzzle, refillSeed: seed);
            while (deal.lesson != null && !deal.level.optionalGuide) {
              expect(deal.play(deal.lesson!), isTrue);
            }
            if (seed >= 12 && seed % 12 != 0) {
              final steps = sampleMoves(puzzle, seed).skip(deal.moves);
              for (final step in steps.take(seed % 12)) {
                if (deal.remaining <= 1 || deal.finished) break;
                expect(deal.play(step), isTrue);
              }
            }
            int? pickPip() {
              final pips = [
                for (var i = 0; i < deal.board.length; i++)
                  if (deal.canPlaceArcana(i)) i,
              ];
              if (pips.isEmpty) return null;
              return pips[seed % pips.length];
            }

            final reserve = ArcanaReserve(
              saved: ['0', for (final _ in ArcanaReserve.cards) '1'],
            );
            if ((card == ElementTile.emperor ||
                    card == ElementTile.pope ||
                    card == ElementTile.lovers) &&
                !deal.board.any((t) => t.numbered)) {
              final fill = deal
                  .options(traceDepth: 3)
                  .where((s) => s.kind == ElementMove.make)
                  .firstOrNull;
              if (fill != null && deal.remaining > 1) {
                if (!deal.play(fill.path) || deal.finished) continue;
              }
            }
            if ((card == ElementTile.emperor ||
                    card == ElementTile.pope ||
                    card == ElementTile.lovers ||
                    card == ElementTile.justice) &&
                !deal.board.any((t) => t.numbered)) {
              final grow = pickPip();
              if (grow == null) continue;
              expect(reserve.place(deal, grow, ElementTile.empress), isTrue);
              if (!deal.play([grow])) continue;
            }
            final cell = card == ElementTile.pope
                ? deal
                          .options()
                          .where((move) => move.kind == ElementMove.tap)
                          .expand((move) => move.firstImpact)
                          .where(deal.canPlaceArcana)
                          .firstOrNull ??
                      pickPip()
                : pickPip();
            if (cell == null) continue;
            expect(reserve.place(deal, cell, card), isTrue, reason: puzzle.id);
            if (card == ElementTile.lovers) {
              final targets = [
                for (final (i, t) in deal.board.indexed)
                  if (t.numbered) i,
              ];
              if (targets.isEmpty ||
                  !deal.play([cell, targets[seed % targets.length]])) {
                continue;
              }
            } else if (card == ElementTile.pope) {
              final trigger = deal
                  .options()
                  .where((a) => a.resolutions.any((w) => w.echoOrigin != null))
                  .firstOrNull;
              if (trigger == null || !deal.play(trigger.path)) continue;
            } else if (card == ElementTile.wheel) {
              if (!deal.play(List.filled(seed.isEven ? 2 : 3, cell))) continue;
            } else if (!deal.play([cell])) {
              continue;
            }
            expect(reserve.count(card), 0);
            used = true;
          }
          expect(used, isTrue, reason: '${puzzle.id} ${card.name}');
        }
      },
    );
  }
  test(
    'the suggested opening chains, stronger cascades charge the reserve faster',
    () {
      final setup = suggestedCascade();
      final strong = strongCascade();
      expect(setup.kind, ElementMove.rectangle);
      expect(ArcanaReserve.gain(smallCascade()), 4.5);
      expect(ArcanaReserve.gain(setup), 9);
      expect(ArcanaReserve.gain(strong), 11.25);
    },
  );

  test('half-rate cascade charges persist without rounding', () async {
    var saved = <String>[];
    final reserve = ArcanaReserve(
      random: _HighestRoll(),
      save: (snapshot) async => saved = snapshot,
    );
    const earned = [ElementTile.fool];
    for (final (stroke, expected) in [
      (smallCascade(), 2.25),
      (suggestedCascade(), 6.75),
      (strongCascade(), 12.375),
    ]) {
      final roll = reserve.resolve(stroke, earned, halfRate: true)!;
      expect(roll.chance, expected);
      expect(roll.card, isNull);
    }
    await reserve.pendingSave;
    expect(ArcanaReserve(saved: saved).chance, 12.375);
  });

  test('ordinary shapes average about eight rolls per award', () {
    final deal = ElementDeal(slackWater);
    deal.board.fillRange(0, deal.board.length, ElementTile.wand);
    final shape = deal.inspect(
      'B2 C2 C3 B3 B2'.split(' ').map(deal.size.parseCell).toList(),
    )!;
    final reserve = ArcanaReserve(random: _HighestRoll());
    var survival = 1.0;
    var expected = 0.0;
    for (var i = 0; i < 100 && survival > 0; i++) {
      final roll = reserve.resolve(shape, [ElementTile.fool])!;
      expected += survival;
      survival *= 1 - roll.chance / 100;
    }
    expect(survival, 0);
    expect(expected, closeTo(8, .05));
  });

  test('a square and a targetless diamond each charge the gauge once', () {
    final deal = ElementDeal(slackWater);
    deal.board.fillRange(0, deal.board.length, ElementTile.wand);
    final reserve = ArcanaReserve(random: _HighestRoll());
    for (final (move, path, chance) in [
      (ElementMove.rectangle, 'B2 C2 C3 B3 B2', 2.25),
      (ElementMove.diamond, 'C1 D2 C3 B2 C1', 4.5),
    ]) {
      final stroke = deal.inspect(
        path.split(' ').map(deal.size.parseCell).toList(),
      )!;
      expect(stroke.kind, move);
      expect(stroke.resolutions, hasLength(1));
      expect(reserve.resolve(stroke, [ElementTile.fool])!.chance, chance);
    }
    expect(reserve.count(ElementTile.fool), 0);
  });

  test('misses survive restoration and guarantee an unlocked card on the 23rd small cascade', () async {
    final stroke = smallCascade();
    var saved = <String>[];
    ArcanaReserve restore() => ArcanaReserve(
      saved: saved,
      random: _HighestRoll(),
      save: (state) async => saved = state,
    );
    final reserve = restore();
    final simple = ElementDeal(slackWater);
    final path = [0, 1];
    for (final cell in path) {
      simple.board[cell] = ElementTile.wand;
    }
    expect(reserve.resolve(simple.inspect(path)!, [ElementTile.fool]), isNull);
    expect(reserve.resolve(stroke, []), isNull);
    for (var n = 1; n <= 22; n++) {
      expect(reserve.resolve(stroke, [ElementTile.fool])!.card, isNull);
      expect(reserve.chance, 4.5 * n);
    }
    await reserve.pendingSave;
    final restored = restore();
    expect(restored.chance, 99);
    expect(restored.resolve(stroke, [ElementTile.fool]), (
      chance: 100,
      card: ElementTile.fool,
      teachWheel: true,
    ));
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
