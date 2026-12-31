import 'dart:io';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_level.dart' show Companion;
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'replay_deal.dart';
import 'blind_player.dart';

enum _Policy { alwaysSupport, current, persistent }

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  stdout.writeln(
    'profile,policy,attempts,clears,three_stars,moves,misses,recoveries,${RefillPace.values.skip(1).map((p) => p.name).join(',')}',
  );
  for (final persona in [Persona.average, Persona.experienced]) {
    for (final policy in _Policy.values) {
      final counts = List.filled(RefillPace.values.length, 0);
      int wins = 0, stars = 0, moves = 0;
      int attempts = 0, misses = 0, recoveries = 0;
      for (int i = 0; i < 32; i++) {
        final seed = i < 16 ? i : i + 9984;
        final history = policy == _Policy.persistent ? CampaignPace() : null;
        final player = calibrationPlayer(persona, seed);
        for (final p in catalog.puzzles.take(28)) {
          player.beginDeal(seed);
          attempts++;
          final refill = seed * 1000 + int.parse(p.id);
          final d = ReplayDeal(
            history?.paceFor(p).targets(p) ?? p,
            pace: history?.paceFor(p) ?? RefillPace.standard,
            practicedShapes: history?.practicedShapes ?? false,
            refillSeed: refill,
            legacyRefills: policy == _Policy.alwaysSupport,
          );
          var missed = false;
          while (!d.finished) {
            final v = visible(d);
            final rejected = <List<int>>[];
            while (true) {
              final noticed = <List<int>>[];
              final path = player.choose(
                v,
                escorts: visibleEscorts(d),
                magpie: d.animal == Companion.magpie,
                moth: d.animal == Companion.moth,
                squirrel: d.animal == Companion.squirrel,
                lion: d.animal == Companion.lion,
                rejected: rejected,
                considered: noticed,
              );
              if (path == null || rejected.length >= 32) {
                throw StateError('Stalled at ${p.id} with seed $seed');
              }
              bool scores(List<int> choice) {
                final stroke = d.inspect(choice);
                return stroke != null && d.gains(stroke) > 0;
              }

              final passed =
                  !missed &&
                  d.lesson == null &&
                  !scores(path) &&
                  noticed.any(scores);
              if (d.play(path)) {
                player.accepted(
                  v,
                  path,
                  remaining(d),
                  followed: followsHint(v, path),
                );
                missed |= passed;
                break;
              }
              rejected.add(path);
            }
            player.observe(remaining(d));
          }
          counts[d.pace.index]++;
          history?.record(
            d.puzzle,
            d.moves,
            won: d.won,
            outstanding: d.outstanding,
            combinations: d.combinations,
          );
          if (missed) {
            misses++;
            if (d.won) recoveries++;
          }
          if (d.stars > 0) wins++;
          if (d.stars == 3) stars++;
          moves += d.moves;
        }
      }
      stdout.writeln(
        '${persona.name},${policy.name},$attempts,$wins,$stars,$moves,$misses,$recoveries,${counts.skip(1).join(',')}',
      );
    }
  }
}
