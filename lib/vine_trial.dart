import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'artwork.dart';
import 'fool/puzzle_definition.dart';
import 'fool/vine_trial_catalog.dart';
import 'main.dart' show TarotSquaredApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    TarotSquaredApp(
      catalog: vineTrialCatalog(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      ),
      artwork: await Artwork.load(),
      unlockedPuzzle: '082',
      refillRandom: Random(),
    ),
  );
}
