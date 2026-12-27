import 'dart:convert';

import 'puzzle_definition.dart';

PuzzleCatalog vineTrialCatalog(String source) {
  final data = jsonDecode(source) as Map<String, dynamic>;
  const starts = {
    '081': ['B4', 'E1', 'D1'],
    '082': ['F1', 'G1', 'A5', 'B5'],
  };
  for (final puzzle in data['puzzles'] as List) {
    if (starts[puzzle['id']] case final cells?) {
      puzzle.remove('fences');
      puzzle['vines'] = cells;
      puzzle['moves'] = puzzle['id'] == '081' ? 38 : 28;
    }
  }
  return PuzzleCatalog.parse(jsonEncode(data));
}
