import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

late final Artwork art;
late final PuzzleCatalog catalog;
late final String catalogSource;

void setUpElementBoard() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    art = await Artwork.load();
    catalogSource = await rootBundle.loadString(PuzzleCatalog.assetPath);
    catalog = PuzzleCatalog.parse(catalogSource);
  });
}
