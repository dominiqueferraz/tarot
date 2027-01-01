import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';

void main() {
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();

  String campaign(List<Map<String, int>> goals) {
    final data = jsonDecode(source);
    final first = data['puzzles'][0];
    data.remove('diamondFrom');
    data['puzzles'] = [
      for (final (index, row) in goals.indexed)
        {...first, 'id': (index + 1).toString().padLeft(3, '0'), 'goals': row},
    ];
    return jsonEncode(data);
  }

  test('the campaign passes before any calibration starts', () {
    calibrationCatalog(source);
  });

  test('recalibration rejects a quota already supplied on the board', () {
    final data = jsonDecode(source);
    data['puzzles'][14]['goals']['O'] = 7;
    expect(
      () => calibrationCatalog(jsonEncode(data)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'stock',
          contains('coin needs arrivals'),
        ),
      ),
    );
  });

  test('a pace adjustment cannot merge two distinct counters', () {
    final source = campaign([
      {'C': 5, 'S': 6},
    ]);
    final catalog = PuzzleCatalog.parse(source);
    expect(
      RefillPace.standard
          .targets(catalog.puzzles.first)
          .elements
          .goals
          .values
          .toSet(),
      {5, 6},
    );
    expect(
      () => calibrationCatalog(source),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'pace',
          contains('skilled'),
        ),
      ),
    );
  });

  test('recalibration rejects repeats before launching simulations', () async {
    final invalid = campaign([
      {'C': 5, 'S': 10},
      {'W': 10, 'O': 5},
    ]);
    await expectLater(runReports(invalid, 2), throwsFormatException);
    expect(() => blindDeals(invalid, 12), throwsFormatException);
  });

  for (final entry in <String, List<Map<String, int>>>{
    'three identical counters despite one different target': [
      {'C': 3, 'S': 3, 'W': 3, 'O': 7},
    ],
    'only two quantities on four counters': [
      {'C': 4, 'S': 4, 'W': 6, 'O': 6},
    ],
    'reordered counters on different families': [
      {'C': 7, 'S': 12},
      {'O': 12, 'W': 7},
    ],
    'one intervening level': [
      {'C': 7, 'S': 12},
      {'C': 15},
      {'O': 12, 'W': 7},
    ],
    'one quantity across four different goal sets': [
      for (var i = 0; i < 4; i++)
        {if (i.isEven) 'C': 6 else 'W': 6, 'S': i + 10},
    ],
    'same family across separated appearances': [
      for (var i = 0; i < 4; i++) ...[
        {'C': 7, 'S': 10 + i},
        {'W': 20 + i},
      ],
    ],
    'a family dominated by one value': [
      for (var i = 0; i < 7; i++) {'C': i == 3 ? 8 : 7, 'S': 10 + i},
    ],
    'too many minimum counters in ten levels': [
      for (var i = 0; i < 10; i++)
        if (i.isEven) {'C': 3, 'S': 10 + i} else {'W': 30 + i},
    ],
    'too many levels containing the minimum': [
      for (var i = 0; i < 10; i++)
        {'C': 10 + i, 'S': 25 + i, 'W': i % 3 == 2 ? 40 + i : 3},
    ],
  }.entries) {
    test('both authoring and calibration reject ${entry.key}', () {
      final invalid = campaign(entry.value);
      final catalog = PuzzleCatalog.parse(invalid);
      expect(catalog.validateGoalQuantities, throwsFormatException);
      expect(() => calibrationCatalog(invalid), throwsFormatException);
    });
  }
}
