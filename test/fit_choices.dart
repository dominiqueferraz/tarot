import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'blind_player.dart';

typedef Json = Map<String, dynamic>;
typedef Decision = ({
  View view,
  String action,
  String family,
  String build,
  String level,
  Map<String, Candidate> options,
  Map<SearchStyle, Map<String, double>> controls,
});

Tile tile(String name) => switch (name) {
  'settling' => Tile.salt,
  'forming' => Tile.semi,
  _ => Tile.values.byName(name),
};

String family(View v, List<int> path) {
  final kind = gesture(v, path);
  if (kind != 'rectangle') return kind;
  final xs = path.map(v.size.columnOf), ys = path.map(v.size.rowOf);
  return xs.reduce(max) - xs.reduce(min) == 1 &&
          ys.reduce(max) - ys.reduce(min) == 1
      ? 'compact'
      : 'rectangle';
}

Map<Tile, int> remaining(Json level, Json state) => {
  for (final e in (level['goals'] as Json).entries)
    if (e.value > state['progress'][e.key])
      tile(e.key): e.value - state['progress'][e.key],
};

Iterable<Decision> read(Json attempt, {required bool evaluate}) sync* {
  final level = attempt['level'] as Json;
  final number = int.parse(level['id']);
  if (number > 12 ||
      !(level['goals'] as Json).keys.every(
        (key) => const {'cup', 'wand', 'coin', 'sword', 'salt'}.contains(key),
      )) {
    return;
  }
  final size = VisibleSize(level['columns'], level['rows']);
  final build = attempt['build']['buildNumber'] as String;
  final players = {
    for (final style in [
      SearchStyle.personal,
      if (evaluate) ...[SearchStyle.standard, SearchStyle.intentions],
    ])
      style: List.generate(
        style == SearchStyle.personal ? 1 : 64,
        (i) => BlindPlayer(Persona.average, 24000 + i, style: style),
      ),
  };
  Json previous = attempt['initial'];
  for (final e in attempt['events']) {
    final state = previous;
    if (e['state']?['board'] != null) previous = e['state'];
    if (e['type'] != 'move') continue;
    if (state['puppy'] != null ||
        state['kitten'] != null ||
        state['walls'].isNotEmpty ||
        state['presses'].isNotEmpty ||
        state['roots']?.isNotEmpty == true) {
      for (final batch in players.values) {
        for (final (i, p) in batch.indexed) {
          p.beginDeal(24000 + i);
        }
      }
      continue;
    }
    final View v = (
      size: size,
      board: (state['board'] as List).cast<String>().map(tile).toList(),
      goals: remaining(level, state),
      moves: (level['moveLimit'] - state['moves']) as int,
      hint: null,
      optional: false,
      rank: number < 5 ? 0 : 3,
      diamonds: false,
      sparks: false,
      anchored: const <int>{},
    );
    if (!ChoiceProfile.supports(v)) throw StateError('Unsupported snapshot');
    final path = (e['path'] as List)
        .cast<String>()
        .map(
          (s) =>
              s.codeUnitAt(0) -
              65 +
              (int.parse(s.substring(1)) - 1) * size.columns,
        )
        .toList();
    final options = <String, Candidate>{};
    final controls = <SearchStyle, Map<String, double>>{};
    final guided = e['guided'] == true;
    for (final entry in players.entries) {
      final counts = <String, double>{};
      for (final p in entry.value) {
        if (!guided) {
          final guess = p.choose(
            v,
            candidates: entry.key == SearchStyle.personal ? options : null,
          );
          if (entry.key != SearchStyle.personal) {
            final key = guess == null ? 'none' : ChoiceProfile.key(v, guess);
            counts[key] = (counts[key] ?? 0) + 1 / entry.value.length;
          }
        }
        final goals = remaining(level, previous);
        p.accepted(v, path, goals, followed: guided);
        p.observe(goals);
      }
      if (entry.key != SearchStyle.personal) controls[entry.key] = counts;
    }
    if (!guided) {
      yield (
        view: v,
        action: ChoiceProfile.key(v, path),
        family: family(v, path),
        build: build,
        level: level['id'] as String,
        options: options,
        controls: controls,
      );
    }
  }
}

