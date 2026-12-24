import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_campaign_probe.dart';
import 'element_replays.dart';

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
    companions: false,
  );
  final foundry = catalog.puzzles.firstWhere((p) => p.id == '041');
  final slackWater = catalog.puzzles.firstWhere(
    (p) => p.id == ArcanaReserve.debut,
  );
  ElementStroke chain(List<String> setup, String followup) {
    final deal = ElementDeal(slackWater);
    List<int> path(String s) => s.split(' ').map(deal.size.parseCell).toList();
    for (final move in setup) {
      expect(deal.play(path(move)), isTrue);
    }
    return deal.inspect(path(followup))!;
  }

  ElementStroke smallCascade() {
    final d = ElementDeal(slackWater);
    d.board[d.size.parseCell('A1')] = ElementTile.cup2;
    d.board[d.size.parseCell('B1')] = ElementTile.cup2;
    return d.inspect([d.size.parseCell('A1')])!;
  }

  ElementStroke suggestedCascade() {
    final deal = ElementDeal(slackWater);
    final routes = deal.level.suggestions;
    expect(routes, hasLength(2));
    expect(deal.play(routes.first), isTrue);
    return deal.inspect(routes.last)!;
  }

  test('a random replacement uses only eligible cells and costs no move', () {
    final destinations = <int>{};
    for (var seed = 0; seed < 80; seed++) {
      final reserve = ArcanaReserve(
        saved: ['0', '1', '0'],
        random: Random(seed),
      );
      final locked = ElementDeal(catalog.puzzles.first);
      expect(reserve.placeRandomly(locked, ElementTile.fool), isNull);
      expect(reserve.count(ElementTile.fool), 1);
      final deal = ElementDeal(catalog.puzzles[92]);
      final before = [...deal.board];
      final eligible = deal.board
          .asMap()
          .keys
          .where(deal.canPlaceArcana)
          .toSet();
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
    final deal = ElementDeal(catalog.puzzles[22]);
    deal.play(deal.lesson!);
    final tap = deal.inspect(deal.lesson!)!;
    expect(
      reserve
          .resolve(
            tap,
            [ElementTile.fool],
            chapterCard: null,
            firstFillLesson: true,
          )
          ?.chance,
      100,
    );
    await reserve.pendingSave;
    final restored = ArcanaReserve(saved: saved, random: _HighestRoll());
    expect(
      restored
          .resolve(
            tap,
            [ElementTile.fool],
            chapterCard: null,
            firstFillLesson: true,
          )
          ?.chance,
      ArcanaReserve.gain(tap),
    );
  });

  test('a reserve book turns after each paid move on an earlier replay', () {
    final deal = ElementDeal(foundry);
    final at = deal.size.parseCell;
    final reserve = ArcanaReserve(saved: ['0', '0', '0', '1', '0']);
    expect(reserve.place(deal, at('F1'), ElementTile.popessRow), isTrue);
    final stroke = [at('A6'), at('B6')];
    expect(deal.play(stroke), isTrue);
    expect(deal.board[at('F1')], ElementTile.popessColumn);
    final sweep = deal.inspect([at('F1')])!;
    expect(sweep.firstImpact, contains(at('F6')));
    expect(sweep.firstImpact, isNot(contains(at('G1'))));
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
    final orchard = level('091');
    final reserve = ArcanaReserve(saved: ['0', '0', '0', '1', '0']);
    final at = orchard.size.parseCell;
    expect(reserve.place(orchard, at('A4'), ElementTile.popessRow), isTrue);
    expect(orchard.moves, 0);
    expect(orchard.play([at('A4')]), isTrue);
    expect(orchard.freeMoves, 1);

    final nursery = level('081');
    final pip = nursery.board.indexWhere((tile) => tile.pip);
    expect(nursery.canPlaceArcana(pip), isFalse);
    expect(nursery.play(nursery.lesson!), isTrue);
    expect(nursery.freeMoves, 0);
  });

  test('the other half is a uniform draw that excludes the chapter card', () {
    const earned = ['Fool', 'Magician', 'Popess', 'Empress'];
    const current = 'Magician';
    final others = [
      for (var i = 0; i < 3; i++)
        ArcanaReserve.drawCard(
          earned,
          current,
          _CardDraw(false, poolSize: 3, index: i),
        ),
    ];
    expect(others, ['Fool', 'Popess', 'Empress']);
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
      final stroke = suggestedCascade();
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
            saved: ['96', '0', '0'],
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
    ];
    for (final (index, chapter) in [
      (3, ElementTile.popessRow),
      (4, ElementTile.empress),
      (5, ElementTile.emperor),
      (6, ElementTile.pope),
      (7, ElementTile.lovers),
      (8, ElementTile.chariot),
    ]) {
      final reserve = ArcanaReserve(
        saved: saved,
        random: _CardDraw(true),
        save: (state) async => saved = state,
      );
      expect(reserve.count(chapter), 0);
      expect(
        reserve.resolve(stroke, earned, chapterCard: chapter)?.card,
        chapter,
      );
      await reserve.pendingSave;
      expect(saved[index], '1');
      expect(saved.take(3), ['0', '2', '3']);
      expect(ArcanaReserve(saved: saved).count(chapter), 1);
      saved[0] = '96';
    }
    expect(saved, ['96', '2', '3', '1', '1', '1', '1', '1', '1', 'wheel=2']);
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
          final result = reserve.resolve(stroke, [
            ElementTile.fool,
          ], chapterCard: null)!;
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
        ], chapterCard: foundry.chapterArcana)!;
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
    test('${puzzle.id} has a winning replay using each earned stock card', () {
      final saved = elementReplays[puzzle.id]?['clear'];
      expect(
        saved,
        isNotNull,
        reason: '${puzzle.id} requires a verified clear',
      );
      final route = saved!
          .split(';')
          .map((step) => step.split(' ').map(puzzle.size.parseCell).toList())
          .toList();
      for (final card in [
        ElementTile.fool,
        ElementTile.magician,
        ElementTile.popessRow,
        ElementTile.empress,
        ElementTile.emperor,
        ElementTile.pope,
        ElementTile.lovers,
      ]) {
        var won = false;
        const attemptsPerPass = 160;
        for (
          var attempt = 0;
          attempt < 2 * attemptsPerPass && !won;
          attempt++
        ) {
          final seed = attempt % attemptsPerPass;
          final deal = ElementDeal(puzzle);
          final guided = deal.level.optionalGuide ? 0 : deal.level.guide.length;
          var prefix = seed < 32
              ? guided
              : max(guided, route.length - 1 - (seed % 6));
          if (attempt >= attemptsPerPass) {
            prefix = guided + seed % max(1, route.length - guided);
          }
          for (final step in route.take(prefix)) {
            expect(deal.play(step), isTrue, reason: puzzle.id);
          }
          int? pickPip() {
            final pips = [
              for (var i = 0; i < deal.board.length; i++)
                if (deal.canPlaceArcana(i)) i,
            ];
            if (pips.isEmpty) return null;
            final pick = attempt < attemptsPerPass ? seed : seed ~/ 3;
            return pips[pick % pips.length];
          }

          final reserve = ArcanaReserve(
            saved: ['0', for (final _ in ArcanaReserve.cards) '1'],
          );
          if ((card == ElementTile.emperor ||
                  card == ElementTile.pope ||
                  card == ElementTile.lovers) &&
              deal.level.maxRank == 0) {
            final grow = pickPip();
            if (grow == null) continue;
            expect(reserve.place(deal, grow, ElementTile.empress), isTrue);
            if (!deal.play([grow])) continue;
          }
          final cell = pickPip();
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
          } else if (!deal.play([cell])) {
            continue;
          }
          expect(reserve.count(card), 0);
          won = probeElementLevel(puzzle, seed, startingDeal: deal).won;
        }
        expect(won, isTrue, reason: '${puzzle.id} ${card.name}');
      }
    });
  }
  test(
    'the suggested opening chains, stronger cascades charge the reserve faster',
    () {
      final setup = suggestedCascade();
      final strong = chain(['F3 F4 G4', 'F3 F4'], 'E2 F3 E4 D3 E2');
      expect(slackWater.id, '022');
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
      (chain(['F3 F4 G4', 'F3 F4'], 'E2 F3 E4 D3 E2'), 12.375),
    ]) {
      final roll = reserve.resolve(
        stroke,
        earned,
        chapterCard: ElementTile.fool,
        halfRate: true,
      )!;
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
      final roll = reserve.resolve(shape, [
        ElementTile.fool,
      ], chapterCard: null)!;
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
      expect(
        reserve.resolve(stroke, [ElementTile.fool], chapterCard: null)!.chance,
        chance,
      );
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
    final path = simple.level.suggestions.first;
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
    for (var n = 1; n <= 22; n++) {
      expect(
        reserve.resolve(stroke, [
          ElementTile.fool,
        ], chapterCard: foundry.chapterArcana)!.card,
        isNull,
      );
      expect(reserve.chance, 4.5 * n);
    }
    await reserve.pendingSave;
    final restored = restore();
    expect(restored.chance, 99);
    expect(
      restored.resolve(stroke, [
        ElementTile.fool,
      ], chapterCard: foundry.chapterArcana),
      (chance: 100, card: ElementTile.fool, teachWheel: true),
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
