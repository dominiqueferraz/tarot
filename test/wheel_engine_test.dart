import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/diagnostics/playthrough_log.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'saved_board_support.dart';
import 'saved_puzzles.dart';
import 'historical_deal.dart';
import 'replay_deal.dart';
import '../bin/playthrough_analysis.dart' as analysis;

PuzzleCatalog _catalog(
  List<String> rows, {
  Map<String, int> facing = const {},
  Map<String, int> ranks = const {},
  Map<String, int> goals = const {'W': 40},
  List<String> lesson = const [],
  bool squirrel = false,
  bool optional = false,
  int antimonyEvery = 0,
}) => replayCatalog(
  jsonEncode({
    'version': 3,
    'diamondFrom': '240',
    'puzzles': [
      {
        'id': '240',
        'scene': 'wheel240',
        'textKey': 'wheel240',
        'board': rows,
        'maxRank': 10,
        'facing': facing,
        'openingValues': ranks,
        'goals': goals,
        'seed': 41,
        'foolArrival': 0,
        'saltEvery': 0,
        'moves': 24,
        'lesson': lesson,
        'optionalGuide': optional,
        'antimonyEvery': antimonyEvery,
        if (squirrel)
          'companion': {
            'animal': 'squirrel',
            'start': 'B4',
            'home': 'F4',
            'moves': 24,
          },
      },
    ],
  }),
  overrides: const {},
);

