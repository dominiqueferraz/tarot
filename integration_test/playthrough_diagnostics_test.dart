import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/diagnostics/playthrough_log.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show english, openPhase;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;

  testWidgets('records a played move and offers a calibration export', (
    tester,
  ) async {
    final scratch = await Directory.systemTemp.createTemp('tarot-diagnostics-');
    final journal = PlaythroughLog(
      build: {'catalog': PuzzleCatalog.assetPath, 'buildNumber': 'test'},
      directory: () async => Directory('${scratch.path}/records'),
    );
    addTearDown(() async {
      await journal.pending;
      await scratch.delete(recursive: true);
    });
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    await tester.pumpWidget(
      TarotSquaredApp(
        artwork: await Artwork.load(),
        catalog: catalog,
        initialLanguage: 'en',
        playthroughs: journal,
      ),
    );
    await tester.pumpAndSettle();
    final settings = find.byTooltip(english.settings);
    await tester.tap(settings);
    await tester.pumpAndSettle();
    final export = find.text(english.exportPlaythroughs);
    final frame = tester.getRect(find.byType(DialogPanel));
    await tester.tap(export);
    await tester.pumpAndSettle();
    expect(find.text(english.noPlaythroughs), findsOneWidget);
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();

    await openPhase(tester, '001');
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(export, findsOneWidget);
    expect(find.text(english.resetLevels), findsOneWidget);
    expect(tester.getRect(find.byType(DialogPanel)), frame);
    for (final tab in [english.settingsDisplay, english.settingsSound]) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(DialogPanel)).width, frame.width);
    }
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    final size = catalog.puzzles.first.size;
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / size.columns;
    final stroke = await tester.startGesture(
      board.topLeft + Offset(.5, 3.5) * pitch,
    );
    await stroke.moveTo(board.topLeft + Offset(1.5, 3.5) * pitch);
    await stroke.up();
    await tester.pumpAndSettle();
    await binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DialogAction, english.returnToPath));
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await tester.pumpAndSettle();

    final file = File('${scratch.path}/test-export.json');
    expect(await journal.writeExport(file), 1);
    final payload = jsonDecode(await file.readAsString()) as Map;
    final attempt = (payload['attempts'] as List).single as Map;
    expect(attempt['outcome'], 'left');
    expect(attempt['events'].first['path'], ['A4', 'B4']);
    expect(attempt['events'].first['state']['moves'], 1);
    expect(tester.getRect(find.byType(DialogPanel)), frame);
    expect(export.hitTestable(), findsOneWidget);

    if (const bool.fromEnvironment('CAPTURE_PLAYTHROUGH_UI')) {
      final name = 'playthrough-diagnostics';
      final screenshot = await binding.takeScreenshot(name);
      final output = File('${Directory.systemTemp.path}/$name.png');
      await output.writeAsBytes(screenshot);
      debugPrint('Playthrough screenshot ${output.path}');
    }

    if (const bool.fromEnvironment('CHECK_NATIVE_PLAYTHROUGH_EXPORT')) {
      await tester.tap(export);
      await tester.pump();
      for (var second = 0; second < 75; second++) {
        if (find.text(english.playthroughsExported).evaluate().isNotEmpty) {
          break;
        }
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text(english.playthroughsExported), findsOneWidget);
    }

    final reset = find.text(english.resetLevels);
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DialogAction, english.resetLevels));
    await tester.pumpAndSettle();
    expect(find.text(english.play), findsOneWidget);
    expect(await journal.writeExport(file), 0);
    expect(jsonDecode(await file.readAsString()), payload);
  });
}
