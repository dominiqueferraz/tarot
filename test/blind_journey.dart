import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'calibration_profiles.dart';

class JourneyDeal {
  bool builtRequestedRank = false;
  int comboUnits = 0,
      otherUnits = 0,
      guided = 0,
      guidedCombos = 0,
      free = 0,
      combos = 0,
      big = 0,
      peak = 0,
      first = 0,
      multi = 0,
      productive = 0,
      dry = 0,
      longestDry = 0,
      choices = 0,
      scoreless = 0,
      stalled = 0,
      recoveries = 0,
      follow = 0,
      echoes = 0,
      reflections = 0;
  String firstGoal = '', lastAction = '';
  final noticed = <String>{}, unaided = <String>{};
  final actions = <String, int>{},
      triggers = <String, int>{},
      progress = <String, int>{};
  void record(
    View before,
    ElementStroke stroke,
    Map<Tile, int> after,
    Set<String> considered,
  ) {
    if (before.hint != null && !before.optional) {
      guided++;
      if (stroke.cascades) guidedCombos++;
      return;
    }
    free++;
    if (stroke.kind == ElementMove.make ||
        stroke.kind == ElementMove.crackFire) {
      builtRequestedRank |= before.goals.keys.any(
        (goal) => goal.numbered && goal.rank == stroke.path.length - 1,
      );
    }
    final action = gesture(before, stroke.path);
    if (before.hint == null) {
      noticed.addAll(considered);
      unaided.add(action);
    }
    actions[action] = (actions[action] ?? 0) + 1;
    if (considered.length >= 2) choices++;
    final advanced = before.goals.entries
        .where((e) => (after[e.key] ?? 0) < e.value)
        .toList();
    if (advanced.length >= 2) multi++;
    if (advanced.isEmpty) {
      scoreless++;
      stalled = max(stalled, scoreless);
    } else {
      if (scoreless >= 3) recoveries++;
      scoreless = 0;
      final points = advanced.fold(
        0,
        (sum, e) => sum + e.value - (after[e.key] ?? 0),
      );
      if (stroke.cascades) {
        comboUnits += points;
      } else {
        otherUnits += points;
      }
      progress[action] = (progress[action] ?? 0) + points;
      if (firstGoal.isEmpty) {
        firstGoal = (advanced.map((e) => e.key.name).toList()..sort()).join(
          '+',
        );
      }
    }
    if (stroke.cascades) {
      combos++;
      if (first == 0) first = free;
      if (advanced.isNotEmpty) productive++;
      if (stroke.resolutions.length >= 3) big++;
      peak = max(peak, stroke.resolutions.length);
      triggers[action] = (triggers[action] ?? 0) + 1;
      if (lastAction == 'fill' || lastAction == 'stamp') follow++;
      dry = 0;
    } else {
      dry++;
      longestDry = max(longestDry, dry);
    }
    if (stroke.resolutions.any((w) => w.echoOrigin != null)) echoes++;
    if (stroke.resolutions.any((w) => w.reflections.isNotEmpty)) reflections++;
    lastAction = action;
  }

  String counts(Map<String, int> m) =>
      m.entries.map((e) => '${e.key}=${e.value}').join(' ');
  String row(int seed, Persona persona, PuzzleDefinition p, Result result) => [
    seed,
    persona.name,
    p.id,
    p.difficulty.name,
    '${p.size.columns}x${p.size.rows}',
    p.limit,
    result.stars,
    result.moves,
    result.rejected,
    guided,
    guidedCombos,
    free,
    combos,
    big,
    peak,
    first,
    productive,
    longestDry,
    multi,
    choices,
    stalled,
    recoveries,
    follow,
    echoes,
    reflections,
    firstGoal,
    counts(actions),
    counts(triggers),
    counts(progress),
    comboUnits,
    otherUnits,
    builtRequestedRank ? 1 : 0,
    noticed.join(' '),
    unaided.join(' '),
    result.left.keys.where((t) => t.numbered).map((t) => t.name).join(" "),
  ].join(',');
}

String journey(int n, {required bool varySeeds}) {
  final seed = n.isEven ? n ~/ 2 : 10000 + n ~/ 2;
  final output = StringBuffer();
  for (final persona in Persona.values) {
    final player = BlindPlayer(persona, seed);
    final draws = Random(seed ^ 0x5eed);
    for (final p in catalog.puzzles) {
      if (!persona.appliesTo(p.id)) break;
      player.beginDeal(varySeeds ? draws.nextInt(1 << 31) : seed);
      final deal = JourneyDeal();
      final result = playBlind(p, player, onTurn: deal.record);
      output.writeln(deal.row(seed, persona, p, result));
    }
  }
  return output.toString();
}

final catalog = PuzzleCatalog.parse(
  File(PuzzleCatalog.assetPath).readAsStringSync(),
);
Future<void> main(List<String> args) async {
  final varySeeds = args.length == 2 && args.last == '--vary-seeds';
  if (args.length != 1 && !varySeeds) {
    throw ArgumentError('Expected COUNT [--vary-seeds]');
  }
  final count = int.parse(args.first);
  if (count < 2 || count.isOdd || count > 512) {
    throw ArgumentError('Use an even count from 2 to 512');
  }
  final workers = min(count, max(1, Platform.numberOfProcessors - 4));
  stdout.writeln(
    'seed,persona,level,tier,size,limit,stars,moves,rejected,guided,guidedCombos,free,combos,big,peak,first,productive,longestDry,multi,choices,stalled,recoveries,follow,echoes,reflections,firstGoal,actions,triggers,progress,comboUnits,otherUnits,builtRequestedRank,noticed,unaided,missingRanks',
  );
  for (int start = 0; start < count; start += workers) {
    final rows = await Future.wait([
      for (int i = start; i < min(count, start + workers); i++)
        Isolate.run(() => journey(i, varySeeds: varySeeds)),
    ]);
    for (final row in rows) {
      stdout.write(row);
    }
  }
}
