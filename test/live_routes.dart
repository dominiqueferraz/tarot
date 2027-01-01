import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'element_replays.dart';

const liveRouteIds = {'049'};

Map<String, String> routesFor(PuzzleDefinition puzzle) {
  if (!liveRouteIds.contains(puzzle.id)) return elementReplays[puzzle.id]!;
  final wins = <String>{};
  String? loss;
  for (var seed = 0; seed < 256; seed++) {
    final steps = <String>[];
    final deal = ElementDeal(puzzle);
    final player = calibrationPlayer(Persona.average, seed)..beginDeal(seed);
    playBlind(
      puzzle,
      player,
      startingDeal: deal,
      recordChoices: false,
      onTurn: (_, stroke, _, _) {
        steps.add(stroke.path.map(puzzle.size.cellLabel).join(' '));
      },
    );
    if (deal.won) {
      wins.add(steps.join(';'));
    } else {
      loss ??= steps.join(';');
    }
    if (wins.length >= 3 && loss != null) {
      return {
        'clear': wins.first,
        'alternate': wins.elementAt(1),
        'recovery': wins.elementAt(2),
        'loss': loss,
      };
    }
  }
  throw StateError('Missing live outcomes for ${puzzle.id}');
}
