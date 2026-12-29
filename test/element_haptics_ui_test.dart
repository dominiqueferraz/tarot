import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/shape_feedback.dart';
import 'package:tarot_squared/fool/stroke.dart';

import 'element_board_fixture.dart';
import 'element_touch_replay.dart';

void main() {
  setUpElementBoard();
  const platforms = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  testWidgets('moves give light impacts followed by softer cascade pulses', (
    tester,
  ) async {
    final impacts = <Object?>[];
    recordIPhoneImpacts(tester, impacts);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          impacts.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await checkFirstCascadeSpeed(
      tester,
      loadedArt: art,
      loadedCatalog: catalog,
    );
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final wave = ios ? 'soft' : 'HapticFeedbackType.selectionClick';
    expect(impacts, [
      for (final cards in [3, 0, 3, 4]) ...[
        if (ios) ...List.filled(cards, 'soft'),
        ios ? 'move' : 'HapticFeedbackType.lightImpact',
      ],
      ios ? 'move' : 'HapticFeedbackType.lightImpact',
      wave,
    ]);
  }, variant: platforms);
  testWidgets(
    'one impact carries the strongest hit and later accents keep their timing',
    (tester) async {
      final impacts = <Object?>[];
      recordIPhoneImpacts(tester, impacts);
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          impacts.add(call.arguments);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final feedback = BoardFeedback((_) {});
      addTearDown(feedback.dispose);
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final heavy = ios ? 'heavy' : 'HapticFeedbackType.heavyImpact';
      final medium = ios ? 'medium' : 'HapticFeedbackType.mediumImpact';
      final soft = ios ? 'soft' : 'HapticFeedbackType.selectionClick';
      feedback.move(lead: BoardSound.advance, detail: BoardSound.copper);
      feedback.move(lead: BoardSound.card, detail: BoardSound.shield);
      feedback.move(lead: BoardSound.trace, detail: BoardSound.root);
      feedback.move(lead: BoardSound.equalize);
      feedback.move(lead: BoardSound.solitude);
      feedback.event(BoardSound.leadDrop);
      feedback.move(lead: BoardSound.trace, detail: BoardSound.bell);
      feedback.pulse(BoardSound.bell);
      feedback.move(lead: BoardSound.whirlwind);
      feedback.move(lead: BoardSound.elastic);
      feedback.pulse(BoardSound.zincArc);
      expect(impacts, [
        heavy,
        heavy,
        medium,
        medium,
        soft,
        heavy,
        medium,
        medium,
        heavy,
        medium,
        medium,
      ]);
      impacts.clear();
      feedback.reducedMotionCascade([
        null,
        BoardSound.rite,
        BoardSound.cogwheel,
      ]);
      await tester.pump(const Duration(milliseconds: 99));
      expect(impacts, isEmpty);
      await tester.pump(const Duration(milliseconds: 101));
      expect(impacts, [soft, medium]);
      feedback.enabled = false;
      feedback.event(BoardSound.ink);
      feedback.pulse(BoardSound.bell);
      feedback.move(lead: BoardSound.revolution);
      await tester.pump(const Duration(milliseconds: 100));
      expect(impacts, [soft, medium]);
    },
    variant: platforms,
  );

  testWidgets('reduced motion spaces waves after an accessible shape release', (
    tester,
  ) async {
    final impacts = <Object?>[];
    recordIPhoneImpacts(tester, impacts);
    final feedback = BoardFeedback((_) {});
    feedback.update(StrokeShape.diamond);
    feedback.release(null);
    feedback.reducedMotionCascade([null, null, null]);
    expect(impacts, ['shape']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape', 'soft']);
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, ['shape', 'shape', 'soft', 'soft']);
    feedback.enabled = false;
    await tester.pump(const Duration(milliseconds: 100));
    expect(impacts, hasLength(4));
    feedback.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  testWidgets('disabling haptics cancels pending pulses and keeps sound', (
    tester,
  ) async {
    final impacts = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') impacts.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    const channel = MethodChannel('tarot/haptics');
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    var sounds = 0;
    final feedback = BoardFeedback((_) => sounds++);
    feedback.update(StrokeShape.rectangle, at: Duration.zero);
    feedback.release(Duration.zero);
    feedback.enabled = false;
    feedback.update(StrokeShape.diamond, at: Duration.zero);
    feedback.release(Duration.zero);
    feedback.move();
    feedback.pulse();
    feedback.reducedMotionCascade([null, null]);
    feedback.finish(won: false);
    feedback.finish(won: true);
    feedback.enabled = true;
    await tester.pump(const Duration(milliseconds: 150));
    expect(sounds, 2);
    expect(impacts, ['HapticFeedbackType.mediumImpact']);
    feedback.move();
    feedback.pulse();
    await tester.pump();
    feedback.finish(won: false);
    feedback.finish(won: true);
    expect(impacts.skip(1), [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.warningNotification',
      'HapticFeedbackType.successNotification',
    ]);
    feedback.dispose();
  }, variant: platforms);
  testWidgets(
    'haptics switch persists and controls ordinary moves',
    (tester) =>
        checkHapticsSetting(tester, loadedArt: art, loadedCatalog: catalog),
    variant: platforms,
  );
  testWidgets(
    'square and diamond haptics follow closure and quick or held release',
    (tester) =>
        checkShapeHaptics(tester, loadedArt: art, loadedCatalog: catalog),
    variant: platforms,
  );
}
