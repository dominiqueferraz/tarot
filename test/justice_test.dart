import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'justice_replays.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  ElementDeal deal(int id) => ElementDeal(puzzles[id - 1]);

  test(
    'the mint has distinct layouts, scheduled escorts and an album award',
    () {
      final chapter = puzzles.where((p) => p.scene.isJustice);
      expect(chapter, hasLength(20));
      expect(chapter.map((p) => p.masked.join(',')).toSet(), hasLength(20));
      expect(chapter.where((p) => p.elements.hasCompanion).map((p) => p.id), [
        '182',
        '188',
        '194',
        '198',
      ]);
      expect(chapter.where((p) => p.awardsJustice).single.id, '191');
      final stained = chapter.where((p) => p.elements.stains.isNotEmpty);
      expect(stained.length, inInclusiveRange(2, 7));
      expect(stained.any((p) => p.elements.hasCompanion), isTrue);
      for (final p in chapter) {
        expect(p.chapterArcana, ElementTile.justice);
      }
    },
  );

  test('186 Ten reaches both ends of its row and column', () {
    final d = deal(186);
    final at = d.size.parseCell;
    expect(d.board[at('F4')], ElementTile.wand10);
    final shot = d.inspect(d.lesson!)!;
    expect(
      shot.resolutions.first.footprint,
      containsAll(['A4', 'H4', 'F1', 'F7'].map(at)),
    );
    expect(shot.resolutions.first.footprint, isNot(contains(at('E3'))));
    expect(ElementTile.wand9.grown, ElementTile.wand10);
    expect(ElementTile.wand10.grown, isNull);
  });

  test('191 taps Justice once to raise every number up to Ten', () {
    final d = deal(191);
    final at = d.size.parseCell;
    final path = d.lesson!;
    expect(path, [at('E4')]);
    d.board[at('A4')] = ElementTile.sword10;
    expect(d.inspect([path.first, at('D3')]), isNull);
    expect(d.inspect(path)!.resolutions.single.absorbed, {
      at('C4'): ElementTile.wand6,
      at('F4'): ElementTile.wand9,
      at('D3'): ElementTile.coin7,
      at('E5'): ElementTile.wand10,
    });
    expect(d.play(path), isTrue);
    expect(d.board[at('C4')], ElementTile.wand6);
    expect(d.board[at('F4')], ElementTile.wand9);
    expect(d.board[at('A4')], ElementTile.sword10);
    expect(d.board[at('D3')], ElementTile.coin7);
    expect(d.board[at('E5')], ElementTile.wand10);
    expect(d.board, isNot(contains(ElementTile.justice)));
    expect(d.moves, 1);
  });
  for (final p in puzzles.where((p) => p.scene.isJustice)) {
    final id = int.parse(p.id);
    final cards = p.elements.opening;
    if (!cards.contains(ElementTile.chariot) &&
        !cards.contains(ElementTile.justice)) {
      continue;
    }
    final power = cards.contains(ElementTile.chariot)
        ? ElementMove.advance
        : ElementMove.equalize;
    test('$id wins using and saving ${power.name}', () {
      for (final key in ['used', 'saved']) {
        final d = ElementDeal(
          PuzzleCatalog.parse(
            File(PuzzleCatalog.assetPath).readAsStringSync(),
            companions: false,
          ).puzzles[id - 1],
        );
        var used = false;
        for (final step in justiceReplays['$id']![key]!.split(';')) {
          final path = step.split(' ').map(d.size.parseCell).toList();
          used |= d.inspect(path)!.kind == power;
          expect(d.play(path), isTrue);
        }
        expect(used, key == 'used');
        expect(d.won, isTrue);
      }
    });
  }
  test('146 and 173 preserve pre-Ink checkpoints', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    for (final id in [146, 173]) {
      final current = catalog.puzzles[id - 1];
      final old = catalog.savedDealPuzzle(current, 34);
      expect(old.elements.stains, isEmpty);
      expect(current.elements.stains, isNotEmpty);
      expect(catalog.savedDealPuzzle(current, 36).elements.stains, isNotEmpty);
    }
  });

  test('148 resumes the original serpent deal before the river change', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    final current = catalog.puzzles[147];
    expect(catalog.savedDealPuzzle(current, 33).limit, 33);
    expect(catalog.savedDealPuzzle(current, 35).limit, 36);
    expect(catalog.savedDealPuzzle(current, 34).elements.hasCompanion, isFalse);
  });

  test('the river example clears the stain and cancels spread', () {
    final d = deal(146);
    final blocked = d.stains.single;
    expect(d.canPlaceArcana(blocked), isFalse);
    expect(d.inkWarnings, hasLength(1));
    expect(d.play(d.lesson!), isTrue);
    expect(d.stains, isEmpty);
    expect(d.inkWarnings, isEmpty);
  });

  test('only untouched side-connected pools spread to marked cards', () {
    final d = deal(184);
    final at = d.size.parseCell;
    d.board.fillRange(0, d.board.length, ElementTile.coin);
    d.stains
      ..clear()
      ..addAll(['B3', 'C3', 'D3', 'G6'].map(at));
    final marks = d.inkWarnings;
    expect(marks, hasLength(2));
    expect(d.inspect(['B3', 'C3'].map(at).toList()), isNull);
    expect(d.inspect(['A3', 'E3', 'E6', 'A6', 'A3'].map(at).toList()), isNull);
    expect(d.play(['C1', 'C2'].map(at).toList()), isTrue);
    expect(
      d.stains,
      unorderedEquals([at('B3'), at('D3'), at('G6'), marks[at('G6')]]),
    );
    expect(d.inkWarnings, hasLength(3));
  });

  test(
    'the magpie crosses only adjacent uncovered Coins and can turn diagonally',
    () {
      final d = deal(182);
      final path = 'B3 C2 D3 E4 F5 G5'
          .split(' ')
          .map(d.size.parseCell)
          .toList();
      expect(d.inspect(path), isNotNull);
      expect(d.inspect([path.first, path[2]]), isNull);
      d.stains.add(path[2]);
      expect(d.inspect(path), isNull);
      d.stains.remove(path[2]);
      d.board[path[2]] = ElementTile.wand;
      expect(d.inspect(path), isNull);
      d.board[path[2]] = ElementTile.coin;
      expect(d.play(path), isTrue);
      expect(d.companionHome, isTrue);
      expect(d.progress[ElementTile.coin], 4);
    },
  );
}
