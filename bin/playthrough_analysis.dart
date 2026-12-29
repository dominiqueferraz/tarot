import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';

import '../test/saved_puzzles.dart';
import '../test/replay_deal.dart';

import 'package:tarot_squared/fool/puzzle_definition.dart';

typedef Json = Map<String, dynamic>;

void count(Json counts, String key, [int amount = 1]) {
  counts[key] = (counts[key] ?? 0) + amount;
}

Object? _recordedGoal(Json values, ElementTile goal) =>
    values[goal.name] ?? (goal == ElementTile.scroll ? values['knot'] : null);

bool matches(ElementDeal deal, Json state) {
  final board = state['board'] as List;
  if (deal.moves != state['moves'] || deal.board.length != board.length) {
    return false;
  }
  final facing = state['facing'] as Map? ?? const {};
  if ((state['quarterTurns'] ?? 0) != deal.quarterTurns ||
      facing.length != deal.facing.length ||
      deal.facing.entries.any(
        (e) => facing[deal.size.cellLabel(e.key)] != e.value,
      )) {
    return false;
  }
  if (deal.quarterTurns != 0 &&
      (state['columns'] != deal.size.columns ||
          state['rows'] != deal.size.rows ||
          state['masked']?.length != deal.masked.length ||
          !deal.masked.every(
            (i) => state['masked'].contains(deal.size.cellLabel(i)),
          ))) {
    return false;
  }
  for (final (i, tile) in deal.board.indexed) {
    if (board[i] != tile.name ||
        (state['walls'][deal.size.cellLabel(i)] ?? 0) !=
            deal.wallStrengthAt(i)) {
      return false;
    }
  }
  for (final key in deal.level.goals.keys) {
    if (_recordedGoal(state['progress'], key) != (deal.progress[key] ?? 0)) {
      return false;
    }
  }
  final animal = deal.animal;
  if (animal != null &&
      state[animal.name] !=
          (deal.animalCell == null
              ? null
              : deal.size.cellLabel(deal.animalCell!))) {
    return false;
  }
  return deal.arrivals == state['arrivals'] &&
      deal.presses.length == state['presses'].length &&
      deal.presses.every(
        (i) => state['presses'].contains(deal.size.cellLabel(i)),
      );
}

bool combo(ElementStroke stroke) =>
    stroke.cascades &&
    stroke.resolutions.skip(1).any((wave) => wave.origin != null);

Json choices(ElementDeal deal) {
  final kinds = <String, int>{};
  var total = 0, advancing = 0, best = 0, combos = 0, fromRefill = 0;
  final incoming = {
    for (final fall in deal.fallRows.entries)
      if (fall.value > deal.size.rowOf(fall.key)) fall.key,
  };
  final powers = <String>{};
  for (final action in deal.options(followOptionalGuide: false)) {
    total++;
    final gain = deal.gains(action);
    if (gain > 0) {
      advancing++;
      if (action.path.any(incoming.contains)) fromRefill++;
    }
    if (power(deal, action) case final card?) powers.add(card);
    if (action.resolutions.any((wave) => wave.echoOrigin != null)) {
      powers.add('pope');
    }
    if (gain > best) best = gain;
    if (combo(action)) combos++;
    final name = action.kind == ElementMove.rectangle && square(deal, action)
        ? 'square'
        : action.kind.name;
    kinds[name] = (kinds[name] ?? 0) + 1;
  }
  return {
    'options': total,
    'scoring': advancing,
    'bestGain': best,
    'combos': combos,
    'byKind': kinds,
    'incoming': incoming.length,
    'scoringWithIncoming': fromRefill,
    if (powers.isNotEmpty) 'powers': powers.toList(),
  };
}

String? power(ElementDeal deal, ElementStroke action) => switch (action.kind) {
  ElementMove.attract => 'lovers',
  ElementMove.renew ||
  ElementMove.transmute ||
  ElementMove.sweep ||
  ElementMove.grow ||
  ElementMove.revolution ||
  ElementMove.order => deal.board[action.path.first].name,
  _ => null,
};

bool square(ElementDeal deal, ElementStroke stroke) {
  final corners = deal.size.rectangleCorners(stroke.path)!;
  final a = corners.first, b = corners[2];
  return (deal.size.columnOf(a) - deal.size.columnOf(b)).abs() ==
      (deal.size.rowOf(a) - deal.size.rowOf(b)).abs();
}

