import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart' show calibrationCatalog;
import 'blind_player.dart';
import 'campaign_targets.dart';

void main() {
  final catalog = calibrationCatalog(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  test('only the first ten deals use the onboarding floor', () {
    final puzzles = catalog.puzzles;
    for (final (i, puzzle) in puzzles.indexed) {
      expect(
        CampaignTarget.forPuzzle(puzzle) == CampaignTarget.onboarding,
        i < 10,
        reason: puzzle.id,
      );
      expect(
        CampaignTarget.forPuzzle(puzzle).rate,
        i < 10
            ? .99
            : switch (puzzle.difficulty) {
                PuzzleDifficulty.normal => .80,
                PuzzleDifficulty.hard => .50,
                PuzzleDifficulty.superHard => .25,
              },
        reason: puzzle.id,
      );
    }
    expect(CampaignTarget.forPuzzle(puzzles[10]), CampaignTarget.normal);
    expect(CampaignTarget.onboarding.status(385 / 512), 'in range');
    expect(CampaignTarget.onboarding.status(383 / 512), 'low');
    expect(CampaignTarget.forPuzzle(puzzles[15]), CampaignTarget.normal);
    expect(CampaignTarget.forPuzzle(puzzles[40]), CampaignTarget.normal);
    expect(CampaignTarget.forPuzzle(puzzles[150]), CampaignTarget.normal);
  });

  test('the two independent cohorts must miss on the same side', () {
    for (final target in CampaignTarget.values) {
      expect(
        target.status(target.lower),
        target == CampaignTarget.onboarding ? 'low' : 'in range',
      );
      expect(target.status(target.upper), 'in range');
      expect(target.confirmedMiss(0, 0, 256), isTrue);
      expect(target.confirmedMiss(0, 256, 256), isFalse);
      expect(target.confirmedMiss(256, 256, 256), target.upper < 1);
    }
    expect(CampaignTarget.normal.confirmedMiss(218, 218, 256), isFalse);
    expect(CampaignTarget.normal.confirmedMiss(254, 255, 256), isTrue);
  });

  test(
    'audit blind targets and free choices across the entire campaign',
    () async {
      final dart = '${Platform.environment['FLUTTER_ROOT']}/bin/dart';
      final run = await Process.run(dart, [
        'test/blind_difficulty.dart',
        '--choices',
        '--check',
      ]);
      final csv = run.stdout as String;
      final rows = const LineSplitter()
          .convert(csv)
          .skip(1)
          .map((r) => r.split(','))
          .toList();
      expect(
        rows.map((r) => r.first),
        catalog.puzzles.map((p) => p.id),
        reason: run.stderr as String,
      );
      final file = File('build/element-targets.csv');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(csv);
      final columns = const LineSplitter().convert(csv).first.split(',');
      final summary = TargetReport();
      for (final (i, row) in rows.indexed) {
        final puzzle = catalog.puzzles[i];
        final target = CampaignTarget.forPuzzle(puzzle);
        String field(String name) => row[columns.indexOf(name)];
        final a = int.parse(field('first_wins')),
            b = int.parse(field('holdout_wins'));
        for (final count in [a, b]) {
          expect(
            count,
            inInclusiveRange(0, calibrationAttempts),
            reason: puzzle.id,
          );
        }
        expect(
          field('attempts'),
          '${2 * calibrationAttempts}',
          reason: puzzle.id,
        );
        expect(field('group'), target.name, reason: puzzle.id);
        expect(
          field('authored_tier'),
          puzzle.difficulty.name,
          reason: puzzle.id,
        );
        for (final (name, expected) in [
          ('target_pct', target.rate),
          ('lower_pct', target.lower),
          ('upper_pct', target.upper),
        ]) {
          expect(field(name), '${(expected * 100).round()}', reason: puzzle.id);
        }
        final rate = (a + b) / (2 * calibrationAttempts);
        final status = target.status(rate);
        final confirmed = target.confirmedMiss(a, b, calibrationAttempts);
        expect(
          field('clear_pct'),
          (100 * rate).toStringAsFixed(2),
          reason: puzzle.id,
        );
        expect(field('status'), status, reason: puzzle.id);
        expect(field('confirmed'), confirmed.toString(), reason: puzzle.id);
        summary.record(puzzle.id, status, confirmed);
      }
      stdout.writeln(summary);
      expect(run.stderr, contains(summary.toString()));
      expect(run.exitCode, 0, reason: run.stderr as String);
      final balance = File('build/mechanic-balance.csv')
          .readAsLinesSync()
          .skip(1)
          .map((row) => row.split(','))
          .toList();
      for (final (file, prefix) in [
        ('mechanics', ''),
        ('ranks', 'rank'),
        ('actions', ''),
      ]) {
        for (final entry in File(
          'docs/levels/$file.csv',
        ).readAsLinesSync().skip(1)) {
          final fields = entry.split(',');
          final name = '$prefix${fields.first}';
          final debut = int.parse(fields[1]);
          final series = balance.where((row) => row.first == name);
          if (file == 'ranks' || fields[2] == 'arcana') {
            expect(series, isEmpty);
            continue;
          }
          expect(
            series.map((row) => int.parse(row[1])),
            catalog.puzzles.skip(debut - 1).map((p) => int.parse(p.id)),
            reason: name,
          );
          if (series.length >= 20) {
            expect(
              series.any((row) => int.parse(row[4]) > 0),
              isTrue,
              reason: '$name has no winning free-play use',
            );
          }
        }
      }
      final choices = File('build/element-choices.csv')
          .readAsLinesSync()
          .skip(1)
          .map((r) => r.split(','))
          .toList();
      for (final p in Persona.values) {
        final rows = choices.where((r) => r[3] == p.name);
        expect(
          rows.map((r) => r.first),
          catalog.puzzles
              .take(p == Persona.beginner ? 30 : catalog.puzzles.length)
              .map((p) => p.id),
        );
        expect(rows.map((r) => r[4]), everyElement('128'));
        for (final row in rows) {
          final completion = double.parse(row[row.length - 2]);
          expect(completion, inInclusiveRange(0, 1));
          expect(
            completion + .00005,
            greaterThanOrEqualTo(int.parse(row[5]) / 128),
          );
          if (p != Persona.beginner) expect(row.last, isEmpty);
        }
      }
      for (final row in rows) {
        int value(String name) => int.parse(row[columns.indexOf(name)]);
        final wins = value('first_wins') + value('holdout_wins');
        final reason = row.first;
        expect(wins, isPositive, reason: reason);
        final retries = value('retries');
        expect(retries, value('attempts') - wins, reason: reason);
        expect(
          value('cleared_within_two'),
          wins + value('retry_wins'),
          reason: reason,
        );
        for (final field in ['retry_wins', 'control_wins']) {
          expect(value(field), inInclusiveRange(0, retries), reason: reason);
        }
        expect(
          value('repeat_scroll_losses'),
          inInclusiveRange(0, retries - value('retry_wins')),
          reason: reason,
        );
        expect(
          value('winning_openings'),
          inInclusiveRange(1, wins),
          reason: reason,
        );
        expect(
          value('recovered_wins'),
          lessThanOrEqualTo(min(wins, value('passed_score'))),
          reason: reason,
        );
        expect(
          value('progress_resumed'),
          lessThanOrEqualTo(value('passed_score')),
          reason: reason,
        );
        expect(
          value('independent_wins_le4'),
          inInclusiveRange(value('free_wins_le4'), wins),
          reason: reason,
        );
        expect(
          value('free_wins_le4'),
          greaterThanOrEqualTo(value('quick_wins')),
          reason: reason,
        );
        expect(
          value('min_free_moves'),
          value('min_win_moves') - value('compulsory_moves'),
          reason: reason,
        );
        expect(
          value('min_independent_moves'),
          inInclusiveRange(0, value('min_free_moves')),
          reason: reason,
        );
        expect(
          value('independent_wins_le4') > 0,
          value('min_independent_moves') <= 4,
          reason: reason,
        );
        final total = double.parse(row[columns.indexOf('median_win_moves')]);
        final free = double.parse(row[columns.indexOf('median_free_moves')]);
        expect(free, total - value('compulsory_moves'), reason: reason);
        expect(
          double.parse(row[columns.indexOf('median_independent_moves')]),
          inInclusiveRange(0, free),
          reason: reason,
        );
      }
      expect(summary.confirmed, isEmpty, reason: file.path);
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
