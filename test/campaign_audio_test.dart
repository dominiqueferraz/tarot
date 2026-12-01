import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/game_audio.dart';
import 'package:tarot_squared/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Artwork artwork;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    artwork = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  test('every campaign level has its intended packaged cue', () async {
    final names = [
      for (final (name, count) in [
        ('the-fools-step', 5),
        ('quay-at-dusk', 5),
        ('cast-off', 5),
        ('the-counterweight', 5),
        ('far-bank', 4),
        ('sleight-of-hand', 5),
        ('the-hidden-passage', 5),
        ('pilot-light', 5),
        ('missed-cue', 5),
        ('before-the-sign-is-lit', 6),
      ])
        ...List.filled(count, name),
    ];
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    for (final (index, name) in names.indexed) {
      expect(campaignCue(index + 1), name);
      expect(manifest.listAssets(), contains('assets/audio/$name.flac'));
    }
    expect(campaignCue(0), isNull);
    expect(campaignCue(51), isNull);
  });

  testWidgets('sound sliders restore and save each volume independently', (
    tester,
  ) async {
    final saved = <AudioLevels>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.scenic,
        catalog: catalog,
        artwork: artwork,
        initialVolumes: (music: 20, effects: 40),
        saveVolumes: (v) async => saved.add(v),
      ),
    );
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sound'));
    await tester.pumpAndSettle();
    final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
    expect(sliders.map((s) => s.value), [20, 40]);
    sliders.first.onChanged!(65);
    await tester.pump();
    tester.widgetList<Slider>(find.byType(Slider)).last.onChanged!(0);
    await tester.pump();
    expect(saved, [(music: 65, effects: 40), (music: 65, effects: 0)]);
    expect(find.text('65%'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });
}
