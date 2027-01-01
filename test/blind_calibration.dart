import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_adapter.dart';
import 'blind_metrics.dart';
import 'blind_player.dart';
import 'calibration_profiles.dart';
import 'campaign_targets.dart';
import 'mechanic_usage.dart';

export 'blind_adapter.dart';

PuzzleCatalog calibrationCatalog(String source) =>
    PuzzleCatalog.parse(source)..validateGoalQuantities();

const calibrationStyle = SearchStyle.personal;

BlindPlayer calibrationPlayer(
  Persona persona,
  int seed, {
  int interest = 0,
  bool delayedLearning = false,
  SearchStyle style = calibrationStyle,
}) => BlindPlayer(
  persona,
  seed,
  interest: interest,
  immediateTrumps: true,
  style: style,
  delayedLearning: delayedLearning,
);

typedef Result = ({
  PuzzleDefinition puzzle,
  bool away,
  bool takenOver,
  Choices choices,
  int stars,
  int moves,
  int rejected,
  int freeMoves,
  int independentMoves,
  bool passedScore,
  int? turnsToProgress,
  Map<Tile, int> left,
});
typedef TurnObserver = void Function(
  View before,
  ElementStroke stroke,
  Map<Tile, int> after,
  Set<String> considered,
);
Result playBlind(
  PuzzleDefinition puzzle,
  BlindPlayer player, {
  CampaignPace? history,
  TurnObserver? onTurn,
  MechanicUsage? usage,
  bool countSuggestedMoves = true,
  bool allowOptionalPowers = false,
  bool recordChoices = true,
  bool measureRecovery = false,
  int? refillSeed,
  int? decisionSeed,
  ElementDeal? startingDeal,
}) {
  final d =
      startingDeal ??
      CampaignLaunch(puzzle, history).start(refillSeed: refillSeed);
  final choices = Choices();
  var left = remaining(d);
  var misses = 0;
  var independentMoves = 0;
  int? passedAt, turnsToProgress;
  bool scores(List<int> path) {
    final stroke = d.inspect(path);
    return stroke != null && d.followsLesson(stroke) && d.gains(stroke) > 0;
  }

  var showSuggestions =
      (d.facing.isNotEmpty ||
          d.level.practiceFool ||
          d.puzzle.id == '011' ||
          d.puzzle.id == '021' ||
          d.teachesScroll) &&
      d.level.suggestions.isNotEmpty;
  while (!d.finished) {
    final view = visible(d, left, const {}, showSuggestions);
    final rejected = <List<int>>[];
    while (true) {
      final free = view.hint == null || view.optional;
      final watch = measureRecovery && free && passedAt == null;
      final paths = onTurn != null || watch ? <List<int>>[] : null;
      final path = player.choose(
        view,
        allowOptionalPowers: allowOptionalPowers,
        escorts: visibleEscorts(d),
        magpie: d.animal == Companion.magpie,
        moth: d.animal == Companion.moth,
        squirrel: d.animal == Companion.squirrel,
        lion: d.animal == Companion.lion,
        rejected: rejected,
        considered: paths,
      );
      if (path == null || rejected.length >= 32) {
        final options = d.options(followOptionalGuide: false).toList();
        final independent = options.where((t) => !d.usesOptionalPower(t));
        final rites = rejected.where((p) => triggersOptionalRite(d, p));
        throw StateError(
          'Stalled at ${puzzle.id} turn ${d.moves}, ${player.persona.name} '
          '${player.style.name}, decision seed $decisionSeed, '
          'refill seed ${d.refillSeed}, pace ${d.pace.name}, '
          '${rejected.length} rejected (${rites.length} optional Rite), '
          '${independent.length} independent of ${options.length} '
          'options at trace depth 4',
        );
      }
      if (!player.immediateTrumps &&
          !allowOptionalPowers &&
          triggersOptionalRite(d, path)) {
        rejected.add(path);
        continue;
      }
      final track =
          usage != null &&
          (view.hint == null || countSuggestedMoves && view.optional);
      final stroke = onTurn == null && !track ? null : d.inspect(path);
      final ink = track && d.stains.isNotEmpty ? {...d.stains} : const <int>{};
      final delivered = track ? d.progress[ElementTile.lead] ?? 0 : 0;
      if (track && stroke != null && d.followsLesson(stroke)) {
        usage.before(d, stroke);
      }
      final passed =
          watch && paths!.length > 1 && !scores(path) && paths.any(scores);
      if (d.play(path)) {
        final followed = followsHint(view, path);
        if (!followed) independentMoves++;
        if (showSuggestions) {
          showSuggestions =
              d.teachesScroll && d.moves == 1 && d.halfOpenScrolls.isNotEmpty ||
              followed;
        }
        if (track) usage.after(d, ink, delivered);
        left = remaining(d);
        player.accepted(view, path, left, followed: followed);
        if (passedAt != null &&
            turnsToProgress == null &&
            view.goals.entries.any((g) => (left[g.key] ?? 0) < g.value)) {
          turnsToProgress = d.moves - passedAt;
        }
        if (passed) passedAt = d.moves;
        if (onTurn != null) {
          onTurn(view, stroke!, left, {
            for (final p in paths!) gesture(view, p),
          });
        }
        if (recordChoices) choices.record(view, path);
        break;
      }
      rejected.add(path);
      misses++;
    }
    player.observe(left);
  }
  player.finishAttempt(won: d.won, remaining: left);
  history?.recordDeal(d);
  return (
    puzzle: d.puzzle,
    away: d.animalCell != null,
    takenOver: d.takenOver,
    choices: choices,
    stars: d.stars,
    moves: d.moves,
    rejected: misses,
    freeMoves: d.freeMoves,
    independentMoves: independentMoves,
    passedScore: passedAt != null,
    turnsToProgress: turnsToProgress,
    left: left,
  );
}

