import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

typedef CurrentClear = ({int seed, List<List<int>> steps});

CurrentClear findCurrentClear(
  PuzzleDefinition puzzle, {
  List<int>? opening,
  bool Function(CurrentClear)? accepts,
}) {
  for (var seed = 0; seed < 512; seed++) {
    final deal = ElementDeal(puzzle, refillSeed: seed);
    final steps = <List<int>>[];
    if (opening != null) {
      expect(deal.play(opening), isTrue, reason: puzzle.id);
      steps.add(opening);
    }
    playBlind(
      puzzle,
      BlindPlayer(Persona.expert, seed, style: SearchStyle.intentions),
      startingDeal: deal,
      allowOptionalPowers: true,
      recordChoices: false,
      onTurn: (_, stroke, _, _) => steps.add(stroke.path),
    );
    if (deal.won) {
      final clear = (seed: seed, steps: steps);
      if (accepts == null || accepts(clear)) return clear;
    }
  }
  fail('No current clear found on ${puzzle.id}');
}
