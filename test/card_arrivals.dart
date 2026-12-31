import 'dart:io';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

Future<void> main(List<String> args) async {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final attempts = args.isEmpty ? 8 : int.parse(args.single);
  final file = File('build/card-arrivals.csv');
  file.parent.createSync(recursive: true);
  final output = file.openWrite();
  output.writeln('level,attempt,rank,opening,arrivals,trace_fills,other_fills');
  for (var k = 0; k < attempts; k++) {
    final seed = k ~/ 2 + (k.isOdd ? 10000 : 0);
    final player = calibrationPlayer(Persona.average, seed);
    for (final (i, p) in puzzles.indexed) {
      final deal = ElementDeal(
        p,
        refillSeed: p.elements.chooseRefillSeed(
          Random(seed ^ (i * 0x9e3779b9)),
        ),
      );
      final counts = <String, List<int>>{};
      void count(ElementTile tile, int source) {
        final key = switch (tile) {
          ElementTile.blank => 'blank',
          ElementTile.press => 'press',
          ElementTile.cracked => 'cracked',
          _ when tile.stamped => 'stamp',
          _ when tile.numbered => '${tile.rank}',
          _ when tile.pip => 'pip',
          _ => 'other',
        };
        (counts[key] ??= List.filled(4, 0))[source]++;
      }

      for (final tile in deal.board) {
        if (tile != ElementTile.water) count(tile, 0);
      }
      void arrivals(List<ElementTile> board, Map<int, int> falls) {
        for (final e in falls.entries) {
          if (e.value > deal.size.rowOf(e.key)) count(board[e.key], 1);
        }
      }

      player.beginDeal(seed);
      playBlind(
        p,
        player,
        startingDeal: deal,
        recordChoices: false,
        onTurn: (view, s, _, _) {
          if (s.kind == ElementMove.make || s.kind == ElementMove.crackFire) {
            count(ElementTile.cup.filledCard(s.path.length - 1), 2);
          }
          if (s.kind == ElementMove.grow) {
            for (final cell in s.cells) {
              final tile = view.board[cell];
              if (tile.numbered || tile.pip) {
                count(ElementTile.cup.filledCard(max(2, tile.rank + 1)), 3);
              }
            }
          }
          for (final wave in s.resolutions) {
            for (final tile in wave.absorbed.values) {
              if (tile.numbered) count(tile, 3);
            }
            if (wave.refillBefore case final f?) arrivals(f.board, f.falls);
          }
          arrivals(deal.board, deal.fallRows);
        },
      );
      for (final entry in counts.entries) {
        output.writeln([p.id, k, entry.key, ...entry.value].join(','));
      }
    }
  }
  await output.close();
}