List<List<int>> sampleMoves(PuzzleDefinition puzzle, int seed) {
  final moves = <List<int>>[];
  playBlind(
    puzzle,
    BlindPlayer(Persona.average, seed),
    refillSeed: seed,
    recordChoices: false,
    onTurn: (_, stroke, _, _) => moves.add(stroke.path),
  );
  return moves;
}

class ProfileStats {
  final sample = DifficultySample();
  final choices = ChoiceStats();
  final uses = <String, int>{};
  final winningUses = <String, int>{};

  void recordUsage(Iterable<String> names, bool won) {
    for (final name in names) {
      uses[name] = (uses[name] ?? 0) + 1;
      if (won) winningUses[name] = (winningUses[name] ?? 0) + 1;
    }
  }

  double shortfall = 0;
  int rejected = 0;

  int get wins => sample.turns.length;

  void add(Result result) {
    sample.add(result);
    choices.add(result.choices, result.stars > 0, result.moves);
    rejected += result.rejected;
    if (result.left.isNotEmpty) {
      shortfall += quotaShortfall(result.puzzle.elements.goals, result.left);
    }
  }

  void merge(ProfileStats other) {
    for (final entry in other.uses.entries) {
      uses[entry.key] = (uses[entry.key] ?? 0) + entry.value;
      winningUses[entry.key] =
          (winningUses[entry.key] ?? 0) + (other.winningUses[entry.key] ?? 0);
    }
    sample.merge(other.sample);
    choices.merge(other.choices);
    rejected += other.rejected;
    shortfall += other.shortfall;
  }
}

List<PuzzleDefinition> blindDeals(String source, int? dealSeed) {
  if (dealSeed == null) {
    return calibrationCatalog(source).puzzles;
  }
  final data = jsonDecode(source) as Map<String, dynamic>;
  for (final row in (data['puzzles'] as List).cast<Map<String, dynamic>>()) {
    if ((row['lesson'] as List).isNotEmpty) continue;
    final id = int.parse(row['id'] as String);
    row['seed'] = Random((dealSeed << 16) ^ id).nextInt(1 << 31);
  }
  return calibrationCatalog(jsonEncode(data)).puzzles;
}

class DifficultySample {
  final turns = <int>[];
  final freeTurns = <int>[];
  final independentTurns = <int>[];
  final progressDelays = <int>[];
  final openings = <String, int>{};
  int passed = 0, recovered = 0;
  int retries = 0, retryWins = 0, controlWins = 0, repeatScrollLosses = 0;
  void retry(
    PuzzleDefinition puzzle,
    BlindPlayer player,
    CampaignPace history,
    Result loss,
    int seed,
  ) {
    final random = Random(seed);
    final decision = random.nextInt(1 << 31);
    final supply = puzzle.elements.chooseRefillSeed(random);
    final launch = CampaignLaunch(puzzle, history);
    Result attempt(Iterable<Tile> priorities) => playBlind(
      puzzle,
      player.fork()..beginDeal(decision, retry: true, unfinished: priorities),
      decisionSeed: decision,
      startingDeal: launch.start(refillSeed: supply),
      recordChoices: false,
    );
    final retry = attempt(loss.left.keys);
    retries++;
    if (retry.stars > 0) retryWins++;
    if (loss.left.containsKey(Tile.scroll) &&
        retry.left.containsKey(Tile.scroll)) {
      repeatScrollLosses++;
    }
    if ((loss.left.isEmpty ? retry : attempt(const [])).stars > 0) {
      controlWins++;
    }
  }

  final unfinished = <Tile, int>{};
  int away = 0;
  int threeStars = 0;
  int twoStars = 0;

