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
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final engine = SoLoud.instance;
  AudioSource? source(String name) => engine.activeSounds
      .where(
        (s) =>
            s.soundPath == 'assets/audio/$name.flac' ||
            s.soundPath == 'synth/$name.wav',
      )
      .firstOrNull;
  Future<void> until(bool Function() done) async {
    final limit = DateTime.now().add(const Duration(seconds: 12));
    while (!done() && DateTime.now().isBefore(limit)) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
    }
    expect(done(), isTrue);
  }

  testWidgets('companion steps and calls play at effects volume', (
    tester,
  ) async {
    final audio = GameAudio((music: 0, effects: 50));
    audio.enter(3);
    try {
      await until(() => source(BoardSound.serpentHiss.asset) != null);
      for (final animal in Companion.values) {
        final cues = CompanionSounds(animal, 2);
        for (final fraction in [.44, 1.0]) {
          final note = cues.advance(fraction, arriving: true)!;
          final effect = source(note.sound.asset)!;
          audio.playEffect(note);
          await until(() => effect.handles.isNotEmpty);
          expect(
            engine.getVolume(effect.handles.single),
            closeTo(sliderGain(50) * note.layer.gain, .001),
          );
          await until(() => effect.handles.isEmpty);
          await Future<void>.delayed(const Duration(milliseconds: 60));
        }
      }
    } finally {
      audio.dispose();
      await until(() => !engine.isInitialized);
    }
  });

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
      double musicGain() => sliderGain(audio.value.music) * .60;
      Future<void> verifyWrap(AudioSource cue) async {
        final handle = cue.handles.single;
        expect(engine.getLength(cue).inMilliseconds, 30000);
        expect(engine.getLooping(handle), isTrue);
        final gain = musicGain();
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

      Future<void> verifyAttack(SoundHandle handle) async {
        await until(() {
          final gain = engine.getVolume(handle);
          return gain > 0 && gain < musicGain() - .01;
        });
        await until(() => (engine.getVolume(handle) - musicGain()).abs() < .001);
      }

      Future<void> verifyRelease(SoundHandle handle, double from) async {
        await until(() {
          final gain = engine.getVolume(handle);
          return gain > 0 && gain < from - .01;
        });
      }

      await verifyAttack(loop);
      await verifyWrap(music);
      expect(engine.getGlobalVolume(), closeTo(.88, .001));
      audio.enter(115);
      audio.trace();
      await until(() => source('trace-complete')?.handles.isNotEmpty ?? false);
      expect(music.handles.single, loop);
      expect(
        engine.getVolume(source('trace-complete')!.handles.single),
        closeTo(sliderGain(25) * .24, .001),
      );
      final chime = source('trace-complete')!;
      final firstHit = chime.handles.single;
      for (final sound in BoardSound.values) {
        audio.playEffect(BoardNote(sound));
      }
      await Future<void>.delayed(const Duration(milliseconds: 125));
      expect(engine.activeSounds.expand((s) => s.handles), hasLength(2));
      expect(chime.handles.single, firstHit);
      expect(audio.musicPosition(), isNot(Duration.zero));
      final phrase = CascadeSounds(115).phrase(2);
      audio.playEffect(phrase.first);
      for (var i = 0; i < 10; i++) {
        audio.playEffect(
          const BoardNote(BoardSound.tin, layer: SoundLayer.detail),
        );
        audio.playEffect(
          const BoardNote(BoardSound.refill, layer: SoundLayer.motion),
        );
      }
      final cascade = source('ceramic-pop')!;
      await until(() => cascade.handles.isNotEmpty);
      expect(
        engine.getRelativePlaySpeed(cascade.handles.single),
        closeTo(phrase.first.speed, .001),
      );
      final tin = source('tin')!.handles.single;
      final refill = source('refill')!.handles.single;
      expect(
        engine.getVolume(tin),
        closeTo(sliderGain(25) * SoundLayer.detail.gain, .001),
      );
      expect(
        engine.getVolume(refill),
        closeTo(sliderGain(25) * SoundLayer.motion.gain, .001),
      );
      expect(
        engine.activeSounds.expand((s) => s.handles).length,
        lessThanOrEqualTo(5),
      );
      audio.playEffect(
        const BoardNote(BoardSound.ice, layer: SoundLayer.detail),
      );
      audio.playEffect(
        const BoardNote(BoardSound.turn, layer: SoundLayer.motion),
      );
      audio.setLevels((music: 60, effects: 40));
      await until(() => chime.handles.isEmpty);
      expect(source('ice')!.handles, isEmpty);
      expect(source('turn')!.handles, isEmpty);
      await until(
        () =>
            (engine.getVolume(cascade.handles.single) -
                    sliderGain(40) * phrase.first.gain)
                .abs() <
            .01,
      );
      await until(() => cascade.handles.isEmpty);
      audio.playEffect(phrase.last);
      final end = source('bubble-end')!;
      await until(() => end.handles.isNotEmpty);
      expect(
        engine.getVolume(end.handles.single),
        closeTo(sliderGain(40) * .9, .001),
      );
      await until(() => end.handles.isEmpty);
      final player = CascadeSounds(115);
      for (final sound in [
        BoardSound.card,
        BoardSound.shape,
        BoardSound.grow,
        BoardSound.silver,
        BoardSound.attraction,
        BoardSound.stamp,
        BoardSound.slide,
        BoardSound.block,
        BoardSound.bell,
        BoardSound.shield,
        BoardSound.reflect,
        BoardSound.shatter,
        BoardSound.cogwheel,
        BoardSound.ratchet,
        BoardSound.wash,
        BoardSound.ink,
        BoardSound.gold,
        BoardSound.nugget,
        BoardSound.equalize,
        BoardSound.phosphorus,
        BoardSound.flash,
        BoardSound.solitude,
        BoardSound.antimony,
        BoardSound.revolution,
        BoardSound.zincArc,
        BoardSound.elastic,
        BoardSound.whirlwind,
        BoardSound.clear,
        BoardSound.fail,
      ]) {
        final generated = source(sound.asset)!;
        audio.playEffect(player.effect(sound, audio.musicPosition()));
        await until(() => generated.handles.isNotEmpty);
        await until(() => generated.handles.isEmpty);
        expect(music.handles.single, loop);
      }
      for (final (closure, release) in [
        (BoardSound.squareClose, BoardSound.shape),
        (BoardSound.diamondClose, BoardSound.diamond),
      ]) {
        final closeSound = source(closure.asset)!;
        final releaseSound = source(release.asset)!;
        audio.playEffect(
          player.effect(
            closure,
            audio.musicPosition(),
            layer: SoundLayer.closure,
          ),
        );
        audio.playEffect(player.effect(release, audio.musicPosition()));
        await until(
          () =>
              closeSound.handles.isNotEmpty && releaseSound.handles.isNotEmpty,
        );
        await until(
          () => closeSound.handles.isEmpty && releaseSound.handles.isEmpty,
        );
        expect(music.handles.single, loop);
      }
      expect(engine.getVolume(loop), closeTo(musicGain(), .01));
      engine.seek(loop, const Duration(seconds: 11));
      audio.foreground(false);
      await verifyRelease(loop, musicGain());
      await until(() => engine.getPause(loop));
      expect(engine.getVolume(loop), 0);
      final pausedAt = engine.getPosition(loop);
      expect(audio.musicPosition(), Duration.zero);
      expect(pausedAt.inMilliseconds, greaterThanOrEqualTo(11000));
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(engine.getPosition(loop), pausedAt);
      audio.foreground(true);
      await until(() => !engine.getPause(loop));
      await verifyAttack(loop);
      await until(() => engine.getPosition(loop) > pausedAt);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        audio.trace();
        await until(() => chime.handles.isNotEmpty);
        final hit = chime.handles.single;
        await interruption(true);
        await Future.wait([
          verifyRelease(loop, musicGain()),
          verifyRelease(hit, sliderGain(40) * .24),
        ]);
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
        await verifyAttack(loop);
        await until(() => engine.getPosition(loop) > interruptedAt);
        expect(music.handles.single, loop);

        await interruption(true);
        await verifyRelease(loop, musicGain());
        await interruption(false);
        await until(() => (engine.getVolume(loop) - musicGain()).abs() < .001);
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
        await verifyAttack(loop);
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
      var previous = source('the-fools-step')!.handles.single;
      await verifyAttack(previous);
      final checked = {track, 'the-fools-step'};
      await verifyWrap(source('the-fools-step')!);
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      for (final puzzle in catalog.puzzles) {
        final phase = int.parse(puzzle.id);
        final name = campaignCue(phase)!;
        if (!checked.add(name)) continue;
        audio.enter(phase);
        await verifyRelease(previous, musicGain());
        await until(() => source(name)?.handles.isNotEmpty ?? false);
        previous = source(name)!.handles.single;
        await verifyAttack(previous);
        await verifyWrap(source(name)!);
        expect(
          engine.activeSounds.where((s) => s.handles.isNotEmpty),
          hasLength(1),
        );
      }
      final lastPhase = int.parse(catalog.puzzles.last.id);
      final finalCue = campaignCue(lastPhase)!;
      audio.enter(lastPhase);
      await until(() => source(finalCue)?.handles.isNotEmpty ?? false);
      final departing = source(finalCue)!.handles.single;
      audio.leave();
      await until(() {
        if (!engine.getIsValidVoiceHandle(departing)) return false;
        final gain = engine.getVolume(departing);
        return gain > 0 && gain < musicGain() - .01;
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
        initialCardEdition: CardEdition.engraved,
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
    final loop = source('the-fools-step')!.handles.single;
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sound'));
    await tester.pumpAndSettle();
    tester.widget<Slider>(sliders.first).onChanged!(100);
    await tester.pump();
    await until(() => (engine.getVolume(loop) - .60).abs() < .001);
    tester.widget<Slider>(sliders.first).onChanged!(50);
    await tester.pump();
    await until(() => (engine.getVolume(loop) - .19).abs() < .001);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(source('the-fools-step')!.handles.single, loop);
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
  Future<ElementDeal> openAudioDeal(WidgetTester tester, String id) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final puzzle = catalog.puzzles.firstWhere((p) => p.id == id);
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
        initialLanguage: 'en',
        initialFastMode: false,
        initialVolumes: (music: 35, effects: 45),
        unlockedPuzzle: id,
        artwork: await Artwork.load(),
        catalog: catalog,
      ),
    );
    await tester.pumpAndSettle();
    await openPhase(tester, id);
    await until(() => source(BoardSound.squirrelChirp.asset) != null);
    return ElementDeal(puzzle);
  }

  Future<void> fire(WidgetTester tester, ElementDeal deal, int cell) async {
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    await tester.tapAt(
      board.topLeft +
          Offset(deal.size.columnOf(cell) + .5, deal.size.rowOf(cell) + .5) *
              pitch,
    );
    await tester.pump();
  }

  testWidgets('the Bell rings only on a committed hit at 136', (tester) async {
    final deal = await openAudioDeal(tester, '136');
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    Offset center(int i) =>
        board.topLeft +
        Offset(deal.size.columnOf(i) + .5, deal.size.rowOf(i) + .5) * pitch;
    final bell = source(BoardSound.bell.asset)!;
    for (final cancel in [true, false]) {
      final path = deal.lesson!;
      final drag = await tester.startGesture(center(path.first));
      for (final cell in path.skip(1)) {
        await drag.moveTo(center(cell));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 200));
      expect(bell.handles, isEmpty);
      if (cancel) {
        await drag.cancel();
        await tester.pumpAndSettle();
        expect(bell.handles, isEmpty);
      } else {
        await drag.up();
        await tester.pump();
        await until(() => bell.handles.isNotEmpty);
        expect(bell.handles, hasLength(1));
      }
    }
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await until(() => !engine.isInitialized);
  });

  testWidgets('a vine sounds only when the trace cuts it', (tester) async {
    final deal = await openAudioDeal(tester, '081');
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final pitch = board.width / deal.size.columns;
    final start = board.topLeft + Offset(pitch * 1.5, pitch * 4.5);
    final end = start + Offset(0, pitch);
    final vine = source(BoardSound.root.asset)!;
    for (final cancel in [true, false]) {
      final gesture = await tester.startGesture(start);
      await gesture.moveTo(end);
      await tester.pump();
      expect(vine.handles, isEmpty);
      if (cancel) {
        await gesture.cancel();
        await tester.pumpAndSettle();
        expect(vine.handles, isEmpty);
      } else {
        await gesture.up();
        await tester.pump();
        await until(() => vine.handles.isNotEmpty);
      }
    }
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await until(() => !engine.isInitialized);
  });

  testWidgets('the Rite takes priority over Tin during the guided cascade', (
    tester,
  ) async {
    final deal = await openAudioDeal(tester, '131');
    final path = deal.lesson!;
    final waves = deal.inspect(path)!.resolutions;
    expect(
      waves.first.targets.map((i) => deal.board[i]),
      contains(ElementTile.tin),
    );
    expect(waves[1].echoOrigin, path.single);
    await fire(tester, deal, path.single);
    await until(() => source('ceramic-pop')!.handles.isNotEmpty);
    expect(source('tin')!.handles, isEmpty);
    expect(source('ceramic-pop')!.handles, hasLength(1));
    for (var i = 0; i < 80 && source('rite')!.handles.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(source('rite')!.handles, hasLength(1));
    expect(
      source(waves.length == 2 ? 'bubble-end' : 'bubble-pop')!.handles,
      hasLength(1),
    );
    expect(source(campaignCue(131)!)!.handles, hasLength(1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await until(() => !engine.isInitialized);
  });

  testWidgets(
    'a reflected Two plays a single glass reply without breaking it',
    (tester) async {
      final deal = await openAudioDeal(tester, '176');
      final cell = deal.level.suggestions.first.single;
      expect(
        deal.inspect([cell])!.resolutions.first.reflectedPaths,
        isNotEmpty,
      );
      await fire(tester, deal, cell);
      final reflection = source(BoardSound.reflect.asset)!;
      await until(() => reflection.handles.isNotEmpty);
      expect(
        engine.getVolume(reflection.handles.single),
        closeTo(sliderGain(45) * SoundLayer.detail.gain, .001),
      );
      expect(source(BoardSound.shatter.asset)!.handles, isEmpty);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await until(() => !engine.isInitialized);
    },
  );
}
