import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'calibration_profiles.dart';
import 'campaign_targets.dart';

typedef Counts = Map<(Persona, CampaignTarget, int), List<int>>;

Counts sample(int start, int end, int attempts, List<Persona> players) {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final counts = <(Persona, CampaignTarget, int), List<int>>{};
  for (var seed = start; seed < end; seed++) {
    for (final persona in players) {
      final history = CampaignPace();
      final player = calibrationPlayer(persona, seed);
      for (final (i, puzzle) in puzzles.indexed) {
        if (!persona.appliesTo(puzzle.id)) break;
        Iterable<Tile> unfinished = const [];
        for (var retry = 0; retry < attempts; retry++) {
          final decision = seed + retry * 1000000;
          player.beginDeal(decision, retry: retry > 0, unfinished: unfinished);
          final key = (persona, CampaignTarget.forPuzzle(puzzle), retry + 1);
          final totals = counts.putIfAbsent(key, () => List.filled(4, 0));
          final result = playBlind(
            puzzle,
            player,
            history: history,
            recordChoices: false,
            refillSeed: puzzle.elements.chooseRefillSeed(
              Random(decision ^ (i * 0x9e3779b9)),
            ),
          );
          totals[result.stars]++;
          if (result.stars > 0) break;
          unfinished = result.left.keys;
        }
      }
    }
  }
  return counts;
}

Future<void> main(List<String> args) async {
  final count = int.parse(args[0]);
  final offset = int.parse(args[1]);
  final attempts = int.parse(args[2]);
  final players = args.skip(3).map(Persona.values.byName).toList();
  if (count < 1 ||
      offset < 0 ||
      attempts < 1 ||
      attempts > 4 ||
      players.isEmpty) {
    throw ArgumentError(
      'Expected count, first seed, 1–4 attempts and player profiles',
    );
  }
  final workers = min(count, max(1, Platform.numberOfProcessors - 4));
  final parts = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () => sample(
          offset + i * count ~/ workers,
          offset + (i + 1) * count ~/ workers,
          attempts,
          players,
        ),
      ),
  ]);
  stdout.writeln('profile,tier,attempt,losses,one,two,three,clear_pct,band');
  for (final player in players) {
    for (final tier in CampaignTarget.values) {
      for (var n = 1; n <= attempts; n++) {
        final totals = List.filled(4, 0);
        for (final part in parts) {
          final row = part[(player, tier, n)];
          if (row != null) {
            for (var i = 0; i < 4; i++) {
              totals[i] += row[i];
            }
          }
        }
        final count = totals.reduce((a, b) => a + b);
        if (count == 0) continue;
        final rate = 1 - totals.first / count;
        stdout.writeln(
          [
            player.name,
            tier.name,
            n,
            ...totals,
            (100 * rate).toStringAsFixed(2),
            if (n == 1) tier.status(rate) else 'retry',
          ].join(','),
        );
      }
    }
  }
}
