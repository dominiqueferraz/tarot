import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'adaptive_calibration.dart';
import 'blind_calibration.dart' show remaining;
import 'blind_player.dart';

enum Recovery {
  intact(0, 0),
  moderateFast(.45, 3),
  moderateSlow(.45, 10),
  severeFast(.9, 3),
  severeSlow(.9, 10);

  const Recovery(this.loss, this.duration);
  final double loss;
  final int duration;
  double rust(int offset) =>
      offset >= duration ? 0 : loss * (1 - offset / duration);
}

class ReturnWindow {
  ReturnWindow(this.days) : assert(days >= 0);
  final int days;
  int visits = 0, dominant = 0, relief = 0;
  bool get active => days >= 7 && visits < 5 && dominant < 2;
  bool get standardReturn => active && days >= 180;
  int adjust(int base, int turn) {
    if (!active) return base;
    if (standardReturn) {
      if (relief > 0) return relief;
      return dominant > 0 ? base.clamp(-1, 0) : 0;
    }
    final floor = switch (days) {
      >= 90 => 0,
      >= 30 => base < 0 ? base ~/ 2 : base,
      _ => turn % 4 == 3 ? base + 1 : base,
    };
    return max(base, floor + relief - dominant).clamp(-2, 2);
  }

  void finish(int stars, double shortfall) {
    if (!active) return;
    visits++;
    if (stars == 3) {
      dominant++;
      relief = 0;
    } else {
      dominant = 0;
      if (stars == 0 && shortfall >= .2) relief = 1;
      if (stars > 0) relief = 0;
    }
  }
}

class ReturnDeal extends TrialDeal {
  ReturnDeal(super.puzzle, super.history, super.retry, this.window);
  final ReturnWindow window;
  @override
  int get persistentSupport => window.adjust(history.support, free);
  @override
  int get shortageThreshold =>
      window.active && (!window.standardReturn || levelShift > 0) ? 1 : 2;
  @override
  void prepare(View view, List<int> path) {
    super.prepare(view, path);
    if (!window.active || view.hint != null) return;
    if (window.standardReturn && free == 0 && retry == 0) {
      levelShift = persistentSupport;
      return;
    }
    final building = path.length >= 3 && view.board[path.last].blankCard;
    final missedRank = evidence.entries.any(
      (e) =>
          view.goals.containsKey(e.key) &&
          e.value.missed > 0 &&
          e.value.used == 0,
    );
    if (!building && dry >= 1 && missedRank) levelShift = max(1, levelShift);
  }
}

History snapshot(History old) => History(System.adaptive)
  ..support = old.support
  ..errors.addAll(old.errors)
  ..changes = old.changes;

typedef Visit = ({
  int stars,
  int attempts,
  bool cleared,
  int missed,
  int taken,
  int moves,
  int helpers,
  int assisted,
  int reduced,
  int rankLoss,
});
Visit visit(
  PuzzleDefinition puzzle,
  int index,
  int seed,
  BlindPlayer player,
  History h,
  double rust, [
  ReturnWindow? window,
]) {
  int stars = 0,
      missed = 0,
      taken = 0,
      moves = 0,
      helpers = 0,
      assisted = 0,
      reduced = 0,
      rankLoss = 0;
  for (var retry = 0; retry < 3; retry++) {
    player.beginDeal(
      seed * 100000 + index * 10 + retry,
      interest: index >= 99 ? 50 : 25,
      rust: rust,
    );
    final d = window == null
        ? TrialDeal(puzzle, h, retry)
        : ReturnDeal(puzzle, h, retry, window);
    d.run(player);
    if (retry == 0) {
      stars = d.stars;
      final left = remaining(d);
      if (left.keys.any((g) => g.numbered)) rankLoss = 1;
      h.record(target(puzzle, index), stars, d.level.goals, left);
      final shortfall =
          d.level.goals.entries.fold<double>(
            0,
            (sum, e) => sum + (left[e.key] ?? 0) / e.value,
          ) /
          d.level.goals.length;
      window?.finish(stars, shortfall);
    }
    missed += d.missed;
    taken += d.taken;
    moves += d.free;
    helpers += d.assisted;
    assisted += d.easier;
    reduced += d.harder;
    if (d.won || retry == 2) {
      return (
        stars: stars,
        attempts: retry + 1,
        cleared: d.won,
        missed: missed,
        taken: taken,
        moves: moves,
        helpers: helpers,
        assisted: assisted,
        reduced: reduced,
        rankLoss: rankLoss,
      );
    }
  }
  throw StateError('Missing visit');
}

const breaks = [3, 14, 60, 120, 180, 240];
const starts = [45, 65, 100, 125];
const horizon = 10;
List<String> simulateReturns(int seed) {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final rows = <String>[];
  for (final persona in [
    Persona.average,
    Persona.experienced,
    Persona.expert,
  ]) {
    final history = History(System.adaptive);
    final player = BlindPlayer(persona, seed);
    for (var i = 0; i < starts.last + seed % 6; i++) {
      if (starts.contains(i + 1 - seed % 6)) {
        for (final recovery in Recovery.values) {
          for (final days in [0, ...breaks]) {
            final branch = snapshot(history);
            final bot = player.fork();
            final window = days == 0 ? null : ReturnWindow(days);
            for (var j = 0; j < horizon; j++) {
              final active = window?.active ?? false;
              final support =
                  window?.adjust(branch.support, 0) ?? branch.support;
              final outcome = visit(
                puzzles[i + j],
                i + j,
                seed,
                bot,
                branch,
                recovery.rust(j),
                window,
              );
              rows.add(
                [
                  seed,
                  persona.name,
                  i + 1,
                  recovery.name,
                  days,
                  j + 1,
                  puzzles[i + j].id,
                  history.support,
                  support,
                  active ? 1 : 0,
                  outcome.stars,
                  outcome.attempts,
                  outcome.cleared ? 1 : 0,
                  outcome.rankLoss,
                  outcome.missed,
                  outcome.taken,
                  outcome.moves,
                  outcome.helpers,
                  outcome.assisted,
                  outcome.reduced,
                  window?.dominant == 2 ? 1 : 0,
                ].join(','),
              );
            }
          }
        }
      }
      visit(puzzles[i], i, seed, player, history, 0);
    }
  }
  return rows;
}

Future<void> main(List<String> args) async {
  final count = int.parse(args.first);
  final firstSeed = args.length == 1 ? 0 : int.parse(args[1]);
  if (firstSeed < 0 || args.length > 2) {
    throw ArgumentError('Use a count and optional nonnegative starting seed');
  }
  if (count < 1) throw ArgumentError('At least one seed required');
  final workers = max(1, Platform.numberOfProcessors - 4);
  stdout.writeln(
    'seed,persona,start,recovery,days,visit,level,previous_support,opening_support,active,first_stars,attempts,cleared,rank_loss,missed,taken,free_moves,helpers,easier,harder,restored_by_wins',
  );
  for (var start = 0; start < count; start += workers) {
    final batch = await Future.wait([
      for (var i = start; i < min(count, start + workers); i++)
        Isolate.run(() => simulateReturns(firstSeed + i)),
    ]);
    for (final rows in batch) {
      stdout.writeln(rows.join('\n'));
    }
  }
}