String reason(ElementDeal deal, List<int> path, ElementStroke? action) {
  if (action != null) return 'guideMismatch';
  if (path.length == 1) return 'singleCell';
  bool legal(List<int> route) {
    final a = deal.inspect(route);
    return a != null && deal.followsLesson(a);
  }

  if (path.first == path.last) return 'invalidOutline';
  final tiles = path.map((i) => deal.board[i]).toList();
  if (path.length > 2 && legal(path.sublist(0, path.length - 1))) {
    if (tiles.first.pip && tiles.last.pip && tiles.first != tiles.last) {
      return 'extraOffSuitEnd';
    }
    return 'extraEnd';
  }
  if (path.length > 2 && legal(path.sublist(1))) return 'extraStart';
  if (tiles.last.blankCard) return 'invalidFill';
  if (tiles.first.pip && tiles.any((t) => t.pip && t != tiles.first)) {
    return 'mixedSuits';
  }
  return 'invalidRoute';
}

Json replay(Json attempt, PuzzleCatalog catalog, String hash) {
  final level = attempt['level'] as Json;
  if (attempt['build']['catalogSha256'] != hash) {
    return {'status': 'catalogMismatch'};
  }
  if (attempt['initial']['moves'] != 0) return {'status': 'partialStart'};
  if (level['boardVersion'] == null || level['refillPace'] == null) {
    return {'status': 'missingRules'};
  }
  final puzzle = catalog.puzzles.firstWhere((p) => p.id == level['id']);
  final pace = RefillPace.values.byName(level['refillPace']);
  final legacyPace = level['legacyPace'] as bool? ?? true;
  final PuzzleDefinition saved;
  try {
    saved = catalog.savedDealPuzzle(puzzle, level['boardVersion']);
  } on FormatException {
    return {'status': 'missingRules'};
  }
  final board = pace.targets(saved, legacy: legacyPace);
  if (board.limit != level['moveLimit'] ||
      board.elements.goals.entries.any(
        (g) => _recordedGoal(level['goals'], g.key) != g.value,
      )) {
    return {'status': 'targetMismatch'};
  }
  final deal = ReplayDeal(
    board,
    pace: pace,
    refillSeed: level['refillSeed'],
    legacyPace: legacyPace,
    practicedShapes: level['practicedShapes'] as bool? ?? false,
    adaptiveRecovery: level['boardVersion'] > 29,
    legacyRotation: level['boardVersion'] < 88,
    legacyIntervals: level['boardVersion'] < 89,
    legacySupply: level['boardVersion'] < 95,
    legacyGilding: level['boardVersion'] <= 90,
    fixedScrolls: level['boardVersion'] <= 93,
  );
  if (!matches(deal, attempt['initial'])) return {'status': 'openingMismatch'};
  final rows = <Json>[];
  final later = <String, int>{};
  Json? available;
  for (final (index, event) in (attempt['events'] as List).indexed) {
    final type = event['type'];
    Json mismatch() => {'status': 'diverged', 'event': index};
    if (type == 'reserve') {
      final cell = deal.size.parseCell(event['cell']);
      if (!deal.canPlaceArcana(cell)) return mismatch();
      deal.board[cell] = ElementTile.values.byName(event['card']);
      available = null;
    }
    if (type == 'move' || type == 'rejected') {
      final path = (event['path'] as List)
          .cast<String>()
          .map(deal.size.parseCell)
          .toList();
      final action = deal.inspect(path);
      if (type == 'rejected') {
        if (action != null && deal.followsLesson(action)) return mismatch();
        rows.add({'event': index, 'rejection': reason(deal, path, action)});
        continue;
      }
      if (action == null ||
          action.kind.name != event['kind'] ||
          !deal.followsLesson(action)) {
        return mismatch();
      }
      final before = available ?? choices(deal);
      final free = deal.lesson == null || deal.level.optionalGuide;
      final byKind = before['byKind'] as Map;
      final Map<ElementTile, int>? first = action.cascades
          ? action.resolutions[1].refillBefore?.progress
          : null;
      final armed = combo(action);
      final wasSquare =
          action.kind == ElementMove.rectangle && square(deal, action);
      final used = power(deal, action);
      final lesson = deal.tutorialStep;
      final guide = lesson == null
          ? null
          : free
          ? 'optional'
          : 'required';
      final beforeProgress = Map.of(deal.progress);
      if (!deal.play(path)) return mismatch();
      if (first != null) {
        for (final g in deal.level.goals.entries) {
          final extra =
              min<int>(g.value, deal.progress[g.key] ?? 0) -
              min<int>(g.value, first[g.key] ?? 0);
          if (extra > 0) later[g.key.name] = (later[g.key.name] ?? 0) + extra;
        }
      }
      available = deal.finished ? null : choices(deal);
      rows.add({
        'event': index,
        'before': before,
        if (free)
          'passedOver': [
            if ((byKind['square'] ?? 0) > 0 && !wasSquare) 'square',
            if ((byKind['rectangle'] ?? 0) > 0 &&
                (action.kind != ElementMove.rectangle || wasSquare))
              'rectangle',
            if ((byKind['diamond'] ?? 0) > 0 &&
                action.kind != ElementMove.diamond)
              'diamond',
            if (before['combos'] > 0 && !armed) 'combo',
          ],
        if (available != null) 'afterScoring': available['scoring'],
        if (available != null) 'afterOptions': available['options'],
        if (available != null)
          'afterScoringWithIncoming': available['scoringWithIncoming'],
        if (armed) 'combo': true,
        'power': ?used,
        if (action.resolutions.any((wave) => wave.echoOrigin != null))
          'echo': true,
        'guide': ?guide,
        if (guide != null)
          'followedGuide': jsonEncode(lesson) == jsonEncode(path),
        if (first != null)
          'laterWaveGain': {
            for (final g in deal.level.goals.entries)
              g.key.name:
                  min<int>(g.value, deal.progress[g.key] ?? 0) -
                  min<int>(g.value, first[g.key] ?? 0),
          },
        'gain': {
          for (final g in deal.level.goals.entries)
            g.key.name:
                min<int>(g.value, deal.progress[g.key] ?? 0) -
                min<int>(g.value, beforeProgress[g.key] ?? 0),
        },
      });
    }
    if (event['state'] != null && !matches(deal, event['state'])) {
      return mismatch();
    }
  }
  return {'status': 'verified', 'laterWaveGain': later, 'decisions': rows};
}

