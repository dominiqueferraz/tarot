import 'dart:convert';
import 'dart:io';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main(List<String> args) {
  try {
    final file = File(args.isEmpty ? PuzzleCatalog.assetPath : args.single);
    final catalog = PuzzleCatalog.parse(file.readAsStringSync());
    if (args.isNotEmpty) {
      final live = jsonDecode(File(PuzzleCatalog.assetPath).readAsStringSync());
      final count = (live['puzzles'] as List).length;
      if (catalog.puzzles.length < count) {
        throw FormatException(
          'Candidate omits levels from the $count-level campaign.',
        );
      }
    }
    catalog.validateGoalQuantities();
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}