  void add(Result result) {
    if (result.away) away++;
    if (result.passedScore) passed++;
    if (result.turnsToProgress case final delay?) progressDelays.add(delay);
    if (result.stars > 0) {
      turns.add(result.moves);
      freeTurns.add(result.freeMoves);
      independentTurns.add(result.independentMoves);
      if (result.passedScore) recovered++;
      if (result.choices.opening case final opening?) {
        openings[opening] = (openings[opening] ?? 0) + 1;
      }
    }
    if (result.stars == 3) threeStars++;
    if (result.stars == 2) twoStars++;
    for (final goal in result.left.keys) {
      unfinished[goal] = (unfinished[goal] ?? 0) + 1;
    }
  }

  void merge(DifficultySample other) {
    away += other.away;
    turns.addAll(other.turns);
    freeTurns.addAll(other.freeTurns);
    independentTurns.addAll(other.independentTurns);
    progressDelays.addAll(other.progressDelays);
    retries += other.retries;
    retryWins += other.retryWins;
    controlWins += other.controlWins;
    repeatScrollLosses += other.repeatScrollLosses;
    passed += other.passed;
    recovered += other.recovered;
    other.openings.forEach(
      (key, n) => openings[key] = (openings[key] ?? 0) + n,
    );
    threeStars += other.threeStars;
    twoStars += other.twoStars;
    for (final e in other.unfinished.entries) {
      unfinished[e.key] = (unfinished[e.key] ?? 0) + e.value;
    }
  }
}

class Reports {
  Reports(int length, {required bool audit, required bool profiles})
    : cohorts = [
        if (audit)
          for (final _ in calibrationSeeds)
            List.generate(length, (_) => DifficultySample()),
      ],
      choices = List.generate(
        profiles ? length * Persona.values.length : 0,
        (_) => ProfileStats(),
      );

  final List<List<DifficultySample>> cohorts;
  final List<ProfileStats> choices;

  void merge(Reports other) {
    for (final (i, group) in other.cohorts.indexed) {
      for (final (j, sample) in group.indexed) {
        cohorts[i][j].merge(sample);
      }
    }
    for (final (i, stats) in other.choices.indexed) {
      choices[i].merge(stats);
    }
  }
}

final auditAttempts = calibrationAttempts * calibrationSeeds.length;
const profileAttempts = 128;

int campaignDecisionSeed(int index, int offset) =>
    offset +
    calibrationSeeds[index % calibrationSeeds.length] +
    index ~/ calibrationSeeds.length;

Reports _batch(
  String source,
  int worker,
  int workers,
  int count,
  bool audit,
  bool campaign,
  int interest,
  int? dealSeed,
  int offsetSeed,
  SearchStyle style,
) {
  final puzzles = blindDeals(source, dealSeed);
  final reports = Reports(puzzles.length, audit: audit, profiles: count > 0);
  void run(int offset, int length, bool profiles) {
    final end = offset + (worker + 1) * length ~/ workers;
    for (var n = offset + worker * length ~/ workers; n < end; n++) {
      final group = n % calibrationSeeds.length;
      final seed = campaignDecisionSeed(n, offsetSeed);
      for (final p in profiles ? Persona.values : const [Persona.average]) {
        final history = campaign ? CampaignPace() : null;
        final persistent = campaign
            ? calibrationPlayer(p, seed, interest: interest, style: style)
            : null;
        for (final (i, puzzle) in puzzles.indexed) {
          if (!p.appliesTo(puzzle.id)) break;
          persistent?.beginDeal(seed);
          final usage = profiles && audit && p == Persona.average
              ? MechanicUsage()
              : null;
          final result = playBlind(
            puzzle,
            persistent ??
                calibrationPlayer(p, seed, interest: interest, style: style),
            history: history,
            decisionSeed: seed,
            measureRecovery: audit && p == Persona.average,
            recordChoices: profiles || audit,
            usage: usage,
            refillSeed: audit
                ? puzzle.elements.chooseRefillSeed(
                    Random(seed ^ (i * 0x9e3779b9)),
                  )
                : null,
          );
          if (profiles) {
            final stats = reports.choices[i * Persona.values.length + p.index];
            stats.add(result);
            if (usage != null) stats.recordUsage(usage.used, result.stars > 0);
          }
          if (audit && p == Persona.average) {
            final sample = reports.cohorts[group][i]..add(result);
            if (result.stars == 0) {
              sample.retry(
                puzzle,
                persistent!,
                history!,
                result,
                (seed + 1000000) ^ (i * 0x9e3779b9),
              );
            }
          }
        }
      }
    }
  }

  run(0, count, true);
  if (audit) run(count, auditAttempts - count, false);
  return reports;
}

