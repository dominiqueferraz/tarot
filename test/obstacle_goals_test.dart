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

import 'element_replays.dart';
import 'companion_replays.dart';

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
    final routes = <String, String>{
      ...?elementReplays[id],
      for (final (i, r) in (companionReplays[id] ?? const <String>[]).indexed)
        'companion$i': r,
    };
    final goal = puzzle.elements.goals.keys.firstWhere(
      (g) => g.growingObstacle,
    );
    final opening = puzzle.elements.goals[goal]!;
    int live(ElementDeal d) =>
        goal == ElementTile.ink ? d.stains.length : d.vines.length;

    test('$id plays hit and growth cues on the corresponding moves', () {
      final heard = <BoardSound>{};
      for (final route in routes.values) {
        final d = ElementDeal(puzzle);
        final sounds = CascadeSounds(int.parse(id));
        for (final step in route.split(';')) {
          final path = step.split(' ').map(d.size.parseCell).toList();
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
        for (final entry in routes.entries) {
          final d = ElementDeal(puzzle);
          for (final step in entry.value.split(';')) {
            final path = step.split(' ').map(d.size.parseCell).toList();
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
            expect(gain, expected, reason: '$id ${entry.key} $step');
            grew |= live(d) > opening;
            expect(opening - d.progress[goal]!, live(d));
            if (live(d) > 0) expect(d.won, isFalse);
          }
          expect(d.won, entry.key != 'loss');
          if (d.won) expect(live(d), 0);
        }
        if (!grew) {
          grew = start.options(traceDepth: 3).any((move) {
            final d = ElementDeal(puzzle);
            return d.play(move.path) && live(d) > opening;
          });
        }
        if (!grew && id == '092') {
          final d = ElementDeal(puzzle, refillSeed: 0);
          for (final step in ['B6 B5 B4', 'B4 E4 E6 B6 B4', 'E3 E2']) {
            expect(
              d.play(step.split(' ').map(d.size.parseCell).toList()),
              isTrue,
            );
            expect(opening - d.progress[goal]!, live(d));
          }
          grew = live(d) > opening;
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
