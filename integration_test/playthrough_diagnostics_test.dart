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
    await tester.tap(find.byTooltip(english.howToPlay));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(english.close));
    await tester.pumpAndSettle();
    final size = catalog.puzzles.first.size;
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / size.columns;
    final start = board.topLeft + Offset(.5, 3.5) * pitch;
    final end = start + Offset(pitch, 0);
    final cancelled = await tester.startGesture(start);
    await cancelled.moveTo(end);
    final ignored = await tester.startGesture(start, pointer: 93);
    await ignored.up();
    await cancelled.cancel();
    final returned = await tester.startGesture(start);
    await returned.moveTo(end);
    await returned.moveTo(start);
    await returned.up();
    final miss = await tester.startGesture(start);
    await miss.moveTo(end + Offset(pitch, 0));
    await miss.up();
    await tester.pumpAndSettle();
    final resting = await tester.startGesture(start + Offset(0, pitch));
    final stroke = await tester.startGesture(start, pointer: 91);
    await stroke.moveTo(start + Offset(.3 * pitch, 0));
    await resting.up();
    await stroke.updateWithCustomEvent(
      PointerUpEvent(
        pointer: 91,
        position: end,
        timeStamp: const Duration(milliseconds: 85),
      ),
    );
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
    final events = attempt['events'] as List;
    expect(events.map((e) => e['type']), [
      'cancelled',
      'cancelled',
      'rejected',
      'move',
      'leave',
    ]);
    expect(events[0]['reason'], 'pointer');
    expect(events[1]['reason'], 'unsubmitted');
    expect(events[2]['path'], ['A4', 'B4', 'C4']);
    expect(events[3]['path'], ['A4', 'B4']);
    expect(events[3]['state']['moves'], 1);
    expect(events[3]['timing']['decisionMs'], greaterThanOrEqualTo(0));
    expect(events[3]['timing']['inputUs'], greaterThanOrEqualTo(0));
    expect(events[3]['timing']['resolutionMs'], greaterThanOrEqualTo(0));
    expect(events[3]['timing']['haptic'], isIn(['system', 'core', 'fallback']));
    expect(events[2]['timing']['haptic'], isNull);
    expect(attempt['observations']['cellDp'], closeTo(pitch, .06));
    expect(attempt['sessions'], hasLength(1));
    expect(attempt['observations']['help']['trace'], 1);
    expect(attempt['observations']['ignored']['otherFinger'], 1);
    for (final event in events.take(4)) {
      expect(event['touch']['samples'], isNotEmpty);
    }
    final touch = events[3]['touch'];
    expect(touch['multi'], true);
    expect(touch['beforeUp'], ['A4']);
    final bytes = base64Decode(touch['samples'] as String);
    expect(bytes.length, 18);
    expect(bytes.take(6), [0, 0, 0, 128, 3, 128]);
    expect(bytes.skip(12), [0, 85, 1, 128, 3, 128]);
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