List<double> fit(List<Decision> data) {
  final weights = List.filled(ChoiceProfile.weights.length, 0.0);
  final scale = List.filled(weights.length, 0.0);
  for (var step = 0; step < 300; step++) {
    final grad = weights.map((w) => -2 * w).toList();
    for (final d in data) {
      if (!d.options.containsKey(d.action)) {
        if (step == 0) stderr.writeln([d.build, d.level, d.action]);
        continue;
      }
      final probabilities = ChoiceProfile.probabilities(d.options, weights);
      for (final e in d.options.entries) {
        final residual = (e.key == d.action ? 1 : 0) - probabilities[e.key]!;
        for (final (j, value) in e.value.features.indexed) {
          grad[j] += value * residual;
        }
      }
    }
    for (var i = 0; i < weights.length; i++) {
      scale[i] += grad[i] * grad[i];
      weights[i] += .5 * grad[i] / sqrt(1e-8 + scale[i]);
    }
  }
  return weights.map((w) => double.parse(w.toStringAsFixed(4))).toList();
}

double brier(Map<String, double> p, String target) =>
    1 - 2 * (p[target] ?? 0) + p.values.fold<double>(0, (s, q) => s + q * q);

double top(Map<String, double> p, String actual) {
  if (p.isEmpty || !p.containsKey(actual)) return 0;
  final highest = p.values.reduce(max);
  return p[actual] == highest
      ? 1 / p.values.where((x) => x == highest).length
      : 0;
}

void main(List<String> args) {
  if (args.length < 3 ||
      !{'fit', 'evaluate', 'cross', 'holdout'}.contains(args.first)) {
    throw ArgumentError(
      'Expected fit, evaluate, cross or holdout followed by builds and exports',
    );
  }
  final evaluate = args.first != 'fit';
  final builds = args[1].split(',').toSet();
  final attempts = <String, Json>{};
  for (final file in args.skip(2)) {
    for (final a in jsonDecode(File(file).readAsStringSync())['attempts']) {
      if (!builds.contains(a['build']['buildNumber'])) continue;
      final old = attempts[a['id']];
      if (old == null || old['events'].length <= a['events'].length) {
        attempts[a['id']] = a;
      }
    }
  }
  final data = [
    for (final a in attempts.values) ...read(a, evaluate: evaluate),
  ];
  final missing = builds.difference(data.map((d) => d.build).toSet());
  if (missing.isNotEmpty) {
    throw StateError('No eligible decisions for $missing');
  }
  if (args.first == 'holdout' && builds.length < 2) {
    throw ArgumentError('Provide training builds before the test build');
  }
  if (args.first == 'cross' && data.map((d) => d.level).toSet().length < 2) {
    throw ArgumentError('Cross-validation requires at least two levels');
  }
  stderr.writeln(
    'Decisions ${data.length}, missing candidates ${data.where((d) => !d.options.containsKey(d.action)).length}',
  );
  if (!evaluate) {
    stdout.writeln(jsonEncode(fit(data)));
    return;
  }
  final folds = <String, List<double>>{};
  if (args.first == 'cross') {
    for (final level in data.map((d) => d.level).toSet()) {
      folds[level] = fit(data.where((d) => d.level != level).toList());
    }
  }
  final testBuild = args[1].split(',').last;
  final weights = args.first == 'holdout'
      ? fit(data.where((d) => d.build != testBuild).toList())
      : ChoiceProfile.weights;
  for (final d in data) {
    if (args.first == 'holdout' && d.build != testBuild) continue;
    for (final entry in {
      ...d.controls,
      SearchStyle.personal: ChoiceProfile.probabilities(
        d.options,
        folds[d.level] ?? weights,
      ),
    }.entries) {
      final kinds = <String, double>{};
      for (final e in entry.value.entries) {
        final candidate = d.options[e.key];
        final kind = candidate == null
            ? 'other'
            : family(d.view, candidate.path);
        kinds[kind] = (kinds[kind] ?? 0) + e.value;
      }
      stdout.writeln(
        jsonEncode({
          'build': d.build,
          'level': d.level,
          'style': entry.key.name,
          'actual': d.family,
          'topAction': top(entry.value, d.action),
          'topFamily': top(kinds, d.family),
          'mix': kinds,
          'match': entry.value[d.action] ?? 0,
          'family': kinds[d.family] ?? 0,
          'brier': brier(entry.value, d.action),
          'familyBrier': brier(kinds, d.family),
        }),
      );
    }
  }
}