List<Json> moves(Json attempt) => (attempt['events'] as List)
    .cast<Json>()
    .where((e) => e['type'] == 'move')
    .toList();

Json summarize(Json a, Json? previous, Json engine) {
  final level = a['level'] as Json;
  final goals = level['goals'] as Json;
  final initial = a['initial'] as Json;
  final companion = Companion.values
      .map((c) => c.name)
      .where(initial.containsKey)
      .firstOrNull;
  var state = initial;
  final advancing = <String, int>{},
      placements = <String, int>{},
      awards = <String, int>{};
  final types = <String, int>{};
  final played = moves(a);
  final opportunities = <String, int>{};
  final haptics = <String, int>{},
      cancellations = <String, int>{},
      used = <String, int>{},
      ignored = <String, int>{},
      rejects = <String, int>{};
  var dryRefills = 0, scoringRefills = 0;
  var drought = 0, longest = 0;
  final timings = <String, List<int>>{};
  for (final e in a['events']) {
    final next = (e['state'] as Json?) ?? state;
    if (e['type'] == 'reserve') count(placements, e['card']);
    if (e['timing']?['haptic'] case final String result) count(haptics, result);
    if (e['type'] == 'cancelled') count(cancellations, e['reason']);
    for (final key in ['decisionMs', 'inputUs', 'resolutionMs']) {
      if (e['timing']?[key] case final int value) {
        (timings[key] ??= []).add(value);
      }
    }
    if (e['type'] == 'move') {
      count(types, e['kind']);
      var advanced = false;
      for (final key in goals.keys) {
        final before = state['progress'][key] as int;
        if (before < goals[key] && next['progress'][key] > before) {
          count(advancing, key);
          advanced = true;
        }
      }
      if (advanced ||
          e['guided'] == true ||
          companion != null &&
              state.containsKey(companion) &&
              !next.containsKey(companion)) {
        drought = 0;
      } else {
        drought++;
      }
      longest = max(longest, drought);
      final stock = state['reserve']?['cards'] as Json?;
      if (stock != null) {
        for (final card in stock.keys) {
          final gain =
              (next['reserve']['cards'][card] as int) - (stock[card] as int);
          if (gain > 0) count(awards, card, gain);
        }
      }
    }
    state = next;
  }
  for (final row in engine['decisions'] ?? []) {
    if (row['rejection'] case final String why) count(rejects, why);
    if (row['power'] case final String card) count(used, card);
    if (row['echo'] == true) count(used, 'pope');
    if (row['afterScoring'] == 0) dryRefills++;
    if ((row['afterScoringWithIncoming'] ?? 0) > 0) scoringRefills++;
    for (final card in row['before']?['powers'] ?? []) {
      if (row['power'] != card &&
          row['passedOver'] != null &&
          !(card == 'pope' && row['echo'] == true)) {
        count(ignored, card);
      }
    }
    for (final choice in row['passedOver'] ?? []) {
      count(opportunities, choice);
    }
  }
  final prior = previous == null ? null : moves(previous);
  var common = 0;
  if (prior != null) {
    while (common < min(prior.length, played.length) &&
        jsonEncode(prior[common]['path']) ==
            jsonEncode(played[common]['path'])) {
      common++;
    }
  }
  final later = engine['laterWaveGain'];
  return {
    'id': a['id'],
    'build': a['build'],
    'level': level['id'],
    'startedAt': a['startedAt'],
    'outcome': a['outcome'],
    'entry': a['entry'],
    'moves': played.length,
    'par': level['par'],
    'moveLimit': level['moveLimit'],
    'kinds': types,
    'movesLeft': level['moveLimit'] - state['moves'],
    'previouslyCleared': level['previouslyCleared'],
    'pace': level['refillPace'],
    'stars': state['stars'],
    if (haptics.isNotEmpty) 'moveHaptics': haptics,
    if (cancellations.isNotEmpty) 'cancellations': cancellations,
    if (later != null) ...{
      'rejections': rejects,
      'powerUses': used,
      'powersPassedOver': ignored,
      'noScoringOptionAfter': dryRefills,
      'scoringOptionWithIncomingAfter': scoringRefills,
    },
    'longestDrought': longest,
    'objectives': {
      for (final key in goals.keys)
        key: {
          'target': goals[key],
          'remaining': max(
            0,
            (goals[key] as int) - (state['progress'][key] as int),
          ),
          'advancedMoves': advancing[key] ?? 0,
          if (played.isNotEmpty)
            'advancingShare': (advancing[key] ?? 0) / played.length,
          'gain':
              min(goals[key] as int, state['progress'][key] as int) -
              min(goals[key] as int, initial['progress'][key] as int),
          if (later != null) 'laterWaves': later[key] ?? 0,
        },
    },
    if (companion != null) 'companionAway': state.containsKey(companion),
    if (previous != null)
      'previous': {
        'id': previous['id'],
        'outcome': previous['outcome'],
        'matchingOpeningMoves': common,
        'sameRefillSeed':
            level['refillSeed'] == previous['level']['refillSeed'],
        'sameTargets':
            level['moveLimit'] == previous['level']['moveLimit'] &&
            jsonEncode(goals) == jsonEncode(previous['level']['goals']),
        'sameOpening':
            jsonEncode(initial['board']) ==
            jsonEncode(previous['initial']['board']),
      },
    if (state['reserve'] != null)
      'reserve': {
        'placed': placements,
        'gained': awards,
        'remaining': state['reserve']['cards'],
      },
    if (later != null) 'passedOver': opportunities,
    'observations': ?a['observations'],
    if (timings.isNotEmpty)
      'timings': {
        for (final item in timings.entries) item.key: stats(item.value),
      },
    'sessions': ?a['sessions'],
    'replay': engine,
  };
}

