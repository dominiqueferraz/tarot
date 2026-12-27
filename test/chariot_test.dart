import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'chariot_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  ElementDeal open(int level) => ElementDeal(catalog.puzzles[level - 1]);
  test('the harbour road has distinct layouts and three teaching deals', () {
    final road = catalog.puzzles.where((p) => p.scene.isChariot);
    expect(road.map((p) => p.id), chariotReplays.keys);
    final shapes = <String>{};
    for (final p in road) {
      final level = p.elements;
      final n = int.parse(p.id);
      expect(
        shapes.add('${p.size.rows}x${p.size.columns}:${p.masked}'),
        isTrue,
        reason: p.id,
      );
      expect(p.chapterArcana, ElementTile.chariot);
      expect(level.guide.isNotEmpty, [162, 166, 171].contains(n));
      expect(level.optionalGuide, n == 166 || n == 171);
      expect(p.awardsChariot, n == 171);
      expect(
        level.maxRank,
        level.opening.any((t) => t.numbered) ? (n < 166 ? 8 : 9) : 0,
      );
      expect(level.goals[ElementTile.lead], level.hasLead ? 3 : null);
      if (n < 171) expect(level.opening, isNot(contains(ElementTile.chariot)));
    }
  });
  for (final id in chariotReplays.keys.where(
    (id) => open(int.parse(id)).board.contains(ElementTile.chariot),
  )) {
    test('$id can spend or save Advance', () {
      for (final use in [true, false]) {
        final deal = const {'172', '173', '178'}.contains(id)
            ? open(int.parse(id))
            : ElementDeal(
                catalog.savedDealPuzzle(catalog.puzzles[int.parse(id) - 1], 44),
              );
        final route = id == '178'
            ? foalReplays[id]![use ? 1 : 0]
            : chariotReplays[id]![use ? 'used' : 'saved']!;
        var fired = false;
        for (final step in route.split(';')) {
          final path = step.split(' ').map(deal.size.parseCell).toList();
          if (deal.inspect(path)?.kind == ElementMove.advance) fired = true;
          expect(deal.play(path), isTrue);
        }
        expect(deal.won, isTrue);
        expect(fired, use);
      }
    });
  }
  test('Lead requires a top entrance and a complete delivery lane', () {
    final data = jsonDecode(source);
    final rows = data['puzzles'][161]['board'];
    rows[0] = rows[0].replaceFirst('p', 'C');
    rows[1] = rows[1].replaceFirst('C', 'p');
    expect(() => PuzzleCatalog.parse(jsonEncode(data)), throwsFormatException);
  });
  test('Advance moves every ingot once even across the trump column', () {
    final deal = open(171);
    final start = deal.board.indexOf(ElementTile.chariot);
    final ingots = <int>[];
    for (final (i, t) in deal.board.indexed) {
      if (t == ElementTile.lead) {
        ingots.add(i);
      } else if (i != start && t != ElementTile.water) {
        deal.board[i] = ElementTile.cup;
      }
    }
    expect(ingots, hasLength(3));
    expect(deal.inspect([start])!.kind, ElementMove.advance);
    expect(deal.play([start]), isTrue);
    for (final i in ingots) {
      expect(deal.board[i + deal.size.columns], ElementTile.lead);
    }
    expect(deal.moves, 1);
    expect(deal.board, isNot(contains(ElementTile.chariot)));
  });
  test(
    'Advance collects exiting ingots and hits elements in the same move',
    () {
      final deal = open(171);
      final start = deal.board.indexOf(ElementTile.chariot);
      for (final i
          in deal.board.indexed
              .where((e) => e.$2 == ElementTile.lead)
              .map((e) => e.$1)
              .toList()) {
        deal.board[i] = ElementTile.cup;
        deal.board[i + deal.size.columns * (deal.size.rows - 2)] =
            ElementTile.lead;
      }
      final salt = deal.board.indexWhere((e) => e.grain);
      expect(salt, isNonNegative);
      expect(deal.inspect([start])!.cells, contains(salt));
      expect(deal.play([start]), isTrue);
      expect(deal.progress[ElementTile.lead], 3);
      expect(deal.board, isNot(contains(ElementTile.lead)));
    },
  );
  test('each harness stays occupied and the goal needs both foals', () {
    final deal = open(161);
    final attached = <int, bool>{};
    for (final step in foalReplays['161']!.first.split(';')) {
      expect(
        deal.play(step.split(' ').map(deal.size.parseCell).toList()),
        isTrue,
      );
      for (final entry in attached.entries) {
        expect(deal.harnessed[entry.key], entry.value);
      }
      attached.addAll(deal.harnessed);
      expect(deal.companionHome, attached.length == 2);
      for (final cell in attached.keys) {
        expect(deal.isDestination(deal.animalCell ?? cell, cell), isFalse);
      }
    }
    expect(attached.values, unorderedEquals([true, false]));
    expect(deal.won, isTrue);
  });
}
