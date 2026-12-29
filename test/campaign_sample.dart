import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

Future<void> main(List<String> args) async {
  final pairs = int.parse(args.single);
  if (pairs < 1 || pairs > calibrationAttempts) throw RangeError.value(pairs);
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final seeds = [
    for (final offset in calibrationSeeds)
      for (var n = 0; n < pairs; n++) offset + n,
  ];
  final workers = min(4, seeds.length);
  final batches = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () => sample(source, [
          for (var n = i; n < seeds.length; n += workers) seeds[n],
        ]),
      ),
  ]);
  stdout.writeln(
    jsonEncode({
      'version': PuzzleCatalog.boardVersion,
      'levels': PuzzleCatalog.parse(source).puzzles.map((p) => p.id).toList(),
      'players': {for (final batch in batches) ...batch},
    }),
  );
}

Map<String, Object> sample(String source, List<int> seeds) {
  final puzzles = PuzzleCatalog.parse(source).puzzles;
  final players = <String, Object>{};
  for (final seed in seeds) {
    final player = BlindPlayer(Persona.average, seed);
    final pace = CampaignPace();
    final outcomes = <String, Object>{};
    for (final (i, puzzle) in puzzles.indexed) {
      player.beginDeal(seed);
      final supply = puzzle.elements.chooseRefillSeed(
        Random(seed ^ (i * 0x9e3779b9)),
      );
      final difficulty = pace.paceFor(puzzle);
      try {
        final result = playBlind(
          puzzle,
          player,
          history: pace,
          refillSeed: supply,
          recordChoices: false,
        );
        outcomes[puzzle.id] = {
          'won': result.stars > 0,
          'supply': supply,
          'pace': difficulty.name,
          'left': result.left.keys.map((k) => k.name).toList(),
        };
      } on StateError catch (error) {
        outcomes[puzzle.id] = {'error': error.toString(), 'supply': supply};
        break;
      }
    }
    players['$seed'] = outcomes;
  }
  return players;
}
