import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'campaign_audio_checks.dart';
import 'companion_replays.dart';
import 'element_replays.dart';
import 'live_routes.dart';

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;

  test('every current route finishes with its recorded outcome', () {
    final examples = File(
      'docs/levels/goal-review-${PuzzleCatalog.boardVersion}.csv',
    ).readAsLinesSync().skip(1).map((line) => line.split(',')).toList();
    expect(examples.map((row) => row.first), puzzles.map((p) => p.id));
    expect([
      ...elementReplays.keys,
      ...liveRouteIds,
    ], unorderedEquals(puzzles.map((p) => p.id)));
    expect(
      companionReplays.keys,
      unorderedEquals(
        puzzles.where((p) => p.elements.hasCompanion).map((p) => p.id),
      ),
    );
    final audio = CampaignAudioCoverage();
    for (final puzzle in puzzles) {
      final example = examples[int.parse(puzzle.id) - 1];
      expect(
        int.parse(example[14]),
        puzzle.elements.goals.length + (puzzle.elements.hasCompanion ? 1 : 0),
        reason: puzzle.id,
      );
      var verified = false;
      final routes = routesFor(puzzle);
      expect(routes, contains('clear'), reason: puzzle.id);
      final escorts = companionReplays[puzzle.id] ?? const <String>[];
      if (puzzle.elements.hasCompanion) {
        expect(escorts, isNotEmpty, reason: puzzle.id);
      }
      final heard = <String>{};
      final primary = puzzle.elements.hasCompanion
          ? escorts.first
          : routes['clear'];
      for (final (name, route) in [
        for (final entry in routes.entries) (entry.key, entry.value),
        for (final (i, steps) in escorts.indexed) ('escort $i', steps),
      ]) {
        final deal = ElementDeal(puzzle);
        final label = '${puzzle.id} $name';
        final win = puzzle.elements.hasCompanion
            ? name.startsWith('escort ')
            : name != 'loss';
        final playAudio = win && heard.add(route)
            ? audio.forDeal(
                deal,
                checkLead: puzzle.scene.isChariot && route == primary,
              )
            : null;
        void play(List<int> path, String reason) {
          if (playAudio != null) {
            playAudio(path);
          } else {
            expect(deal.play(path), isTrue, reason: reason);
          }
        }

        for (final step in route.split(';')) {
          final path = step.split(' ').map(deal.size.parseCell).toList();
          expect(deal.finished, isFalse, reason: '$label before $step');
          if (name == example[9] && deal.moves + 1 == int.parse(example[10])) {
            final before = {...deal.progress};
            expect(step, example[11], reason: label);
            expect(
              deal.inspect(path)!.resolutions,
              hasLength(int.parse(example[12])),
              reason: label,
            );
            play(path, label);
            final advanced = [
              for (final goal in puzzle.elements.goals.entries)
                if ((before[goal.key] ?? 0) < goal.value &&
                    (deal.progress[goal.key] ?? 0) > (before[goal.key] ?? 0))
                  goal.key.name,
            ];
            expect(advanced.join(' '), example[13], reason: label);
            if (int.parse(puzzle.id) > 10) {
              expect(advanced.length, greaterThanOrEqualTo(2), reason: label);
            }
            verified = true;
          } else {
            play(path, '$label at $step');
          }
        }
        expect(deal.finished, isTrue, reason: label);
        expect(deal.won, name != 'loss', reason: label);
      }
      expect(verified, isTrue, reason: puzzle.id);
    }
    audio.verify(puzzles);
  });
}
