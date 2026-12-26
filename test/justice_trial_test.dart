import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'justice_trial.dart' show Trial;

void main() {
  final puzzle = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles[120];
  late Trial d;
  setUp(() {
    d = Trial(puzzle, 1);
    d.board.fillRange(0, d.board.length, ElementTile.coin);
  });
  test('two separate pools each grow exactly once', () {
    d.ink.addAll([0, 1, d.board.length - 1]);
    d.spread({}, Random(1));
    expect(d.ink, hasLength(5));
  });
  test('cleaning one pool pauses its survivors only', () {
    final last = d.board.length - 1;
    d.ink.addAll([0, 1, 2, last]);
    d.spread({d.size.columns + 1}, Random(1));
    expect(d.ink, containsAll([0, 2, last]));
    expect(d.ink, hasLength(4));
    expect(d.ink.where(d.size.neighbours(last).contains), hasLength(1));
    d.spread({}, Random(2));
    expect(d.ink, hasLength(7));
  });
  test('a diagonal Coin can carry the bird unless covered', () {
    final start = d.animalCell!;
    final c = List.generate(d.board.length, (i) => i).firstWhere(
      (i) =>
          d.hops(i, start) == 1 && d.distance(i, start) == 2 && i != d.homeCell,
    );
    final route = [start, c];
    expect(d.inspect(route), isNotNull);
    d.ink.add(c);
    expect(d.inspect(route), isNull);
    d.ink.clear();
    d.board[c] = ElementTile.cup;
    expect(d.inspect(route), isNull);
  });
}
