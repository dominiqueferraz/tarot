import 'dart:convert';
import 'dart:io';

import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_play_calibration.dart';

Future<void> main() async {
  final calibration = ElementCalibration(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final jobs = stdin.transform(utf8.decoder).transform(const LineSplitter());
  await for (final job in jobs) {
    final [index, profile, seed] = job.split(' ');
    final attempts = calibration.sample(
      int.parse(index),
      ElementPlayer.values.byName(profile),
      int.parse(seed),
    );
    stdout.writeln(jsonEncode(attempts.map(encodeElementAttempt).toList()));
  }
}
