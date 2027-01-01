import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';

import 'blind_adapter.dart';
import 'blind_player.dart';

import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'numbered_ranks.dart';

ElementDeal board(
  String mark,
  Object cells,
  int amount, {
  int maxRank = 10,
  String? gold,
  bool salt = false,
  bool sulfur = false,
  ElementTile first = ElementTile.cup,
  String? extraCover,
}) => ElementDeal(
  PuzzleCatalog.parse(
    jsonEncode({
      'version': 3,
      'diamondFrom': '240',
      'puzzles': [
        {
          'id': '240',
          'scene': 'wheel240',
          'textKey': 'wheel240',
          'board': [
            if (mark == 'flower') '✿CCCCCCC' else '${first.symbol}CCCCCCC',
            ...List.filled(7, 'CCCCCCCC'),
          ],
          ?extraCover: ['A1'],
          'maxRank': maxRank,
          'seed': 41,
          if (mark == 'gilding' || gold != null)
            'tuning': {'gildedCell': gold ?? 'A1'},
          if (gold != null) 'gilding': true,
          'goals': {
            'W': 40,
            if (gold != null) 'gilding': 64,
            if (salt) 'a': 4,
            if (sulfur) 'u': 8,
            mark: amount,
          },
          if (sulfur) 'sulfurEvery': 4,
          if (sulfur) 'sulfurLines': true,
          'moves': 24,
          'foolArrival': 0,
          'saltEvery': salt ? 4 : 0,
          'lesson': [],
          if (mark != 'flower')
            (mark == 'gilding' || mark == 'ink') ? mark : '${mark}s': cells,
        },
      ],
    }),
  ).puzzles.single,
);

