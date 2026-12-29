import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/diagnostics/playthrough_log.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import '../bin/playthrough_analysis.dart' as analysis;
import 'element_replays.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PuzzleCatalog catalog;
  late Directory scratch;
  late PlaythroughLog log;
  late String? savedDeal;

  setUpAll(() async {
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  PlaythroughLog newLog(String build) => PlaythroughLog(
    build: {'catalog': PuzzleCatalog.assetPath, 'buildNumber': build},
    directory: () async => Directory('${scratch.path}/logs'),
  );

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('tarot-playthrough-test-');
    savedDeal = null;
    log = newLog('test');
  });
  tearDown(() async {
    await log.pending;
    await scratch.delete(recursive: true);
  });

  Future<void> saveDeal(String? value) async => savedDeal = value;

  Future<List<dynamic>> export(PlaythroughLog log) async {
    final file = File('${scratch.path}/export.json');
    if (await log.writeExport(file) == 0) return [];
    final bundle = jsonDecode(await file.readAsString()) as Map;
    expect(bundle['schemaVersion'], 1);
    return bundle['attempts'] as List;
  }

  test(
    'reset drains pending attempts and starts a new export history',
    () async {
      Playthrough record(PlaythroughLog journal) => journal.begin(
        level: {'id': '001'},
        entry: 'start',
        state: {},
        checkpoint: 'start',
      );
      final older = newLog('old');
      record(older);
      await older.pending;
      final attempt = record(log);
      await log.clear();
      attempt.event('leave');
      expect(await export(log), isEmpty);
      final fresh = record(log);
      await log.pending;
      expect((await export(newLog('new'))).single['id'], fresh.id);
    },
  );

  void play(ActiveDeal active, String route) {
    final deal = active.elements;
    final path = route.split(' ').map(deal.size.parseCell).toList();
    final action = deal.inspect(path)!;
    final guided = deal.lesson != null && !deal.level.optionalGuide;
    expect(deal.play(path), isTrue, reason: route);
    active.move(path, kind: action.kind.name, guided: guided);
  }

  test(
    'offline replay checks the recorded board before reporting options',
    () async {
      final active = ActiveDeal(catalog.puzzles.first, saveDeal);
      await active.recordWith(
        log,
        resumed: false,
        locked: false,
        previouslyCleared: false,
      );
      active.reject([18, 19, 20], guideMismatch: false);
      play(active, 'A4 B4');
      final attempt = (await export(log)).single as Map<String, dynamic>;
      attempt['build']['catalogSha256'] = 'test';
      expect(
        analysis.replay(attempt, catalog, 'another')['status'],
        'catalogMismatch',
      );
      final report = analysis.replay(attempt, catalog, 'test');
      expect(report['status'], 'verified');
      expect(report['decisions'][0]['rejection'], 'extraOffSuitEnd');
      expect(report['decisions'][1]['before']['options'], 1);
      expect(report['decisions'][1]['guide'], 'required');
      final summary = analysis.summarize(attempt, null, report);
      expect(summary['moves'], 1);
      expect(summary['rejections']['extraOffSuitEnd'], 1);
      attempt['events'][1]['state']['board'][0] = 'changed';
      expect(analysis.replay(attempt, catalog, 'test')['status'], 'diverged');
    },
  );

  test('sessions, late timing and frame totals survive export without extra actions', () async {
    final active = ActiveDeal(catalog.puzzles.first, saveDeal);
    await active.recordWith(
      log,
      resumed: false,
      locked: false,
      previouslyCleared: false,
    );
    final metrics = active.metrics!;
    metrics.count('ignored', 'refill');
    metrics.frames([
      for (final duration in [9000, 20000, 60000])
        ui.FrameTiming(
          vsyncStart: 0,
          buildStart: 0,
          buildFinish: duration,
          rasterStart: duration,
          rasterFinish: duration + 3000,
          rasterFinishWallTime: duration + 3000,
        ),
    ]);
    final time = <String, Object>{'decisionMs': 740, 'inputUs': 90};
    active.reject([0], guideMismatch: false, timing: time);
    time['resolutionMs'] = 5;
    log.background();
    log.foreground();
    metrics.count('ignored', 'refill');
    final attempt = (await export(log)).single as Map<String, dynamic>;
    expect(attempt['events'], hasLength(1));
    expect(attempt['sessions'][0]['pausedAt'], isNotNull);
    expect(attempt['sessions'][1]['event'], 1);
    expect(attempt['observations']['ignored']['refill'], 2);
    expect(attempt['observations']['frames'], {
      'count': 3,
      'maxBuildUs': 60000,
      'maxRasterUs': 3000,
      'slow': 2,
      'stalls': 1,
    });
    final summary = analysis.summarize(attempt, null, {
      'status': 'catalogMismatch',
    });
    expect(summary['timings']['resolutionMs']['median'], 5);
    expect(summary.containsKey('passedOver'), isFalse);
  });

  test('013 records scroll goals and replays older exports', () async {
    final active = ActiveDeal(catalog.puzzles[12], saveDeal);
    await active.recordWith(
      log,
      resumed: false,
      locked: false,
      previouslyCleared: false,
    );
    play(active, 'C3 D3 E3 E4');
    play(active, 'F3 F4 E4');
    final attempt = (await export(log)).single as Map<String, dynamic>;
    expect(attempt['level']['goals']['scroll'], 3);
    expect(attempt['initial']['progress']['scroll'], 0);
    expect(attempt['events'].last['state']['progress']['scroll'], 1);
    attempt['build']['catalogSha256'] = 'current';
    expect(analysis.replay(attempt, catalog, 'current')['status'], 'verified');

    final previous = jsonDecode(
      jsonEncode(attempt).replaceAll('"scroll":', '"knot":'),
    );
    previous['build']['catalogSha256'] = 'previous';
    final source = await rootBundle.loadString(PuzzleCatalog.assetPath);
    final oldCatalog = PuzzleCatalog.parse(
      source
          .replaceAll('"scrolls":', '"knots":')
          .replaceAll('"scroll":', '"knot":'),
    );
    expect(
      analysis.replay(previous, catalog, 'current')['status'],
      'catalogMismatch',
    );
    expect(
      analysis.replay(previous, oldCatalog, 'previous')['status'],
      'verified',
    );
  });

  test('the export records the pace used for a deal', () async {
    final history = CampaignPace(saved: ['skilled', 'fast+', 'fast+']);
    final puzzle = catalog.puzzles[18];
    final expected = RefillPace.skilled.targets(puzzle);
    final active = ActiveDeal(
      puzzle,
      saveDeal,
      history: history,
      refillRandom: Random(73),
    );
    await active.recordWith(
      log,
      resumed: false,
      locked: false,
      previouslyCleared: false,
    );
    history.reset();
    final deal = active.elements;
    play(active, deal.options().first.path.map(deal.size.cellLabel).join(' '));
    final attempt = (await export(log)).single as Map<String, dynamic>;
    attempt['build']['catalogSha256'] = 'test';
    expect(analysis.replay(attempt, catalog, 'test')['status'], 'verified');
    final level = attempt['level'];
    expect(level['refillPace'], 'skilled');
    expect(level['practicedShapes'], isTrue);
    expect(level['legacyPace'], isFalse);
    expect(level['boardVersion'], PuzzleCatalog.boardVersion);
    expect(level['refillSeed'], deal.refillSeed);
    expect(level['moveLimit'], expected.limit);
    expect(level['par'], expected.par);
    expect(level['twoStarMoves'], expected.twoStarMoves);
    expect(level['goals'], {for (final goal in expected.elements.goals.entries) goal.key.name: goal.value});
  });

  test(
    'records automatically and keeps attempts across app launches',
    () async {
      expect(await export(log), isEmpty);
      final active = ActiveDeal(catalog.puzzles.first, saveDeal);
      await active.recordWith(
        log,
        resumed: false,
        locked: false,
        previouslyCleared: false,
      );
      final firstMove = elementReplays['001']!['clear']!.split(';').first;
      play(active, firstMove);
      active.leaveRecording();
      await log.pending;
      final reopened = newLog('test');
      for (var exportNumber = 0; exportNumber < 2; exportNumber++) {
        final attempts = await export(reopened);
        expect(attempts.single['outcome'], 'left');
        expect(attempts.single['events'].first['path'], ['A4', 'B4']);
      }
    },
  );

  test('joins a resumed deal, records a loss, retry win and replay', () async {
    final puzzle = catalog.puzzles.first;
    final active = ActiveDeal(puzzle, saveDeal);
    await active.recordWith(
      log,
      resumed: false,
      locked: false,
      previouslyCleared: false,
    );
    final routes = elementReplays['001']!;
    final loss = routes['loss']!.split(';');
    active.reject([0, 1], guideMismatch: false);
    play(active, loss.first);
    await active.pending;
    await log.pending;
    final nextLog = newLog('test');
    final resumed = ActiveDeal.restore(savedDeal!, catalog, 0, saveDeal)!;
    await resumed.recordWith(
      nextLog,
      resumed: true,
      locked: false,
      previouslyCleared: false,
    );
    for (final route in loss.skip(1)) {
      play(resumed, route);
    }
    expect(resumed.elements.won, isFalse);
    resumed.restart();
    for (final route in routes['clear']!.split(';')) {
      play(resumed, route);
    }
    expect(resumed.elements.won, isTrue);

    final replay = ActiveDeal(puzzle, saveDeal);
    await replay.recordWith(
      nextLog,
      resumed: false,
      locked: false,
      previouslyCleared: true,
    );
    replay.leaveRecording();
    final attempts = await export(nextLog);
    expect(attempts.map((attempt) => attempt['entry']), [
      'start',
      'retry',
      'replay',
    ]);
    expect(attempts.map((attempt) => attempt['outcome']), [
      'lost',
      'won',
      'left',
    ]);
    final first = attempts.first as Map;
    final events = first['events'] as List;
    expect(first.containsKey('checkpoint'), isFalse);
    expect(first['initial']['moves'], 0);
    expect(events.take(3).map((event) => event['type']), [
      'rejected',
      'move',
      'resume',
    ]);
    expect(events[1]['guided'], isTrue);
    expect(events[1]['state'], events[2]['state']);
    expect(events.last['state']['moves'], puzzle.limit);
    expect(
      attempts[1]['events'].last['state']['stars'],
      resumed.elements.stars,
    );
  });

  test(
    'captures partial resumes across builds and reserve placement',
    () async {
      final puzzle = catalog.puzzles.firstWhere((level) => level.id == '022');
      final reserve = ArcanaReserve(saved: ['0', '1', '0']);
      final active = ActiveDeal(puzzle, saveDeal);
      await active.recordWith(
        log,
        resumed: false,
        locked: false,
        previouslyCleared: false,
        reserve: reserve,
      );
      final deal = active.elements;
      final cell = deal.board.asMap().keys.firstWhere(deal.canPlaceArcana);
      expect(reserve.place(deal, cell, ElementTile.fool), isTrue);
      active.place(ElementTile.fool, cell);
      await active.pending;
      await log.pending;

      final rebuiltLog = newLog('new-build');
      final resumed = ActiveDeal.restore(savedDeal!, catalog, 21, saveDeal)!;
      await resumed.recordWith(
        rebuiltLog,
        resumed: true,
        locked: false,
        previouslyCleared: false,
        reserve: reserve,
      );
      final attempts = await export(rebuiltLog);
      final first = attempts.first['events'].single as Map;
      expect(first['type'], 'reserve');
      expect(first['cell'], puzzle.size.cellLabel(cell));
      expect(first['state']['reserve']['cards']['fool'], 0);
      expect(attempts.last['entry'], 'resume');
      expect(attempts.last['initial']['board'][cell], 'fool');
    },
  );
}
