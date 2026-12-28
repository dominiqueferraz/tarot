import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/game_audio.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart';

void main() {
  final rules = jsonDecode(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  )['rules'];
  const size = BoardSize(6, 6);
  final at = size.parseCell;
  ElementDeal fixture(
    Map<String, String> pieces, {
    List<String> fences = const [],
    int copperEvery = 0,
    int saltEvery = 0,
    int empressArrival = 0,
    int sulfurEvery = 0,
    int? sulfurStock,
    bool stagedRefills = false,
    Map<String, int> goals = const {'r': 40, '2': 50, '3': 50, '6': 50},
  }) {
    final board = List.filled(36, 'C');
    final ranks = <String, int>{};
    for (final entry in pieces.entries) {
      board[at(entry.key)] = entry.value[0];
      if (entry.value.length > 1) {
        ranks[entry.key] = int.parse(entry.value.substring(1));
      }
    }
    return ElementDeal(
      PuzzleCatalog.parse(
        jsonEncode({
          'version': 3,
          'diamondFrom': '100',
          'rules': rules,
          'puzzles': [
            {
              'id': '100',
              'scene': 'farBank',
              'textKey': 'gatedCrossing',
              'moves': 30,
              'par': 18,
              'board': [
                for (var y = 0; y < 6; y++)
                  board.sublist(y * 6, (y + 1) * 6).join(),
              ],
              'openingValues': ranks,
              'fences': fences,
              'seed': 4567,
              'lesson': [],
              'goals': goals,
              'maxRank': 6,
              'saltEvery': saltEvery,
              'foolArrival': 0,
              'copperEvery': copperEvery,
              'sulfurEvery': sulfurEvery,
              'sulfurStock': ?sulfurStock,
              'stagedRefills': stagedRefills,
              'empressArrival': empressArrival,
            },
          ],
        }),
      ).puzzles.single,
    );
  }

  List<int> route(String s) => s.split(' ').map(at).toList();

  test(
    'a vine blocks tracing, reserve placement, outlines, fills and taps',
    () {
      final d = fixture({'D2': '_', 'F5': 'W2'})
        ..vines.addAll(route('C3 D2 F5'));
      for (final move in [
        'B3 C3',
        'C3 D3',
        'A3 E3 E5 A5 A3',
        'B2 C2 D2 E2',
        'F5',
      ]) {
        expect(d.inspect(route(move)), isNull, reason: move);
        expect(d.play(route(move)), isFalse);
      }
      expect(d.canPlaceArcana(at('C3')), isFalse);
      expect(d.options().any((m) => d.inspect(m.path) == null), isFalse);
      expect(d.moves, 0);
      expect(d.vines, hasLength(3));
    },
  );

  test('only ending the pip trace on the vine frees the trapped card', () {
    final d = fixture({'C3': 'W'})..vines.add(at('C3'));
    expect(d.inspect(route('B3 C3')), isNull);
    expect(d.inspect(route('A3 B3 C3 D3')), isNull);
    expect(d.play(route('A3 B3')), isTrue);
    expect(d.vines, contains(at('C3')));
    expect(d.board[at('C3')], ElementTile.wand);
    final hit = fixture({'C3': 'W'})..vines.add(at('C3'));
    expect(hit.play(route('A3 B3 C3')), isTrue);
    expect(hit.vines, isEmpty);
    expect(hit.board[at('C3')], ElementTile.wand);
  });

  test('a direct blast frees a numbered card without firing it', () {
    final d = fixture({'C6': 'W2', 'D6': 'C3'})..vines.add(at('D6'));
    final m = d.inspect(route('C6'))!;
    expect(m.resolutions.single.vineHits, {at('D6')});
    expect(m.resolutions.single.disappearing, isNot(contains(at('D6'))));
    expect(d.play(m.path), isTrue);
    expect(d.vines, isEmpty);
    expect(d.board[at('D6')], ElementTile.cup3);
    expect(d.inspect(route('D6')), isNotNull);
  });

  test('later chain waves cut several branches and silence growth', () {
    final d = fixture({'A6': 'W2', 'B6': 'W4'})
      ..vines.addAll(route('D6 B4 F1'));
    final m = d.inspect(route('A6'))!;
    final waves = CascadeSounds(82).stroke(d, m, Duration.zero);
    expect(waves.first.detail?.sound, isNot(BoardSound.root));
    expect(waves.last.detail?.sound, BoardSound.root);
    expect(reducedWave(waves).detail?.sound, BoardSound.root);
    expect(m.resolutions.last.vineHits, route('D6 B4').toSet());
    expect(d.vines, hasLength(3));
    expect(d.play(m.path), isTrue);
    expect(d.vines, {at('F1')});
  });

  test('one adjacent branch consistently prefers the goal element', () {
    final puzzle = fixture(
      {'C2': 'r', 'B3': 'a'},
      goals: const {'r': 5},
      saltEvery: 7,
      copperEvery: 5,
    ).puzzle;
    for (var seed = 1; seed <= 100; seed++) {
      ElementDeal start() =>
          ElementDeal(puzzle, refillSeed: seed)..vines.add(at('C3'));
      final d = start(), other = start();
      final m = d.inspect(route('E6 F6'))!;
      expect(
        CascadeSounds(82).stroke(d, m, Duration.zero).single.detail?.sound,
        isNot(BoardSound.root),
      );
      expect(d.play(m.path), isTrue);
      expect(other.play(m.path), isTrue);
      expect(d.vines, other.vines);
      final next = d.vines.difference({at('C3')}).single;
      expect(size.neighbours(at('C3')), contains(next));
      expect(next, at('C2'));
    }
  });

  test('a rail blocks both directions, long outlines and blank fills', () {
    final d = fixture({'D2': '_'}, fences: ['C2 D2', 'B3 C3']);
    for (final text in ['B3 C3', 'C3 B3', 'B2 C2 D2', 'A3 E3 E5 A5 A3']) {
      final path = route(text);
      expect(d.inspect(path), isNull);
      expect(d.play(path), isFalse);
    }
    expect(d.canContinueElementStroke(route('A3 B3 C3')), isFalse);
    expect(d.cardDestinations(route('B2 C2')), isEmpty);
    expect(d.options().any((m) => d.inspect(m.path) == null), isFalse);
    expect(d.inspect(route('A1 F1 F6 A6 A1')), isNotNull);
    expect(d.moves, 0);
    expect(d.fences, hasLength(2));
    expect(() => fixture({}, fences: ['A1 C1']), throwsFormatException);
    expect(
      () => fixture({}, fences: ['A1 A2', 'A2 A1']),
      throwsFormatException,
    );
  });

  test('diagonals can round a post but cannot cut through joined rails', () {
    final d = fixture({}, fences: ['C1 D1']);
    final path = route('C1 E3 C5 A3 C1');
    expect(d.inspect(path), isNotNull);
    d.fences.add(fenceBetween(at('C2'), at('D2')));
    expect(d.inspect(path), isNull);
    expect(d.inspect(path.reversed.toList()), isNull);
  });

  test('a paid turn grows one connected edge with reproducible directions', () {
    final p = fixture({}, fences: ['C3 D3']).puzzle;
    final edges = <Fence>{};
    for (var seed = 1; seed <= 32; seed++) {
      final d = ElementDeal(p, refillSeed: seed);
      final other = ElementDeal(p, refillSeed: seed);
      final path = route('A6 B6');
      expect(d.prepareMove(path), isNotNull);
      expect(d.fences, hasLength(1));
      expect(d.play(path), isTrue);
      expect(other.play(path), isTrue);
      expect(other.fences, d.fences);
      final added = d.fences.difference(p.elements.fences).single;
      expect(
        added,
        isIn([
          for (final pair in [
            'C2 D2',
            'C4 D4',
            'C2 C3',
            'C3 C4',
            'D2 D3',
            'D3 D4',
          ])
            fenceBetween(route(pair).first, route(pair).last),
        ]),
      );
      edges.add(added);
    }
    expect(edges.length, greaterThan(1));
  });

  test(
    'clearing either side opens the rail, stops all growth and allows gravity',
    () {
      for (final side in ['C3 C4', 'D3 D4']) {
        final d = fixture({'C2': 'W', 'D2': 'W'}, fences: ['C3 D3', 'E5 F5']);
        expect(d.play(route(side)), isTrue);
        expect(d.fences, {fenceBetween(at('E5'), at('F5'))});
        expect(d.board[at('${side[0]}4')], ElementTile.wand);
        expect(d.play(route('E5 F5')), isFalse);
        expect(d.play(route('E5 E6')), isTrue);
        expect(d.fences, isEmpty);
        expect(d.play(route('A5 A6')), isTrue);
        expect(d.fences, isEmpty);
      }
    },
  );

  const ring = ['C2 C3', 'C3 C4', 'B3 C3', 'C3 D3'];

  test('fall skips an enclosed card and releases it on the opening wave', () {
    final d = fixture({'C3': 'W', 'C2': 'O', 'D3': 'O'}, fences: ring);
    expect(d.play(route('C6 D6')), isTrue);
    expect(d.enclosedByFence(at('C3')), isTrue);
    expect(d.board[at('C3')], ElementTile.wand);
    expect(d.board[at('C4')], ElementTile.coin);
    expect(d.play(route('C4 D4')), isTrue);
    expect(d.enclosedByFence(at('C3')), isFalse);
    expect(d.board[at('C4')], ElementTile.wand);
  });

  test(
    'edges do not close a fence and a shuffle leaves an enclosed card alone',
    () {
      final d = fixture(
        {'A1': 'F', 'C3': 'W', 'B5': 'S'},
        fences: [...ring, 'A2 B2', 'A1 A2', 'A2 A3'],
      );
      expect(d.enclosedByFence(at('A2')), isFalse);
      final shuffled = d.inspect(route('A1'))!.resolutions.single.targets;
      expect(shuffled, contains(at('B5')));
      expect(shuffled, isNot(contains(at('C3'))));
      expect(d.play(route('A1')), isTrue);
      expect(d.board[at('C3')], ElementTile.wand);
    },
  );

  test('Attraction cannot exchange a fenced card but it can still fire', () {
    final d = fixture({'A1': 'L', 'C3': 'C2'}, fences: ring);
    expect(d.play(route('A1 C3')), isFalse);
    expect(d.play(route('C3 A1')), isFalse);
    expect(d.options().any((m) => m.kind == ElementMove.attract), isFalse);
    expect(d.play(route('C3')), isTrue);
    expect(d.fences, isEmpty);
  });

  test(
    'growth favors the larger share of an unfinished goal and stays random',
    () {
      final p = fixture(
        {'C3': 'W', 'D3': 'S'},
        fences: ['C3 D3'],
        goals: const {'W': 1, 'S': 10},
      ).puzzle;
      int towardWands(bool completed) {
        var hits = 0;
        for (var seed = 0; seed < 192; seed++) {
          final d = ElementDeal(p, refillSeed: seed);
          if (completed) d.progress[ElementTile.wand] = 1;
          expect(d.play(route('A6 B6')), isTrue);
          final added = d.fences.difference(p.elements.fences).single;
          if (added.$1 == at('C3') || added.$2 == at('C3')) hits++;
        }
        return hits;
      }

      final open = towardWands(false), done = towardWands(true);
      expect(open, greaterThan(done + 30));
      expect(open, lessThan(192));
      expect(done, greaterThan(0));
    },
  );

  test(
    'a closed fence blocks traces but leaves taps and outside clears available',
    () {
      final d = fixture({}, fences: ring);
      for (final edge in ring) {
        final cells = route(edge);
        expect(d.inspect(cells), isNull);
        expect(d.inspect(cells.reversed.toList()), isNull);
      }
      expect(d.inspect(route('C3 D4 E3 D2 C3')), isNull);
      expect(d.play(route('A3 B3')), isTrue);
      expect(d.fences, hasLength(3));
      expect(d.fenced(at('C3'), at('B3')), isFalse);

      final tapped = fixture({'C3': 'C2'}, fences: ring);
      expect(tapped.play(route('C3')), isTrue);
      expect(tapped.fences, isEmpty);

      final swept = fixture({}, fences: ring);
      expect(swept.play(route('A1 F1 F6 A6 A1')), isTrue);
      expect(swept.fences, isEmpty);
    },
  );

  test('a later cascade wave can break a rail and suppress growth', () {
    final d = fixture({'B3': 'C2', 'C3': 'C2'}, fences: ['D3 E3', 'A5 A6']);
    final path = route('B3');
    final move = d.inspect(path)!;
    expect(move.resolutions, hasLength(2));
    final waves = CascadeSounds(81).stroke(d, move, Duration.zero);
    expect(waves.first.detail?.sound, isNot(BoardSound.root));
    expect(waves.last.detail?.sound, BoardSound.root);
    expect(reducedWave(waves).detail?.sound, BoardSound.root);
    expect(d.play(path), isTrue);
    expect(d.fences, {fenceBetween(at('A5'), at('A6'))});
  });

  for (final (name, outline, edge) in [
    ('square', 'A1 E1 E5 A5 A1', 'C1'),
    ('rectangle', 'A1 E1 E4 A4 A1', 'C1'),
    ('diamond', 'C1 E3 C5 A3 C1', 'D2'),
  ]) {
    test('a $name hits matches and adds Purification for diamonds', () {
      final path = route(outline);
      for (final corner in [
        ElementTile.wand,
        ElementTile.cup,
        ElementTile.sword,
        ElementTile.coin,
        ElementTile.crystal,
        ElementTile.kindled,
        ElementTile.mercury,
        ElementTile.moltenCopper,
      ]) {
        final deal = fixture(
          {},
          saltEvery: 7,
          goals: {'a': 20, 'u': 20, 'm': 20, 'r': 20},
        );
        for (final cell in path) {
          deal.board[cell] = corner;
        }
        deal.board[at(edge)] = ElementTile.crystal;
        deal.board[at('C3')] = ElementTile.semi;
        deal.board[at('B2')] = ElementTile.sulfur;
        deal.board[at('B4')] = ElementTile.mercury;
        deal.board[at('D4')] = ElementTile.copperIngot;
        deal.board[at('F6')] = corner.base;
        final move = deal.inspect(path)!;
        final expected = {
          for (final (i, tile) in deal.board.indexed)
            if (corner.tracesWith(tile) ||
                name == 'diamond' && tile.traceableElement)
              i,
        };
        expect(move.firstImpact, expected);
        final collected = <ElementTile, int>{};
        for (final i in expected) {
          final tile = deal.board[i];
          if (tile.hits == 1 && deal.level.goals.containsKey(tile.goalKey)) {
            collected.update(tile.goalKey, (v) => v + 1, ifAbsent: () => 1);
          }
        }
        expect(deal.play(path), isTrue);
        expect(deal.progress, collected);
      }
    });
  }

  test('only the matching card blast hits an unrelated grain', () {
    final deal = fixture({'B5': 'C2'}, saltEvery: 7, goals: {'a': 10});
    final path = route('A1 E1 E5 A5 A1');
    for (final i in path) {
      deal.board[i] = ElementTile.wand;
    }
    deal.board[at('B5')] = ElementTile.wand2;
    final grain = at('C5');
    deal.board[grain] = ElementTile.semi;
    final [square, blast] = deal.inspect(path)!.resolutions;
    expect(square.targets, isNot(contains(grain)));
    expect(blast.targets, contains(grain));
    expect(blast.disappearing, isNot(contains(grain)));
    expect(deal.play(path), isTrue);
    expect(deal.board, contains(ElementTile.salt));
  });

  test('Copper and Mercury outlines require four matching pieces', () {
    for (final corner in [ElementTile.copperOre, ElementTile.mercury]) {
      final deal = fixture({});
      final path = route('A1 E1 E5 A5 A1');
      for (final cell in path) {
        deal.board[cell] = corner;
      }
      if (corner.isCopper) deal.board[path[1]] = ElementTile.copperIngot;
      expect(deal.canContinueElementStroke(route('A1 B1 C1 D1 E1 E2')), isTrue);
      expect(deal.inspect(path)?.kind, ElementMove.rectangle);
      for (final other in [ElementTile.wild, ElementTile.salt]) {
        deal.board[path[2]] = other;
        expect(deal.inspect(path), isNull);
      }
    }
  });

  test('element strokes can follow either side of a valid outline', () {
    final deal = fixture({});
    for (final (kind, corners, outline) in [
      (ElementMove.rectangle, 'B2 D2 D4 B4', 'C2 D2 D3 D4 C4 B4 B3 B2 C2'),
      (ElementMove.diamond, 'C1 E3 C5 A3', 'D2 E3 D4 C5 B4 A3 B2 C1 D2'),
    ]) {
      deal.board.fillRange(0, deal.board.length, ElementTile.wand);
      final path = route(outline);
      deal.board[path.first] = ElementTile.salt;
      for (final cell in route(corners)) {
        deal.board[cell] = ElementTile.salt;
      }
      for (final trace in [path, path.reversed.toList()]) {
        for (var length = 2; length < trace.length; length++) {
          expect(
            deal.canContinueElementStroke(trace.take(length).toList()),
            isTrue,
          );
        }
        expect(deal.inspect(trace)?.kind, kind);
      }
    }
  });

  test(
    'staged refills deliver usable forms of Sulfur and Copper in small batches',
    () {
      final deal = fixture(
        {},
        sulfurEvery: 1,
        copperEvery: 1,
        stagedRefills: true,
        goals: const {'u': 12, 'r': 12},
      );
      expect(deal.play(route('A1 F1 F6 A6 A1')), isTrue);

      final sulfur = deal.board.where((tile) => tile.isSulfur);
      final copper = deal.board.where((tile) => tile.isCopper);
      expect(sulfur, hasLength(3));
      expect(sulfur, containsAll([ElementTile.sulfur, ElementTile.kindling]));
      expect(copper, hasLength(3));
      expect(
        copper,
        containsAll([ElementTile.moltenCopper, ElementTile.copperIngot]),
      );
    },
  );

  test('a Sulfur trace can refill with kindled powder beside a burnout', () {
    final deal = fixture(
      {'F5': 'u', 'F6': 'u'},
      sulfurEvery: 1,
      stagedRefills: true,
      goals: const {'u': 12},
    );
    deal.board[at('F4')] = ElementTile.burning;
    final trace = route('F5 F6');
    expect(deal.play(trace, showSpread: true), isTrue);
    expect(deal.lastSpread!.flames, {at('F6')});
    expect(deal.lastSpread!.board[at('F2')], ElementTile.kindled);
    expect(deal.progress[ElementTile.sulfur], 2);
    expect(deal.board[at('F3')], ElementTile.kindled);
    expect(deal.lastAged, isEmpty);

    expect(deal.play(route('A5 A6'), showSpread: true), isTrue);
    expect(deal.board[at('F3')], ElementTile.burning);
    expect(deal.lastSpread, isNull);
    expect(deal.play(route('B5 B6'), showSpread: true), isTrue);
    expect(deal.lastSpread!.flames, contains(at('F3')));
    expect(deal.progress[ElementTile.sulfur], 2);
  });

  for (final element in ElementLevel.stagedElements) {
    test('five blasts age only opening ${element.name}', () {
      final deal = fixture(
        {
          for (final cell in ['B4', 'C4', 'D4', 'E4', 'F4']) cell: 'C2',
        },
        sulfurEvery: element.isSulfur ? 1 : 0,
        saltEvery: element.grain ? 1 : 0,
        copperEvery: element.isCopper ? 1 : 0,
        goals: {element.symbol: 40},
      );
      deal.board[at('A6')] = element;
      final tap = route('B4');
      final waves = deal.inspect(tap)!.resolutions;
      expect(waves.map((wave) => wave.origin), route('B4 C4 D4 E4 F4'));
      final refills = waves.skip(1).map((wave) => wave.refillBefore!).toList();
      for (final refill in refills) {
        expect(refill.falls.values, contains(greaterThan(0)));
        expect(refill.board[at('A6')], element);
        expect(
          refill.board.where((tile) => tile.base == element),
          everyElement(element),
        );
      }
      expect(refills.first.board[at('B3')], element);
      expect(refills[1].falls[at('B4')], 1);
      expect(refills[1].board[at('B4')], element);
      expect(refills.first.board[at('C3')], isNot(element));
      expect(refills[1].board[at('C3')], element);
      expect(refills[2].falls[at('C4')], 1);
      expect(refills[2].board[at('C4')], element);

      expect(deal.play(tap), isTrue);
      expect(deal.moves, 1);
      expect(deal.board[at('A6')], element.aged);
      final arrivals = [
        for (final (cell, tile) in deal.board.indexed)
          if (cell != at('A6') && tile.base == element) cell,
      ];
      expect(arrivals, containsAll(route('B4 C4')));
      expect(arrivals.map((cell) => deal.board[cell]), everyElement(element));

      expect(deal.play(route('A2 A3')), isTrue);
      expect(deal.moves, 2);
      expect(deal.board[at('A6')], element.aged.aged);
      expect(deal.board[at('B4')], element.aged);
      expect(deal.board[at('C4')], element.aged);
    });

    test(
      'a second blast leaves incoming ${element.name} at its dealt stage',
      () {
        final deal = fixture(
          {'C4': 'C2', 'D4': 'C2'},
          sulfurEvery: element.isSulfur ? 1 : 0,
          saltEvery: element.grain ? 1 : 0,
          copperEvery: element.isCopper ? 1 : 0,
          goals: {element.symbol: 12},
        );
        deal.board[at('F6')] = element;
        final tap = route('C4');
        final waves = deal.inspect(tap)!.resolutions;
        expect(waves, hasLength(2));
        final refill = waves.last.refillBefore!;
        expect(refill.board[at('B1')], element);
        expect(refill.board[at('F6')], element);

        expect(deal.play(tap), isTrue);
        expect(deal.board[at('B1')], element);
        expect(deal.board[at('F6')], element.aged);
        expect(deal.moves, 1);
      },
    );
  }

  test('Sulfur refills wait for room in the collectible stock', () {
    final deal = fixture(
      {'A5': 'u', 'A6': 'u'},
      sulfurEvery: 1,
      sulfurStock: 2,
      goals: const {'u': 80},
    );

    expect(deal.play(route('F1 F2')), isTrue);
    expect(deal.board.where((tile) => tile.isSulfur), hasLength(2));
    expect(deal.board[at('A5')], ElementTile.kindling);
    expect(deal.board[at('A6')], ElementTile.kindling);

    expect(deal.play(route('A5 A6')), isTrue);
    expect(deal.progress[ElementTile.sulfur], 2);
    expect(deal.board.where((tile) => tile.isSulfur), hasLength(2));
    expect(
      deal.board.where((tile) => tile == ElementTile.sulfur),
      hasLength(2),
    );
  });

  test('Copper ages once after the move, fresh draws wait, and conversion can complete a Coin corner', () {
    final deal = fixture({
      'A6': 'r',
      'B6': 'i',
      'B5': 'O',
      'C5': 'O',
      'C6': 'O',
    }, copperEvery: 1);
    expect(deal.inspect(route('B5 C5 C6 B6 B5')), isNull);
    expect(deal.play(route('F1 F2')), isTrue);
    expect(deal.board[at('A6')], ElementTile.moltenCopper);
    expect(deal.board[at('F1')], ElementTile.copperOre);
    expect(deal.board[at('B6')], ElementTile.coin);
    expect(deal.inspect(route('B5 C5 C6 B6 B5'))!.kind, ElementMove.rectangle);
    expect(deal.play(route('E1 E2')), isTrue);
    expect(deal.board[at('F1')], ElementTile.moltenCopper);
    expect(deal.board[at('A6')], ElementTile.copperIngot);
    expect(deal.play(route('D1 D2')), isTrue);
    expect(deal.board[at('A6')], ElementTile.coin);
    expect(deal.progress, isEmpty);
  });
  test(
    'Copper stages trace together before sparks unlock and never mix with pips',
    () {
      final deal = fixture({'A5': 'r', 'A6': 'i', 'B6': 'l', 'B5': 'W'});
      expect(deal.inspect(route('A5 B5')), isNull);
      expect(deal.inspect(route('A5 A6 B6 B5 A5')), isNull);
      expect(deal.inspect(route('A5 B6')), isNull);
      deal.board[at('B5')] = ElementTile.salt;
      expect(deal.inspect(route('A5 B5')), isNull);
      expect(deal.play(route('A5 A6 B6')), isTrue);
      expect(deal.progress, {ElementTile.copperOre: 3});
    },
  );
  test('a Six reaches two diagonal steps and its chain ages surviving Copper just once', () {
    final deal = fixture({
      'C3': 'S6',
      'E5': 'W2',
      'D4': 'l',
      'B4': 'i',
      'F6': 'r',
    });
    final turn = deal.inspect(route('C3'))!;
    expect(
      turn.resolutions.first.footprint,
      route('A1 B2 D2 E1 A5 B4 D4 E5').toSet(),
    );
    expect(turn.resolutions.length, greaterThanOrEqualTo(2));
    expect(deal.play(route('C3')), isTrue);
    expect(deal.moves, 1);
    expect(deal.progress[ElementTile.copperOre], 2);
    expect(deal.progress[ElementTile.six], 1);
    expect(deal.progress[ElementTile.two], greaterThanOrEqualTo(1));
    expect(deal.board[at('F6')], ElementTile.moltenCopper);
  });
  test('Mercury reads the ordinary pips before an ingot becomes one', () {
    final deal = fixture({'B6': 'm', 'A6': 'i', 'C6': 'r', 'B5': 'l'});
    expect(deal.play(route('F1 F2')), isTrue);
    expect(deal.board[at('A6')], ElementTile.coin);
    expect(deal.play(route('E1 E2')), isTrue);
    expect(deal.board[at('A6')], ElementTile.mercury);
    expect(deal.progress, isEmpty);
  });
  test('a rooted pip stays while the column falls past it and clears as a rectangle corner', () {
    final deal = fixture({'C3': 'B', 'C2': 'W'});
    expect(deal.canPlaceArcana(at('C3')), isFalse);
    expect(deal.play(route('C5 C6')), isTrue);
    expect(deal.rooted, {at('C3')});
    expect(deal.board[at('C3')], ElementTile.cup);
    expect(deal.board[at('C5')], ElementTile.wand);
    expect(deal.fallRows[at('C5')], 3);
    expect(deal.play(route('A3 C3 C4 A4 A3')), isTrue);
    expect(deal.rooted, isEmpty);
  });
  test('unfilled press and rooted pip survive the Fool shuffle in place', () {
    final deal = fixture({'A1': 'F', 'B4': 'A', 'C3': '='});
    expect(deal.play(route('A1')), isTrue);
    expect(deal.board[at('B4')], ElementTile.wand);
    expect(deal.board[at('C3')], ElementTile.press);
    expect(deal.rooted, {at('B4')});
    expect(deal.presses, {at('C3')});
  });
  test('a reserve Empress can grow up to Six on an unnumbered board', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final puzzle = catalog.savedDealPuzzle(catalog.puzzles[2], 80);
    final deal = ElementDeal(puzzle);
    expect(deal.level.maxRank, 0);
    final center = deal.size.parseCell('C3');
    final cells = deal.size.neighbours(center).toList();
    deal.board[center] = ElementTile.empress;
    deal.board[cells.first] = ElementTile.wand5;
    deal.board[cells.last] = ElementTile.wand6;
    final stroke = deal.inspect([center])!;
    expect(stroke.cells, contains(cells.first));
    expect(stroke.cells, isNot(contains(cells.last)));
  });

  test('Grow previews eligible neighbours, preserves suit, settles and spends one move without rank credit', () {
    final deal = fixture({
      'C5': 'E',
      'C4': 'W',
      'B5': 'W4',
      'C6': 'O5',
      'D5': 'B',
    });
    final stroke = deal.inspect(route('C5'))!;
    expect(stroke.kind, ElementMove.grow);
    expect(stroke.cells, route('C4 B5 C6').toSet());
    expect(deal.gains(stroke), 0);
    expect(deal.play(route('C5')), isTrue);
    expect(deal.moves, 1);
    expect(deal.board.contains(ElementTile.empress), isFalse);
    expect(deal.board[at('C5')], ElementTile.wand2);
    expect(deal.board[at('B5')], ElementTile.wand5);
    expect(deal.board[at('C6')], ElementTile.coin6);
    expect(deal.board[at('D5')], ElementTile.cup);
    expect(deal.rooted, {at('D5')});
    expect(deal.progress, isEmpty);
  });
  test('Grow with a capped Six, a root, ice and a press leaves the board, move budget and supply intact', () {
    final deal = fixture({
      'C5': 'E',
      'C4': '=',
      'B5': 'w',
      'C6': 'O6',
      'D5': 'B',
    });
    final before = [...deal.board];
    expect(deal.inspect(route('C5')), isNull);
    expect(deal.play(route('C5')), isFalse);
    expect(deal.board, before);
    expect(deal.moves, 0);
    expect(deal.arrivals, 0);
  });
  test('the same fill falls from a plain blank but waits in the press through a queued chain', () {
    final plain = fixture({'C3': '_'});
    final press = fixture({'C3': '='});
    final fill = route('A4 B4 C4 C3');
    expect(plain.play(fill), isTrue);
    expect(press.play(fill), isTrue);
    expect(plain.formedAt, at('C4'));
    expect(press.formedAt, at('C3'));
    expect(press.presses, {at('C3')});
    expect(press.board[at('C3')], ElementTile.cup3);
    expect(press.progress, isEmpty);
    press.board[at('D4')] = ElementTile.wand3;
    final chain = press.inspect(route('D4'))!;
    final queued = chain.resolutions[1];
    expect(queued.origin, at('C3'));
    expect(queued.refillBefore!.falls[at('C3')], 0);
    expect(queued.refillBefore!.presses, {at('C3')});
    expect(queued.footprint, route('B2 D2 B4 D4').toSet());
    expect(press.play(route('D4')), isTrue);
    expect(press.presses, isEmpty);
    expect(press.progress[ElementTile.three], 2);
  });
  test('the press holds a formed card through a subsequent flame fall, and cannot be used for reserve placement', () {
    final deal = fixture({'C3': '=', 'C6': 'h'});
    expect(deal.play(route('A4 B4 C4 C3'), showSpread: true), isTrue);
    expect(deal.formedAt, at('C3'));
    expect(deal.canPlaceArcana(at('C3')), isFalse);
    expect(deal.board[at('C3')], ElementTile.cup3);
    expect(deal.presses, {at('C3')});
  });
  test(
    'the Popess sweeps Copper and an empty press with ordinary hit rules',
    () {
      final deal = fixture({'A3': 'P', 'C3': '=', 'D3': 'l'});
      final sweep = deal.inspect(route('A3'))!;
      expect(sweep.cells, containsAll(route('C3 D3')));
      expect(deal.play(route('A3')), isTrue);
      expect(deal.progress[ElementTile.copperOre], 1);
      expect(deal.presses, isEmpty);
    },
  );
  test(
    'a rectangle collects an ingot and leaves an enclosed press blank fixed',
    () {
      final deal = fixture({'B3': '=', 'C3': 'i'});
      final path = route('A2 D2 D4 A4 A2');
      for (final i in path) {
        deal.board[i] = ElementTile.copperOre;
      }
      expect(deal.play(path), isTrue);
      expect(deal.progress, {ElementTile.copperOre: 5});
      expect(deal.presses, {at('B3')});
      expect(deal.board[at('B3')], ElementTile.press);
    },
  );
  test('reserve placement respects anchors and Grow promotes a pressed Three in place', () {
    final deal = fixture({'B5': 'B', 'C3': '=', 'A6': 'r'});
    final reserve = ArcanaReserve(saved: ['0', '0', '0', '0', '1']);
    expect(reserve.place(deal, at('B5'), ElementTile.empress), isFalse);
    expect(reserve.place(deal, at('C3'), ElementTile.empress), isFalse);
    expect(deal.play(route('A4 B4 C4 C3')), isTrue);
    expect(reserve.place(deal, at('C3'), ElementTile.empress), isFalse);
    expect(reserve.count(ElementTile.empress), 1);
    expect(reserve.place(deal, at('D3'), ElementTile.empress), isTrue);
    expect(deal.moves, 1);
    expect(deal.board[at('A6')], ElementTile.moltenCopper);
    expect(deal.inspect(route('D3'))!.cells, contains(at('C3')));
    expect(deal.play(route('D3')), isTrue);
    expect(deal.moves, 2);
    expect(reserve.count(ElementTile.empress), 0);
    expect(deal.board[at('C3')], ElementTile.cup4);
    expect(deal.presses, {at('C3')});
    expect(deal.board[at('A6')], ElementTile.copperIngot);
  });
  test('ordinary refills and retries never supply the Empress', () {
    final one = fixture({}, empressArrival: 1);
    final two = fixture({}, empressArrival: 1);
    for (final deal in [one, two]) {
      expect(deal.play(route('A1 A2')), isTrue);
      expect(deal.board, isNot(contains(ElementTile.empress)));
    }
    expect(one.board, two.board);
    expect(one.arrivals, two.arrivals);
  });
}
