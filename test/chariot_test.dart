import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_replays.dart';
import 'companion_replays.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  ElementDeal open(int level) => ElementDeal(catalog.puzzles[level - 1]);
  test('the harbour road has distinct layouts and two teaching deals', () {
    final road = catalog.puzzles.where((p) => p.scene.isChariot);
    expect(
      road.map((p) => p.id),
      elementReplays.keys.where(
        (id) => int.parse(id) >= 161 && int.parse(id) <= 180,
      ),
    );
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
      expect(level.guide.isNotEmpty, [162, 175].contains(n));
      expect(level.optionalGuide, n == 175);
      expect(p.awardsChariot, n == 175);
      expect(level.maxRank, anyOf(0, 9));
      expect(
        level.goals[ElementTile.lead],
        level.hasLead
            ? level.opening.where((tile) => tile == ElementTile.lead).length
            : null,
      );
      if (n < 175) expect(level.opening, isNot(contains(ElementTile.chariot)));
    }
  });
  test('Lead requires a top entrance and a complete delivery lane', () {
    final data = jsonDecode(source);
    final rows = data['puzzles'][161]['board'];
    rows[0] = rows[0].replaceFirst('p', 'C');
    rows[1] = rows[1].replaceFirst('C', 'p');
    expect(() => PuzzleCatalog.parse(jsonEncode(data)), throwsFormatException);
  });
  test('Advance pushes each ingot once before the trump space collapses', () {
    final deal = open(175)..scrolls.clear();
    final start = deal.board.indexOf(ElementTile.chariot);
    final ingots = <int>[];
    for (final (i, t) in deal.board.indexed) {
      if (t == ElementTile.lead) {
        ingots.add(i);
      } else if (i != start && t != ElementTile.water) {
        deal.board[i] = ElementTile.cup;
      }
    }
    expect(ingots,isNotEmpty);
    expect(deal.pendingUnits(ElementTile.lead),greaterThan(0));
    expect(ingots.length+deal.pendingUnits(ElementTile.lead), deal.level.goals[ElementTile.lead]);
    expect(deal.inspect([start])!.kind, ElementMove.advance);
    expect(deal.play([start]), isTrue);
    for (final i in ingots) {
      final fall = start % deal.size.columns == i ? 2 : 1;
      expect(deal.board[i + fall * deal.size.columns], ElementTile.lead);
    }
    expect(deal.moves, 1);
    expect(deal.board, isNot(contains(ElementTile.chariot)));
  });
  test(
    'Advance collects exiting ingots and hits elements in the same move',
    () {
      final deal = open(175)..scrolls.clear();
      final start = deal.board.indexOf(ElementTile.chariot);
      final pending=deal.pendingUnits(ElementTile.lead);
      for (final i
          in deal.board.indexed
              .where((e) => e.$2 == ElementTile.lead)
              .map((e) => e.$1)
              .toList()) {
        deal.board[i] = ElementTile.cup;
        final exit = i + deal.size.columns * (deal.size.rows - 1);
        deal.board[exit] = ElementTile.cup;
        deal.board[exit - deal.size.columns] = ElementTile.lead;
      }
      final salt = deal.board.indexOf(ElementTile.sulfur);
      deal.board[salt] = ElementTile.salt;
      expect(salt, isNonNegative);
      expect(deal.inspect([start])!.cells, contains(salt));
      expect(deal.play([start]), isTrue);
      expect(
        deal.progress[ElementTile.lead],
        deal.level.goals[ElementTile.lead]!-pending,
      );
      expect(deal.board.where((t)=>t.delivery).length+deal.pendingUnits(ElementTile.lead),pending);
    },
  );
  test('each harness stays occupied and the goal needs both foals', () {
    final deal = open(161);
    final attached = <int, bool>{};
    for (final step in companionReplays['161']!.first.split(';')) {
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
