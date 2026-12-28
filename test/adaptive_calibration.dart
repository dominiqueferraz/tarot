import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart'
    show Companion, ElementTile;
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_adapter.dart';
import 'blind_player.dart';
import 'calibration_profiles.dart';
import 'campaign_targets.dart';
import 'rank_opportunities.dart';

enum System { current, reactive, adaptive, personalised }

class History {
  History(this.system);
  final System system;
  int support = 0, changes = 0;
  final errors = <double>[];
  final skill = <Tile, double>{};
  bool get remembers =>
      system == System.adaptive || system == System.personalised;

  void record(
    double expected,
    int stars,
    Map<Tile, int> goals,
    Map<Tile, int> left, {
    Map<Tile, RankEvidence> evidence = const {},
  }) {
    if (!remembers) return;
    if (system == System.personalised) {
      for (final entry in goals.entries) {
        final key = entry.key;
        final fraction = (left[key] ?? 0) / entry.value;
        final signal = key.numbered
            ? evidence[key]?.difficulty
            : fraction > 0
            ? min(1.0, .5 + fraction)
            : stars == 3
            ? -.5
            : 0.0;
        if (signal == null) continue;
        skill[key] = (skill[key] ?? 0) * .65 + signal * .35;
      }
    }
    errors.add(expected - (stars == 0 ? 0 : 1));
    if (errors.length < 5) return;
    final gap = errors.reduce((a, b) => a + b);
    final step = gap >= 1
        ? 1
        : gap <= -1
        ? -1
        : -support.sign;
    final next = (support + step).clamp(-2, 2);
    if (next != support) changes++;
    support = next;
    errors.clear();
  }
}

class TrialDeal extends ElementDeal {
  TrialDeal(super.puzzle, this.history, this.retry);
  final History history;
  final int retry;
  int levelShift = 0,
      dry = 0,
      free = 0,
      easier = 0,
      harder = 0,
      assisted = 0,
      rescues = 0,
      tapsInChains = 0,
      builds = 0;
  bool changed = false;
  final evidence = <Tile, RankEvidence>{};
  int rankChecks = 0,
      unavailable = 0,
      buildable = 0,
      readyOnly = 0,
      taken = 0,
      deferred = 0,
      missed = 0,
      shortageTurns = 0;
  void assess(
    List<Opportunity> options,
    View view,
    List<int> path,
    Map<Tile, int> left,
    bool gained,
    bool build,
  ) {
    final formed = build ? path.length - 1 : 0;
    for (final o in options) {
      final state = evidence.putIfAbsent(o.goal, RankEvidence.new);
      final possible = o.buildable || o.ready;
      final advanced =
          formed == o.goal.rank || (left[o.goal] ?? 0) < view.goals[o.goal]!;
      final other = gained || build;
      rankChecks++;
      if (o.buildable) {
        buildable++;
      } else if (o.ready) {
        readyOnly++;
      } else {
        unavailable++;
      }
      if (possible) {
        if (advanced) {
          taken++;
        } else if (other) {
          deferred++;
        } else {
          missed++;
        }
      }
      state.record(
        possible: possible,
        advanced: advanced,
        otherProgress: other,
      );
    }
  }

  double weight(Tile key) => history.skill[key] ?? 0;

  int get persistentSupport => history.support;
  int get shortageThreshold => 2;

  void prepare(View view, List<int> path) {
    levelShift = 0;
    if (history.system == System.current || lesson != null) return;
    final build = path.length >= 3 && view.board[path.last].blankCard;
    final done =
        level.goals.entries.fold<double>(
          0,
          (sum, g) => sum + 1 - (view.goals[g.key.visibleTile] ?? 0) / g.value,
        ) /
        level.goals.length;
    final progress = moves / puzzle.limit;
    final stuck = !build && (dry >= 2 || progress - done > .12);
    final ahead = free >= 4 && done - progress > .25 && dry == 0;
    final immediate = stuck
        ? 1
        : ahead
        ? -1
        : 0;
    final persistent = history.remembers
        ? max(persistentSupport, retry == 2 ? 1 : -2)
        : 0;
    levelShift = (persistent + immediate).clamp(-2, 2);
  }

