import 'package:flutter/services.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:flutter/foundation.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/display_card.dart';

import 'element_touch_replay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });
  testWidgets(
    'Fast Mode saves the setting and speeds up a Salt trace',
    (tester) => checkFastMode(tester, loadedArt: art, loadedCatalog: catalog),
  );
  testWidgets('plays the element chapter at Android phone dimensions', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await replayElementChapter(
      tester,
      CardEdition.scenic,
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });
}
