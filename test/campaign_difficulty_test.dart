import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';

import 'campaign_calibration.dart';
import 'campaign_difficulty_debt.dart';
import 'campaign_probe.dart';
import 'campaign_profile.dart';
import 'campaign_replays.dart';

typedef _Enclosure = ({int target, int topLeft, int bottomRight});
typedef _EnclosureProgress = ({int strokes, int points});
typedef _RepeatedEnclosure = ({
  _Enclosure enclosure,
  _EnclosureProgress progress,
  String source,
  List<String> route,
});

typedef _Replay = ({
  PuzzleDeal deal,
  List<String> route,
  Set<int> misses,
  Set<String> sharedPairs,
  bool spentLink,
  Map<_Enclosure, _EnclosureProgress> enclosureProgress,
});

void main() {
  final source = File('assets/puzzles/fool.json').readAsStringSync();
  final catalog = PuzzleCatalog.parse(source);
  final profiles = <String, Future<LevelProfile>>{};
  Future<LevelProfile> profile(String id) => profiles[id] ??= profileLevel(
    source,
    id,
    savedRoutes: [?campaignClears[id], ...?campaignAlternates[id]],
  );
  final ids = catalog.puzzles.map((puzzle) => puzzle.id);

  test(
    'the Fool campaign keeps its full cadence and existing Link lessons',
    () {
      expect(
        ids,
        orderedEquals([
          for (var level = 1; level <= 25; level++)
            level.toString().padLeft(3, '0'),
        ]),
      );
      expect(
        catalog.puzzles.where((puzzle) => puzzle.allowsDiamonds).first.id,
        '011',
      );
      expect(
        catalog.puzzles
            .where((puzzle) => puzzle.linkHand != null)
            .map((puzzle) => puzzle.id),
        orderedEquals(['016', '017', '018', '019', '020', '025']),
      );
      expect(
        catalog.puzzles
            .where((puzzle) => puzzle.movingMarkers.isNotEmpty)
            .first
            .id,
        '021',
      );
      final exact = catalog.puzzles.where(
        (puzzle) => puzzle.targets.values.any((target) => target.isExact),
      );
      expect(exact.first.id, '006');
      for (final puzzle in catalog.puzzles) {
        expect(
          puzzle.targets.values.map((target) => target.suit).toSet(),
          hasLength(lessThanOrEqualTo(3)),
          reason: puzzle.id,
        );
        for (final target in puzzle.targets.values.where(
          (target) => target.isExact,
        )) {
          expect(target.requirements, hasLength(1), reason: puzzle.id);
          expect(target.quota, greaterThan(1), reason: puzzle.id);
        }
      }
      expect({
        for (final puzzle in catalog.puzzles)
          puzzle.targets.values.map((target) => target.suit).toSet().length,
      }, unorderedEquals([1, 2, 3]));
      expect(
        catalog.puzzles.any(
          (puzzle) =>
              puzzle.targets.values.any((target) => target.isExact) &&
              puzzle.targets.values.any((target) => !target.isExact),
        ),
        isTrue,
      );
    },
  );

  test('ranked requests preserve the identities of the board fixtures', () {
    const fixtures = {
      '006': {'C4': TargetLabel.westPan, 'F3': TargetLabel.eastPan},
      '007': {'C4': TargetLabel.westPan, 'F4': TargetLabel.eastPan},
      '011': {'C3': TargetLabel.bowCord, 'E5': TargetLabel.sternCord},
      '015': {'D3': TargetLabel.paymentPan},
      '016': {
        'A3': TargetLabel.drawbridgeInlet,
        'C5': TargetLabel.landingBasin,
      },
      '019': {'D3': TargetLabel.harbourLamp, 'B5': TargetLabel.mooringCord},
    };
    for (final puzzle in catalog.puzzles.where(
      (puzzle) => fixtures.containsKey(puzzle.id),
    )) {
      expect({
        for (final entry in puzzle.targets.entries)
          puzzle.size.cellLabel(entry.key): entry.value.label,
      }, fixtures[puzzle.id]);
      for (final target in puzzle.targets.values) {
        expect(target.kind, target.label.defaultKind);
      }
    }
  });

  test('006 teaches exact aim and matching-only square delivery', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '006');
    final deal = PuzzleDeal(puzzle);
    final west = puzzle.size.parseCell('C4');
    final east = puzzle.size.parseCell('F3');
    var aimed = false;
    var squared = false;
    for (final step in campaignClears[puzzle.id]!) {
      final turn = _playStep(deal, step)!;
      final stroke = turn.stroke;
      if (!stroke.isShape && stroke.deliveries.containsKey(west)) {
        expect(stroke.deliveries, {
          west: {Suit.coin},
        });
        aimed = true;
      }
      if (deal.moves == puzzle.guide.length) {
        expect(stroke.isRectangle, isTrue);
        expect(stroke.suits, {Suit.wand, Suit.cup});
        expect(stroke.deliveries, {
          east: {Suit.coin},
        });
        squared = true;
      }
    }
    expect(
      puzzle.guide.map((lesson) => lesson.cue),
      containsAll([GuideCue.merge, GuideCue.exactSquare]),
    );
    expect(aimed, isTrue);
    expect(squared, isTrue);
    expect(deal.won, isTrue);
  });

  test('007 repeats an aimed route to group Coins and then deliver', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '007');
    final deal = PuzzleDeal(puzzle);
    final end = puzzle.size.parseCell('C3');
    final marker = puzzle.size.parseCell('C4');
    final path = [puzzle.size.parseCell('C2'), end];

    final group = deal.play(path)!;
    expect(group.stroke.merge, (cell: end, value: 2));
    expect(deal.progressAt(marker), 0);
    expect(deal.valueAt(end), 2);

    final delivery = deal.play(path)!;
    expect(delivery.stroke.merge, isNull);
    expect(deal.progressAt(marker), 1);
  });

  test('011 delivers to the matching cord with a single-suit diamond', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '011');
    final deal = PuzzleDeal(puzzle);
    Turn? demonstration;
    for (final lesson in puzzle.guide) {
      final turn = deal.play(lesson.path)!;
      if (lesson.cue == GuideCue.diamond) demonstration = turn;
    }
    final turn = demonstration!;
    final stroke = turn.stroke;
    final suit = stroke.suits.single;
    expect(stroke.isDiamond, isTrue);
    expect(stroke.linkedTargets, isEmpty);
    expect(stroke.cleared, {
      for (final entry in turn.before.indexed)
        if (entry.$2 == suit) entry.$1,
    });
    final ranked = puzzle.size.parseCell('C3');
    final otherCord = puzzle.size.parseCell('E5');
    expect(suit, Suit.sword);
    expect(stroke.deliveries, {
      ranked: {Suit.sword},
    });
    expect(puzzle.targets[ranked]!.requirements, {Suit.sword: 2});
    expect(puzzle.targets[otherCord]!.requirements, {Suit.wand: 2});
    expect(deal.progressAt(otherCord), 0);
  });

  test('018 opens a direct mill approach beyond the old square', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '018');
    final mill = puzzle.targets.entries
        .singleWhere((entry) => entry.value.label == TargetLabel.millInlet)
        .key;
    final oldSquare = 'A1 E1 E5 A5 A1'
        .split(' ')
        .map(puzzle.size.parseCell)
        .toList();
    final corners = puzzle.size.rectangleCorners(oldSquare)!;
    expect(puzzle.size.coversCell(corners, mill), isFalse);

    final deal = PuzzleDeal(puzzle);
    final aim = _playStep(deal, 'A5 A6')!;
    expect(aim.stroke.isShape, isFalse);
    expect(deal.progressAt(mill), 2);
  });

  test('008 gives the Ace basin two aimed approaches across its gaps', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '008');
    final deal = PuzzleDeal(puzzle);
    for (final outline in [
      'E5 G5 G7 E7 E5',
      'E2 G2 G7 E7 E2',
      'D4 F4 F6 D6 D4',
      'C4 E4 E6 C6 C4',
    ]) {
      final path = outline.split(' ').map(puzzle.size.parseCell).toList();
      expect(deal.inspect(path), isNull, reason: outline);
    }
    final basin = puzzle.size.parseCell('E6');
    for (final trace in ['G6 F6', 'C6 D6']) {
      final aim = _playStep(PuzzleDeal(puzzle), trace)!;
      expect(aim.stroke.gains, {basin: 1});
    }
  });

  test('010 breaks former enclosures and leaves an aimed fare', () {
    final puzzle = catalog.puzzles.singleWhere((puzzle) => puzzle.id == '010');
    final deal = PuzzleDeal(puzzle);
    for (final outline in [
      'A2 G2 G8 A8 A2',
      'A3 G3 G9 A9 A3',
      'A6 D6 D9 A9 A6',
      'D6 G6 G9 D9 D6',
    ]) {
      final path = outline.split(' ').map(puzzle.size.parseCell).toList();
      expect(deal.inspect(path), isNull, reason: outline);
    }
    final forming = _playStep(deal, 'B9 C9')!;
    expect(forming.stroke.merge?.value, 2);
    final delivery = _playStep(deal, 'B9 C9')!;
    final pan = puzzle.size.parseCell('D9');
    expect(delivery.stroke.gains, {pan: 1});
  });

  test('enclosure probes find a repeatable scoring square', () {
    final puzzle = PuzzleCatalog.parse('''
      {
        "version": 2,
        "rules": {
          "shapeProgress": 4, "cornerProgressPerPiece": 1,
          "refillSamples": 4, "refillLowerRow": 4, "refillLowerPairWeight": 2,
          "refillOtherPairWeight": 1, "refillAimWeight": 3
        },
        "puzzles": [{
          "id": "001", "scene": "ridge", "textKey": "foolsStep",
          "board": ["WWWW", "WLWW", "WWWW", "WWWW"],
          "target": {"cell": "B2", "suit": "W", "quota": 60, "label": "trailMarker"},
          "moves": 24, "par": 19,
          "refill": {"type": "ribbons", "columns": ["W", "W", "W", "W"]}
        }]
      }
    ''').puzzles.single;

    final result = probeCampaignDeal(puzzle)
        .firstWhere((probe) => probe.enclosure && probe.won);
    final replay = _replay(puzzle, result.route);
    expect(replay.deal.won, isTrue);
    final repeats = _strongestRepeatedEnclosures([
      (source: result.label, replay: replay),
    ], minimumStrokes: 3);
    final repeated = repeats[puzzle.targets.keys.single];
    expect(repeated, isNotNull);
    expect(repeated!.progress.points, greaterThan(30));
  });

  test(
    'every campaign level has difficulty calibration and authored routes',
    () {
      expect(campaignCalibration.keys, unorderedEquals(ids));
      expect(campaignClears.keys, unorderedEquals(ids));
      expect(campaignLosses.keys, unorderedEquals(ids));
      expect(campaignAlternates.keys, everyElement(isIn(ids)));
      expect(formerCampaignShortcuts.keys, everyElement(isIn(ids)));
    },
  );

  for (final puzzle in catalog.puzzles) {
    test('difficulty ${puzzle.id} (${puzzle.textKey.name})', () async {
      final calibration = campaignCalibration[puzzle.id];
      final probes = probeCampaignDeal(
        puzzle,
        minimumClear: calibration?.minimumClear,
      ).toList();
      final enclosureProbes = probes.where((probe) => probe.enclosure);
      final enclosureWins =
          enclosureProbes
              .where((probe) => probe.won)
              .map((probe) => probe.route.length)
              .toList()
            ..sort();
      final probeSummary = [
        for (final probe in probes.where((probe) => !probe.enclosure))
          '${probe.label}=${probe.won ? probe.route.length : 'no clear'}',
        if (enclosureProbes.isNotEmpty)
          enclosureWins.isEmpty
              ? 'enclosure=no clear'
              : 'enclosure=${enclosureWins.first} moves '
                    '(${enclosureWins.length} clears)',
      ].join(', ');
      final probeClears = [
        for (final probe in probes)
          if (probe.won) (source: '${probe.label} probe', route: probe.route),
      ]..sort((a, b) => a.route.length.compareTo(b.route.length));
      printOnFailure('${puzzle.id} probes $probeSummary');
      if (probeClears.isNotEmpty) {
        final best = probeClears.first;
        printOnFailure('${best.source}: ${best.route.join(' | ')}');
      }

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
            'Save a clear that carries the non-scoring free-play stroke '
            '${recovery.trace} on move ${recovery.move} into its recovery.',
      );

      final formerShortcut = formerCampaignShortcuts[puzzle.id];
      final shortcutMoves = formerShortcut == null
          ? null
          : _movesToWin(puzzle, formerShortcut);
      final players = await profile(puzzle.id);
      final simulated = players.fastest;
      final candidates = [
        for (final (index, result) in clears.indexed)
          (
            source: index == 0 ? 'reference' : 'alternate $index',
            route: result.route,
          ),
        if (formerShortcut != null && shortcutMoves != null)
          (
            source: 'former shortcut',
            route: formerShortcut.take(shortcutMoves).toList(),
          ),
        ...probeClears,
        if (simulated != null) (source: 'simulated player', route: simulated),
      ];
      final fastest = candidates.reduce(
        (best, next) => best.route.length <= next.route.length ? best : next,
      );
      final spare = puzzle.limit - fastest.route.length;
      final underPar = puzzle.par - fastest.route.length;
      final targetSpare = (puzzle.limit / 5).round();
      final maximumSpare = calibration.approvedLimit - calibration.minimumClear;
      final maximumUnderPar =
          calibration.approvedPar - calibration.minimumClear;
      final pacingTarget = switch (puzzle.difficulty) {
        PuzzleDifficulty.normal => 'target $targetSpare spare (20% rounded)',
        PuzzleDifficulty.hard => 'playtest target 25% first-attempt losses',
        PuzzleDifficulty.superHard =>
          'playtest target 50% first-attempt losses',
      };

      final referenceMoves = clears.first.deal.moves;
      final analyzedClears = [
        for (final (index, candidate) in candidates.indexed)
          (
            source: candidate.source,
            replay: index < clears.length
                ? clears[index]
                : _replay(puzzle, candidate.route),
          ),
      ];
      final repeatedEnclosures = _strongestRepeatedEnclosures(analyzedClears);
      final enclosureSummary = _repeatedEnclosureSummary(
        puzzle,
        repeatedEnclosures.values,
      );
      final dominantEnclosures =
          _strongestRepeatedEnclosures(
            analyzedClears,
            minimumStrokes: 3,
          ).values.where(
            (entry) =>
                2 * entry.progress.points >=
                puzzle.targets[entry.enclosure.target]!.quota,
          );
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
        'enclosure repeats $enclosureSummary | '
        'probes $probeSummary | $pacingTarget',
      );

      for (final enclosure in dominantEnclosures) {
        stdout.writeln(
          '${puzzle.id} enclosure review | '
          '${_repeatedEnclosureSummary(puzzle, [enclosure])} | '
          '${enclosure.route.join(' | ')}',
        );
      }
      for (final entry in calibration.maximumRepeatedEnclosurePercent.entries) {
        final cell = puzzle.size.parseCell(entry.key);
        final target = puzzle.targets[cell];
        expect(target, isNotNull, reason: 'Calibrated marker at ${entry.key}.');
        final repeat = repeatedEnclosures[cell];
        if (repeat == null) continue;
        final points = repeat.progress.points;
        expect(
          points * 100,
          lessThanOrEqualTo(target!.quota * entry.value),
          reason:
              '${entry.key} earned $points/${target.quota} from one repeated '
              'enclosure in ${repeat.source}. The calibrated maximum is '
              '${entry.value}%. ${repeat.route.join(' | ')}',
        );
      }
      final witness = '${fastest.source}: ${fastest.route.join(' | ')}';
      expect(puzzle.limit, switch (puzzle.difficulty) {
        PuzzleDifficulty.normal => inInclusiveRange(24, 36),
        PuzzleDifficulty.hard => inInclusiveRange(16, 24),
        PuzzleDifficulty.superHard => inInclusiveRange(1, 15),
      }, reason: 'The move limit must fit the level’s difficulty.');
      stdout.writeln(players.summary);
      final measures = players.measures;
      final problems = debtProblems(
        puzzle.id,
        puzzle.difficulty,
        measures,
        campaignDifficultyDebt[puzzle.id] ?? const {},
      );
      expect(
        problems,
        isEmpty,
        reason:
            '${problems.join('\n')}\n$witness\n'
            '${debtEntry(puzzle.id, difficultyFailures(puzzle.difficulty, measures))}',
      );

      expect(
        fastest.route.length,
        greaterThanOrEqualTo(calibration.minimumClear),
        reason:
            'Faster clear than approved. Review this route before '
            'updating calibration. $witness',
      );
      expect(
        spare,
        lessThanOrEqualTo(maximumSpare),
        reason:
            'More moves to spare than approved. Review the move limit '
            'and objectives. $witness',
      );
      expect(
        underPar,
        lessThanOrEqualTo(maximumUnderPar),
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
          greaterThanOrEqualTo(puzzle.id == '020' ? 2 : 1),
        );
        if (const {'017', '018', '019', '020', '025'}.contains(puzzle.id)) {
          expect(clears.any((result) => !result.spentLink), isTrue);
        }
      }
      if (puzzle.id == '024') {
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
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('difficulty rises steadily across the campaign', () async {
    final levels = [for (final id in ids) await profile(id)];
    final curve = campaignCurve(levels);
    final problems = <String>[];
    final entries = <String>[];
    for (final level in levels) {
      final measures = curve[level.id]!;
      problems.addAll(
        debtProblems(
          level.id,
          level.difficulty,
          measures,
          campaignCurveDebt[level.id] ?? const {},
        ),
      );
      final failures = difficultyFailures(level.difficulty, measures);
      if (failures.isNotEmpty) entries.add(debtEntry(level.id, failures));
    }
    final report = File('build/campaign-difficulty.txt')
      ..createSync(recursive: true);
    report.writeAsStringSync(
      [for (final level in levels) level.summary, ''].join('\n'),
    );
    expect(problems, isEmpty, reason: [...problems, ...entries].join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('recorded difficulty debt names live levels and checks', () {
    for (final ledger in [campaignDifficultyDebt, campaignCurveDebt]) {
      expect(ledger.keys, everyElement(isIn(ids)));
      for (final entry in ledger.entries) {
        final difficulty = catalog.puzzles
            .singleWhere((puzzle) => puzzle.id == entry.key)
            .difficulty;
        expect(
          difficultyFailures(difficulty, entry.value).keys,
          unorderedEquals(entry.value.keys),
          reason: entry.key,
        );
      }
    }
  });
}

_Replay _replay(PuzzleDefinition puzzle, List<String> route) {
  final deal = PuzzleDeal(puzzle);
  final misses = <int>{};
  final sharedPairs = <String>{};
  final enclosureProgress = <_Enclosure, _EnclosureProgress>{};
  var spentLink = false;
  for (final (index, step) in route.indexed) {
    final freePlay = deal.guide == null;
    final turn = _playStep(deal, step);
    if (turn == null) {
      fail('${puzzle.id} move ${index + 1} rejected: $step');
    }
    if (puzzle.id == '024' && deal.won) {
      expect(turn.markerSwaps, isEmpty);
    }
    final stroke = turn.stroke;
    final footprint = freePlay && stroke.isRectangle
        ? enclosureFootprint(stroke)
        : null;
    var advanced = 0;
    for (final cell in stroke.gains.keys) {
      final points = deal.progressAt(cell) - (turn.progressBefore[cell] ?? 0);
      if (points <= 0) continue;
      advanced++;
      if (footprint != null) {
        final enclosure = (
          target: cell,
          topLeft: footprint.topLeft,
          bottomRight: footprint.bottomRight,
        );
        final previous = enclosureProgress[enclosure];
        enclosureProgress[enclosure] = (
          strokes: (previous?.strokes ?? 0) + 1,
          points: (previous?.points ?? 0) + points,
        );
      }
    }
    final linked = turn.stroke.linkedTargets.isNotEmpty;
    if (turn.stroke.isDiamond) {
      expect(turn.stroke.linkedTargets, isEmpty);
    }
    if (freePlay && advanced == 0 && !linked) {
      misses.add(deal.moves);
    }
    if (linked) spentLink = true;
    if (turn.linkBefore case final TargetLink link
        when !turn.stroke.isShape && advanced >= 2) {
      sharedPairs.add((link.cells.toList()..sort()).join('/'));
    }
  }
  return (
    deal: deal,
    route: route,
    misses: misses,
    sharedPairs: sharedPairs,
    spentLink: spentLink,
    enclosureProgress: enclosureProgress,
  );
}

Map<int, _RepeatedEnclosure> _strongestRepeatedEnclosures(
  Iterable<({String source, _Replay replay})> clears, {
  int minimumStrokes = 2,
}) {
  final strongestByTarget = <int, _RepeatedEnclosure>{};
  for (final (:source, :replay) in clears) {
    for (final entry in replay.enclosureProgress.entries) {
      final target = entry.key.target;
      if (entry.value.strokes >= minimumStrokes &&
          entry.value.points >
              (strongestByTarget[target]?.progress.points ?? 0)) {
        strongestByTarget[target] = (
          enclosure: entry.key,
          progress: entry.value,
          source: source,
          route: replay.route,
        );
      }
    }
  }
  return strongestByTarget;
}

String _repeatedEnclosureSummary(
  PuzzleDefinition puzzle,
  Iterable<_RepeatedEnclosure> enclosures,
) {
  if (enclosures.isEmpty) return 'none';
  final cellLabel = puzzle.size.cellLabel;
  return enclosures
      .map((entry) {
        final (:target, :topLeft, :bottomRight) = entry.enclosure;
        final (:strokes, :points) = entry.progress;
        final quota = puzzle.targets[target]!.quota;
        return '${cellLabel(target)} $points/$quota with $strokes × '
            '${cellLabel(topLeft)}–${cellLabel(bottomRight)} (${entry.source})';
      })
      .join(', ');
}

int? _movesToWin(PuzzleDefinition puzzle, List<String> route) {
  final deal = PuzzleDeal(puzzle);
  for (final step in route) {
    try {
      if (_playStep(deal, step) == null) return null;
    } on FormatException {
      return null;
    }
    if (deal.won) return deal.moves;
  }
  return null;
}

Turn? _playStep(PuzzleDeal deal, String step) {
  final armLink = step.startsWith('LINK ');
  final trace = armLink ? step.substring(5) : step;
  final path = trace.split(' ').map(deal.puzzle.size.parseCell).toList();
  return deal.play(path, armLink: armLink);
}
