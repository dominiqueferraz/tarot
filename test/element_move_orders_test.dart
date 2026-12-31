import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;

  for (final style in [SearchStyle.standard, calibrationStyle]) {
    test('$style observing free choices and recovery does not steer play', () {
      for (final puzzle in [
        puzzles[10],
        puzzles[12],
        puzzles[15],
        puzzles[18],
        puzzles[233],
      ]) {
        for (var seed = 0; seed < 12; seed++) {
          final baseline = playBlind(
            puzzle,
            calibrationPlayer(Persona.average, seed, style: style),
            refillSeed: seed,
          );
          var independent = 0;
          final observed = playBlind(
            puzzle,
            calibrationPlayer(Persona.average, seed, style: style),
            refillSeed: seed,
            measureRecovery: true,
            onTurn: (before, stroke, after, choices) {
              if (before.hint == null ||
                  before.hint!.join(',') != stroke.path.join(',')) {
                independent++;
              }
            },
          );
          expect(observed.moves, baseline.moves);
          expect(observed.stars, baseline.stars);
          expect(observed.left, baseline.left);
          expect(observed.choices.opening, baseline.choices.opening);
          expect(observed.freeMoves, observed.moves - puzzle.compulsoryMoves);
          expect(observed.independentMoves, independent);
          expect(
            observed.independentMoves,
            lessThanOrEqualTo(observed.freeMoves),
          );
        }
      }
    });

    test(
      '$style playing a retry separately preserves first-attempt history',
      () {
        final puzzle = puzzles.firstWhere(
          (p) => p.difficulty == PuzzleDifficulty.superHard,
        );
        final history = CampaignPace();
        final player = calibrationPlayer(Persona.average, 13, style: style);
        final control = CampaignPace();
        final other = calibrationPlayer(Persona.average, 13, style: style);
        final sample = DifficultySample();
        for (var seed = 0; seed < 32; seed++) {
          final run = playBlind(
            puzzle,
            player..beginDeal(seed),
            history: history,
            refillSeed: seed,
          );
          final check = playBlind(
            puzzle,
            other..beginDeal(seed),
            history: control,
            refillSeed: seed,
          );
          expect(run.moves, check.moves);
          expect(run.left, check.left);
          sample.add(run);
          if (run.stars == 0) {
            sample.retry(puzzle, player, history, run, seed + 1000000);
          }
        }
        expect(sample.retries, isPositive);
        expect(sample.retries + sample.turns.length, 32);
        expect(sample.retryWins, lessThanOrEqualTo(sample.retries));
      },
    );
  }
}
