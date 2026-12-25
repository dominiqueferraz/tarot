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

final _refillOrders = {
  '011': 'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;F6 F5 E5;F3 E3;F1 F2;E5;E2 E1 D1;A6 A5;F3 F2 E2;H1 G1 F1;A2 C2 C3 A3 A2',
  '021': elementReplays['021']!['saveSecondFool']!,
  '024': elementReplays['024']!['alternate']!,
  '025': 'A2 B2;C4 D4;C2 D2;A5 B5;C2 B2;C2 D3 C4 B3 C2;B3 B4 B5;E2 E1 F1;E4 E3 E2;F1 E1 E2;E2',
  '031': 'E3;D5;E1 E2 E3 F3 F4;F4;B2 C2 D2;G3;A4 E4 E5 A5 A4;A3;F2 G2;D1 F1 F6 D6 D1;D4',
  '037': 'D4 E5 D6 C5 D4;B4 C4 C3 D3 D4;D4;D1 D2 C2 B2 B1;E6 E7 D7 C7 C6;D6 D5;B2;D2 C2;C7;C4 E4 E6 C6 C4;B4 C4 C5 C6 B6;B1 B2 C2 C3 B3;D2 C2 C1 B1 B2;B2;A6 A5;A5 D5 D6 A6 A5;B1 C2 B3 A2 B1;B2 B1;C6;B2;A4 D4 D5 A5 A4;C3 D4 C5 B4 C3',
  '044': elementReplays['044']!['goalOrder']!,
  '045': 'B3 B4 C4;A7 A6 A5 A4 B4;B4;A5 A4 B4 B3 A3;A5;D1 D2 C2 B2 B1;B2;A4 B4 B3;C2 C1;E4;E1 F1;D2;G1 F1 E1 D1 C1;D1 C1;C2;D3;D3;E2 G2 G3 E3 E2;D3 D4 C4 C5 B5 A5 A6;F6',
  '048': 'B5 B6 C6 D6 D7;E6;C6;F1 F2;B6 C6;B2 A2;D7;C2 B2;B4;B2 C2 C3 D3;D2 G5 D8 A5 D2;F7 G7 H7 H6 G6;C3 G3 G6 C6 C3;F7;E5 F6 E7 D6 E5;D7 D6 D5 E5 F5;D2 G2 G3 D3 D2',
  '050': 'B6;E6;F2 E2 D2 D1 C1;E1 E2 F2 G2;C2;D3 C3 C2;B7 C7;B8;B2 C2;A2 F2 F3 A3 A2;F7 G7 H7 H8 G8;G8;G2 H2 H6 G6 G2;G6 H6 H7 G7 G6;F1 E1 D1 D2 E2;A2 A3 B3 C3 C4;C4;E2;B5',
  '055': elementReplays['055']!['reverseGoalOrder']!,
  '059': 'D3 D2 C2 B2;E2;F1 E1 D1 D2 C2;C2;D6 C6 C5 C4 C3;B2 C2 C3;C6;C5 C4 C3;C3 C2;E5 F6 E7 D6 E5;D4 D3 D2 D1 C1;C1;C1 D1 E1 E2 F2;A5 E5 E6 A6 A5;E2 E3 E4 D4 C4;E2 E1 D1 C1 C2;B1 D1 D2 B2 B1;C6;A4;C2 E2 E4 C4 C2;C3 C2',
  '062': 'D4;F3 E3 D3 D4 C4 C3;B1 C2 B3 A2 B1;C4;F4;C1 D2 C3 B2 C1;D1 C1 C2 C3 C4 B4;B4;B4 B3 A3;C5;C2',
  '064': 'A8 B8 C8 D8 D7 E7;E7 E6;E6 E5 F5 F4;D3 C3;A1 B1 C1;F1 H1 H2 F2 F1;A2;A1 B1 C1 C2 C3 C4;C4;H1 G1 F1;F1 F2;D2 D1 C1 B1 B2 C2;D4 C4 B4 B3 B2 B1 A1;G1;B1 C1 C4 B4 B1;D1 D2 D3 D4 E4;F2 F3 F4;E3 F3 G3 G4 G5 F5;E1 H4 E7 B4 E1',
  '066': elementReplays['066']!['alternate']!,
  '068': elementReplays['068']!['alternate']!,
  '073': 'A5 B5 B6 A6 A5;A1 A2;A2;A4 B4;B3 C3;A1 A2 A3 A4 B4;A1 B1;B4;B4 B5 B6;A1 B1 B2;A1 B1;A2 D2 D3 A3 A2;A1 B1',
  '082': elementReplays['082']!['reverseGoalOrder']!,
  '084': companionReplays['084']![1],
  '094': elementReplays['094']!['alternate']!,
  '097': elementReplays['097']!['reverseGoalOrder']!,
  '099': 'D2 D1 E1 E2 E3 E4 D4;D4;D5;C2 B2;D1 C1 B1;E1;C4;C5;C5;C2 C1 B1',
  '100': 'A3 B3 B4;E4;G2;F2 F1 E1;B5;B4 B5;B5 C5;C5 C6 D6;B5 B4 B3;E1 E2 E3 D3;C1 C2 B2 B3 B4;B2 B3 B4;B4 B3;D2 E2 E3;F2;D3 E3 E4;E4 F4 F5 E5 E6 D6;E2 D2 D3 C3 C4;C4;G2 H3 G4 F3 G2;D5;D2 D1 E1 E2 F2;F2;H4 H3 G3 F3 F2;E2 E1 D1 C1 C2;F3',
  '102': 'D2 D3 E3 E4;D4;E2 E1;E1 E2;B4;B1;C1;C2 D2 D1 C1;C2;A2;E6 D6 D5;D3 E4 D5 C4 D3;B4 C4;B5 C5 C4 C3;C5;F1 E1 D1 C1;B2 C2;C3;D1 D2 C2 C1;B2;B4;B1',
  '103': 'A1 A2;A2 A3;A3 A4;A4 A5 A6;G4;A1 A2;B3 A3 A4 A5 B5;A2 A1 B1;B5;E2;A1;B2 B3 B4 A4;A1 B1 B2 A2 A1;C2;B4 E4 E5 B5 B4;G2',
  '104': 'D3;E2 F2 G2 G3;B3;A3 B3 C3;C2 B2 B3;B2 B1;D6;B2 B1;B6;B4 B5;G4;E3 E2 E1 F1;E3 D3 D2 C2;B2;F1;G3 F3;F1;C1 C2 D2 E2;E2',
  '106': elementReplays['106']!['reverseGoalOrder']!,
  '107': 'D5 D6 C6 C5;E4;F2 F1;E3;B2;F1;A4 B4 B5 A5 A4;F3;F5 F4 F3 F2 E2 E1 F1;E2;D2;F5;C2 D2 D3 E3 E4 E5 E6',
  '112': 'A3 A2 B2 C2 C3;C3;C3 C2 B2 A2 A3;E4;C5 D5;F2;F1 F2 E2;E6 F6 F5 F4 F3;F4 F3 F2;D5;B3;D5 C5',
  '115': elementReplays['115']!['lastMove']!,
  '116': 'G3 G2 F2 F3 F4;C6 C5 D5 D6;D7 C7;F4;B2;F2 F3;E4 F4 G4 G3 F3;G2 G3 F3 F2;F5;E2 E3 E4 D4 C4;C4;D2 C2 C1 B1 A1;B2;A2;G1 G2 F2 E2 D2;B4;D2',
  '122': companionReplays['122']![2],
  '123': elementReplays['123']!['withoutMagician']!,
  '125': elementReplays['125']!['alternate']!,
  '126': 'D4;E6;B2 D2 D4 B4 B2;B2 B3;E5;D6 C6 B6 B7 C7;B3;C4;C7;D4 F4 F5 D5 D4;C1 B1;E5 E4 E3 D3 C3;C1 E1 E2 C2 C1',
  '131': elementReplays['131']!['withRite']!,
  '134': companionReplays['134']![1],
  '137': elementReplays['137']!['withRite']!,
  '139': companionReplays['139']![1],
  '140': elementReplays['140']!['goalOrder']!,
  '141': elementReplays['141']!['goalOrder']!,
  '147': 'A5;F6 F5;D4;E2 E3 D3 D2 D1 C1 C2;F2 F3;C2;F2 E2;B2 B1',
  '148': companionReplays['148']![2],
  '155': companionReplays['155']![2],
  '159': 'G3;D3;F2 E2 E3 D3 D4 D5;C4 C5;D5;E4 D4 D5 D6 D7 C7;D3;E7',
  '161': elementReplays['161']!['withoutDiamond']!,
  '171': elementReplays['171']!['used']!,
  '172': elementReplays['172']!['saved']!,
  '174': 'A3 B3;F5;B3 B4;B6;B4 C4 C5;H2 H3 H4;H4 H5;H5 G5;G5 F5 E5;G1 H1;A6;B2 B3 C3;C7 D7;D7 C7',
  '173': 'D4 D3 C3 C2;D5;D5 D4 D3 C3;G4 G5 G6 F6;F5;D2;A2 B2;C6;A5 B5 B7 A7 A5;A5 B5 B7 A7 A5;B6 A6;D7;C7;B3 B2 C2 D2 E2',
};

class _MoveOrders {
  _MoveOrders(this.puzzle);
  final PuzzleDefinition puzzle;
  late final reference = _parse(
    _refillOrders[puzzle.id] ??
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
