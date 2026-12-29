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
    ElementTile? openingTarget,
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
            if (openingTarget != null)
              'W${openingTarget.symbol}WWWWWW'
            else if (wallStrength != null)
              'W#${wallStrength}WWWWWW'
            else
              'WWWWWWWW',
            'WWWW.WWW',
            'WWWWWWWW',
            '..WWWWWW',
            '..WWWWWW',
          ],
          if (openingTarget?.directional ?? false) 'facing': {'B4': 1},
          'goals': {
            if (openingTarget == ElementTile.bell) '|': 3,
            'W': 26,
            'C': 26,
            'a': 43,
            '~': 1,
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
  for (final win in [true, false]) {
    test(
      win
          ? 'closing cascade keeps the win and stops drawing'
          : 'a loss leaves numbered cards in place',
      () {
        final deal = ElementDeal(fixture(rankGoals: false), refillSeed: 0);
        for (final label in ['A1', 'D1', 'H2', 'A6', 'D6', 'H8']) {
          deal.board[at(label)] = ElementTile.wand4;
        }
        expect(deal.finishCascade(), isNull);
        if (win) deal.progress.addAll(deal.level.goals);
        deal.moves = win ? 4 : deal.puzzle.limit;
        if (!win) {
          final settled = List.of(deal.board);
          expect(deal.finishCascade(), isNull);
          expect(deal.board, settled);
          return;
        }
        final moves = deal.moves;
        final stars = deal.stars;
        final progress = Map.of(deal.progress);
        final openings = deal.board.where((tile) => tile.numbered).length;
        final vacancies = deal.board
            .where((tile) => tile == ElementTile.water)
            .length;

        final closing = deal.finishCascade()!;
        final waves = closing.resolutions;
        final frames = waves.map((wave) => wave.refillBefore!).toList();
        expect(
          frames.first.armed,
          ['A1', 'D1', 'H2', 'A6', 'D6', 'H8'].map(at),
        );
        expect(
          waves.where((wave) => wave.origin != null).length,
          greaterThan(openings),
        );
        int emptyCells(List<ElementTile> board) =>
            board.where((tile) => tile == ElementTile.water).length;
        expect(
          frames.take(4).map((frame) => emptyCells(frame.board)),
          everyElement(vacancies),
        );
        var empty = vacancies;
        for (final frame in frames.skip(4)) {
          expect(emptyCells(frame.board), greaterThan(empty));
          empty = emptyCells(frame.board);
        }
        expect(emptyCells(deal.board), greaterThan(empty));
        expect(deal.board.any((tile) => tile.numbered), isFalse);
        expect(deal.finishCascade(), isNull);
        expect(deal.won, win);
        expect(deal.moves, moves);
        expect(deal.stars, stars);
        expect(deal.progress, progress);
      },
    );
  }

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

  atC4[9] = {...atC4[6]!, 'F1', 'F7'};
  atG2[9] = {...atG2[6]!, 'D5'};
  atC4[8] = {...atC4[4]!, 'C1', 'C7', 'F4'};
  atG2[8] = {...atG2[4]!, 'D2', 'G5'};
  atC4[10] = {...atC4[8]!, 'G4', 'H4', 'C8'};
  atG2[10] = {...atG2[8]!, 'A2', 'B2', 'C2', 'G6', 'G7', 'G8'};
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
    ElementTile.nine,
    ElementTile.ten,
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
        test('${trigger.name} respects suit and firing rules at C4', () {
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

          if (trigger == _Trigger.square && card.cardSuit != null) {
            final mark = card.cardSuit!;
            for (final (i, tile) in deal.board.indexed) {
              if (tile.pip) {
                deal.board[i] = mark == ElementTile.wand
                    ? ElementTile.cup
                    : ElementTile.wand;
              }
            }
            for (final cell in [...path, at('C4')]) {
              deal.board[cell] = mark;
            }
            deal.board[at('B1')] = ElementTile.wand;
            deal.board[at('B3')] = ElementTile.blank;
          }
          final stroke = deal.inspect(path)!;
          if (trigger == _Trigger.diamond &&
                  card.cardSuit != ElementTile.coin ||
              trigger == _Trigger.square && card.cardSuit == null) {
            expect(stroke.resolutions.single.origin, isNull);
            expect(stroke.cells, isNot(contains(source)));
            expect(deal.play(path), isTrue);
            expect(deal.moves, 1);
            expect(deal.board, contains(card));
            return;
          }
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
          expect(deal.progress[ElementTile.wand] ?? 0, earlierWands + wands);
        });
      }

      final suit = card.cardSuit;
      if (suit != null) {
        test('filling a blank produces the same blast', () {
          final deal = ElementDeal(
            card.rank > 4 ? fixture(maxRank: card.rank) : puzzle,
          );
          final pips = [
            'F1',
            'E1',
            'D1',
            'C1',
            'B1',
            'A1',
            'A2',
            'B2',
            'B3',
            'C3',
          ].skip(10 - card.rank).map(at);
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
        '$name with ${suit.name} corners fills only the enclosed ordinary blank',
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
          });
          expect(
            wave.targets.intersection({inside, at(edge), outside, cracked}),
            isEmpty,
          );
          expect(d.play(corners), isTrue);
          expect(
            d.board.where((tile) => tile == ElementTile.blank).length,
            greaterThanOrEqualTo(2),
          );
          expect(d.board, contains(ElementTile.cracked));
        },
      );
    }
  }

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
    deal.board[at('D2')] = ElementTile.wand4;
    for (final (i, tile) in deal.board.indexed) {
      if (tile.pip && (i % 8 > 3 || i ~/ 8 > 4)) {
        deal.board[i] = ElementTile.cup;
      }
    }
    final path = ['A1', 'D1', 'D5', 'A5', 'A1'].map(at).toList();
    final waves = deal.inspect(path)!.resolutions;
    expect(waves, hasLength(2));
    expect(waves[1].refillBefore!.board[at('D3')].numbered, isFalse);
  });

  test('a non-target Three joins the chain and fires after its own fall', () {
    final deal = ElementDeal(fixture(rankGoals: false), refillSeed: 2235);
    deal.board[at('D2')] = ElementTile.wand4;
    for (final (i, tile) in deal.board.indexed) {
      if (tile.pip && (i % 8 > 3 || i ~/ 8 > 4)) {
        deal.board[i] = ElementTile.cup;
      }
    }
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

  test('a blast stops at the edge of its footprint even across Salt', () {
    final deal = ElementDeal(puzzle);
    deal.board[at('C4')] = ElementTile.sword2;
    deal.board[at('B4')] = ElementTile.salt;
    deal.board[at('A4')] = ElementTile.salt;
    final shot = deal.inspect([at('C4')])!;
    expect(shot.firstImpact, contains(at('B4')));
    expect(shot.firstImpact, isNot(contains(at('A4'))));
    expect(deal.play(shot.path), isTrue);
    expect(deal.progress[ElementTile.salt], 1);
    expect(deal.board[at('A4')], ElementTile.settling);
  });

  for (final overlay in ElementTile.values.where((t) => t.growingObstacle)) {
    test('a blast reaching ${overlay.name} applies its own hit rule', () {
      final deal = ElementDeal(puzzle);
      final origin = at('C4'), target = at('B4');
      deal.board[origin] = ElementTile.sword2;
      deal.board[target] = ElementTile.cup;
      if (overlay == ElementTile.vine) deal.vines.add(target);
      if (overlay == ElementTile.ink) deal.stains.add(target);
      if (overlay == ElementTile.fence) {
        deal.fences.add(fenceBetween(target, at('A4')));
      }
      final shot = deal.inspect([origin])!.resolutions.single;
      expect(shot.footprint, contains(target));
      final protected = overlay != ElementTile.fence;
      expect(shot.vineHits.contains(target), overlay == ElementTile.vine);
      expect(shot.inkHits.contains(target), overlay == ElementTile.ink);
      expect(shot.disappearing.contains(target), !protected);
      expect(deal.play([origin]), isTrue);
      expect(deal.vines, isEmpty);
      expect(deal.stains, isEmpty);
      expect(deal.fences, isEmpty);
      expect(deal.progress[ElementTile.cup] ?? 0, protected ? 0 : 1);
      if (protected) expect(deal.board[target], ElementTile.cup);
    });
  }

  for (final tile in ElementTile.values.where(
    (t) =>
        !t.numbered &&
        !t.rooted &&
        !t.growingObstacle &&
        !t.boardMark &&
        t != ElementTile.water,
  )) {
    test('a blast reaching ${tile.name} applies its own hit rule', () {
      final deal = ElementDeal(switch (tile) {
        ElementTile.stone => fixture(wallStrength: 1),
        ElementTile.mirror ||
        ElementTile.bell ||
        ElementTile.shield ||
        ElementTile.cogwheel ||
        ElementTile.antimony => fixture(openingTarget: tile),
        _ => puzzle,
      });
      final origin = at('C4'), target = at('B4');
      deal.board[origin] = ElementTile.sword2;
      deal.board[target] = tile;
      final waves = deal.inspect([origin])!.resolutions;
      expect(waves, hasLength(tile == ElementTile.pope ? 2 : 1));
      final shot = waves.first;
      expect(shot.footprint, contains(target));
      final damaged = switch (tile) {
        ElementTile.mirror ||
        ElementTile.blank ||
        ElementTile.stampedWand ||
        ElementTile.stampedCup ||
        ElementTile.stampedSword ||
        ElementTile.stampedCoin ||
        ElementTile.cracked ||
        ElementTile.press ||
        ElementTile.empress ||
        ElementTile.justice ||
        ElementTile.hermit ||
        ElementTile.wheel ||
        ElementTile.chariot ||
        ElementTile.lovers ||
        ElementTile.emperor ||
        ElementTile.fool ||
        ElementTile.magician ||
        ElementTile.elastic ||
        ElementTile.strength ||
        ElementTile.popessRow ||
        ElementTile.popessColumn => false,
        _ => true,
      };
      expect(shot.targets.contains(target), damaged);
      expect(
        shot.disappearing.contains(target),
        damaged &&
            tile != ElementTile.bell &&
            tile != ElementTile.lead &&
            !tile.frozen &&
            tile.hits == 1,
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
        expect(deal.progress[ElementTile.wand], switch (tile) {
          ElementTile.wand || ElementTile.mirror => 4,
          ElementTile.bell || ElementTile.antimony => 6,
          _ => 3,
        });
      }
      if (tile == ElementTile.blank || tile == ElementTile.stampedSword) {
        expect(shot.absorbed, {target: ElementTile.sword});
        expect(deal.board[target], ElementTile.sword);
      } else if (!damaged) {
        expect(deal.board[target], tile.popess ? tile.aged : tile);
      } else if (tile.frozen) {
        expect(deal.board[target], tile.cardSuit);
      } else if (tile.isPhosphorus) {
        expect(
          deal.progress[ElementTile.phosphorus] ?? 0,
          tile.hits == 1 ? 1 : 0,
        );
        if (tile.hits > 1) expect(deal.board[target].hits, tile.hits - 1);
      } else if (tile.grain) {
        expect(deal.progress[ElementTile.salt] ?? 0, tile.hits == 1 ? 1 : 0);
        if (tile.hits > 1) expect(deal.board[target].hits, tile.hits - 1);
      } else if (tile.isSulfur) {
        expect(deal.progress[ElementTile.sulfur], 1);
      } else if (tile == ElementTile.wild) {
        expect(deal.progress, {ElementTile.wand: 3, ElementTile.two: 1});
      } else if (tile == ElementTile.bell) {
        expect(deal.progress[tile], 1);
        expect(deal.board[target], tile);
        expect(shot.pulse, hasLength(3));
      } else if (tile == ElementTile.stone) {
        expect(deal.wallStrengthAt(target), 0);
        expect(deal.board[target], isNot(ElementTile.stone));
        expect(deal.progress[ElementTile.stone], 1);
      }
    });
  }

  test('a Two reduces wall strength from three to two', () {
    final deal = ElementDeal(fixture(wallStrength: 3));
    final origin = at('C4'), wall = at('B4');
    deal.board[origin] = ElementTile.sword2;
    final shot = deal.inspect([origin])!.resolutions.single;
    expect(shot.footprint, contains(wall));
    expect(shot.targets, contains(wall));
    expect(shot.disappearing, isNot(contains(wall)));
    expect(deal.play([origin]), isTrue);
    expect(deal.board[wall], ElementTile.stone);
    expect(deal.wallStrengthAt(wall), 2);
    expect(deal.progress[ElementTile.stone], isNull);
  });
}
