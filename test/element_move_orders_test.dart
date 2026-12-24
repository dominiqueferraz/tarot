import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'chariot_replays.dart';
import 'companion_replays.dart';
import 'element_campaign_probe.dart';
import 'element_replays.dart';

typedef _OrderSwap = ({
  int turn,
  String first,
  String second,
  List<List<int>> forward,
  List<List<int>> reverse,
});

class _MoveOrders {
  _MoveOrders(this.puzzle);
  final PuzzleDefinition puzzle;
  late final reference = _parse(
    chariotMoveOrders[puzzle.id] ??
        companionMoveOrders[puzzle.id] ??
        companionReplays[puzzle.id]?.first ??
        elementReplays[puzzle.id]!['clear']!,
  );
  List<List<int>> _parse(String route) => route
      .split(';')
      .map((step) => step.split(' ').map(puzzle.size.parseCell).toList())
      .toList();
  final unverifiedTurns = <int>[];
  int tested = 0;
  _OrderSwap? swap;
  late List<List<int>> fastest = reference;

  String label(List<int> path) => path.map(puzzle.size.cellLabel).join(' ');

  ElementDeal _replay(List<List<int>> prefix) {
    final deal = ElementDeal(puzzle);
    for (final path in prefix) {
      if (!deal.play(path)) {
        throw StateError('Illegal stroke in ${puzzle.id}: ${label(path)}');
      }
    }
    return deal;
  }

  bool _stillScores(ElementDeal before, ElementDeal after, ElementStroke move) {
    if (after.finished) return false;
    final replay = after.inspect(move.path);
    return replay != null &&
        replay.kind == move.kind &&
        move.path.every(
          (cell) => before.board[cell].base == after.board[cell].base,
        ) &&
        after.gains(replay) > 0;
  }

  int _progress(ElementDeal deal, ElementStroke move) {
    final gain = deal.gains(move, includeLeadTravel: true);
    if (!deal.leadsCompanion(move)) return gain;
    final home = deal.destination(move.path.first)!;
    return gain +
        (deal.distance(move.path.last, home) <
                deal.distance(move.path.first, home)
            ? 1
            : 0);
  }

  bool _setsUpScore(ElementDeal before, ElementDeal after, List<int> next) {
    final earlier = before.inspect(next);
    return _progress(after, after.inspect(next)!) >
        (earlier == null ? 0 : _progress(before, earlier));
  }

  List<List<int>>? _clear(List<List<int>> prefix, {ElementDeal? setupFrom}) {
    if (setupFrom != null) {
      final board = _replay(prefix);
      if (board.finished) return null;
      final followUps =
          board
              .options(traceDepth: 7)
              .where(
                (m) =>
                    _progress(board, m) > 0 &&
                    _setsUpScore(setupFrom, board, m.path),
              )
              .toList()
            ..sort((a, b) => board.gains(b).compareTo(board.gains(a)));
      for (final move in followUps) {
        final route = _clear([...prefix, move.path]);
        if (route != null) return route;
      }
      return null;
    }
    for (var seed = 0; seed < (puzzle.elements.hasLead ? 16 : 3); seed++) {
      final deal = _replay(prefix);
      final player = BlindPlayer(Persona.expert, seed);
      final route = [...prefix];
      while (!deal.finished) {
        final path = player.choose(visible(deal), escort: visibleEscort(deal));
        if (path == null || deal.inspect(path) == null) break;
        if (!deal.play(path)) break;
        player.observe(remaining(deal));
        route.add(path);
      }
      if (deal.won) {
        if (route.length < fastest.length) fastest = route;
        return route;
      }
    }
    for (var seed = 0; seed < 16; seed++) {
      final deal = _replay(prefix);
      final result = probeElementLevel(
        puzzle,
        seed,
        startingDeal: deal,
        style: ElementPlayStyle.local,
      );
      if (!result.won) continue;
      final route = [...prefix, ...result.route];
      if (route.length < fastest.length) fastest = route;
      return route;
    }
    return null;
  }

  void check() {
    final prefix = <List<int>>[];
    final board = ElementDeal(puzzle);
    for (final next in reference) {
      if (board.lesson == null || board.level.optionalGuide) {
        tested++;
        final choices =
            board
                .options(
                  traceDepth: puzzle.elements.hasLead ? 7 : 4,
                  followOptionalGuide: false,
                )
                .map((move) => (move: move, gain: board.gains(move)))
                .toList()
              ..sort((a, b) => b.gain.compareTo(a.gain));
        if (!_hasWinningAlternative(prefix, board, next, choices)) {
          unverifiedTurns.add(board.moves + 1);
        }
        swap ??= _findSwap(prefix, board, choices);
      }
      if (!board.play(next)) {
        throw StateError('Invalid reference for ${puzzle.id}');
      }
      prefix.add(next);
    }
  }

  Iterable<List<List<int>>> _winningRoutes() sync* {
    if (companionReplays[puzzle.id] case final routes?) {
      yield* routes.map(_parse);
    } else {
      for (final entry in elementReplays[puzzle.id]!.entries) {
        if (entry.key != 'loss') yield _parse(entry.value);
      }
    }
    for (var seed = 0; seed < 512; seed++) {
      final attempt = probeElementLevel(
        puzzle,
        seed,
        style: ElementPlayStyle.local,
      );
      if (attempt.won) yield attempt.route;
    }
  }

