import 'dart:io' show sleep;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/game_audio.dart';
import 'package:material_ui/material_ui.dart' show Slider, SizedBox;
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final engine = SoLoud.instance;
  AudioSource? source(String name) => engine.activeSounds
      .where((s) => s.soundPath == 'assets/audio/$name.flac')
      .firstOrNull;
  Future<void> until(bool Function() done) async {
    final limit = DateTime.now().add(const Duration(seconds: 12));
    while (!done() && DateTime.now().isBefore(limit)) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
    }
    expect(done(), isTrue);
  }

  testWidgets(
    'level cues loop, yield audio focus and preserve independent volumes',
    (tester) async {
      final audio = GameAudio();
      Future<void> interruption(bool begin, {bool shouldResume = true}) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'com.ryanheise.av_audio_session',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('onInterruptionEvent', [
              begin ? 0 : 1,
              shouldResume ? 1 : 0,
              false,
            ]),
          ),
          (_) {},
        );
      }

      audio.enter(111);
      expect(audio.value, silentLevels);
      expect(engine.isInitialized, isFalse);
      audio.setLevels((music: 60, effects: 25));
      const track = 'at-his-word';
      await until(
        () =>
            engine.isInitialized &&
            (source(track)?.handles.isNotEmpty ?? false),
      );
      final music = source(track)!;
      final loop = music.handles.single;
      Future<void> verifyWrap(AudioSource cue) async {
        final handle = cue.handles.single;
        expect(engine.getLength(cue).inMilliseconds, 30000);
        expect(engine.getLooping(handle), isTrue);
        final gain = audio.value.music / 100;
        await until(() => (engine.getVolume(handle) - gain).abs() < .001);
        engine.seek(handle, const Duration(milliseconds: 29700));
        expect(engine.getPosition(handle).inMilliseconds, greaterThan(29000));
        await until(() {
          expect(engine.getVolume(handle), closeTo(gain, .001));
          return engine.getPosition(handle).inMilliseconds < 1500;
        });
        final wrapped = engine.getPosition(handle);
        await until(() => engine.getPosition(handle) > wrapped);
        expect(cue.handles.single, handle);
      }

      Future<void> verifyAttack() async {
        await until(() {
          final gain = engine.getVolume(loop);
          return gain > 0 && gain < .59;
        });
        await until(() => (engine.getVolume(loop) - .60).abs() < .001);
      }

      Future<void> verifyRelease(SoundHandle handle, double from) async {
        await until(() {
          final gain = engine.getVolume(handle);
          return gain > 0 && gain < from - .01;
        });
      }

      await verifyAttack();
      await verifyWrap(music);
      expect(engine.getGlobalVolume(), closeTo(.88, .001));
      audio.enter(115);
      audio.trace();
      await until(() => source('trace-complete')?.handles.isNotEmpty ?? false);
      expect(music.handles.single, loop);
      expect(
        engine.getVolume(source('trace-complete')!.handles.single),
        closeTo(.25, .01),
      );
      final chime = source('trace-complete')!;
      final firstHit = chime.handles.single;
      audio.trace();
      await until(() => chime.handles.length == 2);
      expect(engine.getIsValidVoiceHandle(firstHit), isTrue);
      audio.setLevels((music: 60, effects: 40));
      await until(
        () =>
            chime.handles.every((h) => (engine.getVolume(h) - .4).abs() < .01),
      );
      await until(() => chime.handles.isEmpty);
      expect(engine.getVolume(loop), closeTo(.60, .01));
      engine.seek(loop, const Duration(seconds: 11));
      audio.foreground(false);
      await verifyRelease(loop, .60);
      await until(() => engine.getPause(loop));
      expect(engine.getVolume(loop), 0);
      final pausedAt = engine.getPosition(loop);
      expect(pausedAt.inMilliseconds, greaterThanOrEqualTo(11000));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(engine.getPosition(loop), pausedAt);
      audio.foreground(true);
      await until(() => !engine.getPause(loop));
      await verifyAttack();
      await until(() => engine.getPosition(loop) > pausedAt);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        audio.trace();
        await until(() => chime.handles.isNotEmpty);
        final hit = chime.handles.single;
        await interruption(true);
        await Future.wait([verifyRelease(loop, .60), verifyRelease(hit, .40)]);
        final releasingAt = engine.getPosition(loop);
        sleep(const Duration(milliseconds: 450));
        expect(engine.getPause(loop), isTrue);
        expect(
          engine.getPosition(loop) - releasingAt,
          lessThan(const Duration(milliseconds: 250)),
        );
        expect(engine.getIsValidVoiceHandle(hit), isFalse);
        await until(() => chime.handles.isEmpty);
        expect(engine.getVolume(loop), 0);
        final interruptedAt = engine.getPosition(loop);
        audio.foreground(false);
        await interruption(false);
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(engine.getPause(loop), isTrue);
        audio.foreground(true);
        await verifyAttack();
        await until(() => engine.getPosition(loop) > interruptedAt);
        expect(music.handles.single, loop);

        await interruption(true);
        await verifyRelease(loop, .60);
        await interruption(false);
        await until(() => (engine.getVolume(loop) - .60).abs() < .001);
        expect(engine.getPause(loop), isFalse);
        expect(music.handles.single, loop);
        expect(chime.handles, isEmpty);

        await engine.stopAudioDevice(force: true);
        final stoppedAt = engine.getPosition(loop);
        await interruption(true);
        await until(() => engine.getPause(loop));
        expect(engine.getVolume(loop), 0);
        expect(engine.getPosition(loop), stoppedAt);
        await interruption(false);
        await verifyAttack();
        await until(() => engine.getPosition(loop) > stoppedAt);

        await interruption(true);
        await until(() => engine.getPause(loop));
        await interruption(false, shouldResume: false);
        await Future<void>.delayed(const Duration(milliseconds: 150));
        expect(engine.getPause(loop), isTrue);
        final deniedAt = engine.getPosition(loop);
        audio.foreground(false);
        audio.foreground(true);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(engine.getPosition(loop), deniedAt);
        expect(engine.getPause(loop), isTrue);
      }
      audio.setLevels((music: 0, effects: 40));
      audio.enter(1);
      audio.trace();
      await until(
        () =>
            source(track) == null &&
            (source('trace-complete')?.handles.isNotEmpty ?? false),
      );
      expect(source('the-fools-step'), isNull);
      audio.setLevels((music: 55, effects: 0));
      await until(() => source('the-fools-step')?.handles.isNotEmpty ?? false);
      expect(source('trace-complete')!.handles, isEmpty);
      final checked = {track};
      for (var phase = 1; phase <= 120; phase++) {
        final name = campaignCue(phase)!;
        if (!checked.add(name)) continue;
        audio.enter(phase);
        await until(() => source(name)?.handles.isNotEmpty ?? false);
        await verifyWrap(source(name)!);
        expect(
          engine.activeSounds.where((s) => s.handles.isNotEmpty),
          hasLength(1),
        );
      }
      final finalCue = campaignCue(120)!;
      audio.enter(120);
      await until(() => source(finalCue)?.handles.isNotEmpty ?? false);
      final departing = source(finalCue)!.handles.single;
      audio.leave();
      await until(() {
        if (!engine.getIsValidVoiceHandle(departing)) return false;
        final gain = engine.getVolume(departing);
        return gain > 0 && gain < .54;
      });
      await until(() => source(finalCue) == null);
      audio.dispose();
      await until(() => !engine.isInitialized);
    },
  );

  testWidgets('settings previews give way to board music and accepted traces', (
    tester,
  ) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final artwork = await Artwork.load();
    final stringsSaved = <AudioLevels>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.scenic,
        initialLanguage: 'en',
        artwork: artwork,
        catalog: catalog,
        saveVolumes: (volumes) async => stringsSaved.add(volumes),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sound'));
    await tester.pumpAndSettle();
    final sliders = find.byType(Slider);
    await tester.tap(sliders.first);
    await tester.pump();
    await until(() => source('the-fools-step')?.handles.isNotEmpty ?? false);
    await tester.tap(sliders.last);
    await tester.pump();
    await until(() => source('trace-complete')?.handles.isNotEmpty ?? false);
    expect(stringsSaved.last.music, greaterThan(0));
    expect(stringsSaved.last.effects, greaterThan(0));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await openPhase(tester, '001');
    await until(() => source('the-fools-step')?.handles.isNotEmpty ?? false);
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / catalog.puzzles.first.size.columns;
    final first = board.topLeft + Offset(pitch * .5, pitch * 3.5);
    final gesture = await tester.startGesture(first);
    await gesture.moveTo(first + Offset(pitch, 0));
    await gesture.up();
    await tester.pump();
    await until(() => source('trace-complete')?.handles.isNotEmpty ?? false);
    expect(engine.getPause(source('the-fools-step')!.handles.single), isFalse);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await until(() => !engine.isInitialized);
  });
}
