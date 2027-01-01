import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/stroke.dart' show BoardSize;

import 'blind_adapter.dart';
import 'blind_player.dart';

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
    pieces.forEach((k, v) => cells[size.parseCell(k)] = v[0]);
    final puzzle = PuzzleDefinition.fromSavedBoard({
      'id': '136',
      'scene': 'foundry136',
      'textKey': 'foundry136',
      'board': [for (var i = 0; i < 49; i += 7) cells.sublist(i, i + 7).join()],
      'openingValues': <String, dynamic>{
        for (final e in pieces.entries)
          if (e.value.length == 2) e.key: int.parse(e.value[1]),
      },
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

  test('a trace can reach the Bell once the adjacent pip is freed', () {
    final d = board({});
    final stroke = path(d, 'B4 C4 D4');
    expect(d.inspect(stroke), isNotNull);
    d.vines.add(stroke[1]);
    expect(d.inspect(stroke), isNull);
    expect(
      d.options().where((m) => m.path.last == stroke.last).map((m) => m.path),
      isNot(contains(equals(stroke))),
    );
    expect(d.play(path(d, 'C2 C3 C4')), isTrue);
    expect(d.vines, isEmpty);
    expect(d.progress[bell], isNull);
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
      expect(
        d.options().any((m) => m.path.last == d.level.bellCells.single),
        isTrue,
      );
    },
  );

  for (final text in ['B2 F2 F6 B6 B2', 'A2 F2 F6 A6 A2', 'D2 F4 D6 B4 D2']) {
    test('$text rings the enclosed Bell once', () {
      final d = board({});
      final route = path(d, text);
      expect(
        d.inspect(route)!.resolutions.single.targets,
        contains(d.level.bellCells.single),
      );
      expect(d.play(route), isTrue);
      expect(d.progress[bell], 1);
      expect(d.hasBell, isTrue);
    });
  }

  test('two Bells share credit but crack independently across waves', () {
    final d = board({
      'E4': '|',
      'A1': 'C',
      'B1': 'C',
      'C1': 'C',
      'D1': 'C',
      'E1': 'C',
      'F1': 'C',
      'G1': 'C',
    }, marks: 6);
    final both = path(d, 'B2 F2 F6 B6 B2');
    final cells = path(d, 'D4 E4');
    final wave = d.inspect(both)!.resolutions.single;
    expect(wave.echoes.keys, cells);
    expect(wave.echoes.values, everyElement(hasLength(3)));
    expect(wave.pulse, hasLength(6));
    expect(d.play(both), isTrue);
    expect(d.progress[bell], 2);
    final landed = path(d, 'D7 E7');
    expect(d.bellMarks, {for (final i in landed) i: 2});
    for (final n in [2, 1]) {
      final hit = path(d, 'B7 C7 D7');
      d.board[hit[0]] = d.board[hit[1]] = ElementTile.coin;
      final next = d.inspect(hit)!.resolutions.first;
      expect(next.echoes[landed.first], hasLength(n));
      expect(d.play(hit), isTrue);
      expect(d.bellMarks[landed.last], 2);
    }
    expect(d.bellMarks, {landed.last: 2});
    expect(d.progress[bell], 4);
    expect(d.won, isFalse);
  });

  test('Purification leaves a distant Bell silent', () {
    final d = board({});
    final route = path(d, 'B1 C2 B3 A2 B1');
    expect(
      d.inspect(route)!.firstImpact,
      isNot(contains(d.level.bellCells.single)),
    );
    expect(d.play(route), isTrue);
    expect(d.progress[bell], isNull);
  });

  test('Echo skips both the newly freed card and the trapped card', () {
    final d = board({'C3': 'W5', 'D3': 'W2', 'G7': 'W3'});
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
    final d = board({'B2': 'W5', 'B3': 't', 'G3': '_'});
    final at = d.size.parseCell;
    d.vines.add(at('G3'));
    final shot = d.inspect([at('B2')])!;
    expect(shot.resolutions.first.vineHits, {at('G3')});
    expect(shot.resolutions.first.targets, isNot(contains(at('G3'))));
    expect(d.play(shot.path), isTrue);
    expect(d.vines, isEmpty);
  });

  test('Tin cannot hit a card in the wave that cuts its vine', () {
    final d = board({'B2': 'W5', 'B3': 't', 'C3': 'C'}, goals: {'C': 1});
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
          'A1': 'W2',
          'C1': 'W2',
          'E1': 'W2',
          'G1': 'W2',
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
        'A1': 'W2',
        'C1': 'W2',
        'E1': 'W2',
        'G1': 'W2',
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
      final d = board({
        'E4': 'W2',
        'D5': 'W2',
        'D6': '_',
        'D7': '_',
      }, goals: {});
      final route = path(d, 'B4 C4 D4');
      final move = d.inspect(route)!;
      final waves = move.resolutions;
      final audio = CascadeSounds(129).stroke(d, move, Duration.zero);
      expect(audio.map((wave) => wave.detail?.sound), [
        BoardSound.bell,
        BoardSound.crackedBell,
        BoardSound.brokenBell,
      ]);
      expect(waves.first.pulse.toList(), path(d, 'E4 D5'));
      expect(waves, hasLength(3));
      expect(waves.last.disappearing, contains(d.level.bellCells.single));
      expect(waves[1].pulse, hasLength(2));
      expect(waves.last.pulse, hasLength(1));
      expect(d.play(route), isTrue);
      expect(d.moves, 1);
      expect(d.hasBell, isFalse);
      expect(d.progress[bell], 3);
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
    expect(waves[2].targets, contains(d.level.bellCells.single));
    expect(waves[2].targets, isNot(contains(d.size.parseCell('D3'))));
    expect(d.play(route), isTrue);
    expect(d.progress[ElementTile.cup], 1);
    expect(d.progress[bell], 2);
  });

  test(
    'fallback excludes the triggering clear and samples only ordinary pips',
    () {
      final d = board(
        {'B4': 'O', 'C4': 'O', 'A1': 'C', 'B1': 'C', 'C1': '_', 'D1': '='},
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
    final setup = path(d, 'C5 B5');
    expect(d.play(setup), isTrue);
    active.move(setup);
    await active.pending;
    final move = d.options().firstWhere(
      (m) => d.bellMarks.containsKey(m.path.last),
    );
    expect(move.resolutions.first.pulse, hasLength(3));
    expect(
      d.inspect(move.path)!.resolutions.first.pulse,
      move.resolutions.first.pulse,
    );
    expect(d.play(move.path), isTrue);
    active.move(move.path);
    await active.pending;
    final restored = ActiveDeal.restore(saved!, catalog, 150, null)!.elements;
    expect(restored.bellMarks, d.bellMarks);
    expect(restored.board, d.board);
    expect(restored.progress, d.progress);
    final next = d.options().first;
    expect(restored.play(next.path), isTrue);
    expect(d.play(next.path), isTrue);
    expect(restored.bellMarks, d.bellMarks);
    expect(restored.board, d.board);
    expect(restored.progress, d.progress);
  });

  test('Bell practice follows the opening, refill and companion plan', () {
    final ids = catalog.puzzles.where((p) => p.elements.bellCells.isNotEmpty);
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
    var trumpet = false;
    for (final p in ids) {
      var cleared = false;
      for (var seed = 0; seed < 512 && !cleared; seed++) {
        final d = ElementDeal(p, refillSeed: seed);
        final player = BlindPlayer(
          Persona.expert,
          seed,
          style: SearchStyle.intentions,
        );
        var companionHit = false;
        while (!d.finished) {
          final view = visible(d, remaining(d), const {}, false);
          final escort = p.id == '139' && !companionHit
              ? d
                    .options(traceDepth: 7)
                    .where(d.leadsCompanion)
                    .where(
                      (move) => move.resolutions.any(
                        (wave) => wave.targets.any(
                          (wave.refillBefore?.bellMarks ?? d.bellMarks)
                              .containsKey,
                        ),
                      ),
                    )
                    .firstOrNull
              : null;
          final path =
              escort?.path ??
              player.choose(
                view,
                allowOptionalPowers: true,
                escorts: visibleEscorts(d),
                magpie: d.animal == Companion.magpie,
                moth: d.animal == Companion.moth,
                squirrel: d.animal == Companion.squirrel,
                lion: d.animal == Companion.lion,
              )!;
          final m = d.inspect(path)!;
          for (final wave in m.resolutions) {
            final tiles = wave.refillBefore?.board ?? d.board;
            if (!tiles.contains(bell)) continue;
            final marks = wave.refillBefore?.bellMarks ?? d.bellMarks;
            expect(
              tiles.indexed.where((e) => e.$2 == bell).map((e) => e.$1),
              unorderedEquals(marks.keys),
            );
            if (wave.targets.any(marks.containsKey) && d.leadsCompanion(m)) {
              companionHit = true;
            }
          }
          expect(d.play(path), isTrue, reason: '${p.id} move ${d.moves}');
          expect(d.hasBell, d.board.contains(bell));
          expect(
            d.hasBell,
            (d.progress[bell] ?? 0) + d.pendingUnits(bell) <
                p.elements.goals[bell]!,
            reason: '${p.id} move ${d.moves}',
          );
          expect(
            d.bellMarks.values.fold<int>(0, (n, v) => n + v) +
                d.pendingUnits(bell) +
                (d.progress[bell] ?? 0),
            p.elements.goals[bell],
            reason: '${p.id} move ${d.moves}',
          );
          player.accepted(
            view,
            path,
            remaining(d),
            followed: followsHint(view, path),
          );
        }
        if (!d.won) continue;
        expect(d.progress[bell], p.elements.goals[bell]);
        if (p.id == '139') trumpet |= companionHit;
        cleared = p.id != '139' || companionHit;
      }
      expect(cleared, isTrue, reason: 'No qualifying current win on ${p.id}');
    }
    expect(trumpet, isTrue);
    final rite = ElementDeal(catalog.puzzles[137]);
    final pope = rite.board.indexOf(ElementTile.pope);
    final besideBell = rite.size.parseCell('D5');
    rite.board[pope] = rite.board[besideBell];
    rite.board[besideBell] = ElementTile.pope;
    final origin = rite.size.parseCell('D6');
    rite.board[origin] = ElementTile.wand2;
    final action = rite.inspect([origin])!;
    expect(action.resolutions.any((wave) => wave.echoOrigin != null), isTrue);
    expect(rite.play([origin]), isTrue);
    expect(rite.progress[bell], greaterThan(0));
  });
}
