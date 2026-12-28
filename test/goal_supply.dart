import 'dart:io';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final file = File('build/goal-supply.csv')
    ..parent.createSync(recursive: true);
  final output = file.openWrite()
    ..writeln(
      'level,pace,seed,goal,opening,quota,loaded_cycle,finished_move,won',
    );
  for (final pace in [
    RefillPace.standard,
    RefillPace.blazing,
    RefillPace.retryAgain,
  ]) {
    for (final seed in [0, 1, 10000, 10001]) {
      final player = BlindPlayer(Persona.average, seed);
      for (final (i, p) in catalog.puzzles.indexed) {
        final q = pace.targets(p);
        final deal = ElementDeal(
          q,
          pace: pace,
          refillSeed: q.elements.chooseRefillSeed(
            Random(seed ^ (i * 0x9e3779b9)),
          ),
        );
        final goals = deal.level.goals;
        final opening = {
          for (final g in goals.keys)
            if (deal.level.refills(g))
              g: deal.board.where((t) => t.goalKey == g).length,
        };
        final stock = {...opening};
        final loaded = {
          for (final g in stock.keys)
            if (stock[g]! >= goals[g]!) g: 0,
        };
        final finished = <ElementTile, int>{};
        var cycle = 0;
        void count(
          List<ElementTile> board,
          Map<int, int> falls,
          Map<ElementTile, int> progress,
        ) {
          final fresh = falls.entries
              .where((e) => e.value > deal.size.rowOf(e.key))
              .map((e) => e.key)
              .toList();
          if (fresh.length >= 3) cycle++;
          for (final cell in fresh) {
            final g = board[cell].goalKey;
            if (!stock.containsKey(g)) continue;
            stock[g] = stock[g]! + 1;
          }
          for (final g in stock.keys) {
            final available = board.where((t) => t.goalKey == g).length;
            stock[g] = max(stock[g]!, (progress[g] ?? 0) + available);
            if (stock[g]! >= goals[g]!) loaded.putIfAbsent(g, () => cycle);
          }
        }

        player.beginDeal(seed);
        playBlind(
          p,
          player,
          startingDeal: deal,
          recordChoices: false,
          onTurn: (_, move, _, _) {
            for (final wave in move.resolutions) {
              if (wave.refillBefore case final refill?) {
                count(refill.board, refill.falls, refill.progress);
              }
            }
            count(deal.board, deal.fallRows, deal.progress);
            for (final g in stock.keys) {
              if ((deal.progress[g] ?? 0) >= goals[g]!) {
                finished.putIfAbsent(g, () => deal.moves);
              }
            }
          },
        );
        for (final g in stock.keys) {
          output.writeln(
            [
              p.id,
              pace.name,
              seed,
              g.name,
              opening[g],
              goals[g],
              loaded[g] ?? '',
              finished[g] ?? '',
              deal.won,
            ].join(','),
          );
        }
      }
    }
  }
  output.close();
}
