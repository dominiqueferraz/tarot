import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'companion_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  ElementDeal open(int level) => ElementDeal(catalog.puzzles[level - 1]);
  List<int> path(ElementDeal deal, String route) =>
      route.split(' ').map(deal.size.parseCell).toList();
  test(
    'the historical house connects an escort and keeps its gold after escape',
    () {
      final d = ElementDeal(
        catalog.savedDealPuzzle(catalog.puzzles[21], 101),
        refillSeed: 53,
      );
      expect(d.gilded, path(d, 'A1 A3').toSet());
      for (final step in ['E3 E2 D2', 'D2 D1', 'D1 C1']) {
        expect(d.play(path(d, step)), isTrue);
        expect(d.gilded, path(d, 'A1 A3').toSet());
      }
      expect(d.play(path(d, 'C1 B1 A1')), isTrue);
      expect(d.companionHome, isTrue);
      expect(d.gilded, path(d, 'A1 A3 B1 C1').toSet());
      for (final step in [
        'B1 F1 F2 B2 B1',
        'E2 D2 D3 C3 B3',
        'B3 G3 G5 B5 B3',
      ]) {
        expect(d.play(path(d, step)), isTrue);
      }
      expect(d.escapeTile, isNotNull);
      expect(d.animalCell, d.size.parseCell('E3'));
      expect(d.gilded, containsAll([d.homeCell, d.animalCell]));
      expect(d.progress[ElementTile.gilding], d.gilded.length);
      expect(visible(d).size.gilded, d.gilded);
    },
  );

  test('a historical kitten carries gold only from a gilded square', () {
    for (final connected in [false, true]) {
      final d = ElementDeal(
        catalog.savedDealPuzzle(catalog.puzzles[24], 101),
        refillSeed: 57,
      );
      d.gilded
        ..clear()
        ..addAll(path(d, connected ? 'F3 B4' : 'F3 F7'));
      expect(d.play(path(d, 'A4 B4 C4')), isTrue);
      expect(d.play(path(d, 'E1 E2 D2')), isTrue);
      expect(d.wander, path(d, 'C4 D4'));
      expect(d.gilded, path(d, connected ? 'F3 A4 B4 C4 D4' : 'F3 F7').toSet());
      expect(d.progress[ElementTile.gilding], d.gilded.length);
    }
  });

  test('each companion starts on schedule, returns three times and stays in its chapter', () {
    final puzzles = catalog.puzzles;
    expect(
      puzzles.where((p) => p.elements.hasCompanion).map((p) => p.id),
      companionReplays.keys,
    );
    for (final animal in Companion.values) {
      final deals = puzzles
          .where((p) => p.elements.companion == animal)
          .toList();
      expect(deals, hasLength(4));
      expect(
        deals.map((p) => p.chapterArcana),
        everyElement(deals.first.chapterArcana),
      );
      final opener = puzzles.firstWhere(
        (p) => p.chapterArcana == deals.first.chapterArcana,
      );
      expect(deals.first.id, animal == Companion.puppy ? '003' : opener.id);
      expect(deals.first.elements.guide, isEmpty);
      expect(deals.first.elements.roomForCompanion, isTrue);
    }
  });
  test(
    'small boards stay clear and the opening leaves one connected region',
    () {
      for (final number in [13, 41, 63, 78]) {
        expect(open(number).level.roomForCompanion, isFalse);
      }
      final data = jsonDecode(source);
      final ram = (data['puzzles'] as List).singleWhere(
        (p) => p['id'] == '113',
      );
      ram['companion']['home'] = 'G2';
      expect(
        () => PuzzleCatalog.parse(jsonEncode(data)),
        throwsFormatException,
      );
    },
  );

  test('every animal tutorial repeats even with a previous tip saved', () {
    final progress = HelpProgress(
      catalog: catalog,
      clearedCount: 2,
      saved: [
        for (final animal in Companion.values) 'companion.${animal.name}',
      ],
    );
    for (final animal in Companion.values) {
      final levels = catalog.puzzles.where(
        (p) => p.elements.companion == animal,
      );
      expect(progress.introducesCompanion(levels.first), isTrue);
      expect(progress.introducesCompanion(levels.first), isTrue);
      expect(progress.introducesCompanion(levels.last), isFalse);
    }
  });
  for (final animal in Companion.values) {
    test('${animal.name} escape, restore and opening options', () async {
      var sawEscape = false;
      for (final puzzle in catalog.puzzles.where(
        (p) => p.elements.companion == animal,
      )) {
        for (var seed = 0; seed < 32; seed++) {
          final d = ElementDeal(puzzle, refillSeed: seed);
          final step = d
              .options(traceDepth: 1, includeShapes: false)
              .firstWhere(d.leadsCompanion);
          if (d.animal == Companion.lion) {
            expect(step.path.length - 1, anyOf(3, 4));
            expect(d.lionLandings, contains(step.path.last));
          } else {
            expect(
              step.path.skip(1).where((i) => !d.isFlight(i)),
              hasLength(1),
            );
          }
          expect(d.play(step.path), isTrue);
          expect(d.animalCell, step.path.last);
          expect(d.moves, 1);
          expect(d.board[step.path.last], ElementTile.water);
        }
        for (
          var seed = 0;
          seed < 16 &&
              (seed < 2 ||
                  !sawEscape && puzzle.elements.companion != Companion.foals);
          seed++
        ) {
          var escaped = false;
          String? save;
          final active = ActiveDeal(puzzle, (s) async {
            save = s;
          }, refillRandom: Random(seed));
          final d = active.elements;
          Iterable<List<int>> escort() sync* {
            final game = ElementDeal(puzzle, refillSeed: d.refillSeed);
            while (!game.finished && !game.companionHome) {
              final moves = game
                  .options(traceDepth: 6)
                  .where(game.leadsCompanion)
                  .toList();
              if (moves.isEmpty) break;
              moves.sort(
                (a, b) => game
                    .distance(a.path.last, game.homeCell!)
                    .compareTo(game.distance(b.path.last, game.homeCell!)),
              );
              final step = moves[seed % min(3, moves.length)].path;
              expect(game.play(step), isTrue);
              yield step;
            }
            final rest = <List<int>>[];
            playBlind(
              puzzle,
              BlindPlayer(Persona.average, seed),
              startingDeal: game,
              onTurn: (_, m, _, _) => rest.add(m.path),
            );
            yield* rest;
          }

          final actions = seed < 2 || d.animal == Companion.foals
              ? sampleMoves(puzzle, d.refillSeed!)
              : escort();
          for (final cells in actions) {
            final eligible = d.companionHome && d.beforeEscapeThreshold;
            final home = d.homeCell;
            expect(d.play(cells), isTrue, reason: cells.toString());
            if (d.escapeTile != null) {
              expect(d.covered(d.animalCell!), isFalse);
              expect(eligible, isTrue);
              expect(escaped, isFalse);
              escaped = sawEscape = true;
              expect(d.beforeEscapeThreshold, isFalse);
              expect(d.remaining, greaterThanOrEqualTo(6));
              expect(d.homeCell, home);
              expect(d.wander!.first, home);
              expect(d.wander!.last, d.animalCell);
              expect(d.wander!.length - 1, inInclusiveRange(4, 6));
              expect(d.companionHome, isFalse);
              expect(d.won, isFalse);
              final escorts = d
                  .options(traceDepth: 8, includeShapes: false)
                  .where(d.leadsCompanion);
              if (d.animal == Companion.squirrel) {
                expect(
                  escorts.any(
                    (move) =>
                        move.path.length >= 3 &&
                        d.distance(move.path.last, home!) <
                            d.distance(move.path.first, home),
                  ),
                  isTrue,
                );
              }
              expect(
                escorts.any((m) => m.path.last == d.destination(m.path.first)),
                isFalse,
              );
            }
            expect(d.board[d.homeCell!], ElementTile.water);
            expect(d.fallRows.containsKey(d.homeCell), isFalse);
            if (d.animalCell case final cell?) {
              expect(d.board[cell], ElementTile.water);
              expect(d.fallRows.containsKey(cell), isFalse);
            }
            if (d.finished) continue;
            active.move(cells);
            await active.pending;
            final resumed = ActiveDeal.restore(
              save!,
              catalog,
              catalog.puzzles.length - 1,
              null,
            )!.elements;
            expect(resumed.board, d.board);
            expect(resumed.progress, d.progress);
            expect(resumed.gilded, d.gilded);
            expect(resumed.stains, d.stains);
            expect(resumed.vines, d.vines);
            expect(resumed.fences, d.fences);
            expect(resumed.animalCell, d.animalCell);
            expect(resumed.homeCell, d.homeCell);
            expect(resumed.secondFoal, d.secondFoal);
            expect(resumed.harnessed, d.harnessed);
            expect(resumed.partnerMoved, d.partnerMoved);
          }
          expect(d.finished, isTrue);
        }
      }
      expect(sawEscape, animal != Companion.foals);
    });
  }
  test('an earlier squirrel turn and move limit survive until restart', () {
    for (final (number, route, limit) in [
      (228, 'B5 B6 A6', 31),
      (238, 'B3 A3 A4', 36),
    ]) {
      final cells = path(open(number), route);
      final active = ActiveDeal.restore(
        '[14,"$number",[[${jsonEncode(cells)},false,false]],null,55,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        number - 1,
        null,
      )!;
      expect(active.elements.animalCell, cells.last);
      expect(active.elements.remaining, limit - 1);
      final straight = ActiveDeal.restore(
        '[14,"$number",[],null,57,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        number - 1,
        null,
      )!.elements;
      expect(straight.remaining, limit + 1);
      expect(straight.play(cells), isFalse);
      active.restart();
      expect(active.elements.remaining, catalog.puzzles[number - 1].limit);
      expect(active.elements.play(cells), isFalse);
    }
  });
  test('saved chapter openings keep their original deal until restart', () {
    for (final first in [25, 51, 76, 101, 121, 141, 161, 181, 201]) {
      final previousEscort = first == 101 ? 103 : first + 1;
      for (final (number, version) in [(first, 54), (previousEscort, 53)]) {
        final id = number.toString().padLeft(3, '0');
        final saved = ActiveDeal.restore(
          '[14,"$id",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
          catalog,
          number - 1,
          null,
        )!;
        expect(saved.elements.level.hasCompanion, number == previousEscort);
        expect(saved.elements.lesson != null, number == first);
        saved.restart();
        expect(saved.elements.level.hasCompanion, number == first);
        expect(saved.elements.level, catalog.puzzles[number - 1].elements);
      }
    }
  });
  test('a saved reunion stays intact until the next deal', () async {
    String? save;
    final puzzle = catalog.puzzles[140];
    final active = ActiveDeal(puzzle, (s) async => save = s);
    final steps = companionReplays['141']!.first.split(';').take(4);
    for (final step in steps) {
      final cells = path(active.elements, step);
      expect(active.elements.play(cells), isTrue);
      active.move(cells);
    }
    await active.pending;
    final current = ActiveDeal.restore(save!, catalog, 140, null)!;
    expect(current.elements.animalCell, active.elements.animalCell);
    expect(current.elements.homeCell, active.elements.homeCell);
    final actions = [
      for (final step
          in 'A1 A2;C5 B5 B6 C6 D6 E6 E7;A1 B1 B2 A2 A1;A4 B4 B3 C3;C3;B2 B1 C1 D1'
              .split(';'))
        [path(active.elements, step), false, false],
    ];
    final old = [11, '142', actions, null, 21, 0, 0, 0, 0, 0, 'standard', 0];
    final restored = ActiveDeal.restore(jsonEncode(old), catalog, 141, null)!;
    expect(restored.elements.companionHome, isTrue);
    expect(restored.elements.beforeEscapeThreshold, isFalse);
    restored.restart();
    expect(restored.elements.level.hasCompanion, isFalse);
    expect(restored.elements.lesson, isNotNull);
  });
  test('an older eaglet deal keeps the old nest, allowance and Fours', () {
    final active = ActiveDeal.restore(
      '[9,"089",[],null,19,0,0,0,0,0]',
      catalog,
      88,
      null,
    )!;
    final original = active.elements;
    expect(original.homeCell, original.size.parseCell('H7'));
    expect(original.remaining, 36);
    expect(original.level.goals[ElementTile.four], 5);
    active.restart();
    final current = active.elements;
    expect(current.homeCell, current.size.parseCell('F6'));
    expect(current.remaining, catalog.puzzles[88].limit);
    expect(current.level.goals, catalog.puzzles[88].elements.goals);
  });
  test('rotation saves retain the previous board until restart', () {
    for (final version in [37, 38]) {
      final active = ActiveDeal.restore(
        '[14,"103",[],null,$version,0,0,0,0,0,"standard",0,0,0]',
        catalog,
        102,
        null,
      )!;
      expect(active.elements.level.triangles, isNotEmpty);
      expect(active.elements.level.hasCompanion, version == 37);
      active.restart();
      expect(
        active.elements.level.triangles,
        catalog.puzzles[102].elements.triangles,
      );
    }
  });
  test('each current save uses the single live deal', () {
    for (final puzzle in catalog.puzzles) {
      expect(
        catalog.savedDealPuzzle(puzzle, PuzzleCatalog.boardVersion),
        same(puzzle),
      );
    }
    final rows = jsonDecode(source)['puzzles'] as List;
    for (final row in rows) {
      if (row['companion'] case final Map settings) {
        expect(
          settings.keys.toSet().difference({
            'animal',
            'start',
            'home',
            'second',
          }),
          isEmpty,
        );
      }
    }
  });
  test('earlier campaigns keep their board and budget until restart', () {
    for (final id in ['089', '103', '122']) {
      final index = int.parse(id) - 1;
      final old = ActiveDeal.restore(
        '[9,"$id",[],null,17,0,0,0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(old.elements.level.hasCompanion, isTrue);
      expect(old.elements.remaining, {'089': 32, '103': 24, '122': 28}[id]);
      expect(old.elements.level.triangles, isEmpty);
      expect(
        catalog.puzzles[index].elements.triangles,
        id == '122' ? isEmpty : isNotEmpty,
      );
      old.restart();
      expect(old.elements.puzzle, catalog.puzzles[index]);
    }
  });
  test('an eaglet playtest keeps its original Copper goal until restart', () {
    final active = ActiveDeal.restore(
      '[9,"077",[],null,18,0,0,0,0,0]',
      catalog,
      76,
      null,
    )!;
    expect(active.elements.remaining, 25);
    expect(active.elements.level.goals[ElementTile.copperOre], 4);
    active.restart();
    expect(active.elements.remaining, catalog.puzzles[76].limit);
    expect(active.elements.level.hasCompanion, isFalse);
    expect(active.elements.level.guide, isNotEmpty);
  });
  test('release saves keep the original deal until restart', () {
    final original = PuzzleCatalog.parse(source);
    for (final id in companionReplays.keys) {
      final index = int.parse(id) - 1;
      final ordinary = ActiveDeal.restore(
        '[9,"$id",[],null,15,0,0,0,0,0]',
        catalog,
        index,
        null,
      )!;
      expect(ordinary.elements.level.hasCompanion, isFalse);
      final prior = original.savedDealPuzzle(original.puzzles[index], 15);
      expect(ordinary.elements.remaining, prior.limit);
      expect(ordinary.elements.level.goals, prior.elements.goals);
      ordinary.restart();
      expect(ordinary.elements.puzzle, catalog.puzzles[index]);
      expect(ordinary.elements.level.hasCompanion, isTrue);
    }
  });

  test(
    'the puppy board offers a rectangle without repeating the gauge lesson',
    () {
      final deal = open(22);
      expect(deal.level.suggestions, isEmpty);
      final route = path(deal, 'A2 D2 D3 A3 A2');
      final rectangle = deal.inspect(route)!;
      expect(rectangle.kind, ElementMove.rectangle);
      expect(rectangle.resolutions, hasLength(1));
      expect(deal.play(route), isTrue);
      expect(deal.animalCell, isNotNull);
    },
  );

  test('a saved serpent pair retains its earlier positions and counters', () {
    final old = ActiveDeal.restore(
      '[9,"155",[],null,17,0,0,0,0,0]',
      catalog,
      154,
      null,
    )!;
    expect(old.elements.homeCell, old.elements.size.parseCell('G2'));
    expect(old.elements.level.goals[ElementTile.salt], 6);
    old.restart();
    expect(old.elements.level.hasCompanion, isFalse);
    expect(old.elements.level.goals, catalog.puzzles[154].elements.goals);
  });
  test('kitten takes one safe step towards a formed card', () {
    final d = open(25);
    for (final cell in path(d, 'B4 C4 D4 B3 B2')) {
      d.board[cell] = ElementTile.cup;
    }
    d.board[d.size.parseCell('E4')] = ElementTile.blank;
    d.scrolls.add(d.size.parseCell('D4'));
    expect(d.play(path(d, 'C4 D4 E4')), isFalse);
    d.scrolls.remove(d.size.parseCell('D4'));
    expect(d.play(path(d, 'C4 D4 E4')), isTrue);
    expect(d.wander, path(d, 'A4 B4'));
    expect(d.board[d.formedAt!].rank, 2);
    expect(d.board[d.size.parseCell('A4')], ElementTile.cup);
  });
  test('owlet flies over one gap without filling it', () {
    final d = open(51);
    expect(d.inspect(path(d, 'F6 E6 D6 C6 C5')), isNull);
    expect(d.play(path(d, 'F6 E6 D6 C6')), isTrue);
    expect(d.board[d.size.parseCell('E6')], ElementTile.water);
    expect(d.animalCell, d.size.parseCell('C6'));
    final walls = open(64);
    for (final cell in path(walls, 'B8 C8')) {
      walls.board[cell] = ElementTile.stone;
    }
    expect(walls.inspect(path(walls, 'A8 B8 C8 D8 E8')), isNull);
  });
  test(
    'eaglet can light a mixed element chain but cannot mix suits and elements',
    () {
      final d = ElementDeal(catalog.savedDealPuzzle(catalog.puzzles[75], 82));
      expect(d.inspect(path(d, 'C2 D2 D3')), isNull);
      d.shutters.remove(d.size.parseCell('D2'));
      expect(d.inspect(path(d, 'C2 B2 A2')), isNotNull);
      expect(d.inspect(path(d, 'C2 D2 D1')), isNull);
      expect(d.inspect(path(d, 'C2 D2 D3'))!.kind, ElementMove.spark);
      expect(d.play(path(d, 'C2 D2 D3')), isTrue);
      expect(d.animalCell, d.size.parseCell('D3'));
      expect(d.progress[ElementTile.salt], greaterThan(0));
    },
  );
  test('the eaglet needs a final hit to land on Salt in mixed fire', () {
    final d = ElementDeal(catalog.savedDealPuzzle(catalog.puzzles[75], 82));
    final route = path(d, 'C2 D2 D3');
    d.shutters.remove(route[1]);
    d.board[route[1]] = ElementTile.salt;
    d.board[route.last] = ElementTile.crystal;
    expect(d.inspect(route), isNull);
    d.board[route[1]] = ElementTile.kindled;
    expect(d.inspect(route), isNull);
    d.board[route.last] = ElementTile.salt;
    expect(d.play(route), isTrue);
    expect(d.animalCell, route.last);
    expect(d.board[route.last], ElementTile.water);
    expect(d.progress[ElementTile.salt], greaterThan(0));
  });
  test('a straight ram charge cracks only one wall stud', () {
    final walls = PuzzleCatalog.parse(
      source.replaceFirst(
        'CCCII..',
        'CCC#3I..',
        source.lastIndexOf('"id": "113"'),
      ),
    );
    final deal = ElementDeal(walls.puzzles[112]);
    final wall = deal.size.parseCell('D5');
    final run = path(deal, 'A5 B5 C5');
    expect(deal.inspect(run)!.charge, wall);
    expect(deal.play(run), isTrue);
    expect(deal.wallStrengthAt(wall), 2);
    expect(deal.board[wall], ElementTile.stone);
    expect(deal.progress[ElementTile.stone], isNull);
  });
  test('ram breaks iron in a straight line', () {
    final d = open(113);
    expect(d.play(path(d, 'A5 B5 C5')), isTrue);
    expect(d.progress[ElementTile.iron], 1);
    expect(d.board[d.size.parseCell('D5')].isIron, isFalse);
  });
  test('trumpet fires adjacent numbers and reserves the landing throughout the cascade', () {
    final d = open(121);
    final route = path(d, 'C5 D5 D6');
    d.board[d.size.parseCell('E6')] = ElementTile.wand4;
    final action = d.inspect(route)!;
    expect(action.cascades, isTrue);
    expect(
      action.resolutions[1].refillBefore!.board[route.last],
      ElementTile.water,
    );
    expect(d.play(route), isTrue);
    expect(d.animalCell, route.last);
    expect(d.board[route.last], ElementTile.water);
    expect(d.moves, 1);
  });
  test('either serpent can move and the other can complete the reunion', () {
    for (final reverse in [true, false]) {
      final d = open(141)..scrolls.clear();
      final steps = path(d, 'C5 B5 B6 C6 D6 E6 E7');
      for (final cell in steps.skip(1).take(5)) {
        d.board[cell] = ElementTile.sword;
      }
      final route = reverse ? steps.reversed.toList() : steps;
      expect(d.play(route.take(3).toList()), isTrue);
      expect(d.animalCell, route[2]);
      expect(d.homeCell, route.last);
      for (final cell in route.skip(3).take(3)) {
        d.board[cell] = ElementTile.sword;
      }
      expect(d.play(route.skip(2).toList().reversed.toList()), isTrue);
      expect(d.companionHome, isTrue);
      expect(d.homeCell, route[2]);
    }
  });
}
