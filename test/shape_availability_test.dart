import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

void main() {
  test('ordinary refills leave room to build shapes in Normal play', () {
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    var turns = 0, rectangles = 0, eligible = 0, diamonds = 0;
    var afterShape = 0, consecutive = 0;
    for (final seed in calibrationSeeds) {
      final player = BlindPlayer(Persona.experienced, seed);
      for (final puzzle in catalog.puzzles) {
        player.beginDeal(seed);
        if (CampaignTarget.forPuzzle(puzzle) != CampaignTarget.normal) {
          playBlind(puzzle, player, recordChoices: false);
          continue;
        }
        final deal = ElementDeal(puzzle);
        var previousShape = false;
        playBlind(
          puzzle,
          player,
          recordChoices: false,
          onTurn: (view, stroke, remaining, considered) {
            final shapes = deal
                .options(followOptionalGuide: false)
                .takeWhile((move) => move.isShape)
                .map((move) => move.kind)
                .toSet();
            turns++;
            if (shapes.contains(ElementMove.rectangle)) rectangles++;
            if (puzzle.allowsDiamonds) eligible++;
            if (shapes.contains(ElementMove.diamond)) diamonds++;
            if (previousShape) {
              afterShape++;
              if (shapes.isNotEmpty) consecutive++;
            }
            previousShape = stroke.isShape;
            expect(deal.play(stroke.path), isTrue, reason: puzzle.id);
          },
        );
      }
    }
    expect(rectangles / turns, lessThan(.70));
    expect(diamonds / eligible, lessThan(.20));
    expect(consecutive / afterShape, lessThan(.92));
  });
}
