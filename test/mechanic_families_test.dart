import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/help_progress.dart';

import 'blind_adapter.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final registry = File('docs/levels/mechanics.csv')
      .readAsLinesSync()
      .skip(1)
      .map((row) => row.split(','))
      .where((row) => int.parse(row[1]) <= catalog.puzzles.length);
  Set<String> names(String kind) => {
    for (final row in registry)
      if (row[2] == kind) row.first,
  };
  final arcana = names('arcana');
  final elements = names('element');
  ElementDeal open() => ElementDeal(catalog.puzzles[74]);
  String family(ElementTile tile) => tile.popess
      ? 'popess'
      : tile.isCopper
      ? 'copper'
      : tile == ElementTile.nugget
      ? 'gold'
      : tile.base.name;

  test(
    'every piece has one family and every released family is represented',
    () {
      expect(ArcanaReserve.cards.map(family).toSet(), arcana);
      expect(ArcanaReserve.cards, hasLength(arcana.length));
      expect(
        ElementTile.values.where((t) => t.coverElement).map(family).toSet(),
        elements,
      );
      for (final t in ElementTile.values) {
        final groups = [
          t.pip,
          t.numbered,
          t.blankCard,
          t.trump,
          t.coverElement,
          t.fixedObstacle,
          t.boardMark,
          t.growingObstacle,
          t == ElementTile.water,
          t == ElementTile.wild,
        ];
        expect(groups.where((v) => v), hasLength(1), reason: t.name);
        expect(t.trump, arcana.contains(family(t)), reason: t.name);
        expect(t.coverElement, elements.contains(family(t)), reason: t.name);
        expect(t.visibleTile.purifiable, t.coverElement, reason: t.name);
        expect(
          t.canBloom,
          t.pip || elements.contains(family(t)),
          reason: t.name,
        );
        expect(
          t.canHoldScroll,
          t.canBloom || t.numbered || t.blankCard,
          reason: t.name,
        );
        expect(
          t.card,
          !t.fixedObstacle &&
              !t.boardMark &&
              !t.growingObstacle &&
              t != ElementTile.water &&
              !elements.contains(family(t)) &&
              !arcana.contains(family(t)),
          reason: t.name,
        );
        expect(
          t.canHoldSpread,
          t.card || elements.contains(family(t)),
          reason: t.name,
        );
        if (t.trump || t.material || t.fixedObstacle) {
          expect(HelpMechanic.forPiece(t), isNotNull, reason: t.name);
        }
        if (t.trump) {
          expect(t.pulseOnTouch, t != ElementTile.pope, reason: t.name);
          expect(
            t.canHoldSpread || t.canHoldScroll || t.canBloom,
            isFalse,
            reason: t.name,
          );
        }
      }
    },
  );

  test('the entire supply participates in help and reaction eligibility', () {
    for (final puzzle in catalog.puzzles) {
      final level = puzzle.elements;
      final supply = {
        ...level.opening,
        ...ElementTile.values.where(level.refills),
      };
      final lessons = HelpMechanic.completedElements(puzzle);
      expect(
        level.hasReactions,
        supply.any((t) => t.reactsOnHit),
        reason: puzzle.id,
      );
      for (final tile in supply.where(
        (t) => t.material || t.trump || t.fixedObstacle,
      )) {
        expect(
          lessons,
          contains(HelpMechanic.forPiece(tile)),
          reason: '${puzzle.id} ${tile.name}',
        );
      }
    }
  });

  test('every trump and orientation is rejected at Vine and Scroll setup', () {
    final data = jsonDecode(source);
    final board = data['puzzles'][91];
    for (final key in ['vines', 'scrolls']) {
      final cell = catalog.puzzles[91].size.parseCell(board[key].first);
      final grid = catalog.puzzles[91].size;
      final y = grid.rowOf(cell), x = grid.columnOf(cell);
      final String row = board['board'][y];
      for (final tile in ElementTile.values.where((t) => t.trump)) {
        board['board'][y] = row.replaceRange(x, x + 1, tile.symbol);
        expect(
          () => PuzzleCatalog.parse(jsonEncode(data)),
          throwsFormatException,
          reason: '$key ${tile.name}',
        );
      }
      board['board'][y] = row;
    }
    expect(
      PuzzleCatalog.parse(jsonEncode(data)).puzzles,
      hasLength(catalog.puzzles.length),
    );
  });

  test('wildcards inherit every trace family in lines and outlines', () {
    final d = open();
    final path = [0, 1, d.size.columns + 1, d.size.columns, 0];
    for (final tile in ElementTile.values.where((t) => t.traceable)) {
      for (final i in path) {
        d.board[i] = tile;
      }
      d.board[1] = ElementTile.wild;
      d.board[path[2]] = ElementTile.wild;
      expect(d.inspect([0, 1])?.kind, ElementMove.trace, reason: tile.name);
      expect(d.inspect(path)?.kind, ElementMove.rectangle, reason: tile.name);
      expect(d.inheritedTile(path, path[2]), tile.base, reason: tile.name);
      expect(d.inspect([1, 0]), isNull, reason: tile.name);
      d.board[path[3]] = tile.pip ? ElementTile.salt : ElementTile.cup;
      expect(d.inspect(path), isNull, reason: tile.name);
    }
  });

  test('mixed fire never crosses a wildcard into an untraced branch', () {
    final d = open();
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    d.board[0] = ElementTile.mercury;
    d.board[1] = ElementTile.wild;
    d.board[2] = ElementTile.phosphorus;
    d.board[d.size.columns + 1] = ElementTile.nugget;
    final hit = d.inspect([0, 1, 2])!;
    expect(hit.kind, ElementMove.spark);
    expect(hit.cells, {0, 1, 2});
    expect(d.inheritedTile(hit.path, 1), ElementTile.mercury);
  });

  test('Advance spends a move even without any exposed target', () {
    for (final p in catalog.puzzles) {
      expect(
        ArcanaReserve.supports(ElementDeal(p), ElementTile.chariot),
        isTrue,
        reason: p.id,
      );
    }
    final d = open();
    d.board.fillRange(0, d.board.length, ElementTile.wand);
    d.board[0] = ElementTile.chariot;
    expect(d.options().any((m) => m.kind == ElementMove.advance), isTrue);
    expect(d.play([0]), isTrue);
    expect(d.moves, 1);
    expect(d.board, isNot(contains(ElementTile.chariot)));
  });

  test(
    'no covered elastic anchor can start an action or be offered as one',
    () {
      final d = ElementDeal(catalog.puzzles[248]);
      final path = d.elasticPaths.first;
      d.stains.add(path.first);
      expect(d.canExtendElastic(path), isFalse);
      expect(d.inspect(path), isNull);
      expect(d.elasticPaths.any((p) => p.contains(path.first)), isFalse);
    },
  );
}