void main() {
  test(
    'Mirrors end a trace and never become a corner or an intermediate step',
    () {
      final d = ElementDeal(
        _catalog(
          ['CCCCC', 'CCCCC', 'CC?CC', 'CCCCC', 'CCCCC'],
          facing: {'C3': 0},
        ).puzzles.single,
      );
      expect(d.inspect([11, 12]), isNull);
      expect(d.inspect([12, 11, 10]), isNull);
      expect(d.inspect([10, 11, 12, 13]), isNull);
      expect(d.inspect([10, 12, 22, 20, 10]), isNull);
      expect(d.inspect([10, 11, 12])!.cells, {10, 11, 12});
      expect(d.play([10, 11, 12]), isTrue);
      expect(d.facing, isEmpty);
      expect(d.board, isNot(contains(ElementTile.mirror)));
    },
  );

  test('an element trace cannot break a Mirror', () {
    final d = ElementDeal(
      _catalog(
        ['CCCCC', 'CCCCC', 'mm?CC', 'CCCCC', 'CCCCC'],
        facing: {'C3': 1},
      ).puzzles.single,
    );
    expect(d.inspect([10, 11, 12]), isNull);
    expect(d.play([10, 11, 12]), isFalse);
    expect(d.facing, contains(12));
  });

  test('a Two reflects in the preview and every wave uses the same angle', () {
    for (final side in [0, 3]) {
      final d = ElementDeal(
        _catalog(
          ['CCCCC', 'CCCCC', 'CC?CC', 'CCCCC', 'CCCCC'],
          facing: {'C3': side},
          ranks: {'B3': 2, 'C2': 2, 'C4': 2},
        ).puzzles.single,
      );
      final shot = d.inspect([11])!;
      final hit = side == 0 ? 7 : 17;
      expect(shot.firstImpact, contains(hit));
      expect(shot.resolutions.first.reflectedPaths, [
        [11, 12, hit],
      ]);
      expect(shot.firstImpact, isNot(contains(side == 0 ? 17 : 7)));
      expect(shot.resolutions.length, greaterThan(1));
      expect(shot.resolutions.every((r) => !r.targets.contains(12)), isTrue);
      expect(d.facing[12], side);
      expect(d.play([11]), isTrue);
      expect(d.board[12], ElementTile.mirror);
      expect(d.facing[12], (side + 1) % 4);
      expect(d.play([12]), isFalse);
      expect(d.facing[12], (side + 1) % 4);
    }
  });

  test('a reflected ray checks the next face and credits only the hits', () {
    for (final side in [1, 3]) {
      final d = ElementDeal(
        _catalog(
          ['CCCCC', 'C?C?C', 'CCCCC', 'C@C[C', 'CCCCC'],
          facing: {'B2': 2, 'D2': side, 'D4': 0},
          goals: {'C': 40},
        ).puzzles.single,
      );
      final shot = d.inspect([16])!;
      final bounces = side == 3;
      expect(shot.firstImpact, containsAll([11, 7]));
      expect(shot.firstImpact.contains(18), bounces);
      expect(shot.resolutions.first.reflectedPaths, [
        [
          16,
          11,
          6,
          7,
          if (bounces) ...[8, 13, 18],
        ],
      ]);
      expect(d.play([16]), isTrue);
      expect(d.facing, {6: 3, 8: (side + 1) % 4, if (!bounces) 18: 0});
      expect(d.progress[ElementTile.cup], bounces ? 3 : 2);
    }
  });

  test('the brass back stops blasts from either direction on every facing', () {
    for (var side = 0; side < 4; side++) {
      final d = ElementDeal(
        _catalog(
          ['CCCCC', 'CCCCC', 'CC?CC', 'CCCCC', 'CCCCC'],
          facing: {'C3': side},
          ranks: {'B3': 2, 'D3': 2, 'C2': 2, 'C4': 2},
        ).puzzles.single,
      );
      const around = [7, 13, 17, 11];
      for (var i = 0; i < 4; i++) {
        final source = around[i];
        final paths = d.inspect([source])!.resolutions.first.reflectedPaths;
        if (i == side || i == (side + 3) % 4) {
          final target = around[i == side ? (i + 3) % 4 : side];
          expect(paths, [
            [source, 12, target],
          ]);
        } else {
          expect(paths, isEmpty);
        }
      }
    }
  });

  test('Mirrors turn book sweeps, Tin crosses, Silver and diagonal shots', () {
    for (final source in ['P', 't', 'z']) {
      final d = ElementDeal(
        _catalog(
          ['CCCCC', 'CCCCC', 'C${source}C?C', 'CCCCC', 'CCCCC'],
          facing: {'D3': 0},
          ranks: source == 'P' ? {} : {'B4': 2},
        ).puzzles.single,
      );
      final blast = d.inspect([source == 'P' ? 11 : 16])!;
      expect(blast.firstImpact, contains(8), reason: source);
      expect(blast.firstImpact, isNot(contains(14)));
      expect(blast.firstImpact, isNot(contains(13)));
    }
    final d = ElementDeal(
      _catalog(
        ['CCCCC', 'CCCCC', 'CC?CC', 'CCCCC', 'CCCCC'],
        facing: {'C3': 0},
        ranks: {'B2': 3},
      ).puzzles.single,
    );
    expect(d.inspect([6])!.resolutions.first.reflectedPaths, [
      [6, 12],
    ]);
    expect(d.inspect([6])!.firstImpact, isNot(contains(18)));
  });

  test(
    'Revolution turns the Mirror with the board before the regular turn',
    () {
      final d = ElementDeal(
        _catalog(
          ['&CCCC', 'CCCC?', 'CCCCC', 'CCCCC', 'CCCCC'],
          facing: {'E2': 0},
        ).puzzles.single,
      );
      expect(d.play([0, 0]), isTrue);
      expect(d.facing, {23: 2});
      expect(d.board[23], ElementTile.mirror);
    },
  );

  test('a squirrel must keep its heading through the nest and can turn after release', () {
    final d = ElementDeal(
      _catalog([
        'CWCWCWC',
        'WCWCWCW',
        'SWWWWWS',
        'SWWWWWS',
        'CWCWCWC',
        'WCWCWCW',
      ], squirrel: true).puzzles.single,
    );
    List<int> path(String route) =>
        route.split(' ').map(d.size.parseCell).toList();
    expect(d.inspect(path('C3 C4 D4')), isNotNull);
    expect(d.play(path('B4 C4 C3')), isFalse);
    expect(d.moves, 0);
    expect(d.canEnterHome(path('B4 C4 D4 E4')), isTrue);
    expect(d.play(path('B4 B3')), isTrue);
    expect(d.canEnterHome(path('B3 C3 D3 E3 F3')), isFalse);
    expect(d.play(path('B3 C3 D3 E3 F3 F4')), isFalse);
    expect(d.play(path('B3 C3 D3 E3 F3')), isTrue);
    expect(d.play(path('F3 F4')), isTrue);
    expect(d.companionHome, isTrue);
    expect(d.moves, 3);
  });

  test(
    'Antimony fires straight up, stops at the first wall and spends one move',
    () {
      final d = ElementDeal(
        _catalog(['CCWOO', 'WC#2CO', 'CCOOW', 'SW@OO', 'CCSOW']).puzzles.single,
      );
      expect(d.inspect([17, 16]), isNull);
      expect(d.inspect([17])!.firstImpact, {17, 12, 7});
      expect(d.play([17]), isTrue);
      expect(d.moves, 1);
      expect(d.wallStrengthAt(7), 1);
      expect(d.board[17], ElementTile.wand);
      expect(d.board[22], ElementTile.sword);
      expect(d.board[16], ElementTile.wand);
    },
  );

  test(
    'a numbered blast ignites Antimony which arms a number after the fall',
    () {
      final d = ElementDeal(
        _catalog(
          ['CCWOO', 'WCSCO', 'CCOOW', 'SW@OO', 'CCSOW'],
          ranks: {'B4': 2, 'C2': 2},
          goals: {'@': 1, 'W': 40},
        ).puzzles.single,
      );
      final shot = d.inspect([16])!;
      expect(shot.resolutions, hasLength(2));
      expect(shot.firstImpact, containsAll([17, 12, 7, 2]));
      expect(shot.resolutions.last.origin, 17);
      expect(d.play(shot.path), isTrue);
      expect(d.progress[ElementTile.antimony], 1);
      expect(d.moves, 1);
    },
  );

  test(
    'Antimony cascades through Tin in one wave and leaves blanks untouched',
    () {
      final d = ElementDeal(
        _catalog(['CCWOO', 'WC_CO', 'W@tCO', 'SW@OO', 'CCSOW']).puzzles.single,
      );
      final shot = d.inspect([17])!;
      expect(shot.resolutions, hasLength(1));
      expect(shot.firstImpact, containsAll([17, 12, 11, 6, 1, 2]));
      expect(shot.firstImpact, isNot(contains(7)));
      expect(d.play([17]), isTrue);
      expect(d.board, contains(ElementTile.blank));
    },
  );

  test(
    'early stock leaves one arrival for later unless the deal needs help',
    () {
      final puzzle = _catalog(
        ['CCWOO', 'WCSCO', 'CCOOW', 'SW@OO', 'CCSOW'],
        antimonyEvery: 1,
        goals: {'@': 3, 'W': 40},
      ).puzzles.single;
      int stock(ElementDeal deal) {
        expect(deal.play([0, 1]), isTrue);
        return deal.board.where((t) => t == ElementTile.antimony).length;
      }

      expect(stock(ElementDeal(puzzle)), 2);
      expect(stock(ReplayDeal(puzzle, legacyGoalSupply: true)), 3);
      expect(stock(ElementDeal(puzzle, pace: RefillPace.retryAgain)), 3);
      expect(stock(ElementDeal(puzzle)..moves = puzzle.limit - 5), 3);
    },
  );

  test('an Antimony refill enters at the top while the quota is open', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WCSCO', 'CCOOW', 'SW@OO', 'CCSOW'],
        antimonyEvery: 1,
        goals: {'@': 4, 'W': 40},
      ).puzzles.single,
    );
    expect(d.play([0, 1]), isTrue);
    expect(d.board.take(2), [ElementTile.antimony, ElementTile.antimony]);
    expect(d.progress[ElementTile.antimony], isNull);
  });

  test('a side-on numbered shot cannot break a shield, a rear shot can', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WC[CO', 'CCOOW', 'SWCOO', 'CCSOW'],
        facing: {'C2': 1},
        ranks: {'C3': 2, 'D2': 2},
        goals: {'[': 1, 'W': 40},
      ).puzzles.single,
    );
    expect(d.inspect([12])!.firstImpact, isNot(contains(7)));
    expect(d.inspect([8])!.firstImpact, contains(7));
    expect(d.play([8]), isTrue);
    expect(d.progress[ElementTile.shield], 1);
    expect(d.facing, isEmpty);
  });

  test('the catalog rejects missing, stray and invalid weak sides', () {
    for (final sides in [
      <String, int>{},
      {'A1': 1},
      {'C2': 4},
    ]) {
      expect(
        () => _catalog([
          'CCWOO',
          'WC[CO',
          'CCOOW',
          'SWCOO',
          'CCSOW',
        ], facing: sides),
        throwsFormatException,
      );
    }
  });

  test('Popess, Tin and Silver strike from their actual row source', () {
    for (final source in ['P', 't', 'z']) {
      for (final side in [1, 3]) {
        final d = ElementDeal(
          _catalog(
            ['CCWOO', 'WCSCO', '${source}COO[', 'SWCOO', 'CCSOW'],
            ranks: source == 'P' ? {} : {'A2': 2},
            facing: {'E3': side},
            goals: {'[': 1, 'W': 40},
          ).puzzles.single,
        );
        final path = [source == 'P' ? 10 : 5];
        expect(d.inspect(path)!.firstImpact.contains(14), side == 3);
        expect(d.play(path), isTrue);
        expect(d.progress[ElementTile.shield] ?? 0, side == 3 ? 1 : 0);
        expect(d.facing.containsKey(14), side != 3);
      }
    }
  });

  test('a diagonal hit and Purification leave the cog intact', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WCWCO', 'CW]WO', 'SWWOO', 'CCSOW'],
        ranks: {'B2': 3},
        facing: {'C3': 3},
      ).puzzles.single,
    );
    expect(d.inspect([6])!.firstImpact, isNot(contains(12)));
    final diamond = [7, 13, 17, 11, 7];
    expect(d.play(diamond), isTrue);
    expect(d.facing[12], 0);
    expect(d.board[12], ElementTile.cogwheel);
  });

  test('the Pope echo resolves before a surviving cog turns', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WC]CO', 'CVCOW', 'SWCOO', 'CCSOW'],
        ranks: {'C3': 2},
        facing: {'C2': 1},
      ).puzzles.single,
    );
    final shot = d.inspect([12])!;
    expect(shot.resolutions.last.echoOrigin, 12);
    expect(d.play(shot.path), isTrue);
    expect(d.facing[7], 2);
    expect(d.board[7], ElementTile.cogwheel);
  });

  test('shield backs and cog openings only accept aligned hits', () {
    for (final side in [0, 1, 2, 3]) {
      final d = ElementDeal(
        _catalog(
          ['CCWOO', 'WC[CO', 'CC@OW', 'SW]OO', 'CC@OW'],
          facing: {'C2': side, 'C4': side},
        ).puzzles.single,
      );
      for (final (origin, target) in [(12, 7), (22, 17)]) {
        final shot = d.inspect([origin])!;
        expect(shot.firstImpact.contains(target), side == 2);
        expect(shot.firstImpact.contains(target - 5), isFalse);
      }
    }
  });

  test('cancelled choices and reserve placement leave the cog still until a paid move', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WC]CO', 'CC@OW', 'SWCOO', 'CCSOW'],
        facing: {'C2': 1},
        goals: {']': 1, 'W': 40},
      ).puzzles.single,
    );
    final reserve = ArcanaReserve(saved: ['0', '1', '0']);
    expect(reserve.place(d, 23, ElementTile.fool), isTrue);
    expect(d.play([7]), isFalse);
    expect(d.facing[7], 1);
    expect(d.play([0, 1]), isTrue);
    expect(d.facing[7], 2);
    expect(d.play([12]), isTrue);
    expect(d.facing, isEmpty);
    expect(d.progress[ElementTile.cogwheel], 1);
  });

  test('all waves see the same cog opening', () {
    final d = ElementDeal(
      _catalog(
        ['CCWOO', 'WC]CO', 'CCWOW', 'SWCOO', 'CCSOW'],
        facing: {'C2': 1},
        ranks: {'C3': 2, 'C4': 4},
      ).puzzles.single,
    );
    final shot = d.inspect([12])!;
    expect(shot.resolutions, hasLength(2));
    expect(d.play(shot.path), isTrue);
    expect(d.facing[7], 2);
    expect(d.board[7], ElementTile.cogwheel);
  });

  test('an alternate opening dismisses the optional post-turn shot', () {
    final puzzle = _catalog(
      ['&CWO.', 'WCWCO', 'C[@OW', 'SWCO]', 'CCSOW', 'WCWC&'],
      facing: {'B3': 1, 'E4': 0},
      lesson: ['A1 A1', 'D3'],
      optional: true,
    ).puzzles.single;
    for (final path in [
      [0, 0],
      [0, 0, 0],
      [29, 29],
      [20, 21],
    ]) {
      final d = ElementDeal(puzzle);
      expect(d.play(path), isTrue);
      if (path.first == 0 && path.length == 2) {
        expect(d.tutorialStep, [15]);
      } else {
        expect(d.tutorialStep, isNull);
        expect(d.options().length, greaterThan(1));
      }
    }
  });

  test('clockwise Revolution moves the shield without exposing its back', () {
    final d = ElementDeal(
      _catalog(
        ['&CWO.', 'WCWCO', 'C[@OW', 'SWCO]', 'CCSOW', 'WCWCC'],
        facing: {'B3': 1, 'E4': 0},
        lesson: ['A1 A1', 'D3'],
      ).puzzles.single,
    );
    expect(d.play([0]), isFalse);
    expect(d.play([0, 0, 0]), isFalse);
    expect(d.play([0, 0]), isTrue);
    expect((d.size.columns, d.size.rows), (6, 5));
    expect(d.masked, {29});
    expect(d.facing, {9: 1, 26: 2});
    expect(d.level.facing, {9: 1, 26: 1});
    expect(d.board[15], ElementTile.antimony);
    expect(d.play([15]), isTrue);
    expect(d.facing, {9: 1, 26: 3});
  });

  test('a counterclockwise turn moves the animal, home, blanks and walls', () {
    final d = ElementDeal(
      _catalog([
        '&CWO.CW',
        'WC#2COCW',
        'C=_OWWW',
        'SWCOCOO',
        'CCSOWWW',
        'WCWWCCW',
      ], squirrel: true).puzzles.single,
    );
    expect(d.play([0, 0, 0]), isTrue);
    final at = d.size.parseCell;
    expect(d.animalCell, at('D6'));
    expect(d.homeCell, at('D2'));
    expect(d.masked, {at('A3')});
    expect(d.wallStrengthAt(at('B5')), 2);
    expect(d.presses, {at('C6')});
    expect(d.board[at('C5')], ElementTile.blank);
    expect(d.board[at('A7')], ElementTile.cup);
    expect(d.outlines.expand((o) => o.path), isNot(contains(at('A3'))));
  });

  test('a turned ingot exits at the screen bottom', () {
    final d = ElementDeal(
      _catalog(
        ['&CWOp', 'WCWCO', 'CCOOW', 'SWCOO', 'CCSOW', 'WCWCC'],
        goals: {'p': 1, 'W': 40},
      ).puzzles.single,
    );
    expect(d.play([0, 0]), isTrue);
    expect(d.progress[ElementTile.lead], 1);
    expect(d.board.contains(ElementTile.lead), isFalse);
  });

  test('turning can rescue several ingots above a blocked exit', () {
    final d = ElementDeal(
      _catalog(
        ['&ppp.', 'WCWCO', 'CCOOW', 'SWCOO', 'CCSOW', 'WCWC&'],
        goals: {'p': 3, 'W': 40},
      ).puzzles.single,
    );
    expect(d.play([0, 0]), isTrue);
    expect(d.progress[ElementTile.lead], isNull);
    final wheel = d.board.indexOf(ElementTile.wheel);
    expect(d.play([wheel, wheel]), isTrue);
    expect(d.progress[ElementTile.lead], 3);
    expect(d.board.contains(ElementTile.lead), isFalse);
  });

  test(
    'the diagnostic path uses the pre-turn width, then the new width',
    () async {
      final catalog = _catalog(
        ['CCWO.', 'WCWCO', 'C[@OW', 'SWCO]', 'CCSOW', 'WCWC&'],
        facing: {'B3': 1, 'E4': 0},
      );
      final active = ActiveDeal(catalog.puzzles.single, null);
      final folder = await Directory.systemTemp.createTemp('wheel-log-');
      addTearDown(() => folder.delete(recursive: true));
      final log = PlaythroughLog(
        build: {'catalogSha256': 'test'},
        directory: () async => folder,
      );
      await active.recordWith(
        log,
        resumed: false,
        locked: false,
        previouslyCleared: false,
      );
      for (final path in [
        [29, 29],
        [15],
      ]) {
        final action = active.elements.inspect(path)!;
        expect(active.elements.play(path), isTrue);
        active.move(path, kind: action.kind.name);
      }
      await log.pending;
      final file = await folder.list().single as File;
      final attempt = jsonDecode(await file.readAsString());
      final events = attempt['events'];
      expect(events[0]['path'], ['E6', 'E6']);
      expect(events[1]['path'], ['D3']);
      expect(analysis.replay(attempt, catalog, 'test')['status'], 'verified');
      events[1]['state']['facing']['C5'] = 1;
      expect(analysis.replay(attempt, catalog, 'test')['status'], 'diverged');
    },
  );

  test('an unsupported historical board leaves the log readable', () {
    final catalog = replayCatalog(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final result = analysis.replay(
      {
        'build': {'catalogSha256': 'test'},
        'initial': {'moves': 0},
        'level': <String, dynamic>{
          'id': '022',
          'boardVersion': 80,
          'refillPace': 'standard',
        },
      },
      catalog,
      'test',
    );
    expect(result['status'], 'missingRules');
  });

  test('reserve turns preserve refill lanes on earlier and saved hatch layouts', () async {
    final catalog = replayCatalog(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    var rectangular = 0, sloped = 0, historical = 0;
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      if (puzzle.scene.isWheel || puzzle.elements.triangles.isEmpty) continue;
      for (final version in [null, 31, 54]) {
        if (version != null &&
            (!supportsBoard(catalog, puzzle, version) ||
                identical(catalog.savedDealPuzzle(puzzle, version), puzzle))) {
          continue;
        }
        for (final count in [2, 3]) {
          String? saved;
          Future<void> save(String? value) async {
            saved = value;
          }

          final active = version == null
              ? ActiveDeal(puzzle, save)
              : HistoricalDeal.restore(
                  '[14,"${puzzle.id}",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
                  catalog,
                  index,
                  save,
                )!;
          final d = active.elements;
          if (d.lesson != null) continue;
          final reserve = ArcanaReserve(
            saved: ['0', for (final _ in ArcanaReserve.cards) '1'],
          );
          final cell = d.board.asMap().keys.firstWhere(d.canPlaceArcana);
          final before = d.size;
          final reason = '${puzzle.id} $version $count';
          expect(
            reserve.place(d, cell, ElementTile.wheel),
            isTrue,
            reason: reason,
          );
          active.place(ElementTile.wheel, cell);
          final path = List.filled(count, cell);
          expect(d.play(path), isTrue, reason: reason);
          active.move(path);
          expect(
            (d.size.columns, d.size.rows),
            (before.rows, before.columns),
            reason: reason,
          );
          if (version == null) {
            final turn = BoardTurn(before, clockwise: count == 2);
            expect(
              d.level.triangles,
              turn.positions(puzzle.elements.triangles),
            );
          }
          final lanes = d.level.refillLanes.expand((lane) => lane);
          expect(
            lanes,
            unorderedEquals(
              d.board.asMap().keys.where((i) => !d.masked.contains(i)),
            ),
            reason: reason,
          );
          expect(
            d.level.outlets.keys.any(d.masked.contains),
            isFalse,
            reason: reason,
          );
          final next =
              d.options(traceDepth: 2, includeShapes: false).firstOrNull ??
              d.options().first;
          expect(d.play(next.path), isTrue, reason: reason);
          active.move(next.path, kind: next.kind.name);
          await active.pending;
          expect(saved, isNotNull, reason: reason);
          final copy = HistoricalDeal.restore(
            saved!,
            catalog,
            index,
            null,
          )!.elements;
          expect(copy.board, d.board, reason: reason);
          expect(copy.masked, d.masked, reason: reason);
          expect(copy.fallRows, d.fallRows, reason: reason);
          if (before.columns != before.rows) rectangular++;
          if (d.level.outlets.isNotEmpty) sloped++;
          if (version != null) historical++;
        }
      }
    }
    expect(rectangular, isPositive);
    expect(sloped, isPositive);
    expect(historical, isPositive);
  });

  test('a saved pre-88 turn keeps the original Shield orientation rule', () {
    final catalog = _catalog(
      ['&CWO.', 'WCWCO', 'C[@OW', 'SWCO]', 'CCSOW', 'WCWCC'],
      facing: {'B3': 1, 'E4': 0},
    );
    final restored = HistoricalDeal.restore(
      '[14,"240",[],null,87,0,0,0,0,0,"standard",0,0,0]',
      catalog,
      0,
      null,
    )!;
    expect(restored.elements.play([0, 0]), isTrue);
    expect(restored.elements.facing, {9: 2, 26: 2});
    restored.restart();
    expect(restored.elements.play([0, 0]), isTrue);
    expect(restored.elements.facing, {9: 1, 26: 2});
  });

  test('resume replays both rotations, falls, facing and supply', () async {
    final catalog = _catalog(
      ['&CWO.', 'WCWCO', 'C[@OW', 'SWCO]', 'CCSOW', 'WCWC&'],
      facing: {'B3': 1, 'E4': 0},
      antimonyEvery: 3,
    );
    String? saved;
    final active = ActiveDeal(catalog.puzzles.single, (value) async {
      saved = value;
    });
    final d = active.elements;
    for (final n in [2, 3]) {
      final path = List.filled(n, d.board.indexOf(ElementTile.wheel));
      expect(d.play(path), isTrue);
      active.move(path, kind: ElementMove.revolution.name);
      await active.pending;
      final copy = HistoricalDeal.restore(saved!, catalog, 0, null)!.elements;
      expect(copy.board, d.board);
      expect(copy.facing, d.facing);
      expect(copy.masked, d.masked);
      expect(copy.size.columns, d.size.columns);
      expect(copy.quarterTurns, d.quarterTurns);
      expect(copy.arrivals, d.arrivals);
      final path2 = d.options().first.path;
      expect(copy.play(path2), isTrue);
      expect(copy.board, isNot(d.board));
    }
  });
}
