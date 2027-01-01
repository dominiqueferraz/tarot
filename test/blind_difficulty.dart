import 'dart:io';
import 'dart:math';

import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'blind_progression.dart';
import 'campaign_targets.dart';

Object median(List<int> values) {
  if (values.isEmpty) return '';
  values.sort();
  final last = values.length - 1;
  return (values[last ~/ 2] + values[(last + 1) ~/ 2]) / 2;
}

Future<void> main(List<String> args) async {
  final styles = args.where((a) => a.startsWith('--style='));
  final style = styles.isEmpty
      ? calibrationStyle
      : SearchStyle.values.byName(styles.single.substring('--style='.length));
  final offsets = args.where((a) => a.startsWith('--offset='));
  final offset = offsets.isEmpty ? 0 : int.parse(offsets.single.substring(9));
  final progress = args.where((a) => a.startsWith('--progression='));
  if (progress.isNotEmpty) {
    final budgets = args.where((a) => a.startsWith('--retry-budget='));
    if (budgets.length != 1 ||
        args.any(
          (a) => !const [
            '--progression=',
            '--retry-budget=',
            '--style=',
            '--offset=',
          ].any(a.startsWith),
        )) {
      throw ArgumentError(
        'Expected --progression=PLAYERS --retry-budget=RETRIES_PER_PLAYER '
        '[--offset=N] [--style=personal|standard|patterns|intentions]',
      );
    }
    await runProgression(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
      players: int.parse(progress.single.substring('--progression='.length)),
      retryBudget: int.parse(
        budgets.single.substring('--retry-budget='.length),
      ),
      offset: offset,
      style: style,
    );
    return;
  }
  if (offset < 0 ||
      args.any(
        (arg) =>
            arg != '--check' &&
            arg != '--choices' &&
            !arg.startsWith('--style=') &&
            !arg.startsWith('--offset='),
      )) {
    throw ArgumentError(
      'Expected [--check] [--choices] [--offset=N] [--style=personal|standard|patterns|intentions]',
    );
  }
  final choices = args.contains('--choices');
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = calibrationCatalog(source).puzzles;
  final reports = await runReports(
    source,
    choices ? profileAttempts : 0,
    audit: true,
    style: style,
    offsetSeed: offset,
  );
  if (choices) {
    final file = File('build/element-choices.csv');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      choiceReport(puzzles, reports.choices, profileAttempts),
    );
  }
  final [first, second] = reports.cohorts;

  if (choices) {
    final output = StringBuffer('level,attempts,wins,used,winning_uses\n');
    for (final (i, puzzle) in puzzles.indexed) {
      final stats =
          reports.choices[i * Persona.values.length + Persona.average.index];
      String counts(Map<String, int> values) => (values.keys.toList()..sort())
          .where((k) => values[k]! > 0)
          .map((k) => '$k=${values[k]}')
          .join(' ');
      output.writeln(
        '${puzzle.id},$profileAttempts,${stats.wins},${counts(stats.uses)},${counts(stats.winningUses)}',
      );
    }
    File('build/element-use.csv').writeAsStringSync(output.toString());
    final balance = await Process.run('python3', [
      '-m',
      'bin.mechanic_balance',
    ]);
    if (balance.exitCode != 0) {
      stderr.write(balance.stderr);
      exitCode = 1;
    }
  }
  final summary = TargetReport();
  stdout.writeln(
    'level,group,authored_tier,compulsory_moves,move_limit,target_pct,lower_pct,upper_pct,first_wins,holdout_wins,attempts,clear_pct,status,confirmed,median_win_moves,three_star_wins,unfinished_on_losses,two_star_wins,quick_wins,median_free_moves,free_wins_le4,p05_independent_moves,median_independent_moves,independent_wins_le4,passed_score,progress_resumed,median_turns_to_progress,recovered_wins,winning_openings,top_opening_wins,lower95_pct,upper95_pct,seed_offset,retries,retry_wins,control_wins,repeat_scroll_losses,min_win_moves,min_free_moves,min_independent_moves,cleared_within_two',
  );
  for (final (i, puzzle) in puzzles.indexed) {
    final target = CampaignTarget.forPuzzle(puzzle);
    final sample = first[i];
    final a = sample.turns.length, b = second[i].turns.length;
    sample.merge(second[i]);
    final independent = sample.independentTurns..sort();
    final interval = clearInterval(a + b, auditAttempts);
    final goals = sample.unfinished.entries.toList()
      ..sort(
        (x, y) => x.value == y.value
            ? x.key.name.compareTo(y.key.name)
            : y.value.compareTo(x.value),
      );
    final rate = (a + b) / auditAttempts;
    final confirmed = target.confirmedMiss(a, b, calibrationAttempts);
    summary.record(puzzle.id, target.status(rate), confirmed);
    stdout.writeln(
      [
        puzzle.id,
        target.name,
        puzzle.difficulty.name,
        puzzle.compulsoryMoves,
        puzzle.limit,
        for (final value in [target.rate, target.lower, target.upper])
          (100 * value).round(),
        a,
        b,
        auditAttempts,
        (100 * rate).toStringAsFixed(2),
        target.status(rate),
        confirmed,
        median(sample.turns),
        sample.threeStars,
        [
          if (sample.away > 0) 'animal=${sample.away}',
          ...goals.map((e) => '${e.key.name}=${e.value}'),
        ].join(' '),
        sample.twoStars,
        sample.turns.where((n) => n <= 4).length,
        median(sample.freeTurns),
        sample.freeTurns.where((n) => n <= 4).length,
        if (independent.isEmpty)
          ''
        else
          independent[(independent.length - 1) ~/ 20],
        median(independent),
        independent.where((n) => n <= 4).length,
        sample.passed,
        sample.progressDelays.length,
        median(sample.progressDelays),
        sample.recovered,
        sample.openings.length,
        sample.openings.values.fold<int>(0, max),
        (100 * interval.$1).toStringAsFixed(2),
        (100 * interval.$2).toStringAsFixed(2),
        offset,
        sample.retries,
        sample.retryWins,
        sample.controlWins,
        sample.repeatScrollLosses,
        sample.turns.firstOrNull ?? '',
        sample.freeTurns.firstOrNull ?? '',
        independent.firstOrNull ?? '',
        a + b + sample.retryWins,
      ].join(','),
    );
  }
  stderr.writeln(summary);
  if (args.contains('--check') && summary.confirmed.isNotEmpty) exitCode = 1;
}
