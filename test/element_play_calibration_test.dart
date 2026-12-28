import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_player.dart';
import 'campaign_targets.dart';

void main() {
  final catalog = PuzzleCatalog.parse(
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
      final level = puzzle.elements;
      final tutorial = i < 11 || level.guide.isNotEmpty && !level.optionalGuide;
      expect(
        CampaignTarget.forPuzzle(puzzle).rate,
        tutorial
            ? .99
            : switch (puzzle.difficulty) {
                PuzzleDifficulty.normal => .80,
                PuzzleDifficulty.hard => .50,
                PuzzleDifficulty.superHard => .25,
              },
        reason: puzzle.id,
      );
    }
    expect(CampaignTarget.forPuzzle(puzzles[10]), CampaignTarget.tutorial);
    expect(CampaignTarget.onboarding.status(385 / 512), 'in range');
    expect(CampaignTarget.onboarding.status(383 / 512), 'low');
    expect(CampaignTarget.forPuzzle(puzzles[15]), CampaignTarget.tutorial);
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
    expect(CampaignTarget.tutorial.confirmedMiss(254, 255, 256), isFalse);
  });

  test('audit blind targets and free choices across the entire campaign', () async {
    final dart = '${Platform.environment['FLUTTER_ROOT']}/bin/dart';
    final run = await Process.run(dart, [
      'test/blind_difficulty.dart',
      '--choices',
    ]);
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
        if (fields[2] == 'arcana') {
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
    final csv = run.stdout as String;
    final rows = const LineSplitter()
        .convert(csv)
        .skip(1)
        .map((r) => r.split(','))
        .toList();
    expect(rows.map((r) => r.first), catalog.puzzles.map((p) => p.id));
    final file = File('build/element-targets.csv');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(csv);
    expect(
      rows.where((row) => row[12] != 'in range').map((row) => row.first),
      isEmpty,
      reason: file.path,
    );
    final confirmed = rows.where((r) => r[13] == 'true').length;
    stdout.writeln(
      'Blind target audit reports $confirmed confirmed misses across ${rows.length} levels. See ${file.path}.',
    );
  }, timeout: const Timeout(Duration(minutes: 15)));
}