Json stats(List<int> values) {
  values.sort();
  return {
    'n': values.length,
    'median':
        (values[(values.length - 1) ~/ 2] + values[values.length ~/ 2]) / 2,
    'max': values.last,
  };
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: bin/playthrough-analysis export.json [...]');
    exitCode = 64;
    return;
  }
  final source = File.fromUri(
    Platform.script.resolve('../${PuzzleCatalog.assetPath}'),
  ).readAsBytesSync();
  final catalog = replayCatalog(
    utf8.decode(source),
    overrides: jsonDecode(
      File.fromUri(Platform.script.resolve('../test/fixtures/saved_deals.json'))
          .readAsStringSync(),
    ),
  );
  final hash = sha256.convert(source).toString();
  final attempts = <String, Json>{};
  for (final name in args) {
    final payload = jsonDecode(File(name).readAsStringSync());
    if (payload['schemaVersion'] != 1) {
      throw FormatException('Unsupported export: $name');
    }
    for (final a in payload['attempts']) {
      final prior = attempts[a['id']];
      if (prior == null || prior['events'].length <= a['events'].length) {
        attempts[a['id']] = a;
      }
    }
  }
  final latest = <String, Json>{};
  final ordered = attempts.values.toList()
    ..sort((a, b) => a['startedAt'].compareTo(b['startedAt']));
  for (final (i, a) in ordered.indexed) {
    final key = jsonEncode([a['build'], a['level']['id']]);
    final engine = replay(a, catalog, hash);
    final report = summarize(a, latest[key], engine);
    if (i + 1 < ordered.length) {
      final next = ordered[i + 1];
      report['nextAttempt'] = {
        'id': next['id'],
        'level': next['level']['id'],
        'entry': next['entry'],
        if (a['sessions']?.isNotEmpty == true &&
            next['sessions']?.isNotEmpty == true)
          'newSession':
              a['sessions'].last['start'] != next['sessions'].first['start'],
      };
    }
    stdout.writeln(jsonEncode(report));
    latest[key] = a;
  }
}