void main() {
  for (final outline in [
    'B2 F2 F6 B6 B2',
    'B2 F2 F5 B5 B2',
    'D2 F4 D6 B4 D2',
  ]) {
    test('$outline ignores matching pieces under remote covers', () {
      for (final mark in ['scroll', 'shutter', 'vine', 'ink']) {
        for (final tile in [
          ElementTile.wand,
          ElementTile.salt,
          ElementTile.wand.filledCard(2),
        ]) {
          final d = board(mark, ['A1'], 1);
          final path = outline.split(' ').map(d.size.parseCell).toList();
          d.board[0] = tile;
          for (final i in path) {
            d.board[i] = tile.grain ? tile : ElementTile.wand;
          }
          final action = d.inspect(path)!;
          final seen = shapeHits(
            visible(d),
            path.take(4).toList(),
            tile.grain ? Tile.salt : Tile.wand,
            diamond: action.kind == ElementMove.diamond,
          );
          expect(seen, isNot(contains(0)), reason: '$mark $tile');
          expect(action.firstImpact, isNot(contains(0)), reason: '$mark $tile');
          expect(d.play(path), isTrue);
          expect(d.covered(0), isTrue, reason: '$mark $tile');
          expect(d.halfOpenScrolls, isEmpty);
          expect(d.openShutters, isEmpty);
        }
      }
    });

    test('$outline hits enclosed covers without needing a matching piece', () {
      for (final mark in ['scroll', 'shutter', 'flower', 'vine', 'ink']) {
        final d = board(mark, ['D4'], 1);
        final at = d.size.parseCell;
        final cell = at('D4');
        final path = outline.split(' ').map(at).toList();
        if (mark == 'flower') {
          d.flowers
            ..clear()
            ..add(cell);
          d.board[0] = ElementTile.coin;
          d.board[cell] = ElementTile.flower;
        } else {
          d.board[cell] = ElementTile.crystal;
        }
        for (final i in path) {
          d.board[i] = ElementTile.wand;
        }
        final action = d.inspect(path)!;
        final wave = action.resolutions.first;
        expect(action.firstImpact, contains(cell), reason: mark);
        expect(wave.targets, isNot(contains(cell)));
        if (mark == 'flower') expect(wave.seedFlights[cell], hasLength(3));
        expect(d.play(path), isTrue);
        switch (mark) {
          case 'scroll':
            expect(d.halfOpenScrolls, hasLength(1));
          case 'shutter':
            expect(d.openShutters, {cell});
          case 'flower':
            expect(d.flowers, isEmpty);
          case 'vine':
            expect(d.vines, isEmpty);
          case 'ink':
            expect(d.stains, isEmpty);
        }
        if (mark != 'flower' && mark != 'scroll') {
          expect(d.board, contains(ElementTile.crystal));
        }
      }
    });
  }

  test(
    'a diamond advances border and interior gates but skips a remote purified grain',
    () {
      final d = board('canal', ['B4 C4 D4 E4', 'B7 C7 D7 E7', 'C3 D3 E3 F3'], 6);
      final at = d.size.parseCell;
      for (final cell in ['D4', 'D7', 'E3']) {
        d.board[at(cell)] = ElementTile.crystal;
      }
      final path = 'D2 F4 D6 B4 D2'.split(' ').map(at).toList();
      expect(d.inspect(path)!.firstImpact, containsAll([at('D4'), at('D7'), at('E3')]));
      expect(d.play(path), isTrue);
      expect(d.filledCanalCells, {at('D4'), at('E3')});
    },
  );

  test(
    'a rectangle opens and then releases an enclosed Scroll on the next move',
    () {
      final d = board('scroll', ['D4'], 1);
      final at = d.size.parseCell;
      final path = 'B2 F2 F6 B6 B2'.split(' ').map(at).toList();
      for (final i in path) {
        d.board[i] = ElementTile.wand;
      }
      expect(d.play(path), isTrue);
      expect(d.halfOpenScrolls, {at('D6')});
      expect(d.inspect(path), isNull);
      final follow = 'B2 F2 F7 B7 B2'.split(' ').map(at).toList();
      for (final i in follow) {
        d.board[i] = ElementTile.wand;
      }
      expect(d.inspect(follow)!.resolutions.first.spellPaths, isNotEmpty);
      expect(d.play(follow), isTrue);
      expect(d.progress[ElementTile.scroll], 1);
    },
  );

  test('longer canal routes keep independent gates', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final levels = catalog.puzzles.where((p) => p.elements.canals.isNotEmpty);
    expect(levels.first.id, '072');
    final counts = <int>{};
    for (final p in levels) {
      final routes = p.elements.canals;
      counts.add(routes.length);
      final cells = <int>{};
      for (final route in routes) {
        expect(route.length, greaterThanOrEqualTo(3), reason: p.id);
        for (final cell in route) {
          expect(
            cells.add(cell),
            isTrue,
            reason: '${p.id} ${p.size.cellLabel(cell)}',
          );
        }
      }
      expect(p.elements.canalCells, cells);
      final seeds = routes.length * 2;
      expect(p.elements.goals[ElementTile.canal], cells.length - seeds);
      final d = ElementDeal(p);
      expect(d.canalGates, routes.map((route) => route[2]));
      expect(cells.where(d.hasWater), hasLength(seeds));
    }
    expect(counts, {1, 2, 3});
  });
  test('resuming 253 preserves the three independent canal gates', () async {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final puzzle = catalog.puzzles[252];
    String? saved;
    final active = ActiveDeal(puzzle, (value) async {
      saved = value;
    });
    final path = 'A3 B3 B4'.split(' ').map(puzzle.size.parseCell).toList();
    expect(active.elements.play(path), isTrue);
    active.move(path);
    await active.pending;
    final resumed = ActiveDeal.restore(saved!, catalog, 253, null)!.elements;
    expect(resumed.progress[ElementTile.canal], 1);
    expect(resumed.canalGates, hasLength(3));
    expect(resumed.canalGates, active.elements.canalGates);
    expect(resumed.filledCanalCells, active.elements.filledCanalCells);
    expect(resumed.board, active.elements.board);
  });

  test('each canal owns its seeds, active gate and future cells', () {
    final d = board('canal', ['A1 B1 C1 D1', 'A2 B2 C2 D2', 'A3 B3 C3 D3'], 6);
    for (final cell in [2, 3]) {
      d.board[cell - 1] = ElementTile.cup;
      d.board[cell] = ElementTile.cup;
      expect(d.play([cell - 1, cell]), isTrue);
      expect(d.hasWater(cell), isTrue);
      expect(d.canalGates, containsAll([10, 18]));
      expect(d.hasWater(10), isFalse);
      expect(d.hasWater(18), isFalse);
    }
    expect(d.canalGates, [10, 18]);
    expect(d.progress[ElementTile.canal], 2);
    expect(d.filledCanalCells, {2, 3});
  });

  test('even shared seeds and perpendicular crossings are rejected', () {
    for (final routes in [
      ['A1 B1 C1', 'A1 A2 A3'],
      ['A3 B3 C3 D3', 'C1 C2 C3 C4'],
      ['A1 B1 C1 D1', 'E1 E2 D2 D1'],
    ]) {
      expect(
        () => board(
          'canal',
          routes,
          routes.fold<int>(0, (total, r) => total + r.split(' ').length - 2),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'reason',
            contains('overlap'),
          ),
        ),
      );
    }
  });

  test(
    'one trace can open two independent gates without skipping either route',
    () {
      final d = board('canal', ['A1 B1 C1 D1', 'A2 B2 C2 D2'], 4);
      expect(d.play([2, 10]), isTrue);
      expect(d.canalGates, [3, 11]);
      expect(d.progress[ElementTile.canal], 2);
      expect(d.play([3, 11]), isTrue);
      expect(d.canalGates, isEmpty);
      expect(d.filledCanalCells, {2, 3, 10, 11});
    },
  );

  test('rotation moves water and gates together without scoring', () {
    final d = board('canal', ['A1 B1 C1 D1', 'A2 B2 C2 D2'], 4);
    expect(d.play([1, 2]), isTrue);
    d.board[4] = ElementTile.wheel;
    expect(d.play([4, 4]), isTrue);
    expect(d.filledCanalCells, {23});
    expect(d.canalGates, [31, 22]);
    expect(d.progress[ElementTile.canal], 1);
    expect(d.hasWater(7), isTrue);
  });

  test('a later cascade wave opens the gate once', () {
    final d = board('canal', ['D2 C2 B2 A2'], 2);
    d.board[0] = d.board[1] = ElementTile.cup4;
    final sound = MarkSounds(d);
    final blast = d.inspect([0])!;
    expect(blast.firstImpact, isNot(contains(9)));
    expect(blast.waveImpact(1), contains(9));
    expect(d.play([0]), isTrue);
    expect(sound.changes(d), [BoardSound.bubble]);
    expect(d.canalGates, [8]);
    expect(d.progress[ElementTile.canal], 1);
  });

  test('a gate lets a live element use its usual interaction', () {
    final d = board('canal', ['A1 B1 C1 D1'], 2, sulfur: true);
    d.board[2] = ElementTile.sulfur;
    expect(d.endsOnElement([0, 1, 2]), isTrue);
    expect(d.play([0, 1, 2]), isTrue);
    expect(d.hasWater(2), isTrue);
    expect(d.canalGates, [3]);
  });
  test('canals share a dry-square target and never block their pieces', () {
    final d = board('canal', [
      'A1 B1 C1 D1 E1 F1',
      'A2 B2 C2 D2 E2 F2 G2 H2',
    ], 10);
    expect(d.level.canalTarget, 10);
    expect(d.canalGates, [2, 10]);
    expect(d.hasWater(0), isTrue);
    expect(d.hasWater(1), isTrue);
    expect(d.hasWater(2), isFalse);
    expect(d.filledCanalCells, isEmpty);
    expect(d.covered(2), isFalse);
    expect(d.play([4, 5]), isTrue);
    expect(d.canalGates, [2, 10]);
    final sounds = MarkSounds(d);
    expect(d.play([2, 3]), isTrue);
    expect(sounds.changes(d), contains(BoardSound.bubble));
    expect(d.canalGates, [3, 10]);
    expect(d.progress[ElementTile.canal], 1);
    for (final route in d.level.canals) {
      for (final i in route.skip(2)) {
        if (d.hasWater(i)) continue;
        d.board[i] = ElementTile.cup;
        d.board[i - 1] = ElementTile.cup;
        expect(d.play([i - 1, i]), isTrue);
        expect(d.hasWater(i), isTrue);
      }
    }
    expect(d.progress[ElementTile.canal], 10);
    expect(d.canalGates, isEmpty);
    expect(d.level.canals.expand((r) => r).every(d.hasWater), isTrue);
  });
  test('canal routes reject seed credit, overlaps, gaps and excess canals', () {
    for (final routes in [
      ['A1 B1 C1'],
      ['A1 B1 C1 D1', 'D1 E1 F1'],
      ['A1 B1 D1 E1 F1'],
      ['A1 B1 C1', 'A2 B2 C2', 'A3 B3 C3', 'A4 B4 C4'],
    ]) {
      expect(
        () => board('canal', routes, routes.length == 4 ? 4 : 3),
        throwsFormatException,
      );
    }
  });
  test(
    'a refill pauses each missed goal independently and preserves scarce stock',
    () {
      final puzzle = board('scroll', ['H8'], 1, sulfur: true).puzzle;
      const wand = ElementTile.wand, sulfur = ElementTile.sulfur;
      const incoming = {0, 1};
      for (final pace in [
        RefillPace.standard,
        RefillPace.blazing,
        RefillPace.retryAgain,
      ]) {
        final d = ElementDeal(puzzle, pace: pace);
        d.board.fillRange(2, 14, wand);
        d.board.fillRange(14, 18, sulfur);
        d.board[0] = wand;
        d.board[1] = sulfur;
        d.progress[wand] = 4;
        d.paceGoalSupply(incoming, {wand: 40, sulfur: 8});
        expect(d.board[0], wand);
        expect(d.board[1] == sulfur, pace == RefillPace.retryAgain);
        d.board[1] = sulfur;
        d.progress[sulfur] = 1;
        d.paceGoalSupply(incoming, {wand: 36, sulfur: 8});
        expect(d.board[0] == wand, pace == RefillPace.retryAgain);
        expect(d.board[1], sulfur);
        d.board.fillRange(14, 18, ElementTile.cup);
        d.paceGoalSupply(incoming, {sulfur: 7});
        expect(d.board[1], sulfur);
        d.board.fillRange(14, 18, sulfur);
        d.moves = puzzle.limit - 4;
        d.paceGoalSupply(incoming, {sulfur: 7});
        expect(d.board[1], sulfur);
      }
    },
  );

  test('opening covers prefer available goal elements, then other elements', () {
    final puzzles = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ).puzzles;
    for (final p in puzzles) {
      final d = ElementDeal(p);
      final reserved = <int>{};
      final turns = <BoardTurn>[];
      var size = p.size;
      for (final path in p.elements.guide) {
        for (final cell in path) {
          reserved.add(turns.reversed.fold(cell, (i, turn) => turn.cell(i)));
        }
        if (BoardTurn.isChoice(path)) {
          final turn = BoardTurn(size, clockwise: path.length == 2);
          turns.add(BoardTurn(turn.after, clockwise: !turn.clockwise));
          size = turn.after;
        }
      }
      for (final i in d.scrolls) {
        expect(
          d.level.refills(d.board[i].base),
          isTrue,
          reason:
              '${p.id} cannot replace ${d.board[i]} at ${d.size.cellLabel(i)}',
        );
      }
      int priority(int i) {
        final t = d.board[i];
        if (!t.coverElement) return t.pip ? 2 : 3;
        return d.level.goals.containsKey(
              t == ElementTile.gold ? ElementTile.nugget : t.goalKey,
            )
            ? 0
            : 1;
      }

      final free = Iterable<int>.generate(d.board.length).where(
        (i) =>
            !reserved.contains(i) &&
            !d.covered(i) &&
            !d.occupied(i) &&
            d.board[i].coverElement,
      );
      for (final i in Iterable<int>.generate(d.board.length).where(
        (i) => d.covered(i) && !d.flowers.contains(i) && !reserved.contains(i),
      )) {
        expect(
          free.any(
            (j) =>
                (!d.scrolls.contains(i) || d.level.refills(d.board[j].base)) &&
                priority(j) < priority(i),
          ),
          isFalse,
          reason: '${p.id} ${d.size.cellLabel(i)}',
        );
      }
    }
  });

  test('spreading covers use unfinished elements ahead of pips', () {
    for (final mark in ['vine', 'ink']) {
      final d = board(mark, ['E5'], 1, sulfur: true);
      final targets = [35, 37];
      d.board[targets.first] = ElementTile.sulfur;
      d.board[targets.last] = ElementTile.silver;
      expect(d.play([0, 1]), isTrue);
      expect(d.covered(targets.first), isTrue, reason: mark);
    }
  });

  test('matching pips hit Stone and enter only the open face', () {
    for (final piece in ['#2', '[', ']']) {
      final source = jsonDecode(
        File(PuzzleCatalog.assetPath).readAsStringSync(),
      );
      final level = {
        'id': '240',
        'scene': 'wheel240',
        'textKey': 'wheel240',
        'maxRank': 10,
        'board': ['CC${piece}CCCCC', ...List.filled(7, 'CCCCCCCC')],
        'goals': {piece[0]: 1, 'W': 20},
        'seed': 41,
        'moves': 24,
        'lesson': [],
        'saltEvery': 0,
        'foolArrival': 0,
        if (piece != '#2') 'facing': {'C1': 3},
      };
      source['puzzles'] = [level];
      source['diamondFrom'] = '240';
      final d = ElementDeal(
        PuzzleCatalog.parse(jsonEncode(source)).puzzles.single,
      );
      if (piece != '#2') expect(d.inspect([4, 3, 2]), isNull);
      expect(d.inspect([1, 2]), isNull);
      expect(d.play([0, 1, 2]), isTrue);
      if (piece == '#2') {
        expect(d.wallStrengthAt(2), 1);
        expect(d.play([4, 3, 2]), isTrue);
      }
      expect(d.progress[ElementTile.read(piece[0])], 1);
    }
  });
  test('animal and home cells are clear on every opening', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    for (final puzzle in catalog.puzzles.where(
      (p) => p.elements.hasCompanion,
    )) {
      final d = ElementDeal(puzzle);
      expect(d.covered(d.animalCell!), isFalse);
      expect(d.covered(d.homeCell!), isFalse);
    }
  });

  test('013 reveals a neighbour and casts Water at every pace', () {
    final puzzle = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ).puzzles[12];
    for (final pace in RefillPace.values) {
      final reveals = <ElementTile>{};
      final firstDraws = <String>{};
      for (final seed in [
        null,
        ...List.generate(24, (i) => i),
        2147483648,
        4294967295,
      ]) {
        final d = ElementDeal(
          pace.targets(puzzle),
          pace: pace,
          refillSeed: seed,
        );
        final cell = d.size.parseCell('E4');
        expect(d.scrolls.length + d.pendingUnits(ElementTile.scroll), 3);
        final paths = d.level.suggestions;
        expect(paths, hasLength(2));
        expect(d.board[cell], ElementTile.salt);
        late ElementTile revealed;
        for (final (i, path) in paths.indexed) {
          final sounds = MarkSounds(d);
          expect(path.last, cell);
          expect(d.play(path), isTrue);
          if (i == 0 && seed != null) {
            firstDraws.add(
              [
                for (final fall in d.fallRows.entries)
                  if (fall.value > d.size.rowOf(fall.key))
                    d.board[fall.key].name,
              ].join(','),
            );
          }
          expect(d.halfOpenScrolls, i == 0 ? {cell} : isEmpty);
          expect(d.covered(cell), i == 0);
          if (i == 0) {
            revealed = d.board[cell];
            reveals.add(revealed);
            expect(revealed.traceable, isTrue);
            expect(
              d.board.indexed.any(
                (e) =>
                    e.$1 != cell &&
                    !d.covered(e.$1) &&
                    (d.size.rowOf(cell) - d.size.rowOf(e.$1)).abs() <= 1 &&
                    (d.size.columnOf(cell) - d.size.columnOf(e.$1)).abs() <=
                        1 &&
                    revealed.tracesWith(e.$2),
              ),
              isTrue,
            );
          } else {
            expect(d.board[cell], revealed);
          }
          expect(d.progress[ElementTile.scroll], i);
          expect(sounds.changes(d), contains(BoardSound.root));
        }
        expect(d.scrolls.length + d.pendingUnits(ElementTile.scroll), 2);
      }
      expect(reveals.length, greaterThan(1));
      expect(firstDraws.length, greaterThan(1), reason: pace.name);
    }
  });

  for (final scroll in [false, true]) {
    test(
      '${scroll ? "Scroll" : "Blast"} charges a press and fires cracks before gravity',
      () {
        final d = board('scroll', ['D4'], 1);
        d.inscriptions[27] = ScrollSpell.fire;
        d.halfOpenScrolls.add(27);
        final path = scroll ? [25, 26, 27] : [27];
        if (!scroll) {
          d.scrolls.clear();
          d.halfOpenScrolls.clear();
          d.inscriptions.clear();
          d.board[27] = ElementTile.wand4;
        }
        d.board[19] = ElementTile.cracked;
        d.board[35] = ElementTile.press;
        d.presses.add(35);
        final stroke = d.inspect(path)!;
        final waves = stroke.resolutions;
        final sounds = CascadeSounds(240).stroke(d, stroke, Duration.zero);
        expect(
          sounds.first.detail?.sound,
          scroll ? BoardSound.sweepColumn : BoardSound.crack,
        );
        expect(waves.first.absorbed[19]?.rank, scroll ? 2 : 3);
        expect(waves.first.absorbed[35]?.rank, scroll ? 2 : 3);
        expect(waves[1].origin, 19);
        final view = visible(d);
        final estimate = cascadeEstimate(
          view,
          path,
          scroll ? path : blastEstimate(view, 27, 27, estimate: true),
        );
        expect(estimate.waves, 2);
        expect(waves[1].refillBefore!.falls, isEmpty);
        expect(waves[1].refillBefore!.board[19], waves.first.absorbed[19]);
        expect(waves[1].targets, contains(scroll ? 18 : 10));
        expect(d.play(path), isTrue);
        expect(d.board[35], waves.first.absorbed[35]);
        expect(d.presses, contains(35));
        expect(d.board, isNot(contains(ElementTile.water)));
        expect(d.play([35]), isTrue);
        expect(d.presses, isNot(contains(35)));
      },
    );
  }

  test('a charged press stays fixed until a later blast arms it', () {
    final puzzle = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ).puzzles[81];
    final d = ElementDeal(puzzle);
    final at = d.size.parseCell;
    d.board[at('D3')] = ElementTile.wand4;
    d.board[at('D2')] = ElementTile.cracked;
    final path = [at('D3')];
    final waves = d.inspect(path)!.resolutions;
    final press = at('D4');
    expect(waves.map((wave) => wave.origin), [
      at('D3'),
      at('D2'),
      at('E3'),
      press,
    ]);
    for (final wave in waves.skip(1)) {
      expect(wave.refillBefore!.presses, contains(press));
      expect(wave.refillBefore!.board[press], ElementTile.wand3);
    }
    expect(d.play(path), isTrue);
    expect(d.presses, isNot(contains(press)));
  });

  test('a reflected spell counts the mirror and both legs', () {
    final d = board('scroll', ['D4'], 1);
    d.inscriptions[27] = ScrollSpell.water;
    d.halfOpenScrolls.add(27);
    d.board[29] = ElementTile.mirror;
    d.facing[29] = 0;
    d.board[13] = ElementTile.blank;
    final wave = d.inspect([25, 26, 27])!.resolutions.single;
    expect(wave.absorbed[13]?.rank, 5);
  });

  test('nested and simultaneous cracks finish before the first fall', () {
    final d = board('scroll', ['D4'], 1);
    d.inscriptions[27] = ScrollSpell.fire;
    d.halfOpenScrolls.add(27);
    d.board[11] = ElementTile.cracked;
    d.board[35] = ElementTile.cracked;
    d.board[18] = ElementTile.cracked;
    final path = [25, 26, 27];
    final waves = d.inspect(path)!.resolutions;
    expect(waves.skip(1).map((w) => w.origin), [11, 35, 18]);
    for (final wave in waves.skip(1)) {
      expect(wave.refillBefore!.falls, isEmpty);
    }
    expect(d.play(path), isTrue);
    expect(d.board, isNot(contains(ElementTile.water)));
    expect(d.moves, 1);
  });

  test('Scrolls respect locked ranks, stamps, gaps and covers', () {
    final d = board('scroll', ['D4'], 1, maxRank: 4);
    d.inscriptions[27] = ScrollSpell.fire;
    d.halfOpenScrolls.add(27);
    d.board[19] = ElementTile.stampedSword;
    d.board[11] = ElementTile.blank;
    d.vines.add(11);
    d.board[35] = ElementTile.water;
    d.board[43] = ElementTile.stampedCup;
    d.board[51] = ElementTile.blank;
    d.board[59] = ElementTile.blank;
    final wave = d.inspect([25, 26, 27])!.resolutions.single;
    expect(wave.absorbed.keys, unorderedEquals([19, 43, 51]));
    expect(wave.absorbed[19], ElementTile.sword.filledCard(2));
    expect(wave.absorbed[43], ElementTile.cup.filledCard(3));
    expect(wave.absorbed[51]!.rank, 4);
  });

  test('Scroll suits vary across seeds and stay stable through preview', () {
    final puzzle = board('scroll', ['D4'], 1).puzzle;
    final suits = <ElementTile?>{};
    for (var seed = 0; seed < 32; seed++) {
      final d = ElementDeal(puzzle, refillSeed: seed);
      d.inscriptions[27] = ScrollSpell.water;
      d.halfOpenScrolls.add(27);
      d.board[28] = ElementTile.blank;
      final path = [25, 26, 27];
      final card = d.inspect(path)!.resolutions.single.absorbed[28]!;
      suits.add(card.cardSuit);
      expect(d.play(path), isTrue);
      expect(d.board[28], card);
    }
    expect(suits, hasLength(4));
  });

  for (final spell in ScrollSpell.values) {
    test('${spell.name} counts both endpoints and charges each blank', () {
      final d = board('scroll', ['D4'], 1);
      d.inscriptions[27] = spell;
      d.halfOpenScrolls.add(27);
      final step = spell.dy * 8 + spell.dx;
      for (var n = 1; n <= 3; n++) {
        d.board[27 + n * step] = ElementTile.blank;
      }
      final wave = d.inspect([25, 26, 27])!.resolutions.single;
      for (var n = 1; n <= 3; n++) {
        expect(wave.absorbed[27 + n * step]?.rank, n + 1);
      }
    });

    test('a released ${spell.name} scroll hits both ways for one credit', () {
      final d = board('scroll', ['D4'], 1);
      d.inscriptions[27] = spell;
      d.halfOpenScrolls.add(27);
      final path = [25, 26, 27];
      final stroke = d.inspect(path)!;
      final expected = <int>{
        ...path,
        for (var i = 0; i < 64; i++)
          if ((i % 8 - 3) * spell.dy == (i ~/ 8 - 3) * spell.dx) i,
      };
      expect(stroke.firstImpact, expected);
      expect(stroke.resolutions.single.spellPaths, hasLength(2));
      expect(d.play(path), isTrue);
      expect(d.progress[ElementTile.scroll], 1);
      expect(d.inscriptions, isEmpty);
    });
  }

  test('spells chain through ready scrolls and only open a fresh one once', () {
    final d = board('scroll', ['C4', 'E4', 'E6'], 3);
    d.inscriptions = {
      26: ScrollSpell.water,
      28: ScrollSpell.fire,
      44: ScrollSpell.air,
    };
    d.halfOpenScrolls.addAll([26, 28]);
    final path = [24, 25, 26];
    final stroke = d.inspect(path)!;
    expect(stroke.firstImpact, containsAll([31, 60, 44]));
    expect(stroke.resolutions.single.spellPaths, hasLength(4));
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.scroll], 2);
    expect(d.halfOpenScrolls, d.scrolls);
    expect(d.inscriptions.values.single, ScrollSpell.air);
  });

  test('a card firing after the fall casts from the new position', () {
    final d = board('scroll', ['C3'], 1);
    d.board[35] = ElementTile.cup3;
    d.board[27] = ElementTile.cup2;
    d.halfOpenScrolls.add(18);
    d.inscriptions[18] = ScrollSpell.water;
    d.board[24] = ElementTile.blank;
    final stroke = d.inspect([27])!;
    expect(stroke.resolutions.first.spellPaths, isEmpty);
    final last = stroke.resolutions.last;
    expect(last.refillBefore!.halfOpenScrolls, {26});
    expect(last.absorbed[24]?.rank, 3);
    expect(last.spellPaths.map((ray) => ray.$2.first), [26, 26]);
    final waves = CascadeSounds(240).stroke(d, stroke, Duration.zero);
    expect(waves.last.detail?.sound, BoardSound.sweepRow);
    expect(reducedWave(waves).detail?.sound, BoardSound.sweepRow);
    expect(d.play([27]), isTrue);
    expect(d.progress[ElementTile.scroll], 1);
  });

  test('full and half-open scrolls move with their own piece', () {
    final d = board('scroll', ['C1'], 1);
    d.board[2] = ElementTile.salt;
    expect(d.play([10, 11]), isTrue);
    expect(d.scrolls, {10});
    expect(d.board[10], ElementTile.salt);
    expect(d.halfOpenScrolls, isEmpty);
    expect(d.play([26, 18, 10]), isTrue);
    expect(d.halfOpenScrolls, {26});
    final revealed = d.board[26];
    expect(revealed.traceable, isTrue);
    expect(d.play([24, 25, 26]), isTrue);
    expect(d.scrolls, isEmpty);
    expect(d.board[26], revealed);
    expect(d.progress[ElementTile.scroll], 1);
  });

  test('a missed half-open scroll unrolls where it lands', () {
    final d = board('scroll', ['C1'], 1);
    d.board[2] = ElementTile.salt;
    expect(d.play([18, 10, 2]), isTrue);
    final revealed = d.board[d.halfOpenScrolls.single];
    final sounds = MarkSounds(d);
    expect(d.play([26, 27]), isTrue);
    expect(d.scrolls, {26});
    expect(d.halfOpenScrolls, isEmpty);
    expect(d.board[26], revealed);
    expect(sounds.changes(d), [BoardSound.block]);
    d.board[24] = d.board[25] = ElementTile.cup;
    expect(d.play([24, 25, 26]), isTrue);
    expect(d.board[d.halfOpenScrolls.single], revealed);
  });

  test('scrolls cover cards and release only the direct hit', () {
    final d = board('scroll', ['C1', 'D1'], 2);
    final sound = MarkSounds(d);
    expect(d.inspect([2, 3]), isNull);
    expect(d.inspect([1, 2, 3]), isNull);
    expect(d.play([8, 9]), isTrue);
    expect(d.scrolls, {2, 3});
    expect(d.play([0, 1, 2]), isTrue);
    expect(d.scrolls, {2, 3});
    expect(d.halfOpenScrolls, {2});
    expect(d.covered(2), isTrue);
    expect(d.progress[ElementTile.scroll], 0);
    final closed = MarkSounds(d);
    expect(d.play([12, 13]), isTrue);
    expect(closed.changes(d), contains(BoardSound.block));
    expect(d.covered(2), isTrue);
    expect(d.progress[ElementTile.scroll], 0);
    expect(d.halfOpenScrolls, isEmpty);
    d.board[0] = d.board[1] = ElementTile.cup;
    expect(d.play([0, 1, 2]), isTrue);
    d.board[0] = d.board[1] = ElementTile.cup;
    expect(d.play([0, 1, 2]), isTrue);
    expect(d.halfOpenScrolls, isEmpty);
    expect(d.scrolls, {11});
    expect(d.covered(2), isFalse);
    expect(d.progress[ElementTile.scroll], 1);
    expect(sound.changes(d), [BoardSound.root]);
  });
  test('a Shutter stays partly open and blocked between separate hits', () {
    final d = board('shutter', ['A8'], 1);
    void hit() {
      d.board[57] = d.board[58] = ElementTile.cup;
      expect(d.covered(56), isTrue);
      expect(d.inspect([56, 57]), isNull);
      expect(d.inspect([57, 56]), isNull);
      final hidden = d.board[56];
      expect(d.play([58, 57, 56]), isTrue);
      expect(d.board[56], hidden);
    }

    final first = MarkSounds(d);
    hit();
    expect(first.changes(d), [BoardSound.press]);
    final paused = MarkSounds(d);
    final hidden = d.board[56];
    for (var i = 0; i < 3; i++) {
      d.board[2] = d.board[3] = ElementTile.cup;
      expect(d.play([2, 3]), isTrue);
      expect(d.openShutters, {56});
      expect(d.shutters, {56});
      expect(d.covered(56), isTrue);
      expect(d.board[56], hidden);
      expect(d.progress[ElementTile.shutter], 0);
      expect(paused.changes(d), isEmpty);
    }
    final last = MarkSounds(d);
    hit();
    expect(d.shutters, isEmpty);
    expect(d.covered(56), isFalse);
    expect(last.changes(d), [BoardSound.crack]);
  });
  test('two hits in one cascade count as only one paid move', () {
    for (final mark in ['scroll', 'shutter']) {
      final d = board(mark, ['C1'], 1);
      d.board[0] = d.board[1] = ElementTile.cup4;
      d.board[2] = ElementTile.burning;
      final blast = d.inspect([0])!;
      expect(
        blast.resolutions.where((wave) => wave.vineHits.contains(2)),
        hasLength(2),
      );
      expect(d.play([0]), isTrue);
      expect(d.covered(2), isTrue);
      if (mark == 'scroll') {
        expect(d.board[2].traceable, isTrue);
        expect(d.board[2], isNot(ElementTile.burning));
      } else {
        expect(d.board[2], ElementTile.burning);
      }
      expect(mark == 'scroll' ? d.halfOpenScrolls : d.openShutters, {2});
      expect(
        d.progress[mark == 'scroll' ? ElementTile.scroll : ElementTile.shutter],
        0,
      );
    }
  });
  test('covers block pips, numbered cards and elements until release', () {
    for (final mark in ['scroll', 'shutter', 'vine', 'ink']) {
      for (final tile in [
        ElementTile.cup,
        ElementTile.cup2,
        ElementTile.salt,
      ]) {
        final d = board(mark, ['C1'], 1);
        d.board[2] = tile;
        final reason = '$mark over ${tile.name}';
        expect(d.inspect([2]), isNull, reason: reason);
        expect(d.inspect([2, 3]), isNull, reason: reason);
        expect(d.inspect([0, 1, 2, 3]), isNull, reason: reason);
        d.board[0] = d.board[1] = ElementTile.salt;
        expect(d.inspect([0, 1, 2]), isNull, reason: reason);
        d.board[0] = d.board[1] = ElementTile.cup;
        expect(d.play([0, 1, 2]), isTrue, reason: reason);
        if (mark == 'scroll' || mark == 'shutter') {
          expect(d.covered(2), isTrue, reason: reason);
          if (mark == 'scroll') {
            expect(d.board[2].traceable, isTrue, reason: reason);
          } else {
            expect(d.board[2], tile, reason: reason);
          }
          expect(d.inspect([2]), isNull, reason: reason);
          d.board[0] = d.board[1] = ElementTile.cup;
          expect(d.play([0, 1, 2]), isTrue, reason: reason);
        }
        expect(d.covered(2), isFalse, reason: reason);
      }
    }
  });
  ElementDeal golden(int start, {bool sulfur = false}) {
    final d = board('gilding', true, 64, sulfur: sulfur);
    expect(d.gilded, hasLength(1));
    expect(d.progress[ElementTile.gilding], 1);
    d.gilded
      ..clear()
      ..add(start);
    return d;
  }

  test('a Scroll fires from beside Gilding or reaches it along a ray', () {
    for (final start in [28, 59, 36]) {
      final d = golden(start);
      d.scrolls.add(27);
      d.inscriptions[27] = ScrollSpell.fire;
      d.halfOpenScrolls.add(27);
      final path = [25, 26, 27];
      final stroke = d.inspect(path)!;
      expect(stroke.resolutions.single.spellPaths, hasLength(2));
      expect(d.gildingWave(stroke, 0), stroke.firstImpact);
    }
  });

  test('a Scroll charge beside gold connects its ray and trace', () {
    final d = board('scroll', ['D4'], 1, gold: 'E5');
    d.inscriptions[27] = ScrollSpell.fire;
    d.halfOpenScrolls.add(27);
    d.board[35] = ElementTile.blank;
    final path = [25, 26, 27];
    final stroke = d.inspect(path)!;
    expect(stroke.resolutions.single.absorbed[35]?.rank, 2);
    final view = visible(d);
    final hits = reactionEstimate(view, path);
    expect(hits, stroke.firstImpact);
    expect(gildingEstimate(view, path, hits), stroke.firstImpact);
    expect(d.play(path), isTrue);
    expect(d.gilded, {36, ...stroke.firstImpact});
  });

  test('side contact anywhere gilds the whole trace in either direction', () {
    final d = golden(2);
    expect(d.play([0, 1]), isTrue);
    expect(d.gilded, {0, 1, 2});
    final middle = golden(9);
    expect(middle.play([0, 1, 2]), isTrue);
    expect(middle.gilded, {0, 1, 2, 9});
    expect(middle.progress[ElementTile.gilding], 4);
    final reverse = golden(2);
    expect(reverse.play([1, 0]), isTrue);
    expect(reverse.gilded, {0, 1, 2});
    final diagonal = golden(10);
    expect(diagonal.play([0, 1]), isTrue);
    expect(diagonal.gilded, {10});
    final outside = golden(2);
    expect(outside.play([0, 1, 2, 3]), isTrue);
    expect(outside.gilded, {0, 1, 2, 3});
  });
  test('a distant hit gilds the whole blast and its falling follow-up', () {
    final d = golden(29);
    d.board[27] = ElementTile.cup4;
    d.board[19] = ElementTile.cup3;
    final shot = d.inspect([27])!;
    expect(shot.firstImpact, contains(29));
    expect(shot.resolutions[1].chainedGold, isTrue);
    expect(d.play([27]), isTrue);
    expect(d.gilded, {...shot.firstImpact, ...shot.waveImpact(1)});
  });

  test('late contact gilds the second and third blasts only', () {
    final d = golden(53);
    d.board[27] = ElementTile.cup2;
    d.board[19] = ElementTile.cup6;
    d.board[17] = ElementTile.cup3;
    final shot = d.inspect([27])!;
    expect(shot.resolutions, hasLength(3));
    expect(d.gildingWave(shot, 0), isEmpty);
    expect(shot.resolutions[1].origin, 35);
    expect(shot.waveImpact(1), contains(53));
    expect(shot.resolutions[2].chainedGold, isTrue);
    expect(d.play([27]), isTrue);
    expect(d.gilded, {...shot.waveImpact(1), ...shot.waveImpact(2)});
    expect(d.gilded, isNot(contains(27)));
  });

  test('a side hit away from the origin connects the entire blast', () {
    final d = golden(21);
    d.board[27] = ElementTile.cup4;
    final shot = d.inspect([27])!;
    expect(shot.firstImpact, contains(29));
    expect(shot.firstImpact, isNot(contains(21)));
    expect(d.play([27]), isTrue);
    expect(d.gilded, {21, ...shot.firstImpact});
  });

  test('each rank connects through side hits but not diagonals alone', () {
    for (final rank in numberedRanks) {
      final d = golden(0);
      d.board[27] = ElementTile.cup.filledCard(rank);
      final shot = d.inspect([27])!;
      final hits = shot.firstImpact;
      final sides = hits.expand(d.size.neighbours).toSet()..removeAll(hits);
      expect(sides, isNotEmpty);
      for (var cell = 0; cell < d.board.length; cell++) {
        if (hits.contains(cell)) continue;
        d.gilded
          ..clear()
          ..add(cell);
        final expected = sides.contains(cell) ? hits : <int>{};
        expect(
          d.gildingWave(shot, 0),
          expected,
          reason: 'rank $rank, cell $cell',
        );
      }
    }
  });

  test('direct powers spread from a side or through a distant target', () {
    for (final power in [
      ElementTile.popessRow,
      ElementTile.popessColumn,
      ElementTile.strength,
      ElementTile.chariot,
      ElementTile.hermit,
    ]) {
      for (final nearby in [true, false]) {
        final d = golden(0);
        d.board[27] = power;
        d.board[63] = power == ElementTile.hermit
            ? ElementTile.wand
            : ElementTile.salt;
        final shot = d.inspect([27])!;
        final target = shot.firstImpact.firstWhere(
          (i) => i != 27 && !d.size.neighbours(27).contains(i),
        );
        final seed = nearby ? 26 : target;
        d.gilded
          ..clear()
          ..add(seed);
        expect(d.play([27]), isTrue, reason: power.name);
        expect(d.gilded, {seed, ...shot.firstImpact}, reason: power.name);
      }
    }
  });

  test('the Emperor connects all orders only from a connected crown', () {
    for (final seed in [1, 20]) {
      final d = golden(seed);
      d.board[0] = ElementTile.emperor;
      d.board[18] = ElementTile.cup4;
      d.board[54] = ElementTile.cup2;
      final shot = d.inspect([0])!;
      expect(shot.resolutions, hasLength(2));
      expect(d.play([0]), isTrue);
      expect(d.gilded, {
        seed,
        ...shot.firstImpact,
        if (seed == 1) ...shot.waveImpact(1),
      });
    }
  });

  test('the Pope carries contact and the Lovers fire at the heart', () {
    final d = golden(29);
    d.board[27] = ElementTile.cup4;
    d.board[19] = ElementTile.pope;
    final shot = d.inspect([27])!;
    expect(shot.resolutions[1].echoOrigin, 27);
    expect(shot.resolutions[1].chainedGold, isTrue);
    expect(d.play([27]), isTrue);
    expect(d.gilded, {...shot.firstImpact, ...shot.waveImpact(1)});
    for (final path in [
      [0, 27],
      [27, 0],
    ]) {
      final pair = golden(29);
      pair.board[0] = ElementTile.cup4;
      pair.board[27] = ElementTile.lovers;
      final move = pair.inspect(path)!;
      expect(move.resolutions.first.origin, 27);
      expect(pair.play(path), isTrue);
      expect(pair.gilded, move.firstImpact);
    }
  });

  test('shuffle, transformation, upgrades and rotation add no gold', () {
    for (final power in [
      ElementTile.fool,
      ElementTile.magician,
      ElementTile.empress,
      ElementTile.justice,
      ElementTile.wheel,
    ]) {
      final d = golden(26);
      d.board[27] = power;
      d.board[28] = ElementTile.cup2;
      d.board[0] = ElementTile.sword;
      expect(
        d.play(power == ElementTile.wheel ? [27, 27] : [27]),
        isTrue,
        reason: power.name,
      );
      expect(d.gilded, hasLength(1));
      expect(d.gilded.single, power == ElementTile.wheel ? isNot(26) : 26);
    }
  });

  test('gilding leaves a covered square blocked', () {
    final d = golden(1);
    d.scrolls.add(2);
    expect(d.play([0, 1, 2]), isTrue);
    expect(d.gilded, contains(2));
    expect(d.covered(2), isTrue);
    expect(d.inspect([2, 3]), isNull);
    expect(d.inspect([4, 5]), isNotNull);
  });
  test('covered pieces cannot burn, age or contribute to a goal', () {
    for (final mark in ['scroll', 'shutter', 'vine', 'ink']) {
      final d = board(mark, ['C1'], 1);
      d.board[2] = ElementTile.burning;
      expect(d.inspect([2]), isNull, reason: mark);
      expect(d.play([10, 11]), isTrue, reason: mark);
      final landed = mark == 'scroll' ? 10 : 2;
      expect(d.board[landed], ElementTile.burning, reason: mark);
      expect(d.covered(landed), isTrue, reason: mark);
      expect(d.progress[ElementTile.sulfur] ?? 0, 0, reason: mark);
    }
  });
  for (final mark in ['vine', 'ink']) {
    test('$mark needs an unobstructed opening', () {
      for (final tile in [
        ...ElementTile.values.where((t) => t.trump),
        ElementTile.iron,
        ElementTile.warpedIron,
        ElementTile.stone,
        ElementTile.elastic,
      ]) {
        expect(
          () => board(mark, ['A1'], 1, first: tile),
          throwsFormatException,
          reason: tile.name,
        );
      }
      for (final cover in [
        'scrolls',
        'shutters',
        'flowers',
        mark == 'vine' ? 'ink' : 'vines',
      ]) {
        expect(
          () => board(mark, ['A1'], 1, extraCover: cover),
          throwsFormatException,
          reason: cover,
        );
      }
      expect(
        board(mark, ['A1'], 1, first: ElementTile.wild).covered(0),
        isTrue,
      );
    });

    test('$mark skips every trump and accepts every card variant', () {
      for (final tile in ElementTile.values.where((t) => t.card || t.trump)) {
        final d = board(mark, ['A1'], 1);
        final spread = mark == 'vine' ? d.vines : d.stains;
        d.board[1] = tile;
        d.board[8] = ElementTile.iron;
        if (tile == ElementTile.press) d.presses.add(1);
        expect(d.play([62, 63]), isTrue, reason: tile.name);
        expect(spread, tile.trump ? {0} : {0, 1}, reason: tile.name);
      }
    });

    test('$mark releases a clamped blank or numbered card in place', () {
      for (final tile in [ElementTile.press, ElementTile.cup2]) {
        final d = board(mark, ['A1'], 1, first: ElementTile.press);
        d.board[0] = tile;
        expect(d.play([2, 1, 0]), isTrue);
        expect(d.covered(0), isFalse);
        expect(d.presses, contains(0));
        expect(d.board[0], tile);
      }
    });

    test('$mark skips every fixed obstacle and other cover during growth', () {
      for (final tile in ElementTile.values.where((t) => t.fixedObstacle)) {
        final d = board(mark, ['A1'], 1);
        final spread = mark == 'vine' ? d.vines : d.stains;
        d.board[1] = d.board[8] = tile;
        expect(d.play([62, 63]), isTrue, reason: tile.name);
        expect(spread, {0}, reason: tile.name);
      }
      for (final cover in ['scroll', 'shutter', 'flower']) {
        final d = board(mark, ['A1'], 1);
        final spread = mark == 'vine' ? d.vines : d.stains;
        final blocked = switch (cover) {
          'scroll' => d.scrolls,
          'shutter' => d.shutters,
          _ => d.flowers,
        };
        blocked.addAll([1, 8]);
        expect(d.play([62, 63]), isTrue, reason: cover);
        expect(spread, {0}, reason: cover);
      }
    });
  }

  test('ink absorbs the hit before an underlying element', () {
    final d = board('ink', ['C1'], 1);
    d.board[2] = ElementTile.salt;
    expect(d.play([0, 1, 2]), isTrue);
    expect(d.stains, isEmpty);
    expect(d.covered(2), isFalse);
    expect(d.board[2], ElementTile.salt);
  });
  test('gilding starts on one square, persists and counts each cell once', () {
    final d = golden(1);
    expect(d.gilded, {1});
    final sound = MarkSounds(d);
    expect(d.play([0, 1, 9]), isTrue);
    expect(d.gilded, {0, 1, 9});
    expect(sound.changes(d), [BoardSound.gold]);
    final repeat = MarkSounds(d);
    d.board[0] = d.board[1] = ElementTile.cup;
    expect(d.play([1, 0]), isTrue);
    expect(repeat.changes(d), isEmpty);
    expect(d.progress[ElementTile.gilding], 3);
    d.board[9] = d.board[10] = ElementTile.cup;
    d.board[11] = ElementTile.blank;
    expect(d.play([9, 10, 11]), isTrue);
    expect(d.gilded, {0, 1, 9, 10, 11});
  });
  test(
    'shape removals follow connected paths and stop at surviving pieces',
    () {
      for (final path in [
        [0, 3, 19, 16, 0],
        [2, 20, 34, 16, 2],
      ]) {
        final d = golden(62);
        d.board.fillRange(35, 64, ElementTile.wand);
        d.board[63] = d.board[55] = ElementTile.cup;
        d.board[46] = ElementTile.cup;
        d.board[54] = ElementTile.salt;
        d.board[61] = ElementTile.crystal;
        expect(d.play(path), isTrue);
        expect(d.gilded, {
          62,
          63,
          55,
          if (path.first == 2) ...[54, 46],
        });
        expect(d.progress[ElementTile.gilding], d.gilded.length);
      }
    },
  );

  test('connected outlines also gild adjacent removals on a suit sweep', () {
    for (final (path, edge) in [
      ([0, 3, 19, 16, 0], {0, 1, 2, 3, 8, 11, 16, 17, 18, 19}),
      ([2, 20, 34, 16, 2], {2, 11, 20, 27, 34, 25, 16, 9}),
    ]) {
      final d = golden(edge.last);
      d.board[10] = ElementTile.salt;
      expect(d.play(path), isTrue);
      expect(d.gilded, {for (var i = 0; i < 64; i++) i});
    }
  });
  test('a chain of removals reaches an outline and continues beyond it', () {
    final d = golden(63);
    d.board.fillRange(0, 64, ElementTile.wand);
    const path = [0, 3, 19, 16, 0];
    for (final cell in [...path, 62, 61, 60, 59, 51, 43, 35, 27, 9, 10, 5]) {
      d.board[cell] = ElementTile.cup;
    }
    expect(d.play(path), isTrue);
    expect(d.gilded, {
      63,
      62,
      61,
      60,
      59,
      51,
      43,
      35,
      27,
      19,
      18,
      17,
      16,
      8,
      0,
      1,
      2,
      3,
      11,
      9,
      10,
    });
  });

  test('Gold and nuggets are not Gilding sources', () {
    for (final tile in [ElementTile.gold, ElementTile.nugget]) {
      final d = golden(63);
      d.board[2] = tile;
      expect(d.play([1, 0]), isTrue);
      expect(d.gilded, {63});
    }
  });

  test('gilding follows each blast after the cards fall', () {
    final d = golden(27);
    d.board[27] = ElementTile.cup2;
    d.board[19] = ElementTile.cup3;
    final action = d.inspect([27])!;
    expect(action.cascades, isTrue);
    final hits = {...action.firstImpact, ...action.waveImpact(1)};
    expect(hits.difference(action.firstImpact), isNotEmpty);
    expect(d.gilded, {27});
    expect(d.play([27]), isTrue);
    expect(d.gilded, hits);
    expect(d.progress[ElementTile.gilding], hits.length);
  });
  test('a falling card can hit beside gold after an unconnected blast', () {
    for (final hitsBesideGold in [false, true]) {
      final d = golden(0);
      d.board[27] = ElementTile.cup2;
      d.board[19] = ElementTile.cup3;
      final shot = d.inspect([27])!;
      final origin = shot.resolutions[1].origin!;
      expect(origin, isNot(19));
      if (hitsBesideGold) {
        expect(shot.waveImpact(1), isNot(contains(origin + 10)));
        d.gilded
          ..clear()
          ..add(origin + 10);
      }
      expect(d.gildingWave(shot, 0), isEmpty);
      expect(d.play([27]), isTrue);
      expect(
        d.gilded,
        hitsBesideGold ? {origin + 10, ...shot.waveImpact(1)} : {0},
      );
    }
  });
  test('a spark connects through an untraced group hit', () {
    final d = golden(3, sulfur: true);
    d.board[0] = d.board[2] = ElementTile.salt;
    d.board[1] = ElementTile.sulfur;
    expect(d.play([0, 1]), isTrue);
    expect(d.gilded, {0, 1, 2, 3});
  });
  test('seeds hit obstacles then goals then cards and arm numbered cards', () {
    final d = board('flower', ['A1'], 1, sulfur: true);
    d.board[3] = ElementTile.warpedIron;
    d.board[4] = ElementTile.sulfur;
    d.board.fillRange(5, 64, ElementTile.cup2);
    final action = d.inspect([2, 1, 0])!;
    final targets = action.resolutions.first.seedFlights[0]!;
    expect(targets.take(2), [3, 4]);
    expect(targets.last, greaterThanOrEqualTo(5));
    expect(action.cascades, isTrue);
  });
  test(
    'a later numbered wave blossoms and seeds cannot finish a closed Scroll',
    () {
      final d = board('flower', ['A1'], 1);
      d.board[8] = ElementTile.wand2;
      d.board[9] = ElementTile.cup2;
      d.scrolls.add(45);
      final action = d.inspect([9])!;
      expect(action.resolutions.first.seedFlights, isEmpty);
      final flights = action.resolutions.last.seedFlights;
      expect(flights[0], hasLength(3));
      expect(flights[0]!.where((i) => i == 45), hasLength(1));
      expect(d.play(action.path), isTrue);
      expect(d.halfOpenScrolls, hasLength(1));
      expect(d.flowers, isEmpty);
    },
  );
  test('Iron gets five of nine draws and can take two hits', () {
    final puzzle = board('flower', ['A1'], 1).puzzle;
    final draws = <int>{};
    for (var seed = 0; draws.length < 9 && seed < 100; seed++) {
      final draw = Random(seed).nextInt(9);
      if (!draws.add(draw)) continue;
      final d = ElementDeal(puzzle, refillSeed: seed);
      d.board[3] = ElementTile.iron;
      d.board[4] = ElementTile.warpedIron;
      final action = d.inspect([2, 1, 0])!;
      final targets = action.resolutions.single.seedFlights[0]!;
      expect(targets.first, draw < 5 ? 3 : 4);
      expect(targets, unorderedEquals([3, 3, 4]));
      expect(action.resolutions.single.disappearing, containsAll([3, 4]));
      expect(d.play(action.path), isTrue);
      expect(d.board.any((t) => t.isIron), isFalse);
    }
    expect(draws, hasLength(9));
  });
  test('two seeds take a crystal through two stages without scoring it', () {
    final d = board('flower', ['A1'], 1, salt: true);
    d.board[17] = ElementTile.crystal;
    final hit = d
        .options(includeShapes: false, followOptionalGuide: false)
        .firstWhere((m) => d.flowers.contains(m.path.last));
    final targets = hit.resolutions.first.seedFlights.values.single;
    expect(targets.take(2), [17, 17]);
    expect(d.board[targets.last].card, isTrue);
    expect(d.play(hit.path), isTrue);
    expect(d.board, contains(ElementTile.salt));
    expect(d.progress[ElementTile.salt] ?? 0, 0);
  });
}