  String checkGoalOrder() {
    final opening = ElementDeal(puzzle);
    while (opening.lesson != null && !opening.level.optionalGuide) {
      if (!opening.play(opening.lesson!)) {
        throw StateError('Invalid guide for ${puzzle.id}');
      }
    }
    final goals = opening.level.goals.entries
        .where((goal) => (opening.progress[goal.key] ?? 0) < goal.value)
        .toList();
    final companion = opening.animal;
    if (goals.length + (companion == null ? 0 : 1) < 2) {
      return 'Fewer than two unfinished goals';
    }

    final orders = <(Enum, Enum), List<List<int>>>{};
    for (final route in _winningRoutes()) {
      final board = ElementDeal(puzzle);
      final completed = <Enum, int>{};
      for (final stroke in route) {
        if (!board.play(stroke)) {
          throw StateError('Invalid replay for ${puzzle.id}');
        }
        if (companion != null) {
          if (board.companionHome) {
            completed.putIfAbsent(companion, () => board.moves);
          } else {
            completed.remove(companion);
          }
        }
        for (final goal in goals) {
          if ((board.progress[goal.key] ?? 0) >= goal.value) {
            completed.putIfAbsent(goal.key, () => board.moves);
          }
        }
      }
      if (!board.won) throw StateError('Replay failed to clear ${puzzle.id}');
      if (route.length < fastest.length) fastest = route;
      for (final a in completed.entries) {
        for (final b in completed.entries) {
          if (a.value >= b.value) continue;
          final reversed = orders[(b.key, a.key)];
          if (reversed != null) {
            return '${a.key.name} before ${b.key.name} · `${route.map(label).join(";")}`\n\n'
                '${b.key.name} before ${a.key.name} · `${reversed.map(label).join(";")}`';
          }
          orders.putIfAbsent((a.key, b.key), () => route);
        }
      }
    }
    throw StateError(
      '${puzzle.id} needs clears finishing two free-play goals in either order',
    );
  }

  bool _hasWinningAlternative(
    List<List<int>> prefix,
    ElementDeal board,
    List<int> path,
    List<({ElementStroke move, int gain})> choices,
  ) {
    final first = board.inspect(path)!;
    final cells = path.toSet();
    final original = _replay([...prefix, path]);
    for (final choice in choices) {
      final other = choice.move;
      if (other.kind == first.kind &&
          (other.path.every(cells.contains) ||
              cells.every(other.path.contains))) {
        continue;
      }
      final alternative = [...prefix, other.path];
      final changed = _replay(alternative);
      if (changed.animalCell == original.animalCell &&
          changed.homeCell == original.homeCell &&
          changed.board.indexed.every(
            (cell) => cell.$2 == original.board[cell.$1],
          ) &&
          board.level.goals.keys.every(
            (goal) => changed.progress[goal] == original.progress[goal],
          )) {
        continue;
      }
      if (_clear(
            alternative,
            setupFrom: _progress(board, other) == 0 ? board : null,
          ) !=
          null) {
        return true;
      }
    }
    return false;
  }

  _OrderSwap? _findSwap(
    List<List<int>> prefix,
    ElementDeal board,
    List<({ElementStroke move, int gain})> choices,
  ) {
    final scoring = choices
        .takeWhile((choice) => choice.gain > 0)
        .map((choice) => choice.move)
        .toList();
    for (final (index, a) in scoring.indexed) {
      final afterA = _replay([...prefix, a.path]);
      for (final b in scoring.skip(index + 1)) {
        if (b.path.any(a.path.contains) || !_stillScores(board, afterA, b)) {
          continue;
        }
        final afterB = _replay([...prefix, b.path]);
        if (!_stillScores(board, afterB, a)) continue;
        final ab = _clear([...prefix, a.path, b.path]);
        if (ab == null) continue;
        final ba = _clear([...prefix, b.path, a.path]);
        if (ba != null) {
          return (
            turn: board.moves + 1,
            first: label(a.path),
            second: label(b.path),
            forward: ab,
            reverse: ba,
          );
        }
      }
    }
    return null;
  }
}

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final rows = <String>[], routes = <String>[];
  for (final puzzle in catalog.puzzles) {
    test('${puzzle.id} clears with different free-play move orders', () {
      final audit = _MoveOrders(puzzle)..check();
      expect(audit.tested, greaterThan(0));
      expect(
        audit.unverifiedTurns,
        isEmpty,
        reason: '${puzzle.id} needs a winning alternative on these paid turns',
      );
      expect(
        audit.swap,
        isNotNull,
        reason:
            '${puzzle.id} needs two scoring strokes that win in either order',
      );
      final goalOrders = audit.checkGoalOrder();
      final swap = audit.swap!;
      rows.add(
        '| ${puzzle.id} | ${audit.tested} | ${swap.turn} | ${swap.first} | ${swap.second} | ${swap.forward.length} / ${swap.reverse.length} |',
      );
      routes.add(
        '### ${puzzle.id}\n\nFastest observed · ${audit.fastest.length} moves · `${audit.fastest.map(audit.label).join(";")}`\n\nA then B · `${swap.forward.map(audit.label).join(";")}`\n\nB then A · `${swap.reverse.map(audit.label).join(";")}`\n\n$goalOrders',
      );
    });
  }
  tearDownAll(() {
    final report = File('build/element-move-orders.md');
    report.parent.createSync(recursive: true);
    report.writeAsStringSync(
      [
        '# Winning move orders',
        '',
        '| Level | Free reference turns with a winning alternative | Paid turn of swap | Stroke A | Stroke B | Paid moves to clear, AB / BA |',
        '|---|---:|---:|---|---|---:|',
        ...rows,
        '',
        '## Replays from the opening board',
        '',
        routes.join('\n\n'),
        '',
      ].join('\n'),
    );
  });
}
