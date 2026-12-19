import 'dart:math';

import 'blind_player.dart';

class Choices {
  final used = <String>{};
  String? opening;
  void record(View view, List<int> path) {
    if (view.hint != null && !view.optional) return;
    final kind = gesture(view, path);
    used.add(kind);
    if (opening != null) return;
    final cells = path.toSet().toList();
    if (path.first == path.last || kind == 'attraction') {
      cells.sort();
    } else if (kind != 'spark' &&
        (kind == 'trace' || view.board[path.first].traceableElement) &&
        cells.first > cells.last) {
      cells.setAll(0, cells.reversed.toList());
    }
    opening = '$kind@${cells.map(view.size.cellLabel).join("-")}';
  }
}

class ChoiceStats {
  final usage = <String, int>{};
  final starts = <String, int>{};
  final clears = <String, int>{};
  final costs = <String, int>{};
  void add(Choices choices, bool won, int moves) {
    for (final kind in choices.used) {
      usage[kind] = (usage[kind] ?? 0) + 1;
    }
    final key = choices.opening;
    if (key == null) return;
    starts[key] = (starts[key] ?? 0) + 1;
    if (won) {
      clears[key] = (clears[key] ?? 0) + 1;
      costs[key] = (costs[key] ?? 0) + moves;
    }
  }

  void merge(ChoiceStats other) {
    void sum(Map<String, int> a, Map<String, int> b) {
      b.forEach((k, v) {
        a[k] = (a[k] ?? 0) + v;
      });
    }

    sum(usage, other.usage);
    sum(starts, other.starts);
    sum(clears, other.clears);
    sum(costs, other.costs);
  }

  List<Object> columns(int attempts, int casual, int experienced) {
    final families = <String, int>{};
    for (final e in clears.entries) {
      final kind = e.key.split('@').first;
      families[kind] = (families[kind] ?? 0) + e.value;
    }
    final leaders = clears.keys.toList()
      ..sort(
        (a, b) => clears[b] != clears[a]
            ? clears[b]!.compareTo(clears[a]!)
            : a.compareTo(b),
      );
    final top = leaders.firstOrNull;
    final wins = clears.values.fold(0, (a, b) => a + b);
    final n = clears[top] ?? 0;
    String ratio(int a, int b) => b == 0 ? '' : (a / b).toStringAsFixed(4);
    String counts(Map<String, int> m) =>
        (m.keys.toList()..sort()).map((k) => '$k=${m[k]}').join(' ');
    final entropy = families.values.fold(0.0, (sum, count) {
      final share = count / wins;
      return sum - share * log(share);
    });
    return [
      counts(usage),
      counts(families),
      families.length,
      leaders.length,
      top ?? '',
      ratio(n, wins),
      ratio(n, starts[top] ?? 0),
      ratio(
        wins - n,
        starts.values.fold(0, (a, b) => a + b) - (starts[top] ?? 0),
      ),
      ratio(costs[top] ?? 0, n),
      ratio(
        costs.values.fold(0, (a, b) => a + b) - (costs[top] ?? 0),
        wins - n,
      ),
      ratio(experienced - casual, attempts),
      wins == 0 ? '' : exp(entropy).toStringAsFixed(4),
    ];
  }
}
