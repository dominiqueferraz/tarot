import 'package:flutter/services.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:flutter_test/flutter_test.dart';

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
  testWidgets('the Gold preview marks the split before release', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.reset);
    await replayElementChapter(
      tester,
      opening: '182',
      loadedArt: art,
      loadedCatalog: catalog,
    );
  });
}
