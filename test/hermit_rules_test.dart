import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  ElementDeal deal(int id) => ElementDeal(puzzles[id - 1]);

  test('the lighthouse awards Solitude and schedules four moth journeys', () {
    final chapter = puzzles.where((p) => p.scene.isHermit);
    expect(chapter, hasLength(20));
    expect(chapter.map((p) => p.masked.join(',')).toSet(), hasLength(20));
    expect(
      chapter
          .where((p) => p.elements.companion == Companion.moth)
          .map((p) => p.id),
      ['201', '208', '214', '218'],
    );
    expect(chapter.where((p) => p.awardsHermit).single.id, '211');
    expect(
      chapter.map((p) => p.chapterArcana),
      everyElement(ElementTile.hermit),
    );
  });

  test('202 advances individual forms once and collects only black', () {
    final d = deal(202);
    final path = d.lesson!;
    final move = d.inspect(path)!;
    expect(move.resolutions.single.disappearing, {path.last});
    expect(d.gains(move), 1);
    expect(d.play(path), isTrue);
    expect(path.take(3).map((i) => d.board[i]), [
      ElementTile.phosphorusRed,
      ElementTile.phosphorusViolet,
      ElementTile.phosphorusBlack,
    ]);
    expect(d.progress[ElementTile.phosphorus], 1);
  });

  test('mixed fire hits crystals and hardened Salt once from either end', () {
    for (final reverse in [false, true]) {
      final d = deal(202);
      final path = d.lesson!.take(2).toList();
      d.board[path.first] = ElementTile.crystal;
      d.board[path.last] = ElementTile.phosphorusRed;
      final move = d.inspect(reverse ? path.reversed.toList() : path)!;
      expect(move.kind, ElementMove.spark);
      expect(move.firstImpact, containsAll(d.lesson!));
      expect(d.play(move.path), isTrue);
      expect(d.board[path.first], ElementTile.semi);
      expect(d.board[path.last], ElementTile.phosphorusViolet);
    }
  });

  test(
    'a bend passes a crystal without hitting it until the trace ends on it',
    () {
      final d = deal(202);
      final at = d.size.parseCell;
      final path = ['D3', 'E3', 'E4'].map(at).toList();
      for (final i in path) {
        d.board[i] = ElementTile.wand;
      }
      d.board[at('D4')] = d.board[at('A5')] = ElementTile.phosphorus;
      expect(d.inspect(path)!.firstImpact, isNot(contains(at('D4'))));
      expect(d.play([...path, at('D4')]), isTrue);
      expect(d.board[at('D4')], ElementTile.phosphorusRed);
      expect(d.board[at('A5')], ElementTile.phosphorus);
    },
  );

  test('changing a crystal leaves its untraced neighbours untouched', () {
    final d = deal(202);
    final line = d.lesson!;
    d.board[line[0]] = ElementTile.phosphorus;
    d.board[line[1]] = ElementTile.phosphorusRed;
    d.board[line[2]] = ElementTile.phosphorusViolet;
    expect(d.play(line.take(2).toList()), isTrue);
    expect(d.board[line[2]], ElementTile.phosphorusViolet);
    expect(d.progress[ElementTile.phosphorus] ?? 0, 0);
  });

  test('a blank fill leaves adjacent crystals unchanged', () {
    final d = deal(202);
    final at = d.size.parseCell;
    d.board[at('C3')] = d.board[at('D3')] = ElementTile.coin;
    d.board[at('E3')] = ElementTile.blank;
    d.board[at('C4')] = ElementTile.phosphorusBlack;
    d.board[at('D4')] = ElementTile.phosphorusRed;
    d.board[at('E4')] = ElementTile.phosphorus;
    final path = ['C3', 'D3', 'E3'].map(at).toList();
    expect(d.inspect(path)!.kind, ElementMove.make);
    expect(d.play(path), isTrue);
    expect(d.progress[ElementTile.phosphorus] ?? 0, 0);
    expect(d.board[at('C4')], ElementTile.phosphorusBlack);
    expect(d.board[at('D4')], ElementTile.phosphorusRed);
    expect(d.board[at('E4')], ElementTile.phosphorus);
  });

  test('Purification reaches outside the diamond and overlaps only once', () {
    final d = deal(202);
    final at = d.size.parseCell;
    final path = ['D3', 'E4', 'D5', 'C4', 'D3'].map(at).toList();
    for (final i in path) {
      d.board[i] = ElementTile.wand;
    }
    d.board[at('D4')] = d.board[at('A5')] = ElementTile.phosphorus;
    final move = d.inspect(path)!;
    expect(move.kind, ElementMove.diamond);
    expect(move.firstImpact, containsAll([at('A5'), at('D4')]));
    expect(d.play(path), isTrue);
    expect(d.board.where((t) => t == ElementTile.phosphorusRed), hasLength(2));
  });

  test('independent blasts advance the same crystal after the fall', () {
    final d = deal(202);
    final at = d.size.parseCell;
    for (final (i, t) in d.board.indexed) {
      if (t.numbered || t.isPhosphorus) d.board[i] = ElementTile.sword;
    }
    d.board[at('D4')] = ElementTile.wand2;
    d.board[at('E4')] = ElementTile.wand5;
    d.board[at('D5')] = ElementTile.phosphorus;
    final shot = [at('D4')];
    final waves = d.inspect(shot)!.resolutions;
    expect(waves, hasLength(2));
    expect(waves.last.refillBefore!.board[at('D5')], ElementTile.phosphorusRed);
    expect(d.play(shot), isTrue);
    expect(d.board[at('D5')], ElementTile.phosphorusViolet);
  });

  test('Fragile Wings compares each pip with its immediate predecessor', () {
    final d = deal(201);
    final start = d.animalCell!;
    final line = d
        .options(traceDepth: 3)
        .firstWhere(
          (s) =>
              s.path.first == start &&
              s.path.length == 4 &&
              s.path.last != d.homeCell,
        )
        .path;
    d.board[line[1]] = d.board[line[3]] = ElementTile.sword;
    d.board[line[2]] = ElementTile.cup;
    expect(d.inspect(line), isNotNull);
    d.board[line[3]] = ElementTile.cup;
    expect(d.inspect(line), isNull);
    d.board[line[3]] = ElementTile.sword;
    expect(d.play(line), isTrue);
    expect(d.animalCell, line.last);
  });

  test('Solitude checks side neighbours before any falls', () {
    final d = deal(211);
    final start = d.lesson!.single;
    final at = d.size.parseCell;
    for (final (i, t) in d.board.indexed) {
      if (t.pip) d.board[i] = ElementTile.cup;
    }
    final a = at('D4'), b = at('E5');
    d.board[a] = d.board[b] = ElementTile.sword;
    d.board[at('D5')] = ElementTile.phosphorusViolet;
    final action = d.inspect([start])!;
    expect(action.kind, ElementMove.solitude);
    expect(action.firstImpact, containsAll([a, b]));
    expect(action.firstImpact, isNot(contains(at('D5'))));
    expect(d.play([start]), isTrue);
    expect(d.board, isNot(contains(ElementTile.hermit)));
    expect(d.board[at('D5')], ElementTile.phosphorusViolet);
  });

  test('Solitude spares pairs, Ink, roots and numbered cards', () {
    final d = deal(211);
    final at = d.size.parseCell;
    final protected = ['C3', 'D3', 'E3', 'F3', 'G3'].map(at).toList();
    d.board[protected[0]] = d.board[protected[1]] = ElementTile.coin;
    d.board[protected[2]] = ElementTile.cup;
    d.board[protected[3]] = ElementTile.wand;
    d.board[protected[4]] = ElementTile.sword2;
    d.stains.add(protected[2]);
    d.rooted.add(protected[3]);
    expect(d.solitudeTargets.where(protected.contains), isEmpty);
  });

  test('an empty Solitude tap preserves the lantern and the move', () {
    final d = deal(211);
    final start = d.lesson!.single;
    for (final (i, t) in d.board.indexed) {
      if (t.pip) d.board[i] = ElementTile.phosphorus;
    }
    expect(d.play([start]), isFalse);
    expect(d.moves, 0);
    expect(d.board[start], ElementTile.hermit);
  });
}
