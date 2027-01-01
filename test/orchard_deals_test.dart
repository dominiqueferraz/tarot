import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final levels = PuzzleCatalog.parse(
    File('assets/puzzles/elements.json').readAsStringSync(),
  ).puzzles;
  ElementDeal deal(int number) => ElementDeal(levels[number - 1]);
  List<int> stroke(ElementDeal d, String route) =>
      route.split(' ').map(d.size.parseCell).toList();
  ElementTile tile(ElementDeal d, String cell) =>
      d.board[d.size.parseCell(cell)];

  test('each orchard has its own shoreline and reproduces a sampled draw', () {
    final masks = <String>{};
    for (final puzzle in levels.skip(75).take(25)) {
      final seed = int.parse(puzzle.id);
      final first = ElementDeal(puzzle, refillSeed: seed),
          retry = ElementDeal(puzzle, refillSeed: seed);
      final signature =
          '${first.size.rows}x${first.size.columns}:${puzzle.masked.toList()..sort()}';
      expect(masks.add(signature), isTrue, reason: puzzle.id);
      for (final path in sampleMoves(puzzle, seed)) {
        expect(first.play(path), isTrue, reason: puzzle.id);
        expect(retry.play(path), isTrue);
        expect(retry.board, first.board);
        expect(retry.progress, first.progress);
        expect(retry.fallRows, first.fallRows);
        expect(retry.vines, first.vines);
        expect(retry.presses, first.presses);
      }
      expect(retry.finished, isTrue);
      expect(retry.won, first.won);
    }
  });

  test(
    '077 keeps covered Copper inert while a second pair can be collected',
    () {
      final d=deal(77);
      final host=d.size.parseCell('D5');
      expect(d.scrolls,contains(host));
      expect(d.board[host].isCopper,isTrue);
      expect(d.inspect(stroke(d,'C5 D5')),isNull);
      for(final step in ['E1 F1','C3 C4 B4','B2 A2 A3','A1 B1']){
        expect(d.play(stroke(d,step)),isTrue);
      }
      expect(d.progress[ElementTile.copperOre],2);
      expect(d.scrolls,contains(host));
      expect(d.board[host].isCopper,isTrue);
    },
  );

  test('092 frees the nursery Cup before the rectangle', () {
    final d = deal(92);
    const rectangle = 'B4 E4 E6 B6 B4';
    expect(d.inspect(stroke(d, rectangle)), isNull);
    expect(d.play(stroke(d, 'B6 B5 B4')), isTrue);
    expect(d.vines, isNot(contains(d.size.parseCell('B4'))));
    expect(d.vines, hasLength(2));
    expect(tile(d, 'B6'), ElementTile.cup);
    expect(d.inspect(stroke(d, rectangle))?.kind, ElementMove.rectangle);
  });

  test('067 makes a Six that fires a second card beside a closed Shutter', () {
    final d = deal(67), at = d.size.parseCell;
    expect(d.play(stroke(d, 'A4 A3 B3 C3 C4 B4 B5')), isTrue);
    expect(tile(d, 'B5'), ElementTile.wand6);
    final blast = d.inspect([at('B5')])!;
    expect(blast.firstImpact, containsAll([at('D3'), at('D7')]));
    expect(blast.resolutions.map((wave) => wave.origin), [at('B5'), at('D7')]);
    expect(d.play([at('B5')]), isTrue);
    expect(d.shutters, contains(at('E4')));
    expect(d.openShutters, isEmpty);
    expect(d.progress[ElementTile.copperOre], isNull);
  });

  test('growing a Five can exchange a near copper harvest for a distant Three chain', () {
    final harvest = deal(95), grow = deal(95), at = grow.size.parseCell;
    for (final d in [harvest, grow]) {
      d.board[at('E4')] = ElementTile.cup5;
      d.board[at('G2')] = ElementTile.sword3;
    }
    final five = harvest.inspect([at('E4')])!;
    expect(five.firstImpact, contains(at('F4')));
    expect(five.firstImpact, isNot(contains(at('G2'))));
    expect(harvest.play([at('E4')]), isTrue);
    expect(harvest.progress[ElementTile.copperOre], greaterThan(0));
    expect(grow.play([at('D4')]), isTrue);
    expect(tile(grow, 'E4').rank, 6);
    final six = grow.inspect([at('E4')])!;
    expect(six.firstImpact, contains(at('G2')));
    expect(six.firstImpact, isNot(contains(at('F4'))));
    expect(six.resolutions.map((wave) => wave.origin), contains(at('G2')));
  });
  test('099 offers an immediate nursery cut or a different opening', () {
    final opening = deal(99);
    final vine = opening.size.parseCell('E5');
    expect(opening.vines, contains(vine));
    final cut=deal(99);
    expect(cut.play(stroke(cut,'D4 D5 E5')),isTrue);
    final cuts = <bool>{!cut.vines.contains(vine)};
    for (final move in opening.options(traceDepth: 6)) {
      final run = deal(99);
      expect(run.play(move.path), isTrue);
      cuts.add(!run.vines.contains(vine));
    }
    expect(cuts, {true, false});
  });

  test('089 lets the player open a scroll or lead the eaglet first', () {
    final opening = deal(89);
    expect(opening.vines, isEmpty);
    final moves = opening.options(traceDepth: 6);
    expect(moves.any(opening.leadsCompanion), isTrue);
    expect(
      moves.any((move) {
        final run = deal(89);
        return run.play(move.path) && run.halfOpenScrolls.isNotEmpty;
      }),
      isTrue,
    );
  });

  test(
    '082 offers the same four Wands to a loose blank or to a fixed press',
    () {
      final d = deal(82), at = d.size.parseCell;
      expect(d.inspect(stroke(d, 'A3 B3 C3 D3 E3'))?.kind, ElementMove.make);
      expect(d.play(stroke(d, 'A3 B3 C3 D3 D4')), isTrue);
      expect(tile(d, 'D4'), ElementTile.wand4);
      expect(d.play(stroke(d, 'D6 D7')), isTrue);
      expect(tile(d, 'D4'), ElementTile.wand4);
      expect(d.presses, contains(at('D4')));
      expect(d.inspect([at('D4')])!.firstImpact, contains(at('F4')));
      expect(d.play([at('D4')]), isTrue);
      expect(d.pendingUnits(ElementTile.stone),2);
      expect(d.wallStrengthAt(at('F4')), 0);
      expect(d.progress[ElementTile.stone], isNull);
      expect(d.presses, isNot(contains(at('D4'))));
    },
  );
}