  @override
  ({double margin, int scoreless, int cooldown, double value}) get refillPace {
    final base = super.refillPace;
    final s = levelShift;
    if (s == 0) return base;
    return (
      margin: base.margin - .08 * s,
      scoreless: max(1, base.scoreless - s),
      cooldown: max(1, base.cooldown - s),
      value: max(.5, base.value - .6 * s),
    );
  }

  @override
  double refillNeed(ElementTile tile, int cell) =>
      super.refillNeed(tile, cell) * (1 + weight(tile.goalKey.visibleTile));

  void track(void Function() apply) {
    if (changed) {
      apply();
      return;
    }
    final before = List.of(board);
    apply();
    for (var i = 0; i < before.length; i++) {
      if (before[i] != board[i]) {
        changed = true;
        return;
      }
    }
  }

  @override
  bool rescueRefill(Set<int> incoming, ElementStroke previous) {
    final ok = super.rescueRefill(incoming, previous);
    if (ok) {
      changed = true;
      rescues++;
    }
    return ok;
  }

  @override
  void guideRefill(
    Set<int> incoming,
    ElementStroke previous, {
    required bool helpRefill,
    required bool practiceDiamonds,
  }) {
    if (!practiceDiamonds &&
        !helpRefill &&
        (levelShift == -2 || levelShift == -1 && moves.isEven)) {
      return;
    }
    track(
      () => super.guideRefill(
        incoming,
        previous,
        helpRefill: helpRefill,
        practiceDiamonds: practiceDiamonds,
      ),
    );
  }

  @override
  void supportNextMove(Set<int> incoming) {
    track(() => super.supportNextMove(incoming));
  }

  @override
  void supportCardTrace(Set<int> incoming) {
    final ranks = level.goals.keys
        .where((t) => t.numbered && (progress[t] ?? 0) < level.goals[t]!)
        .map((t) => t.visibleTile)
        .toList();
    final shortage =
        history.remembers &&
        ranks.any((r) => (evidence[r]?.drought ?? 0) >= shortageThreshold);
    if (shortage) shortageTurns++;
    final needsHelp = ranks.any((r) => weight(r) > .2);
    final fluent = ranks.isNotEmpty && ranks.every((r) => weight(r) < -.25);
    final shift =
        levelShift +
        (needsHelp
            ? 1
            : fluent
            ? -1
            : 0);
    if (!shortage &&
        (shift <= -2 && moves % 3 != 0 || shift == -1 && moves.isEven)) {
      return;
    }
    track(() => super.supportCardTrace(incoming));
  }

  void run(BlindPlayer player, {void Function(View)? onView}) {
    var showSuggestions = true;
    while (!finished) {
      final view = visible(this, null, const {}, showSuggestions);
      onView?.call(view);
      final options = opportunities(view);
      final rejected = <List<int>>[];
      changed = false;
      while (true) {
        final path = player.choose(
          view,
          escort: visibleEscort(this),
          magpie: animal == Companion.magpie,
          moth: animal == Companion.moth,
          squirrel: animal == Companion.squirrel,
          lion: animal == Companion.lion,
          rejected: rejected,
        );
        if (path == null || rejected.length >= 32) {
          throw StateError('Stalled ${puzzle.id} turn $moves');
        }
        prepare(view, path);
        final build = path.length >= 3 && view.board[path.last].blankCard;
        final tap = path.length == 1 && view.board[path.first].numbered;
        final cascade = tap && inspect(path)!.cascades;
        if (!play(path)) {
          rejected.add(path);
          continue;
        }
        final hint = view.hint;
        showSuggestions =
            showSuggestions &&
            hint != null &&
            hint.length == path.length &&
            path.indexed.every((e) => hint[e.$1] == e.$2);
        final left = remaining(this);
        player.observe(left);
        if (view.hint == null) {
          free++;
          if (levelShift > 0) easier++;
          if (levelShift < 0) harder++;
          if (changed) assisted++;
          if (cascade) tapsInChains++;
          if (build) builds++;
          final gained = view.goals.entries.any(
            (g) => (left[g.key] ?? 0) < g.value,
          );
          assess(options, view, path, left, gained, build);
          dry = gained || build ? 0 : dry + 1;
        }
        break;
      }
    }
  }
}

