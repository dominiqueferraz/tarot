import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

enum _Trigger { tap, square, diamond, chain }

void main() {
  final catalog = jsonDecode(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ) as Map<String, dynamic>;
  PuzzleDefinition fixture({
    int? wallStrength,
    int maxRank = 4,
    bool rankGoals = true,
  }) => PuzzleCatalog.parse(
    jsonEncode({
      'version': 3,
      'rules': catalog['rules'],
      'diamondFrom': '001',
      'puzzles': [
        {
          'id': '001',
          'scene': 'farBank',
          'textKey': 'gatedCrossing',
          'moves': 18,
          'par': 16,
          'board': [
            'WWWWWW..',
            'WWWWWWWW',
            'WWWWWWWW',
            wallStrength == null ? 'WWWWWWWW' : 'W#${wallStrength}WWWWWW',
            'WWWW.WWW',
            'WWWWWWWW',
            '..WWWWWW',
            '..WWWWWW',
          ],
          'goals': {
            'W': 26,
            'C': 26,
            'a': 43,
            'u': 1,
            '#': 1,
            if (rankGoals) ...{'2': 1, '3': 1, '4': 1},
          },
          'seed': 194906,
          'maxRank': maxRank,
          'saltEvery': 4,
          'foolArrival': 32,
          'lesson': [],
        },
      ],
    }),
  ).puzzles.single;
  final puzzle = fixture();
  final at = puzzle.size.parseCell;
  final atC4 = {
    6: {'A2', 'B3', 'D3', 'E2', 'B5', 'D5', 'A6', 'E6'},
    5: {'B3', 'C3', 'D3', 'B4', 'D4', 'B5', 'C5', 'D5'},
    2: {'C3', 'B4', 'D4', 'C5'},
    3: {'B3', 'D3', 'B5', 'D5'},
    4: {'C2', 'C3', 'A4', 'B4', 'D4', 'E4', 'C5', 'C6'},
  };
  final atG2 = {
    6: {'F1', 'F3', 'H3', 'E4'},
    5: {'F1', 'F2', 'H2', 'F3', 'G3', 'H3'},
    2: {'F2', 'H2', 'G3'},
    3: {'F1', 'F3', 'H3'},
    4: {'E2', 'F2', 'H2', 'G3', 'G4'},
  };

  atC4[8] = {...atC4[4]!, 'C1', 'C7', 'F4'};
  atG2[8] = {...atG2[4]!, 'D2', 'G5'};
  atC4[7] = atC4[3]!.union(atC4[4]!);
  atG2[7] = atG2[3]!.union(atG2[4]!);
  final numberedCards = {
    ElementTile.two,
    ElementTile.three,
    ElementTile.four,
    ElementTile.five,
    ElementTile.six,
    ElementTile.seven,
    ElementTile.eight,
    for (final suit in [
      ElementTile.wand,
      ElementTile.cup,
      ElementTile.sword,
      ElementTile.coin,
    ])
      for (final rank in atC4.keys) suit.filledCard(rank),
  };
  test('the blast cases cover every numbered card', () {
    expect(
      ElementTile.values.where((tile) => tile.numbered).toSet(),
      numberedCards,
    );
  });

  for (final card in numberedCards) {
    group(card.name, () {
      final footprint = atC4[card.rank]!.map(at).toSet();
      for (final trigger in _Trigger.values) {
        test('${trigger.name} fires the full footprint from C4', () {
          final deal = ElementDeal(puzzle);
          final source = at(trigger == _Trigger.tap ? 'C4' : 'C3');
          deal.board[source] = card;
          deal.board[at(trigger == _Trigger.square ? 'B1' : 'B4')] =
              ElementTile.blank;
          deal.board[at('B5')] = ElementTile.blank;
          if (trigger == _Trigger.chain) {
            deal.board[at('D4')] = ElementTile.cup3;
          }
          final path = switch (trigger) {
            _Trigger.tap => [source],
            _Trigger.square => ['B2', 'D2', 'D4', 'B4', 'B2'].map(at).toList(),
            _Trigger.diamond => ['C2', 'D3', 'C4', 'B3', 'C2'].map(at).toList(),
            _Trigger.chain => [at('D4')],
          };

          if (trigger == _Trigger.diamond) {
            for (final cell in path) {
              deal.board[cell] = ElementTile.coin;
            }
          }

          final stroke = deal.inspect(path)!;
          expect(
            stroke.resolutions,
            hasLength(trigger == _Trigger.tap ? 1 : 2),
          );
          final shot = stroke.resolutions.last;
          final refill = shot.refillBefore;
          if (trigger == _Trigger.tap) {
            expect(refill, isNull);
          } else {
            expect(refill!.armed, [at('C4')]);
            expect(refill.falls[at('C4')], 1);
            expect(refill.board[at('C4')], card);
          }
          final settled = refill?.board ?? deal.board;
          final blank = at([3, 6].contains(card.rank) ? 'B5' : 'B4');
          expect(settled[blank], ElementTile.blank);
          final suit = card.cardSuit;
          expect(shot.absorbed, {
            if (suit != null)
              for (final cell in footprint.where(
                (i) => settled[i] == ElementTile.blank,
              ))
                cell: card.rank == 2 ? suit : suit.filledCard(card.rank - 1),
          });
          expect(shot.origin, at('C4'));
          expect(shot.footprint, footprint);
          expect(
            shot.targets,
            footprint.where((i) => settled[i] != ElementTile.blank).toSet(),
          );
          expect(shot.disappearing, {at('C4'), ...shot.targets});
          final wands = shot.targets
              .where((i) => settled[i] == ElementTile.wand)
              .length;
          final earlierWands = refill?.progress[ElementTile.wand] ?? 0;
          expect(deal.play(path), isTrue);
          expect(deal.moves, 1);
          expect(deal.progress[ElementTile.wand], earlierWands + wands);
        });
      }

      final suit = card.cardSuit;
      if (suit != null) {
        test('filling a blank produces the same blast', () {
          final deal = ElementDeal(
            card.rank > 4 ? fixture(maxRank: card.rank) : puzzle,
          );
          final pips = [
            'D1',
            'C1',
            'B1',
            'A1',
            'A2',
            'B2',
            'B3',
            'C3',
          ].skip(8 - card.rank).map(at);
          for (final cell in pips) {
            deal.board[cell] = suit;
          }
          final endpoint = at('C4');
          deal.board[endpoint] = ElementTile.blank;
          expect(deal.play([...pips, endpoint]), isTrue);
          expect(deal.formedAt, endpoint);
          expect(deal.board[endpoint], card);
          final shot = deal.inspect([endpoint])!.resolutions.first;
          expect(shot.origin, endpoint);
          expect(shot.footprint, footprint);
          expect(deal.play([endpoint]), isTrue);
        });
      }

      test('clips shots at the board edge and skips water', () {
        final deal = ElementDeal(puzzle);
        deal.board[at('G2')] = card;
        final shot = deal.inspect([at('G2')])!.resolutions.single;
        final expected = atG2[card.rank]!.map(at).toSet();
        expect(shot.footprint, expected);
        expect(shot.targets, expected);
        expect(shot.disappearing, {at('G2'), ...expected});
      });
    });
  }

  for (final (name, path, edge) in [
    ('square', 'B2 F2 F6 B6 B2', 'C2'),
    ('rectangle', 'B2 F2 F4 B4 B2', 'C2'),
    ('diamond', 'D1 F3 D5 B3 D1', 'C2'),
  ]) {
    for (final suit in [ElementTile.cup, ElementTile.salt]) {
      test(
        '$name with ${suit.name} corners resolves ordinary and cracked blanks',
        () {
          final d = ElementDeal(puzzle);
          final corners = path.split(' ').map(at).toList();
          for (final cell in corners) {
            d.board[cell] = suit;
          }
          final inside = at('D3'), outside = at('G3'), cracked = at('C3');
          for (final cell in [inside, at(edge), outside]) {
            d.board[cell] = ElementTile.blank;
          }
          d.board[cracked] = ElementTile.cracked;
          d.board[at('C1')] = ElementTile.sword;
          d.board[at('D2')] = ElementTile.coin;
          final action = d.inspect(corners)!;
          final wave = action.resolutions.single;
          expect(wave.absorbed, {
            inside: suit.pip ? ElementTile.cup2 : ElementTile.coin2,
            at(edge): suit.pip ? ElementTile.cup2 : ElementTile.sword2,
          });
          expect(
            wave.disappearing.intersection({
              inside,
              at(edge),
              outside,
              cracked,
            }),
            isEmpty,
          );
          expect(d.play(corners), isTrue);
          expect(d.progress[ElementTile.two], isNull);
          expect(
            d.board.where((tile) => tile == ElementTile.cracked),
            hasLength(1),
          );
          expect(
            d.board.indexed
                .where(
                  (entry) =>
                      entry.$2.numbered &&
                      (d.fallRows[entry.$1] ?? 0) <= d.size.rowOf(entry.$1),
                )
                .map((entry) => entry.$2),
            unorderedEquals(wave.absorbed.values),
          );
          expect(d.board[outside], ElementTile.blank);
        },
      );
    }
  }

  test('element fills scan each square ring clockwise from north', () {
    final d = ElementDeal(puzzle);
    final path = 'B2 F2 F4 B4 B2'.split(' ').map(at).toList();
    final center = at('D3');
    for (var i = 0; i < d.board.length; i++) {
      if (d.board[i].pip) d.board[i] = ElementTile.sulfur;
    }
    d.board[center] = ElementTile.blank;
    d.board[at('C3')] = ElementTile.press;
    d.board[at('D2')] = ElementTile.frozenCoin;
    d.board[at('E2')] = ElementTile.sword3;
    d.board[at('E3')] = ElementTile.wild;
    Map<int, ElementTile> fills() =>
        d.inspect(path)!.resolutions.first.absorbed;
    expect(fills(), isEmpty);
    d.board[at('C1')] = ElementTile.wand;
    expect(fills(), {center: ElementTile.wand2});
    d.board[at('F3')] = ElementTile.cup;
    expect(fills(), {center: ElementTile.cup2});
    d.board[at('D1')] = ElementTile.coin;
    expect(fills(), {center: ElementTile.coin2});
    d.board[at('C2')] = ElementTile.sword;
    expect(fills(), {center: ElementTile.sword2});
    d.board[at('E4')] = ElementTile.wand;
    expect(fills(), {center: ElementTile.wand2});
  });

  test('a top-edge blank skips off-board cells and never wraps rows', () {
    final d = ElementDeal(puzzle);
    final path = 'A1 D1 D3 A3 A1'.split(' ').map(at).toList();
    for (final cell in path) {
      d.board[cell] = ElementTile.mercury;
    }
    d.board[at('B1')] = ElementTile.blank;
    d.board[at('C1')] = ElementTile.sword;
    d.board[at('A2')] = ElementTile.blank;
    d.board[at('H1')] = ElementTile.coin;
    d.board[at('B2')] = ElementTile.mercury;
    d.board[at('B3')] = ElementTile.mercury;
    expect(d.inspect(path)!.resolutions.single.absorbed, {
      at('B1'): ElementTile.sword2,
      at('A2'): ElementTile.sword2,
    });
  });

  test('a Two made by an element square fires only after a later hit', () {
    final d = ElementDeal(puzzle);
    final path = 'B2 D2 D4 B4 B2'.split(' ').map(at).toList();
    for (final cell in path) {
      d.board[cell] = ElementTile.copperOre;
    }
    d.board[at('C2')] = ElementTile.cup2;
    d.board[at('C3')] = ElementTile.blank;
    final waves = d.inspect(path)!.resolutions;
    expect(waves.first.absorbed, {at('C3'): ElementTile.wand2});
    expect(waves[1].refillBefore!.armed, [at('C3')]);
    expect(waves[1].refillBefore!.board[at('C4')], ElementTile.wand2);
    expect(waves[1].refillBefore!.progress[ElementTile.two], isNull);
    expect(waves[1].targets, contains(at('C4')));
    expect(waves.last.origin, at('C4'));
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.two], 2);
  });

  test(
    'a blank falls as a Two, then another blast sets it off in the same move',
    () {
      final deal = ElementDeal(puzzle);
      deal.board[at('C4')] = ElementTile.cup3;
      deal.board[at('B3')] = ElementTile.blank;
      deal.board[at('D3')] = ElementTile.wand4;
      deal.board[at('A4')] = ElementTile.blank;

      final waves = deal.inspect([at('C4')])!.resolutions;
      expect(waves.map((wave) => wave.origin), ['C4', 'D4', 'B4'].map(at));
      expect(waves.first.absorbed, {at('B3'): ElementTile.cup2});
      final firstFall = waves[1].refillBefore!;
      expect(firstFall.armed, [at('D4')]);
      expect(firstFall.falls[at('B4')], 1);
      expect(firstFall.board[at('B4')], ElementTile.cup2);
      expect(firstFall.progress[ElementTile.two], isNull);
      expect(waves[1].targets, contains(at('B4')));
      final nextFall = waves[2].refillBefore!;
      expect(nextFall.armed, [at('B4')]);
      expect(nextFall.board[at('B4')], ElementTile.cup2);
      expect(waves[2].footprint, ['A4', 'C4', 'B3', 'B5'].map(at).toSet());
      expect(waves[2].absorbed, {at('A4'): ElementTile.cup});

      expect(deal.play([at('C4')]), isTrue);
      expect(deal.progress[ElementTile.two], 1);
      expect(deal.progress[ElementTile.three], 1);
      expect(deal.progress[ElementTile.four], 1);
      expect(deal.board[at('A4')], ElementTile.cup);
      expect(deal.moves, 1);
    },
  );

  test('completing a rank does not return it to the cascade supply', () {
    final deal = ElementDeal(puzzle);
    deal.progress[ElementTile.three] = deal.level.goals[ElementTile.three]!;
    deal.board[at('D2')] = ElementTile.sword4;
    final path = ['A1', 'D1', 'D5', 'A5', 'A1'].map(at).toList();
    final waves = deal.inspect(path)!.resolutions;
    expect(waves, hasLength(2));
    expect(waves[1].refillBefore!.board[at('D3')].numbered, isFalse);
  });

  test('a non-target Three joins the chain and fires after its own fall', () {
    final deal = ElementDeal(fixture(rankGoals: false));
    deal.board[at('D2')] = ElementTile.sword4;
    final path = ['A1', 'D1', 'D5', 'A5', 'A1'].map(at).toList();
    final waves = deal.inspect(path)!.resolutions;
    expect(waves, hasLength(3));
    final four = waves[1], three = waves[2];
    expect(four.origin, at('D5'));
    expect(four.refillBefore!.armed, [at('D5')]);
    expect(deal.board[at('D3')], ElementTile.wand);
    expect(four.refillBefore!.board[at('D3')], ElementTile.wand3);
    expect(four.targets, contains(at('D3')));
    expect(four.disappearing, isNot(contains(at('D3'))));
    expect(three.refillBefore!.armed, [at('D7')]);
    expect(three.refillBefore!.falls[at('D7')], 4);
    expect(three.refillBefore!.board[at('D7')], ElementTile.wand3);
    expect(three.origin, at('D7'));
    expect(three.footprint, {'C6', 'E6', 'C8', 'E8'}.map(at).toSet());
    expect(deal.play(path), isTrue);
    expect(deal.moves, 1);
  });

  for (final tile in ElementTile.values.where(
    (t) => !t.numbered && !t.rooted && t != ElementTile.water,
  )) {
    test('a blast reaching ${tile.name} applies its own hit rule', () {
      final deal = tile == ElementTile.stone
          ? ElementDeal(fixture(wallStrength: 2))
          : ElementDeal(puzzle);
      final origin = at('C4'), target = at('B4');
      deal.board[origin] = ElementTile.sword2;
      deal.board[target] = tile;
      final waves = deal.inspect([origin])!.resolutions;
      expect(waves, hasLength(tile == ElementTile.pope ? 2 : 1));
      final shot = waves.first;
      expect(shot.footprint, contains(target));
      final damaged = switch (tile) {
        ElementTile.blank ||
        ElementTile.stampedWand ||
        ElementTile.stampedCup ||
        ElementTile.stampedSword ||
        ElementTile.stampedCoin ||
        ElementTile.cracked ||
        ElementTile.press ||
        ElementTile.empress ||
        ElementTile.lovers ||
        ElementTile.emperor ||
        ElementTile.fool ||
        ElementTile.magician ||
        ElementTile.popessRow ||
        ElementTile.popessColumn => false,
        _ => true,
      };
      expect(shot.targets.contains(target), damaged);
      expect(
        shot.disappearing.contains(target),
        damaged && !tile.frozen && tile.hits == 1,
      );
      expect(deal.play([origin]), isTrue);
      if (tile == ElementTile.pope) {
        expect(waves.last.echoOrigin, origin);
        expect(waves.last.footprint, shot.footprint);
        expect(deal.progress[ElementTile.two], 1);
        final landed = waves.last.refillBefore!.board;
        final wands = shot.footprint.where(
          (i) => landed[i] == ElementTile.wand,
        );
        expect(wands, hasLength(3));
        expect(deal.progress[ElementTile.wand], 3 + wands.length);
      } else {
        expect(
          deal.progress[ElementTile.wand],
          tile == ElementTile.wand ? 4 : 3,
        );
      }
      if (tile == ElementTile.blank || tile == ElementTile.stampedSword) {
        expect(shot.absorbed, {target: ElementTile.sword});
        expect(deal.board[target], ElementTile.sword);
      } else if (!damaged) {
        expect(deal.board[target], tile.popess ? tile.aged : tile);
      } else if (tile.frozen) {
        expect(deal.board[target], tile.cardSuit);
      } else if (tile.grain) {
        expect(deal.progress[ElementTile.salt] ?? 0, tile.hits == 1 ? 1 : 0);
        if (tile.hits > 1) expect(deal.board[target].hits, tile.hits - 1);
      } else if (tile.isSulfur) {
        expect(deal.progress[ElementTile.sulfur], 1);
      } else if (tile == ElementTile.wild) {
        expect(deal.progress, {ElementTile.wand: 3, ElementTile.two: 1});
      } else if (tile == ElementTile.stone) {
        expect(deal.wallStrengthAt(target), 0);
        expect(deal.board[target], isNot(ElementTile.stone));
        expect(deal.progress[ElementTile.stone], 1);
      }
    });
  }

  test('a Two reduces wall strength from three to one', () {
    final deal = ElementDeal(fixture(wallStrength: 3));
    final origin = at('C4'), wall = at('B4');
    deal.board[origin] = ElementTile.sword2;
    final shot = deal.inspect([origin])!.resolutions.single;
    expect(shot.footprint, contains(wall));
    expect(shot.targets, contains(wall));
    expect(shot.disappearing, isNot(contains(wall)));
    expect(deal.play([origin]), isTrue);
    expect(deal.board[wall], ElementTile.stone);
    expect(deal.wallStrengthAt(wall), 1);
    expect(deal.progress[ElementTile.stone], isNull);
  });
}
