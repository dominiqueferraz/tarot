import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

const _bell = ElementTile.bell;

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final levels = catalog.puzzles.where(
    (p) => p.elements.flowers.isNotEmpty && p.elements.bellCells.isNotEmpty,
  );
  ElementStroke flower(ElementDeal d) => d
      .options(includeShapes: false, followOptionalGuide: false)
      .firstWhere((m) => d.flowers.contains(m.path.last));
  test(
    'every Flower and Bell opening supports compound Echo and resume',
    () async {
      expect(levels.map((p) => p.id), ['213', '217', '259']);
      for (final p in levels) {
        String? saved;
        Future<void> write(String? value) async {
          saved = value;
        }

        final index = catalog.puzzles.indexOf(p);
        final hits = <int>{};
        for (var seed = 0; seed < 128 && hits.length < 2; seed++) {
          final active = ActiveDeal(p, write, refillRandom: Random(seed));
          final d = active.elements;
          final move = flower(d);
          final wave = move.resolutions.first;
          final cell = d.bellMarks.keys.single;
          final count = wave.seedFlights.values
              .expand((v) => v)
              .where((i) => i == cell)
              .length;
          if (count == 0 || !hits.add(count)) continue;
          expect(wave.bellCredit, count);
          expect(d.progress[_bell] ?? 0, 0);
          expect(d.bellMarks[cell], 3);
          if (p.id == '259') {
            expect(wave.pulse, {d.size.parseCell('H4')});
            expect(move.resolutions.length, greaterThan(1));
          } else {
            expect(wave.pulse, hasLength(count == 2 ? 5 : 3));
            expect(wave.pulse.intersection(move.path.toSet()), isEmpty);
            expect(wave.pulse.intersection(wave.inkHits), isEmpty);
            expect(wave.pulse.intersection(wave.vineHits), isEmpty);
          }
          expect(d.inspect(move.path)!.resolutions.first.echoes, wave.echoes);
          final sound = CascadeSounds(index + 1).stroke(d, move, Duration.zero);
          expect(
            sound.first.detail?.sound,
            count == 2 ? BoardSound.crackedBell : BoardSound.bell,
          );
          active.checkpoint();
          await active.pending;
          final before = ActiveDeal.restore(saved!, catalog, index, write)!;
          expect(
            before.elements.inspect(move.path)!.resolutions.first.echoes,
            wave.echoes,
          );
          expect(d.play(move.path), isTrue);
          active.move(move.path);
          await active.pending;
          expect(d.progress[_bell], count);
          final after = ActiveDeal.restore(saved!, catalog, index, write)!;
          expect(after.elements.bellMarks, d.bellMarks);
          expect(after.elements.progress, d.progress);
          expect(after.elements.board, d.board);
          after.checkpoint();
          await after.pending;
          final reopened = ActiveDeal.restore(saved!, catalog, index, write)!;
          expect(reopened.elements.board, d.board);
          reopened.restart();
          await reopened.pending;
          expect(reopened.elements.bellMarks.values.single, 3);
          expect(reopened.elements.progress[_bell] ?? 0, 0);
        }
        expect(hits, {1, 2}, reason: p.id);
      }
    },
  );

  ElementDeal withMarks(int seed, int marks) {
    final d = ElementDeal(levels.first, refillSeed: seed);
    d.bellMarks[d.bellMarks.keys.single] = marks;
    d.progress[_bell] = 3 - marks;
    return d;
  }

  int findSeed(int marks, int hits) =>
      Iterable<int>.generate(128).firstWhere((seed) {
        final deal = withMarks(seed, marks);
        return flower(deal).resolutions.first
                .bellHits(deal.bellMarks.keys.single) ==
            hits;
      });
  late final doubleSeed = findSeed(3, 2);
  ElementDeal opening() => ElementDeal(levels.first, refillSeed: doubleSeed);

  test('five Echoes maximize distinct impacts before reading order', () {
    final d = opening();
    final move = flower(d);
    for (final label in [
      'A1',
      'B1',
      'C1',
      'D1',
      'E1',
      'F1',
      'G1',
      'H1',
      'A2',
    ]) {
      d.board[d.size.parseCell(label)] = ElementTile.silver;
    }
    final wave = d.inspect(move.path)!.resolutions.first;
    expect(wave.pulse.map(d.size.cellLabel), ['A1', 'B1', 'C1', 'D1', 'A2']);
  });

  test('a dense wave keeps the first optimal five Echoes', () {
    final d = opening();
    final move = flower(d);
    final cells = [
      for (final (i, tile) in d.board.indexed)
        if (tile.pip && !d.covered(i) && !move.path.contains(i)) i,
    ];
    expect(cells.length, greaterThan(40));
    for (final i in cells) {
      d.board[i] = ElementTile.tin;
    }
    final wave = d.inspect(move.path)!.resolutions.first;
    expect(wave.pulse, orderedEquals(cells.take(5)));
  });

  test('Echoes and breaking sound respect the remaining marks', () {
    for (final marks in [1, 2]) {
      final d = withMarks(marks == 1 ? findSeed(1, 1) : doubleSeed, marks);
      final cell = d.bellMarks.keys.single;
      final move = flower(d);
      final wave = move.resolutions.first;
      expect(wave.echoes, contains(cell));
      expect(wave.bellHits(cell), marks);
      expect(wave.bellCredit, marks);
      expect(wave.pulse, hasLength(marks == 1 ? 1 : 3));
      expect(wave.disappearing, contains(cell));
      expect(
        CascadeSounds(213).stroke(d, move, Duration.zero).first.detail?.sound,
        BoardSound.brokenBell,
      );
      expect(d.play(move.path), isTrue);
      expect(d.progress[_bell], 3);
      expect(d.bellMarks.length + d.pendingUnits(_bell) ~/ 3, 1);
    }
  });
}
