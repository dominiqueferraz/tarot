import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';

typedef _Visit = ({RefillPace firstPace, int attempts, bool won});

List<_Visit> _journey(String source, int seed, SearchStyle style, int budget) {
  final player = calibrationPlayer(Persona.average, seed, style: style);
  final history = CampaignPace();
  final visits = <_Visit>[];
  for (final (i, puzzle) in PuzzleCatalog.parse(source).puzzles.indexed) {
    final firstPace = history.paceFor(puzzle);
    final retries = Random((seed + 1000000) ^ (i * 0x9e3779b9));
    Iterable<Tile> unfinished = const [];
    var attempts = 0;
    while (true) {
      final retry = attempts > 0;
      if (retry) budget--;
      final decision = retry ? retries.nextInt(1 << 31) : seed;
      final supply = puzzle.elements.chooseRefillSeed(
        retry ? retries : Random(seed ^ (i * 0x9e3779b9)),
      );
      player.beginDeal(decision, retry: retry, unfinished: unfinished);
      final result = playBlind(
        puzzle,
        player,
        history: history,
        decisionSeed: decision,
        refillSeed: supply,
        recordChoices: false,
      );
      attempts++;
      final won = result.stars > 0;
      if (won || budget == 0) {
        visits.add((firstPace: firstPace, attempts: attempts, won: won));
        if (!won) return visits;
        break;
      }
      unfinished = result.left.keys;
    }
  }
  return visits;
}

Future<void> runProgression(
  String source, {
  required int players,
  required int retryBudget,
  required int offset,
  required SearchStyle style,
}) async {
  if (players < 1 || players > auditAttempts || retryBudget < 0 || offset < 0) {
    throw ArgumentError(
      'Choose 1–$auditAttempts players from the audit cohorts and a '
      'nonnegative retry budget and offset.',
    );
  }
  final puzzles = calibrationCatalog(source).puzzles;
  final rows = [for (final _ in puzzles) <_Visit>[]];
  final workers = min(players, max(1, Platform.numberOfProcessors - 4));
  var next = 0, finished = 0, censored = 0, total = 0;
  Future<void> worker() async {
    while (next < players) {
      final seed = campaignDecisionSeed(next++, offset);
      final visits = await Isolate.run(
        () => _journey(source, seed, style, retryBudget),
      );
      for (final (i, visit) in visits.indexed) {
        rows[i].add(visit);
        total += visit.attempts;
      }
      finished++;
      if (!visits.last.won) censored++;
      stderr.writeln(
        'Progression $finished/$players players, $total attempts, '
        '${finished - censored} completed, $censored censored',
      );
    }
  }

  await Future.wait([for (var i = 0; i < workers; i++) worker()]);
  final csv = StringBuffer(
    'level,style,seed_offset,players,retry_budget,reached,unreached,'
    'first_attempts,first_wins,first_clear_pct,attempts,retries,retry_wins,'
    'wins,censored,censored_attempts,cleared_within_two,censored_before_two,'
    'mean_attempts_to_clear,median_attempts_to_clear,max_attempts_to_clear',
  );
  for (final pace in RefillPace.values) {
    csv.write(',first_${pace.name}');
  }
  csv.writeln();
  var expected = players;
  for (final (i, row) in rows.indexed) {
    final reached = row.length;
    final clears = [
      for (final v in row)
        if (v.won) v.attempts,
    ]..sort();
    final wins = clears.length;
    final first = clears.where((n) => n == 1).length;
    final attempts = row.fold(0, (n, v) => n + v.attempts);
    final successful = clears.fold(0, (n, v) => n + v);
    if (expected != reached || attempts < reached || attempts < successful) {
      throw StateError('Progression accounting failed at ${puzzles[i].id}');
    }
    expected = wins;
    csv.writeln(
      [
        puzzles[i].id,
        style.name,
        offset,
        players,
        retryBudget,
        reached,
        players - reached,
        reached,
        first,
        if (reached == 0) '' else (100 * first / reached).toStringAsFixed(2),
        attempts,
        attempts - reached,
        wins - first,
        wins,
        reached - wins,
        attempts - successful,
        clears.where((n) => n <= 2).length,
        row.where((v) => !v.won && v.attempts == 1).length,
        if (wins == 0) '' else (successful / wins).toStringAsFixed(2),
        if (wins == 0)
          ''
        else
          (clears[(wins - 1) ~/ 2] + clears[wins ~/ 2]) / 2,
        clears.lastOrNull ?? '',
        for (final pace in RefillPace.values)
          row.where((v) => v.firstPace == pace).length,
      ].join(','),
    );
  }
  if (expected + censored != players ||
      total > players * (puzzles.length + retryBudget)) {
    throw StateError('Unreconciled progression totals');
  }
  stdout.write(csv);
}
