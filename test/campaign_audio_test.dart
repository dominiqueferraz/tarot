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
        ('silver-in-the-margins', 5),
        ('frost-on-the-pane', 5),
        ('brass-dividers', 5),
        ('the-facing-page', 5),
        ('ink-becomes-a-road', 5),
        ('through-the-pear-gate', 5),
        ('water-at-the-roots', 5),
        ('wind-in-the-grafts', 5),
        ('a-basket-for-the-crown', 5),
        ('lamp-under-the-mother-tree', 5),
        ('iron-at-the-gate', 5),
        ('weight-on-the-arch', 5),
        ('at-his-word', 5),
        ('the-span-holds', 5),
        ('tin-and-copper', 5),
        ('seven-measures', 5),
        ('the-rite', 5),
        ('the-first-peal', 5),
      ])
        ...List.filled(count, name),
    ];
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(catalog.puzzles.length, names.length);
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      final name = names[index];
      expect(campaignCue(int.parse(puzzle.id)), name);
      expect(manifest.listAssets(), contains('assets/audio/$name.flac'));
    }
    expect(campaignCue(0), isNull);
    expect(campaignCue(names.length + 1), isNull);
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
