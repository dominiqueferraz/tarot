import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/effect_synth.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_audio.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/game_audio.dart';
import 'package:tarot_squared/main.dart';

import 'element_replays.dart';
import 'companion_replays.dart';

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
        ('silver-on-the-water', 5),
        ('two-shores', 5),
        ('the-invitation', 5),
        ('where-the-rivers-meet', 5),
        ('cargo-at-dawn', 5),
        ('two-sets-of-hooves', 5),
        ('the-star-canopy', 5),
        ('harbour-dance', 5),
        ('light-change', 5),
        ('touchstone', 5),
        ('rolling-gold', 5),
        ('the-keepers-seal', 5),
        ('no-answer', 5),
        ('silver-thread', 5),
        ('the-spare-key', 5),
        ('beacon-turning', 5),
        ('high-tide', 5),
        ('brass-guard', 5),
        ('escapement', 5),
        ('sun-hand', 5),
        ('petals-on-the-road', 5),
        ('the-crooked-path', 5),
        ('under-a-white-mane', 5),
        ('the-valley-opens', 5),
      ])
        ...List.filled(count, name),
    ];
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    for (final sound in BoardSound.values.where((s) => s.recorded)) {
      expect(
        manifest.listAssets(),
        contains('assets/audio/${sound.asset}.flac'),
      );
    }
    expect(catalog.puzzles.length, names.length);
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      final name = names[index];
      expect(campaignCue(int.parse(puzzle.id)), name);
      expect(manifest.listAssets(), contains('assets/audio/$name.flac'));
    }
    expect(campaignCue(0), isNull);
    expect(campaignCue(names.length + 1), isNull);
  });

  test('gaits follow both play speeds and each animal calls once at home', () {
    final calls = <BoardSound>{};
    for (final animal in Companion.values) {
      for (final stepMs in [170, 340]) {
        final cues = CompanionSounds(animal, 6);
        final notes = [
          for (var ms = 0; ms < stepMs * 6 + 500; ms += 16)
            ?cues.advance(ms / (stepMs * 6), arriving: true),
        ];
        expect(
          notes.where((n) => n.layer == SoundLayer.gait),
          hasLength(switch (animal) {
            Companion.lion => 1,
            Companion.eaglet => 3,
            _ => 6,
          }),
        );
        final call = notes.singleWhere((n) => n.layer == SoundLayer.animalCall);
        expect(call, notes.last);
        if (animal == Companion.foals) {
          expect(notes.first.sound, BoardSound.foalSteps);
          expect(call.sound, BoardSound.foalArrival);
        }
        calls.add(call.sound);
      }
      final wandering = CompanionSounds(animal, 4);
      expect(wandering.advance(0, arriving: false), isNull);
      expect(wandering.advance(.8, arriving: false)!.layer, SoundLayer.gait);
      expect(wandering.advance(.8, arriving: false), isNull);
      expect(wandering.advance(1, arriving: false), isNull);
      final skipped = CompanionSounds(animal, 4);
      expect(
        skipped.advance(1.2, arriving: true)!.layer,
        SoundLayer.animalCall,
      );
      expect(skipped.advance(1.3, arriving: true), isNull);
    }
    expect(calls, hasLength(Companion.values.length));
  });

  test('generated sounds have clean ends and leave room for the music', () {
    final waves = synthesizeEffects();
    expect(
      waves.keys,
      unorderedEquals(BoardSound.values.where((s) => !s.recorded)),
    );
    for (final entry in waves.entries) {
      final data = ByteData.sublistView(entry.value);
      expect(data.getUint32(40, Endian.little), data.lengthInBytes - 44);
      expect(data.getUint32(24, Endian.little), 44100);
      expect(data.getInt16(44, Endian.little), 0);
      expect(data.getInt16(data.lengthInBytes - 2, Endian.little), 0);
      const window = 4410;
      var peak = 0, energy = 0, maxEnergy = 0;
      for (var i = 44; i < data.lengthInBytes; i += 4) {
        final amplitude = data.getInt16(i, Endian.little).abs();
        if (amplitude > peak) peak = amplitude;
        energy += amplitude * amplitude;
        if (i >= 44 + window * 4) {
          final previous = data.getInt16(i - window * 4, Endian.little);
          energy -= previous * previous;
        }
        if (energy > maxEnergy) maxEnergy = energy;
      }
      expect(peak, inInclusiveRange(1000, 7865), reason: entry.key.name);
      expect(
        maxEnergy / window / (32767 * 32767),
        inInclusiveRange(.031 * .031, .046 * .046),
        reason: entry.key.name,
      );
    }
    expect(
      waves[BoardSound.ceramicEnd]!.length,
      greaterThan(waves[BoardSound.ceramic]!.length),
    );
    expect(
      waves[BoardSound.bubbleEnd]!.length,
      greaterThan(waves[BoardSound.bubble]!.length),
    );
  });

  test('board effects follow the current key and keep the original trace', () {
    final player = CascadeSounds(71);
    for (final sound in [
      BoardSound.card,
      BoardSound.shape,
      BoardSound.grow,
      BoardSound.clear,
      BoardSound.fail,
    ]) {
      expect(player.effect(sound, Duration.zero).semitones, 0);
      expect(player.effect(sound, const Duration(seconds: 26)).semitones, 5);
    }
    expect(
      player.effect(BoardSound.trace, const Duration(seconds: 26)).speed,
      1,
    );
  });

  test('011 distinguishes fresh Salt, Cups and the Wand sweep', () {
    final deal = ElementDeal(catalog.puzzles[10]);
    final player = CascadeSounds(11);
    for (final path in deal.level.suggestions) {
      expect(deal.play(path), isTrue);
    }
    for (final (step, sound) in [
      ('B3 C3', BoardSound.salt),
      ('C3 D3', BoardSound.trace),
      ('D1 E1 E3 D3 D1', BoardSound.shape),
    ]) {
      final path = step.split(' ').map(deal.size.parseCell).toList();
      final waves = player.stroke(deal, deal.inspect(path)!, Duration.zero);
      for (final wave in [waves.first, reducedWave(waves)]) {
        expect(wave.lead.sound, sound);
        expect(wave.detail?.sound, isNot(BoardSound.salt));
      }
      expect(deal.play(path), isTrue);
    }
  });

  test('the Lovers use one opening pluck and one Silver reply per chain', () {
    for (final phase in [142, 155]) {
      final deal = ElementDeal(catalog.puzzles[phase - 1]);
      final move = deal.inspect(deal.lesson!)!;
      final waves = CascadeSounds(phase).stroke(deal, move, Duration.zero);
      expect(
        waves.first.lead.sound,
        phase == 142 ? BoardSound.ceramic : BoardSound.attraction,
      );
      expect(waves.first.detail?.sound, BoardSound.silver);
      if (phase == 155) {
        final reverse = deal.inspect(move.path.reversed.toList())!;
        final other = CascadeSounds(phase).stroke(deal, reverse, Duration.zero);
        expect(other.first.lead.sound, BoardSound.attraction);
        expect(other.first.detail?.sound, BoardSound.silver);
        expect(other.first.lead.speed, waves.first.lead.speed);
      }
      expect(waves.skip(1).every((wave) => wave.detail == null), isTrue);
    }
  });

  for (final showSpread in [true, false]) {
    test('Lead only sounds on a fall or delivery with spread $showSpread', () {
      for (final puzzle in catalog.puzzles.where((p) => p.scene.isChariot)) {
        final deal = ElementDeal(puzzle);
        for (final text
            in (puzzle.elements.hasCompanion
                    ? companionReplays[puzzle.id]!.first
                    : elementReplays[puzzle.id]!['clear']!)
                .split(';')) {
          final path = text.split(' ').map(deal.size.parseCell).toList();
          final before = [
            for (final (i, tile) in deal.board.indexed)
              if (tile == ElementTile.lead) i,
          ];
          final leadRows = remainingLeadRows(deal);
          expect(deal.play(path, showSpread: showSpread), isTrue);
          final moved = before.any((i) => deal.board[i] != ElementTile.lead);
          expect(
            leadLanding(deal, leadRows),
            moved ? BoardSound.leadDrop : null,
            reason: '${puzzle.id} $text',
          );
        }
      }
    });
  }

  test('the guided moves keep their own material and power cues', () {
    for (final (phase, sound) in [
      (39, BoardSound.stamp),

      (82, BoardSound.press),
      (135, BoardSound.rite),

      (182, BoardSound.gold),
      (195, BoardSound.equalize),
      (202, BoardSound.flash),
      (229, BoardSound.cogwheel),
      (215, BoardSound.solitude),
      (222, BoardSound.antimony),
      (235, BoardSound.revolution),
      (242, BoardSound.zincArc),
      (249, BoardSound.elastic),
      (255, BoardSound.whirlwind),
    ]) {
      final deal = ElementDeal(catalog.puzzles[phase - 1]);
      final player = CascadeSounds(phase);
      final routes = deal.lesson == null
          ? deal.level.suggestions
          : [deal.lesson!];
      expect(routes, isNotEmpty);
      for (final path in routes) {
        final move = deal.inspect(path)!;
        final wave = reducedWave(player.stroke(deal, move, Duration.zero));
        if (path == routes.last) {
          expect(
            [wave.lead.sound, wave.detail?.sound],
            contains(sound),
            reason: 'Level $phase',
          );
          if (sound == BoardSound.equalize) expect(wave.detail, isNull);
        }
        expect(deal.play(path), isTrue);
      }
    }
  });

  test('Zinc accents the aligned wave ahead of Tin, never a lone piece', () {
    final deal = ElementDeal(catalog.puzzles[241]);
    final at = deal.size.parseCell;
    final player = CascadeSounds(242);
    deal.board[at('D4')] = ElementTile.tin;
    final move = deal.inspect(deal.lesson!)!;
    final arc = move.resolutions.indexWhere((wave) => wave.zincArcs.isNotEmpty);
    expect(arc, greaterThan(0));
    expect(move.resolutions[arc].targets, contains(at('D4')));
    final sounds = player.stroke(deal, move, Duration.zero);
    expect(sounds[arc].detail?.sound, BoardSound.zincArc);
    expect(reducedWave(sounds).detail?.sound, BoardSound.zincArc);
    deal.board[at('F4')] = ElementTile.cup;
    final single = deal.inspect(deal.lesson!)!;
    expect(single.resolutions.expand((wave) => wave.zincArcs), isEmpty);
    final quiet = player.stroke(deal, single, Duration.zero);
    expect(
      quiet.map((wave) => wave.detail?.sound),
      isNot(contains(BoardSound.zincArc)),
    );
  });

  test('a spreading vine makes no cutting sound', () {
    final deal = ElementDeal(
      catalog.puzzles.firstWhere(
        (p) =>
            p.elements.vines.isNotEmpty &&
            p.elements.guide.isEmpty &&
            !p.elements.hasCompanion,
      ),
    );
    final path = deal
        .options()
        .firstWhere(
          (s) =>
              s.kind == ElementMove.trace &&
              !s.firstImpact.any(deal.vines.contains),
        )
        .path;
    final move = deal.inspect(path)!;
    final waves = CascadeSounds(82).stroke(deal, move, Duration.zero);
    expect(waves.map((w) => w.detail?.sound), isNot(contains(BoardSound.root)));
    expect(reducedWave(waves).detail?.sound, isNot(BoardSound.root));
    expect(deal.play(path), isTrue);
    expect(deal.vines.length, deal.level.vines.length + 1);
  });

  test('directional hits distinguish blocks, reflections and breaks', () {
    final deal = ElementDeal(catalog.puzzles.first);
    deal.board.fillRange(0, deal.board.length, ElementTile.wand);
    final player = CascadeSounds(1);
    BoardSound? detail(List<int> path) => player
        .stroke(deal, deal.inspect(path)!, Duration.zero)
        .single
        .detail
        ?.sound;
    deal.board[1] = ElementTile.wand2;
    for (final (tile, sound) in [
      (ElementTile.shield, BoardSound.shield),
      (ElementTile.cogwheel, BoardSound.cogwheel),
      (ElementTile.mirror, BoardSound.reflect),
    ]) {
      deal.board[2] = tile;
      deal.facing[2] = 1;
      expect(detail([1]), BoardSound.block);
      deal.facing[2] = 3;
      expect(detail([1]), sound);
      expect(deal.board[2], tile);
    }
    deal.board[1] = ElementTile.wand;
    expect(detail([0, 1, 2]), BoardSound.shatter);
    expect(detail([0, 1]), isNull);
  });

  test('an untouched Ink pool turning with the board stays quiet', () {
    final deal = ElementDeal(catalog.puzzles.first);
    deal.board[0] = ElementTile.wheel;
    deal.stains.add(1);
    for (final path in [
      [0, 0],
      [0, 0, 0],
    ]) {
      final before = inkBeforeFall(deal, deal.inspect(path)!);
      final turn = BoardTurn(deal.size, clockwise: path.length == 2);
      expect(inkSound(before, {turn.cell(1)}), isNull);
      expect(inkSound(before, {turn.cell(1), turn.cell(2)}), BoardSound.ink);
      expect(inkSound(before, {turn.cell(2)}), BoardSound.wash);
    }
  });

  test('every single rank has a distinct pop in the same key', () {
    final deal = ElementDeal(catalog.puzzles.first);
    final pitches = <int>{};
    for (var rank = 2; rank <= 10; rank++) {
      deal.board[0] = ElementTile.wand.filledCard(rank);
      final wave = CascadeSounds(1)
          .stroke(deal, deal.inspect([0])!, Duration.zero)
          .single;
      expect(wave.lead.sound, BoardSound.card);
      pitches.add(wave.lead.semitones);
    }
    expect(pitches, hasLength(9));
  });

  test('wave sounds follow the resolved campaign moves and refills', () {
    final heard = <BoardSound>{};
    final moves = <ElementMove>{};
    for (final puzzle in catalog.puzzles) {
      final routes = puzzle.elements.hasCompanion
          ? companionReplays[puzzle.id]!
          : elementReplays[puzzle.id]!.entries
                .where((entry) => entry.key != 'loss')
                .map((entry) => entry.value);
      for (final route in routes.toSet()) {
        final player = CascadeSounds(int.parse(puzzle.id));
        final deal = ElementDeal(puzzle);
        for (final text in route.split(';')) {
          final path = text.split(' ').map(deal.size.parseCell).toList();
          final move = deal.inspect(path)!;
          moves.add(move.kind);
          final waves = player.stroke(deal, move, Duration.zero);
          if (move.isShape) {
            expect(
              waves.first.lead.sound,
              move.kind == ElementMove.diamond
                  ? BoardSound.diamond
                  : BoardSound.shape,
            );
          }
          expect(
            waves.length,
            move.resolutions.isEmpty ? 1 : move.resolutions.length,
          );
          expect(
            waves
                .where(
                  (wave) =>
                      wave.detail != null &&
                      wave.detail?.sound != BoardSound.bell,
                )
                .length,
            lessThanOrEqualTo(1),
          );
          for (final (index, wave) in waves.indexed) {
            if (move.resolutions.isNotEmpty) {
              final resolution = move.resolutions[index];
              final board = resolution.refillBefore?.board ?? deal.board;
              expect(
                wave.detail?.sound == BoardSound.bell,
                resolution.targets.any((i) => board[i] == ElementTile.bell),
              );
            }
            expect(wave.lead.layer, SoundLayer.lead);
            heard.add(wave.lead.sound);
            if (wave.detail case final detail?) {
              expect(detail.layer, SoundLayer.detail);
              expect(detail.sound, isNot(wave.lead.sound));
              heard.add(detail.sound);
            }
          }
          if (move.kind == ElementMove.advance) {
            expect(waves.first.lead.sound, BoardSound.advance);
            expect(waves.first.lead.speed, 1);
          }
          final compact = reducedWave(waves);
          expect(
            compact.detail,
            waves.map((w) => w.detail).nonNulls.firstOrNull,
          );
          final opening = waves.first.lead.sound;
          expect(
            compact.lead,
            opening == BoardSound.ceramic || opening == BoardSound.bubble
                ? waves.last.lead
                : waves.first.lead,
          );
          final leadRows = remainingLeadRows(deal);
          final ink = inkBeforeFall(deal, move);
          expect(deal.play(path, showSpread: true), isTrue, reason: puzzle.id);
          if (inkSound(ink, deal.stains) case final sound?) heard.add(sound);
          if (leadLanding(deal, leadRows) case final sound?) heard.add(sound);
          if (settlementSound(deal) case final sound?) heard.add(sound);
          if (deal.lastSpread case final spread?) {
            heard.add(player.spread(spread, Duration.zero)!.sound);
          }
        }
        expect(deal.won, isTrue, reason: puzzle.id);
      }
    }
    final legacy = ElementDeal(catalog.puzzles.first);
    legacy.board[0] = ElementTile.wand2;
    legacy.board[1] = ElementTile.frozenWand;
    final thaw = CascadeSounds(1)
        .stroke(legacy, legacy.inspect([0])!, Duration.zero);
    expect(thaw.first.detail?.sound, BoardSound.ice);
    heard.add(thaw.first.detail!.sound);
    final archive = ElementDeal(catalog.puzzles[55]);
    final book = archive.board.indexWhere((tile) => tile.pip);
    archive.board[book] = ElementTile.popessRow;
    final sweep = CascadeSounds(56)
        .stroke(archive, archive.inspect([book])!, Duration.zero);
    expect(sweep.first.lead.sound, BoardSound.sweepRow);
    heard.add(sweep.first.lead.sound);
    final blast = CascadeSounds(52).spread((
      board: archive.board,
      scrolls: {},
      halfOpenScrolls: {},
      falls: {},
      converted: {},
      flames: {},
      explosions: {book},
      ironHits: {},
    ), Duration.zero);
    expect(blast?.sound, BoardSound.explosion);
    heard.add(blast!.sound);
    final quarry = ElementDeal(
      catalog.savedDealPuzzle(catalog.puzzles[30], 15),
    );
    final column = quarry.size.parseCell('C1');
    quarry.board[column] = ElementTile.popessColumn;
    final hit = CascadeSounds(31)
        .stroke(quarry, quarry.inspect([column])!, Duration.zero);
    expect(hit.first.detail?.sound, BoardSound.stone);
    heard.add(hit.first.detail!.sound);
    expect(moves, containsAll(ElementMove.values));
    for (final animal in Companion.values) {
      final cues = CompanionSounds(animal, 2);
      heard.add(cues.advance(.45, arriving: true)!.sound);
      heard.add(cues.advance(1, arriving: true)!.sound);
    }
    expect(BoardSound.values.toSet().difference(heard), {
      BoardSound.charge,
      BoardSound.clear,
      BoardSound.fail,
      BoardSound.wheel,
      BoardSound.select,
      BoardSound.place,
      BoardSound.award,
      BoardSound.undo,
      BoardSound.miss,
      BoardSound.squareClose,
      BoardSound.diamondClose,
    });
  });

  test('phrases answer in both voices and land on the cue tonic', () {
    for (var phase = 1; phase <= catalog.puzzles.length; phase++) {
      final key = campaignMusic(phase)!.$2;
      final picker = CascadeSounds(phase);
      for (var length = 1; length <= 32; length++) {
        final notes = picker.phrase(length);
        expect(notes, hasLength(length));
        expect(notes.last.semitones, key.semitones[2]);
        expect(
          notes.last.sound,
          isIn([BoardSound.bubbleEnd, BoardSound.ceramicEnd]),
        );
        for (final note in notes.take(length - 1)) {
          expect(note.sound, isIn([BoardSound.ceramic, BoardSound.bubble]));
          expect(note.semitones, isIn(key.semitones));
        }
        if (length >= 2) {
          expect(
            notes.map((n) => n.sound.asset.split('-').first).toSet(),
            hasLength(2),
          );
        }
      }
    }
    final pope = CascadeSounds(140);
    expect(pope.phrase(8).map((n) => n.semitones), [-2, 0, 3, 0, -2, 3, 5, 3]);
    expect(pope.phrase(3).map((n) => n.semitones), [0, -2, 3]);
    expect(CascadeSounds(1).phrase(3).last.semitones, 5);
  });

  test('board phrases share the key of each chapter score', () {
    for (final (start, key) in [
      (181, CascadeKey.dm),
      (201, CascadeKey.em),
      (221, CascadeKey.g),
    ]) {
      for (var phase = start; phase < start + 20; phase++) {
        expect(campaignMusic(phase)!.$2, key, reason: 'Level $phase');
      }
    }
  });

  test('phrases follow key changes and reset when the loop wraps', () {
    for (final (phase, second, before, after) in [
      (35, 15, CascadeKey.e, CascadeKey.g),
      (56, 25, CascadeKey.em, CascadeKey.e),
      (61, 24, CascadeKey.gm, CascadeKey.g),
      (71, 25, CascadeKey.c, CascadeKey.g),
      (116, 13, CascadeKey.dm, CascadeKey.d),
      (156, 12, CascadeKey.dm, CascadeKey.f),
      (160, 12, CascadeKey.dm, CascadeKey.f),
      (256, 15, CascadeKey.dm, CascadeKey.d),
      (260, 15, CascadeKey.dm, CascadeKey.d),
    ]) {
      expect(campaignMusic(phase, Duration(seconds: second - 1))!.$2, before);
      expect(campaignMusic(phase, Duration(seconds: second))!.$2, after);
      expect(
        campaignMusic(phase, const Duration(seconds: 30)),
        campaignMusic(phase),
      );
    }
    expect(
      CascadeSounds(71).phrase(2, const Duration(seconds: 26)).last.semitones,
      5,
    );
  });

  for (final reduced in [false, true]) {
    testWidgets(
      'first cascade sounds follow the board with reduced motion $reduced',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final puzzle = catalog.puzzles[4];
        final deal = ElementDeal(puzzle);
        final sounds = <BoardNote>[];
        final lives = LifePool();
        addTearDown(lives.dispose);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: MediaQuery(
              data: MediaQueryData.fromView(tester.view)
                  .copyWith(disableAnimations: reduced),
              child: ElementPage(
                puzzle: puzzle,
                artwork: artwork,
                lives: lives,
                onClear: (_) {},
                onSound: sounds.add,
                helpProgress: HelpProgress(catalog: catalog, clearedCount: 4),
                catalog: catalog,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final board = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = board.width / puzzle.size.columns;
        Offset center(int i) =>
            board.topLeft +
            Offset(puzzle.size.columnOf(i) + .5, puzzle.size.rowOf(i) + .5) *
                pitch;
        while (deal.lesson != null) {
          final path = deal.lesson!;
          final action = deal.inspect(path)!;
          sounds.clear();
          final gesture = await tester.startGesture(center(path.first));
          for (final cell in path.skip(1)) {
            await gesture.moveTo(center(cell));
          }
          expect(sounds, isEmpty);
          await gesture.up();
          await tester.pumpAndSettle();
          if (action.cascades) {
            expect(
              sounds
                  .where((n) => n.layer == SoundLayer.lead)
                  .map((n) => n.sound),
              [if (!reduced) BoardSound.ceramic, BoardSound.bubbleEnd],
            );
            return;
          }
          expect(
            sounds.where((n) => n.layer == SoundLayer.lead).map((n) => n.sound),
            [
              action.kind == ElementMove.make
                  ? BoardSound.fill
                  : path.length == 1
                  ? BoardSound.card
                  : BoardSound.trace,
            ],
          );
          expect(deal.play(path), isTrue);
        }
        fail('Expected the guided cascade on 005');
      },
    );
  }

  test('volume midpoint attenuates both channels by about 10 dB', () {
    expect(sliderGain(0), 0);
    expect(sliderGain(50), closeTo(.316, .001));
    expect(sliderGain(100), 1);
    for (var level = 1; level <= 100; level++) {
      expect(sliderGain(level), greaterThan(sliderGain(level - 1)));
    }
  });

  testWidgets('sound sliders restore and save each volume independently', (
    tester,
  ) async {
    final saved = <AudioLevels>[];
    await tester.pumpWidget(
      TarotSquaredApp(
        initialCardEdition: CardEdition.engraved,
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
