import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'package:tarot_squared/fool/stroke.dart';

import 'companion_replays.dart';
import 'element_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  const bell = ElementTile.bell;

  ElementDeal board(
    Map<String, String> pieces, {
    Map<String, int> goals = const {'O': 60},
    String background = 'O',
    int marks = 3,
    int? seed,
  }) {
    const size = BoardSize(7, 7);
    final cells = List.filled(49, background);
    cells[size.parseCell('D4')] = '|';
    pieces.forEach((k, v) => cells[size.parseCell(k)] = v);
    final puzzle = PuzzleDefinition.fromSavedBoard({
      'id': '136',
      'scene': 'foundry136',
      'textKey': 'foundry136',
      'board': [for (var i = 0; i < 49; i += 7) cells.sublist(i, i + 7).join()],
      'openingValues': <String, dynamic>{},
      'goals': <String, dynamic>{...goals, '|': marks},
      'maxRank': 7,
      'saltEvery': 0,
      'foolArrival': 0,
      'moves': 24,
      'seed': 197,
      'lesson': <String>[],
    }, allowsDiamonds: true);
    return ElementDeal(puzzle, refillSeed: seed);
  }

  List<int> path(ElementDeal d, String text) =>
      text.split(' ').map(d.size.parseCell).toList();

  test('a trace may ring the Bell only across an open side', () {
    final d = board({});
    final stroke = path(d, 'B4 C4 D4');
    expect(d.inspect(stroke), isNotNull);
    d.fences.add(fenceBetween(stroke[1], stroke[2]));
    expect(d.inspect(stroke), isNull);
    expect(
      d.options().where((m) => m.path.last == stroke.last).map((m) => m.path),
      isNot(contains(equals(stroke))),
    );
    expect(d.play(path(d, 'B4 C4')), isTrue);
    expect(d.fences, isEmpty);
    expect(d.play(stroke), isTrue);
    expect(d.progress[bell], 1);
  });

  test(
    'Bell is mandatory, stays fixed and only accepts the end of a valid trace',
    () {
      expect(() => board({}, marks: 2), throwsFormatException);
      final d = board({'A1': 'F', 'B1': 'C'}, goals: {'C': 3});
      expect(d.inspect(path(d, 'C4 D4')), isNull);
      expect(d.inspect(path(d, 'B4 C4 D4 E4')), isNull);
      expect(d.inspect(path(d, 'A4 G4 G6 A6 A4')), isNull);
      expect(d.inspect(path(d, 'D4')), isNull);
      expect(d.play(path(d, 'A1')), isTrue);
      expect(d.hasBell, isTrue);
      expect(d.progress[bell], isNull);
      d.progress[ElementTile.cup] = 3;
      expect(d.won, isFalse);
      expect(d.options().any((m) => m.path.last == d.level.bellCell), isTrue);
    },
  );

  for (final text in ['B2 F2 F6 B6 B2', 'A2 F2 F6 A6 A2', 'D2 F4 D6 B4 D2']) {
    test('$text rings the enclosed Bell once', () {
      final d = board({});
      final route = path(d, text);
      expect(
        d.inspect(route)!.resolutions.single.targets,
        contains(d.level.bellCell),
      );
      expect(d.play(route), isTrue);
      expect(d.progress[bell], 1);
      expect(d.hasBell, isTrue);
    });
  }

  test('Purification leaves a distant Bell silent', () {
    final d = board({});
    final route = path(d, 'B1 C2 B3 A2 B1');
    expect(d.inspect(route)!.firstImpact, isNot(contains(d.level.bellCell)));
    expect(d.play(route), isTrue);
    expect(d.progress[bell], isNull);
  });

  test('Echo skips both the newly freed card and the trapped card', () {
    final d = board({'C3': '5', 'D3': '2', 'G7': '3'});
    final at = d.size.parseCell;
    d.vines.addAll([at('D3'), at('G7')]);
    final shot = d.inspect([at('C3')])!;
    expect(shot.resolutions.first.vineHits, {at('D3')});
    expect(shot.resolutions.first.pulse, isNot(contains(at('D3'))));
    expect(shot.resolutions.first.targets, isNot(contains(at('D3'))));
    expect(shot.resolutions, hasLength(1));
    expect(d.play(shot.path), isTrue);
    expect(d.vines, {at('G7')});
  });

  test('Tin cuts a vine even when the blank underneath resists the hit', () {
    final d = board({'B2': '5', 'B3': 't', 'G3': '_'});
    final at = d.size.parseCell;
    d.vines.add(at('G3'));
    final shot = d.inspect([at('B2')])!;
    expect(shot.resolutions.first.vineHits, {at('G3')});
    expect(shot.resolutions.first.targets, isNot(contains(at('G3'))));
    expect(d.play(shot.path), isTrue);
    expect(d.vines, isEmpty);
  });

  test('Tin cannot hit a card in the wave that cuts its vine', () {
    final d = board({'B2': '5', 'B3': 't', 'C3': 'C'}, goals: {'C': 1});
    final at = d.size.parseCell;
    d.vines.add(at('C3'));
    final shot = d.inspect([at('B2')])!;
    expect(shot.resolutions.first.vineHits, {at('C3')});
    expect(shot.resolutions.first.disappearing, isNot(contains(at('C3'))));
    expect(d.play(shot.path), isTrue);
    expect(d.progress[ElementTile.cup] ?? 0, 0);
  });

  test('Echo optimizes the group, caps duplicate goals and breaks ties in reading order', () {
    for (final seed in [1, 2, 300]) {
      final d = board(
        {
          'A1': '2',
          'C1': '2',
          'E1': '2',
          'G1': '2',
          'A2': 'C',
          'C2': 'C',
          'E2': 'W',
          'G2': 'S',
        },
        goals: {'C': 1, 'W': 1, 'S': 1},
        seed: seed,
      );
      final waves = d.inspect(path(d, 'B4 C4 D4'))!.resolutions;
      expect(waves.first.pulse.toList(), path(d, 'A1 E1 G1'));
      expect(d.progress, isEmpty);
      expect(waves, hasLength(4));
    }
    final d = board(
      {
        'A1': '2',
        'C1': '2',
        'E1': '2',
        'G1': '2',
        'B1': 'C',
        'E2': 'W',
        'G2': 'S',
      },
      goals: {'C': 3, 'W': 3, 'S': 3},
    );
    expect(
      d.inspect(path(d, 'B4 C4 D4'))!.resolutions.first.pulse.toList(),
      path(d, 'A1 E1 G1'),
    );
  });

  test(
    'two armed blasts ring again and the last Echo resolves before victory',
    () {
      final d = board(
        {'E4': '2', 'D5': '2', 'D6': '_', 'D7': '_'},
        goals: {'2': 2},
      );
      final route = path(d, 'B4 C4 D4');
      final waves = d.inspect(route)!.resolutions;
      expect(waves.first.pulse.toList(), path(d, 'E4 D5'));
      expect(waves, hasLength(3));
      expect(waves.last.disappearing, contains(d.level.bellCell));
      expect(waves.last.pulse, hasLength(3));
      expect(d.play(route), isTrue);
      expect(d.moves, 1);
      expect(d.hasBell, isFalse);
      expect(d.progress[bell], 3);
      expect(d.progress[ElementTile.two], 2);
      expect(d.won, isTrue);
    },
  );

  test('only a pip trace can ring the Bell and trigger a reactive piece', () {
    final d = board({'B4': 'u', 'C4': 'u', 'D6': 't'}, goals: {'t': 1});
    final route = path(d, 'B4 C4 D4');
    expect(d.inspect(route), isNull);
    expect(d.inspect(route.take(2).toList()), isNotNull);
    d.board[route.first] = d.board[route[1]] = ElementTile.wand;
    final waves = d.inspect(route)!.resolutions;
    expect(waves.first.pulse.single, d.size.parseCell('D6'));
    expect(d.play(route), isTrue);
    expect(d.progress[ElementTile.tin], 1);
    expect(d.progress[bell], 2);
  });

  test('Echo fires Silver and Antimony through their ordinary effects', () {
    final d = board({'A1': 'z', 'G1': 'C', 'D6': '@'}, goals: {'C': 1});
    final route = path(d, 'B4 C4 D4');
    final waves = d.inspect(route)!.resolutions;
    expect(waves.first.pulse.toList(), path(d, 'A1 D6'));
    expect(waves[1].reflections, {
      d.size.parseCell('A1'): d.size.parseCell('G1'),
    });
    expect(waves[2].targets, contains(d.level.bellCell));
    expect(waves[2].targets, isNot(contains(d.size.parseCell('D3'))));
    expect(d.play(route), isTrue);
    expect(d.progress[ElementTile.cup], 1);
    expect(d.progress[bell], 2);
  });

  test(
    'fallback excludes the triggering clear and samples only ordinary pips',
    () {
      final d = board(
        {'B4': 'O', 'C4': 'O', 'A1': 'C', 'B1': 'C', 'C1': 'B', 'D1': 'j'},
        background: '_',
        goals: {'C': 4},
      );
      final route = path(d, 'B4 C4 D4');
      final pulse = d.inspect(route)!.resolutions.single.pulse;
      expect(pulse, unorderedEquals(path(d, 'A1 B1')));
      expect(d.play(route), isTrue);
      expect(d.progress[ElementTile.cup], 2);
    },
  );

  test('random fallback, progress and supply replay on resume', () async {
    final p = catalog.puzzles[150];
    String? saved;
    final active = ActiveDeal(p, (s) async {
      saved = s;
    });
    final d = active.elements;
    final move = d.options().firstWhere((m) => m.path.last == d.level.bellCell);
    expect(move.resolutions.first.pulse, hasLength(3));
    expect(
      d.inspect(move.path)!.resolutions.first.pulse,
      move.resolutions.first.pulse,
    );
    expect(d.play(move.path), isTrue);
    active.move(move.path);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 150, null)!.elements;
    expect(restored.board, d.board);
    expect(restored.progress, d.progress);
    final next = d.options().first;
    expect(restored.play(next.path), isTrue);
    expect(d.play(next.path), isTrue);
    expect(restored.board, d.board);
    expect(restored.progress, d.progress);
  });

  test('Bell practice follows the opening, refill and companion plan', () {
    final ids = catalog.puzzles.where((p) => p.elements.bellCell >= 0);
    expect(ids.first.id, '129');
    expect(ids.first.elements.guide.single.map(ids.first.size.cellLabel), [
      'D6',
      'E6',
      'E5',
      'E4',
    ]);
    expect(ids.elementAt(1).id, '130');
    expect(ids.elementAt(1).elements.guide, isEmpty);
    expect(ids.elementAt(1).elements.suggestions, isEmpty);
    expect(
      ids.where((p) => int.parse(p.id) <= 160).length,
      inInclusiveRange(6, 8),
    );
    var rite = false;
    for (final p in ids) {
      final runs = [
        ...?companionReplays[p.id],
        ...elementReplays[p.id]!.entries
            .where((e) => e.key != 'loss')
            .map((e) => e.value),
      ];
      for (final steps in runs) {
        final d = ElementDeal(p);
        for (final text in steps.split(';')) {
          final cells = path(d, text);
          final m = d.inspect(cells)!;
          for (final wave in m.resolutions) {
            final tiles = wave.refillBefore?.board ?? d.board;
            if (!tiles.contains(bell)) continue;
            expect(tiles.indexOf(bell), d.level.bellCell);
            expect(tiles.where((t) => t == bell), hasLength(1));
            if (wave.targets.contains(d.level.bellCell)) {
              rite |=
                  p.id == '138' &&
                  m.resolutions.any((r) => r.echoOrigin != null);
            }
          }
          expect(d.play(cells), isTrue, reason: '${p.id} $text');
          expect(d.hasBell, (d.progress[bell] ?? 0) < 3);
        }
        expect(d.progress[bell], 3);
        expect(d.won, isTrue);
      }
    }
    final elephant = ElementDeal(catalog.puzzles[138]);
    for (final move in ['D3 C3', 'C4 D5 C6 B5 C4']) {
      expect(elephant.play(path(elephant, move)), isTrue);
    }
    final trumpet = elephant.inspect(path(elephant, 'C3 C2 D2'))!;
    expect(elephant.leadsCompanion(trumpet), isTrue);
    expect(
      trumpet.resolutions.any(
        (wave) => wave.targets.contains(elephant.level.bellCell),
      ),
      isTrue,
    );
    final hits = elephant.progress[bell] ?? 0;
    expect(elephant.play(trumpet.path), isTrue);
    expect(elephant.progress[bell], greaterThan(hits));
    expect(rite, isTrue);
  });
}
