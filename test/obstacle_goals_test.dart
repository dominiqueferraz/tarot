import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final targets = catalog.puzzles.where((p) => p.elements.hasObstacleCounter);

  test('a growing goal requires exactly its opening stock', () {
    for (final puzzle in targets) {
      final data = jsonDecode(source);
      final board = data['puzzles'][int.parse(puzzle.id) - 1];
      final key = puzzle.elements.goals.keys.firstWhere(
        (g) => g.growingObstacle,
      );
      board['goals'][key.symbol]--;
      expect(
        () => PuzzleCatalog.parse(jsonEncode(data)),
        throwsFormatException,
      );
    }
  });

  for (final puzzle in targets) {
    final id = puzzle.id;
    final goal = puzzle.elements.goals.keys.firstWhere(
      (g) => g.growingObstacle,
    );
    final opening = puzzle.elements.goals[goal]!;
    int live(ElementDeal d) =>
        goal == ElementTile.ink ? d.stains.length : d.vines.length;

    test('$id plays hit and growth cues on the corresponding moves', () {
      final heard = <BoardSound>{};
      for (var seed = 0; seed < 6; seed++) {
        final d = ElementDeal(puzzle, refillSeed: seed);
        final sounds = CascadeSounds(int.parse(id));
        for (final path in sampleMoves(puzzle, seed)) {
          final move = d.inspect(path)!;
          final ink = inkBeforeFall(d, move);
          final branches = d.vines.length;
          final waves = sounds.stroke(d, move, Duration.zero);
          expect(d.play(path), isTrue);
          final accents = waves.map((w) => w.detail?.sound).nonNulls;
          if (d.vines.length > branches) {
            expect(accents, isNot(contains(BoardSound.root)));
          }
          heard.addAll(accents);
          if (inkSound(ink, d.stains) case final sound?) heard.add(sound);
        }
      }
      if (goal == ElementTile.vine && !heard.contains(BoardSound.root)) {
        final deal = ElementDeal(puzzle);
        for (final move in deal.options(traceDepth: 6)) {
          final waves = CascadeSounds(int.parse(id))
              .stroke(deal, move, Duration.zero);
          if (waves.any((w) => w.detail?.sound == BoardSound.root)) {
            final before = deal.vines.length;
            expect(deal.play(move.path), isTrue);
            expect(deal.vines.length, lessThan(before));
            heard.add(BoardSound.root);
            break;
          }
        }
      }
      if (goal == ElementTile.ink && !heard.contains(BoardSound.ink)) {
        for (final move in ElementDeal(puzzle).options(traceDepth: 3)) {
          final deal = ElementDeal(puzzle);
          final ink = inkBeforeFall(deal, move);
          if (deal.play(move.path) &&
              inkSound(ink, deal.stains) == BoardSound.ink) {
            heard.add(BoardSound.ink);
            break;
          }
        }
      }
      expect(
        heard,
        goal == ElementTile.ink
            ? containsAll([BoardSound.ink, BoardSound.wash])
            : contains(BoardSound.root),
      );
    });

    test(
      '$id counts every surviving obstacle after direct hits and spread',
      () {
        final start = ElementDeal(puzzle);
        expect(opening, greaterThan(0));
        expect(opening, live(start));
        for (final move in start.options(traceDepth: 3)) {
          final d = ElementDeal(puzzle);
          expect(d.play(move.path), isTrue);
          expect(opening - d.progress[goal]!, live(d));
          if (live(d) > 0) expect(d.won, isFalse);
        }
        var grew = false;
        for (var seed = 0; seed < 6; seed++) {
          final d = ElementDeal(puzzle, refillSeed: seed);
          for (final path in sampleMoves(puzzle, seed)) {
            final before = Map.of(d.progress);
            final gain = d.gains(d.inspect(path)!);
            expect(d.progress, before);
            expect(d.play(path), isTrue);
            final expected = d.level.goals.entries.fold<int>(
              0,
              (sum, e) =>
                  sum +
                  max(
                    0,
                    min(e.value, d.progress[e.key] ?? 0) -
                        min(e.value, before[e.key] ?? 0),
                  ),
            );
            expect(gain, expected, reason: '$id $seed $path');
            grew |= live(d) > opening;
            expect(opening - d.progress[goal]!, live(d));
            if (live(d) > 0) expect(d.won, isFalse);
          }
          expect(d.finished, isTrue);
          if (d.won) expect(live(d), 0);
        }
        if (!grew) {
          grew = start.options(traceDepth: 3).any((move) {
            final d = ElementDeal(puzzle);
            return d.play(move.path) && live(d) > opening;
          });
        }
        for (var seed = 0; !grew && seed < 6; seed++) {
          final d = ElementDeal(puzzle, refillSeed: seed);
          while (!d.finished && live(d) > 0 && !grew) {
            final path =
                d.lesson ??
                d
                    .options()
                    .where((move) {
                      return move.resolutions.every(
                        (wave) => wave.vineHits.isEmpty && wave.inkHits.isEmpty,
                      );
                    })
                    .firstOrNull
                    ?.path;
            if (path == null) break;
            expect(d.play(path), isTrue);
            expect(opening - d.progress[goal]!, live(d));
            grew = live(d) > opening;
          }
        }
        expect(grew, isTrue);
      },
    );
  }

  for (final (id, step) in [('125', 'E3'), ('162', 'D4')]) {
    test('$id resumes with a counter above the opening count', () async {
      final index = int.parse(id) - 1;
      final p = catalog.puzzles[index];
      String? saved;
      final active = ActiveDeal(p, (text) async => saved = text);
      final path = step.split(' ').map(p.size.parseCell).toList();
      expect(active.elements.play(path), isTrue);
      active.move(path);
      await active.pending;
      final restored = ActiveDeal.restore(
        saved!,
        catalog,
        index,
        null,
      )!.elements;
      final key = p.elements.goals.keys.firstWhere((g) => g.growingObstacle);
      expect(restored.progress[key], isNegative);
      expect(restored.progress, active.elements.progress);
      expect(restored.stains, active.elements.stains);
      expect(restored.vines, active.elements.vines);
      expect(restored.outstanding, active.elements.outstanding);
    });
  }
}
