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
  if (args.isEmpty || args.length > 2) {
    throw ArgumentError(
      'Expected PAIRS [standard|patterns|intentions|personal]',
    );
  }
  final pairs = int.parse(args.first);
  final style = args.length == 2
      ? SearchStyle.values.byName(args.last)
      : calibrationStyle;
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
        () => sample(
          source,
          [for (var n = i; n < seeds.length; n += workers) seeds[n]],
          style,
          args.length == 2,
        ),
      ),
  ]);
  stdout.writeln(
    jsonEncode({
      if (args.length == 2) 'style': style.name,
      'version': PuzzleCatalog.boardVersion,
      'levels': PuzzleCatalog.parse(source).puzzles.map((p) => p.id).toList(),
      'players': {for (final batch in batches) ...batch},
    }),
  );
}

Map<String, Object> sample(
  String source,
  List<int> seeds,
  SearchStyle style,
  bool measure,
) {
  final puzzles = PuzzleCatalog.parse(source).puzzles;
  final players = <String, Object>{};
  for (final seed in seeds) {
    final player = calibrationPlayer(Persona.average, seed, style: style);
    final pace = CampaignPace();
    final outcomes = <String, Object>{};
    for (final (i, puzzle) in puzzles.indexed) {
      player.beginDeal(seed);
      final supply = puzzle.elements.chooseRefillSeed(
        Random(seed ^ (i * 0x9e3779b9)),
      );
      final difficulty = pace.paceFor(puzzle);
      try {
        var compact = 0, outlines = 0, fills = 0, followed = 0, chains = 0;
        var made = false;
        final result = playBlind(
          puzzle,
          player,
          history: pace,
          onTurn: !measure
              ? null
              : (view, stroke, after, considered) {
                  final path = stroke.path;
                  final kind = gesture(view, path);
                  if (view.hint == null) {
                    if (kind == 'rectangle') {
                      outlines++;
                      if (path.length == 5 &&
                          (path[0] % view.size.columns -
                                      path[2] % view.size.columns)
                                  .abs() ==
                              1 &&
                          (path[0] ~/ view.size.columns -
                                      path[2] ~/ view.size.columns)
                                  .abs() ==
                              1) {
                        compact++;
                      }
                    }
                    if (kind == 'fill') fills++;
                    if (made && kind == 'tap') followed++;
                    if (kind == 'tap' &&
                        blastEstimate(
                          view,
                          path.first,
                          path.first,
                          estimate: true,
                        ).any(
                          (i) => i != path.first && view.board[i].numbered,
                        )) {
                      chains++;
                    }
                  }
                  made = view.hint == null && kind == 'fill';
                },
          refillSeed: supply,
          recordChoices: false,
        );
        outcomes[puzzle.id] = {
          if (measure) ...{
            'moves': result.moves,
            'stars': result.stars,
            'away': result.away,
            'compact': compact,
            'outlines': outlines,
            'fills': fills,
            'tapAfterFill': followed,
            'chains': chains,
          },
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
