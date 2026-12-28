import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'adaptive_calibration.dart';
import 'blind_calibration.dart';
import 'blind_player.dart';
import 'rank_opportunities.dart';
import 'return_calibration.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final puzzles = catalog.puzzles;
  final legacy = puzzles.map((p) => catalog.savedDealPuzzle(p, 81));
  test('shorter breaks preserve existing extra support', () {
    for (final pair in {
      0: -2,
      6: -2,
      7: -2,
      29: -2,
      30: -1,
      89: -1,
      90: 0,
      179: 0,
    }.entries) {
      final w = ReturnWindow(pair.key);
      expect(w.adjust(-2, 0), pair.value);
      expect(w.adjust(2, 0), 2);
      expect(w.adjust(1, 0), greaterThanOrEqualTo(1));
    }
    expect(ReturnWindow(14).adjust(-2, 3), -1);
    expect(ReturnWindow(6).adjust(-2, 3), -2);
  });
  test('long breaks start at standard regardless of saved assistance', () {
    for (final days in [180, 181, 240, 365]) {
      for (var base = -2; base <= 2; base++) {
        final w = ReturnWindow(days);
        for (var turn = 0; turn < 8; turn++) {
          expect(w.adjust(base, turn), 0);
        }
        w.finish(1, 0);
        expect(w.adjust(base, 0), 0);
        w.finish(0, .19);
        expect(w.adjust(base, 0), 0);
        w.finish(0, .2);
        expect(w.adjust(base, 0), 1);
        w.finish(2, 0);
        expect(w.adjust(base, 0), 0);
      }
    }
  });
  test(
    'a strong return releases the temporary setting after two dominant wins',
    () {
      final w = ReturnWindow(180);
      w.finish(3, 0);
      expect(w.adjust(-2, 0), -1);
      expect(w.adjust(2, 0), 0);
      w.finish(3, 0);
      expect(w.active, isFalse);
      expect(w.adjust(-2, 0), -2);
    },
  );
  test('the first free move has standard assistance until there is evidence of struggle', () {
    final puzzle = legacy.firstWhere(
      (p) =>
          p.elements.guide.isEmpty &&
          p.elements.goals.keys.any((g) => g.numbered),
    );
    for (final base in [-2, 0, 2]) {
      final h = History(System.adaptive)..support = base;
      final d = ReturnDeal(puzzle, h, 0, ReturnWindow(180));
      final view = visible(d);
      d.prepare(view, [0]);
      expect(d.levelShift, 0);
      expect(d.shortageThreshold, 2);
      expect(
        d.refillPace,
        TrialDeal(puzzle, History(System.adaptive), 0).refillPace,
      );
      d.free = 1;
      d.dry = 1;
      d.prepare(view, [0]);
      expect(d.levelShift, 0);
      final key = view.goals.keys.firstWhere((g) => g.numbered);
      d.evidence[key] = RankEvidence()..missed = 1;
      d.prepare(view, [0]);
      expect(d.levelShift, 1);
      expect(d.shortageThreshold, 1);
      expect(h.support, base);
      expect(visible(d).hint, isNull);
    }
  });
  test(
    'major loss affects the retry and two strong clears restore normal control',
    () {
      final w = ReturnWindow(120);
      w.finish(0, .19);
      expect(w.adjust(-2, 0), 0);
      w.finish(0, .2);
      expect(w.adjust(-2, 0), 1);
      w.finish(3, 0);
      expect(w.adjust(-2, 0), -1);
      w.finish(3, 0);
      expect(w.active, isFalse);
      expect(w.adjust(-2, 0), -2);
    },
  );
  test('support expires even without a dominant win', () {
    final w = ReturnWindow(240);
    for (var i = 0; i < 5; i++) {
      expect(w.active, isTrue);
      w.finish(0, .4);
    }
    expect(w.active, isFalse);
    expect(w.adjust(-2, 0), -2);
  });
  test('each trajectory recovers on schedule', () {
    for (final r in Recovery.values) {
      expect(r.rust(0), r.loss);
      expect(r.rust(r.duration), 0);
      for (var i = 1; i <= r.duration; i++) {
        expect(r.rust(i), lessThan(r.rust(i - 1)));
      }
    }
  });
  test('matched copies preserve practice and isolate later performance', () {
    final old = History(System.adaptive)
      ..support = -2
      ..errors.add(-.25);
    final player = BlindPlayer(Persona.experienced, 11);
    final a = snapshot(old);
    a.record(.75, 0, {}, {});
    a.support++;
    expect(old.support, -2);
    expect(old.errors, [-.25]);
    for (final i in [0, 18, 48, 66, 103, 125, 138]) {
      final plain = snapshot(old), gap = snapshot(old);
      final control = visit(puzzles[i], i, 11, player.fork(), plain, .45);
      final returned = visit(
        puzzles[i],
        i,
        11,
        player.fork(),
        gap,
        .45,
        ReturnWindow(3),
      );
      expect(returned, control);
      expect(gap.errors, plain.errors);
      expect(gap.support, plain.support);
      visit(puzzles[i], i, 11, player, old, 0);
    }
  });
  test('rank recovery can respond to a missed opportunity without a hint', () {
    final puzzle = legacy.firstWhere(
      (p) =>
          p.elements.guide.isEmpty &&
          p.elements.goals.keys.any((t) => t.numbered),
    );
    final h = History(System.adaptive)..support = -2;
    final d = ReturnDeal(puzzle, h, 0, ReturnWindow(60))..dry = 1;
    final key = d.level.goals.keys.firstWhere((g) => g.numbered);
    d.evidence[key.visibleTile] = RankEvidence()..missed = 1;
    d.prepare(visible(d), [0]);
    expect(d.levelShift, 1);
    expect(h.support, -2);
    expect(visible(d).hint, isNull);
    expect(d.board, puzzle.elements.opening);
  });
}