Future<Reports> runReports(
  String source,
  int count, {
  bool audit = false,
  int offsetSeed = 0,
  SearchStyle style = calibrationStyle,
  bool campaign = true,
  int interest = 0,
  int? dealSeed,
}) async {
  if (count < (audit ? 0 : 2) || count > auditAttempts || count.isOdd) {
    throw ArgumentError(
      'Use an even attempt count between 2 and $auditAttempts',
    );
  }
  if (audit && (!campaign || interest != 0 || dealSeed != null)) {
    throw ArgumentError('The audit requires ordinary campaign play');
  }
  calibrationCatalog(source);
  final workers = min(
    audit ? auditAttempts : count,
    max(1, Platform.numberOfProcessors - 4),
  );
  final batches = await Future.wait([
    for (var i = 0; i < workers; i++)
      Isolate.run(
        () => _batch(
          source,
          i,
          workers,
          count,
          audit,
          campaign,
          interest,
          dealSeed,
          offsetSeed,
          style,
        ),
      ),
  ]);
  final reports = batches.first;
  for (final part in batches.skip(1)) {
    reports.merge(part);
  }
  return reports;
}

Future<void> main(List<String> args) async {
  final count = int.parse(args.first);
  final campaign = args.contains('--campaign');
  int? dealSeed;
  var interest = 0;
  var style = calibrationStyle;
  for (final arg in args.skip(1)) {
    if (arg == '--campaign') continue;
    if (arg.startsWith('--style=')) {
      style = SearchStyle.values.byName(arg.substring('--style='.length));
      continue;
    }
    if (arg.startsWith('--deal-seed=')) {
      dealSeed = RangeError.checkValueInInterval(
        int.parse(arg.substring('--deal-seed='.length)),
        0,
        0x7fffffff,
      );
      continue;
    }
    if (!arg.startsWith('--interest=')) {
      throw ArgumentError('Unknown option $arg');
    }
    interest = int.parse(arg.substring('--interest='.length));
  }
  if (interest < 0 || interest > 100) {
    throw ArgumentError('Interest must be between 0 and 100');
  }

  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final reports = await runReports(
    source,
    count,
    style: style,
    campaign: campaign,
    interest: interest,
    dealSeed: dealSeed,
  );
  stdout.write(
    choiceReport(
      calibrationCatalog(source).puzzles,
      reports.choices,
      count,
      campaign: campaign,
      interest: interest,
      dealSeed: dealSeed,
    ),
  );
}

String choiceReport(
  List<PuzzleDefinition> puzzles,
  List<ProfileStats> totals,
  int count, {
  bool campaign = true,
  int interest = 0,
  int? dealSeed,
}) {
  final output = StringBuffer();

  output.writeln(
    'level,tier,mode,persona,attempts,wins,three_stars,winning_moves,rejected,unfinished,'
    'usage,winning_families,families,winning_openings,leader,win_share,leader_rate,other_rate,leader_moves,other_moves,experienced_minus_casual,effective_families,quota_completion,beginner_review',
  );
  for (final (i, puzzle) in puzzles.indexed) {
    for (final p in Persona.values) {
      if (!p.appliesTo(puzzle.id)) continue;
      final s = totals[i * Persona.values.length + p.index];
      final review = <String>[];
      if (p == Persona.beginner &&
          puzzles
              .skip(max(0, i - 2))
              .take(min(3, i + 1))
              .any(
                (p) =>
                    p.elements.guide.isNotEmpty ||
                    p.elements.suggestions.isNotEmpty,
              )) {
        final floor = switch (puzzle.difficulty) {
          PuzzleDifficulty.normal => .50,
          PuzzleDifficulty.hard => .25,
          PuzzleDifficulty.superHard => .10,
        };
        if (s.wins / count < floor) review.add('low');
        if (i > 0 &&
            totals[(i - 1) * Persona.values.length + p.index].wins - s.wins >
                count * .25) {
          review.add('drop');
        }
      }
      output.writeln(
        [
          puzzle.id,
          puzzle.difficulty.name,
          [
            campaign ? 'campaign' : 'isolated',
            if (dealSeed != null)
              puzzle.elements.guide.isEmpty ? 'deal$dealSeed' : 'guided-fixed',
            if (interest > 0) 'interest$interest',
          ].join('-'),
          p.name,
          count,
          s.wins,
          s.sample.threeStars,
          s.sample.turns.fold<int>(0, (sum, moves) => sum + moves),
          s.rejected,
          s.sample.unfinished.entries
              .map((e) => '${e.key.name}=${e.value}')
              .join(' '),
          ...s.choices.columns(
            count,
            totals[i * Persona.values.length + Persona.casual.index].wins,
            totals[i * Persona.values.length + Persona.experienced.index].wins,
          ),
          (1 - s.shortfall / count).toStringAsFixed(4),
          review.join(' '),
        ].join(','),
      );
    }
  }
  return output.toString();
}