typedef Table = Map<String, List<int>>;
const fields =
    'first_wins,first_three,second_wins,third_wins,attempts,free_moves,assisted_moves,rescues,easier_moves,harder_moves,builds,chain_taps,changes,first_moves,first_rank_losses,rank_checks,unavailable,buildable,ready_only,taken,deferred,missed,shortage_turns';
Table simulate(
  int start,
  int end, {
  bool individual = false,
  bool adaptiveOnly = false,
}) {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final rows = <String, List<int>>{};
  for (var n = start; n < end; n++) {
    for (final persona in Persona.values) {
      for (final system
          in adaptiveOnly
              ? const [System.adaptive, System.personalised]
              : System.values) {
        final player = BlindPlayer(persona, n);
        final history = History(system);
        for (final (i, puzzle) in puzzles.indexed) {
          if (!persona.appliesTo(puzzle.id)) break;
          final interest = i >= 99 ? 50 : 25;
          final prefix = individual ? '$n,' : '';
          final key =
              '$prefix${puzzle.id},${puzzle.difficulty.name},${persona.name},${system.name}';
          final r = rows.putIfAbsent(key, () => List.filled(23, 0));
          for (var retry = 0; retry < 3; retry++) {
            player.beginDeal(
              n * 100000 + i * 10 + retry,
              interest: interest,
              retry: retry > 0,
            );
            final deal = TrialDeal(puzzle, history, retry)..run(player);
            if (retry == 0) {
              final old = history.changes;
              final left = remaining(deal);
              history.record(
                CampaignTarget.forPuzzle(puzzle).rate,
                deal.stars,
                visibleGoals(deal.level.goals),
                left,
                evidence: deal.evidence,
              );
              r[12] += history.changes - old;
              r[13] += deal.moves;
              if (left.keys.any((g) => g.numbered)) r[14]++;
              if (deal.won) r[0]++;
              if (deal.stars == 3) r[1]++;
            } else if (deal.won) {
              r[retry + 1]++;
            }
            r[4]++;
            r[5] += deal.free;
            r[6] += deal.assisted;
            r[7] += deal.rescues;
            r[8] += deal.easier;
            r[9] += deal.harder;
            r[10] += deal.builds;
            r[11] += deal.tapsInChains;
            final extra = [
              deal.rankChecks,
              deal.unavailable,
              deal.buildable,
              deal.readyOnly,
              deal.taken,
              deal.deferred,
              deal.missed,
              deal.shortageTurns,
            ];
            for (final (i, value) in extra.indexed) {
              r[15 + i] += value;
            }
            if (deal.won) break;
          }
        }
      }
    }
  }
  return rows;
}

Future<void> main(List<String> args) async {
  final count = int.parse(args.first);
  final individual = args.contains('--individual');
  if (count < 1) throw ArgumentError('Use at least one campaign per persona');
  final workers = min(count, max(1, Platform.numberOfProcessors - 4));
  final parts = await Future.wait([
    for (var j = 0; j < workers; j++)
      Isolate.run(
        () => simulate(
          j * count ~/ workers,
          (j + 1) * count ~/ workers,
          individual: individual,
          adaptiveOnly: args.contains('--adaptive-only'),
        ),
      ),
  ]);
  if (individual) {
    stdout.writeln('player,level,tier,persona,system,players,$fields');
    for (final part in parts) {
      for (final e in part.entries) {
        stdout.writeln('${e.key},1,${e.value.join(',')}');
      }
    }
    return;
  }
  stdout.writeln('level,tier,persona,system,players,$fields');
  for (final key in parts.first.keys) {
    final total = parts.first[key]!;
    for (final other in parts.skip(1)) {
      for (var i = 0; i < total.length; i++) {
        total[i] += other[key]![i];
      }
    }
    stdout.writeln('$key,$count,${total.join(',')}');
  }
}
