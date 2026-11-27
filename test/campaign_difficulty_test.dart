import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_calibration.dart';
import 'campaign_probe.dart';
import 'campaign_replays.dart';

typedef _Replay = ({
  PuzzleDeal deal,
  List<String> route,
  Set<int> misses,
  Set<String> sharedPairs,
  bool spentLink,
});

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final ids = catalog.puzzles.map((puzzle) => puzzle.id);

  test(
    'every campaign level has difficulty calibration and authored routes',
    () {
      expect(campaignCalibration.keys, unorderedEquals(ids));
      expect(campaignClears.keys, unorderedEquals(ids));
      expect(campaignLosses.keys, unorderedEquals(ids));
      expect(campaignAlternates.keys, everyElement(isIn(ids)));
    },
  );

  for (final puzzle in catalog.puzzles) {
    test('difficulty ${puzzle.id} (${puzzle.textKey.name})', () {
      final probes = probeCampaignDeal(puzzle).toList();
      final probeSummary = probes
          .map((probe) {
            final result = probe.won ? probe.route.length : 'no clear';
            return '${probe.strategy.name}=$result';
          })
          .join(', ');
      final probeClears = [
        for (final probe in probes)
          if (probe.won)
            (source: '${probe.strategy.name} probe', route: probe.route),
      ]..sort((a, b) => a.route.length.compareTo(b.route.length));
      printOnFailure('${puzzle.id} probes $probeSummary');
      if (probeClears.isNotEmpty) {
        final best = probeClears.first;
        printOnFailure('${best.source}: ${best.route.join(' | ')}');
      }

      final calibration = campaignCalibration[puzzle.id];
      final reference = campaignClears[puzzle.id];
      final lossRoute = campaignLosses[puzzle.id];
      if (calibration == null || reference == null || lossRoute == null) {
        fail(
          'Add calibration, a reference clear, and a loss for ${puzzle.id}.',
        );
      }

      final clears = [
        _replay(puzzle, reference),
        for (final route in campaignAlternates[puzzle.id] ?? const [])
          _replay(puzzle, route),
      ];
      for (final result in clears) {
        expect(result.deal.won, isTrue, reason: result.route.join(' | '));
      }

      final recovery = calibration.recovery;
      final recoveryClears = [
        for (final result in clears)
          if (result.misses.contains(recovery.move) &&
              result.route[recovery.move - 1] == recovery.trace)
            result.deal.moves,
      ]..sort();
      expect(
        recoveryClears,
        isNotEmpty,
        reason:
            'Save a clear that carries the free-play miss '
            '${recovery.trace} on move ${recovery.move} into its recovery.',
      );

      final candidates = [
        for (final (index, result) in clears.indexed)
          (
            source: index == 0 ? 'reference' : 'alternate $index',
            route: result.route,
          ),
        ...probeClears,
      ];
      final fastest = candidates.reduce(
        (best, next) => best.route.length <= next.route.length ? best : next,
      );
      final spare = puzzle.limit - fastest.route.length;
      final underPar = puzzle.par - fastest.route.length;
      final referenceMoves = clears.first.deal.moves;
      final loss = _replay(puzzle, lossRoute).deal;
      final unfinished = [
        for (final entry in puzzle.targets.entries)
          if (loss.progressAt(entry.key) < entry.value.quota)
            '${puzzle.size.cellLabel(entry.key)} '
                '${loss.progressAt(entry.key)}/${entry.value.quota}',
      ];
      stdout.writeln(
        '${puzzle.id} ${puzzle.difficulty.name} | par ${puzzle.par}, '
        'limit ${puzzle.limit} | reference $referenceMoves, '
        'fastest ${fastest.route.length} (${fastest.source}), '
        'spare $spare, under par $underPar | '
        'recovery ${recoveryClears.first}, loss replay unresolved ${unfinished.join(', ')} | '
        'probes $probeSummary',
      );

      final witness = '${fastest.source}: ${fastest.route.join(' | ')}';
      expect(
        fastest.route.length,
        greaterThanOrEqualTo(calibration.minimumClear),
        reason:
            'Faster clear than approved. Review this route before '
            'updating calibration. $witness',
      );
      expect(
        spare,
        lessThanOrEqualTo(calibration.maximumSpare),
        reason:
            'More moves to spare than approved. Review the move limit '
            'and objectives. $witness',
      );
      expect(
        underPar,
        lessThanOrEqualTo(calibration.maximumUnderPar),
        reason:
            'Three stars have more room than approved. Review par. $witness',
      );
      expect(
        referenceMoves,
        lessThanOrEqualTo(puzzle.par),
        reason: 'The reference route must earn par.',
      );
      expect(
        recoveryClears.first,
        lessThanOrEqualTo(recovery.finishBy),
        reason: 'The named recovery takes longer than approved.',
      );
      if (calibration.lastMoveWin) {
        expect(
          clears.any((result) => result.deal.moves == puzzle.limit),
          isTrue,
          reason: 'Keep a winning replay that spends the final move.',
        );
      }
      if (puzzle.linkHand != null) {
        final sharedPairs = clears
            .expand((result) => result.sharedPairs)
            .toSet();
        expect(
          sharedPairs.length,
          greaterThanOrEqualTo(puzzle.id == '015' ? 2 : 1),
        );
        if (const {'013', '015', '019'}.contains(puzzle.id)) {
          expect(clears.any((result) => !result.spentLink), isTrue);
        }
      }
      if (puzzle.id == '018') {
        final finishingCells = clears
            .map((result) => result.deal.markerCells.values.single)
            .toSet();
        expect(finishingCells, hasLength(greaterThan(1)));
      }
      expect(
        loss.moves,
        puzzle.limit,
        reason: 'The loss must reach the limit.',
      );
      expect(
        loss.lost,
        isTrue,
        reason: 'The losing replay completed its goals.',
      );
    });
  }
}

_Replay _replay(PuzzleDefinition puzzle, List<String> route) {
  final deal = PuzzleDeal(puzzle);
  final misses = <int>{};
  final sharedPairs = <String>{};
  var spentLink = false;
  for (final (index, step) in route.indexed) {
    final armLink = step.startsWith('LINK ');
    final trace = armLink ? step.substring(5) : step;
    final path = trace.split(' ').map(puzzle.size.parseCell).toList();
    final freePlay = deal.guide == null;
    final turn = deal.play(path, armLink: armLink);
    if (turn == null) {
      fail('${puzzle.id} move ${index + 1} rejected: $step');
    }
    if (puzzle.id == '018' && deal.won) {
      expect(turn.markerSwaps, isEmpty);
    }
    final advanced = turn.stroke.gains.keys
        .where(
          (cell) => deal.progressAt(cell) > (turn.progressBefore[cell] ?? 0),
        )
        .length;
    final linked = turn.stroke.linkedTargets.isNotEmpty;
    if (freePlay && advanced == 0 && !linked) misses.add(deal.moves);
    if (linked) spentLink = true;
    if (turn.linkBefore case final TargetLink link
        when !turn.stroke.isRectangle && advanced >= 2) {
      sharedPairs.add((link.cells.toList()..sort()).join('/'));
    }
  }
  return (
    deal: deal,
    route: route,
    misses: misses,
    sharedPairs: sharedPairs,
    spentLink: spentLink,
  );
}
