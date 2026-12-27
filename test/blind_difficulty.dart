import 'dart:io';

import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'campaign_targets.dart';

Future<void> main(List<String> args) async {
  if (args.any((arg) => arg != '--check' && arg != '--choices')) {
    throw ArgumentError('Expected [--check] [--choices]');
  }
  final choices = args.contains('--choices');
  final reports = await runReports(choices ? profileAttempts : 0, audit: true);
  if (choices) {
    final file = File('build/element-choices.csv');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(choiceReport(reports.choices, profileAttempts));
  }
  final [first, second] = reports.cohorts;
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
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
  final misses = <String>[];
  stdout.writeln(
    'level,group,authored_tier,compulsory_moves,move_limit,target_pct,lower_pct,upper_pct,first_wins,holdout_wins,attempts,clear_pct,status,confirmed,median_win_moves,three_star_wins,unfinished_on_losses,two_star_wins,quick_wins',
  );
  for (final (i, puzzle) in puzzles.indexed) {
    final target = CampaignTarget.forPuzzle(puzzle);
    final sample = first[i];
    final a = sample.turns.length, b = second[i].turns.length;
    sample.merge(second[i]);
    sample.turns.sort();
    final last = sample.turns.length - 1;
    final goals = sample.unfinished.entries.toList()
      ..sort(
        (x, y) => x.value == y.value
            ? x.key.name.compareTo(y.key.name)
            : y.value.compareTo(x.value),
      );
    final rate = (a + b) / auditAttempts;
    final confirmed = target.confirmedMiss(a, b, calibrationAttempts);
    if (confirmed) misses.add(puzzle.id);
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
        if (sample.turns.isEmpty)
          ''
        else
          (sample.turns[last ~/ 2] + sample.turns[(last + 1) ~/ 2]) / 2,
        sample.threeStars,
        [
          if (sample.away > 0) 'animal=${sample.away}',
          ...goals.map((e) => '${e.key.name}=${e.value}'),
        ].join(' '),
        sample.twoStars,
        sample.turns.where((n) => n <= 4).length,
      ].join(','),
    );
  }
  if (args.contains('--check') && misses.isNotEmpty) {
    stderr.writeln(
      'Confirmed target misses on ${misses.length} boards: ${misses.join(", ")}',
    );
    exitCode = 1;
  }
}
