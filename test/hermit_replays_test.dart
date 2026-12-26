import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'hermit_replays.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  for (final puzzle in catalog.puzzles.where((p) => p.scene.isHermit)) {
    test(
      '${puzzle.id} offers distinct wins, power choices and rank builds',
      () {
        final runs = hermitReplays[puzzle.id]!;
        expect({
          runs['clear'],
          runs['recovery'],
          runs['alternate'],
        }, hasLength(3));
        final routes =
            mothReplays[puzzle.id] ??
            [
              for (final entry in runs.entries)
                if (entry.key != 'loss') entry.value,
            ];
        final trumps = puzzle.elements.opening
            .map((t) => t.popess ? ElementTile.popessRow : t)
            .where(ArcanaReserve.cards.contains)
            .toSet();
        final spent = <ElementTile>{};
        final saved = <ElementTile>{};
        final builds = <int>{};
        for (final route in routes) {
          final d = ElementDeal(puzzle);
          final used = <ElementTile>{};
          for (final step in route.split(';')) {
            final cells = step.split(' ').map(d.size.parseCell).toList();
            final move = d.inspect(cells)!;
            if (move.kind == ElementMove.make) builds.add(cells.length - 1);
            if (move.resolutions.any((r) => r.echoOrigin != null)) {
              used.add(ElementTile.pope);
            }
            if (move.kind == ElementMove.attract) used.add(ElementTile.lovers);
            if (cells.length == 1) {
              final card = d.board[cells.first];
              used.add(card.popess ? ElementTile.popessRow : card);
            }
            expect(d.play(cells), isTrue, reason: step);
          }
          expect(d.won, isTrue);
          spent.addAll(used.intersection(trumps));
          saved.addAll(trumps.difference(used));
        }
        expect(spent, trumps);
        expect(saved, trumps);
        for (final t in puzzle.elements.goals.keys.where((t) => t.numbered)) {
          expect(builds, contains(t.rank));
        }
      },
    );
  }
}
