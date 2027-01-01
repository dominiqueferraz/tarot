import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/campaign_pace.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart' show ElementTile;
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'reserve_stock.dart';
import 'blind_journey.dart' show JourneyDeal;
import 'blind_metrics.dart';
import 'blind_player.dart';

void main() {
  test('all calibration cohorts share personal play and retain the standard control', () {
    expect(
      calibrationPlayer(Persona.average, 42).fork().style,
      SearchStyle.personal,
    );
    expect(
      calibrationPlayer(Persona.average, 42, style: SearchStyle.standard).style,
      SearchStyle.standard,
    );
    for (final persona in Persona.values.where((p) => p != Persona.average)) {
      expect(calibrationPlayer(persona, 42).style, SearchStyle.personal);
    }
  });

  test('the player runs with only visible data and the Dart SDK', () async {
    final scratch = Directory.systemTemp.createTempSync('blind-player-');
    addTearDown(() => scratch.deleteSync(recursive: true));
    for (final name in ['blind_player.dart', 'blind_view.dart']) {
      final source = File('test/$name').readAsStringSync();
      final directives = RegExp(r'\b(?:import|export|part)\b[^;]*;')
          .allMatches(source)
          .map((m) => m[0]);
      expect(
        directives,
        name == 'blind_player.dart'
            ? [
                "import 'dart:math';",
                "import 'blind_view.dart';",
                "export 'blind_view.dart';",
              ]
            : isEmpty,
      );
      File('${scratch.path}/$name').writeAsStringSync(source);
    }
    File('${scratch.path}/packages.json')
        .writeAsStringSync('{"configVersion":2,"packages":[]}');
    File('${scratch.path}/play.dart').writeAsStringSync("""
import 'blind_player.dart';

void main() {
  final View view = (
    size: const VisibleSize(3,1),board: const [Tile.cup,Tile.cup,Tile.cup],
    goals: const {Tile.cup: 2},moves: 1,hint:null,optional:false,
    rank:2,diamonds:false,sparks:false,anchored:const <int>{},
  );
  if (BlindPlayer(Persona.average,7).choose(view) == null) throw StateError('No trace');
}
""");
    final result = await Process.run(
      '${Platform.environment['FLUTTER_ROOT']}/bin/dart',
      ['--packages=packages.json', 'play.dart'],
      workingDirectory: scratch.path,
    );
    expect(result.exitCode, 0, reason: result.stderr.toString());
  });

  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final puzzles = PuzzleCatalog.parse(source).puzzles;

  test('a journey spends its retry on the same level and stops on loss', () async {
    final result = await Process.run(
      '${Platform.environment['FLUTTER_ROOT']}/bin/dart',
      ['test/blind_difficulty.dart', '--progression=1', '--retry-budget=1'],
    );
    expect(result.exitCode, 0, reason: result.stderr.toString());
    final lines = const LineSplitter().convert(result.stdout as String);
    final fields = lines.first.split(',');
    final rows = [
      for (final line in lines.skip(1)) Map.fromIterables(fields, line.split(',')),
    ];
    expect(rows.map((r) => r['level']), puzzles.map((p) => p.id));
    final retry = rows.singleWhere((r) => r['retries'] == '1');
    expect(retry['first_wins'], '0');
    expect(retry['attempts'], '2');
    final stop = rows.indexWhere((r) => r['censored'] == '1');
    expect(stop, inInclusiveRange(rows.indexOf(retry), rows.length - 2));
    expect(rows.take(stop).every((r) => r['wins'] == '1'), isTrue);
    expect(rows[stop]['wins'], '0');
    expect(rows.skip(stop + 1).every((r) => r['attempts'] == '0'), isTrue);
  });

  test('the preferred Tin changes with the visible Silver target', () {
    int chosenTin(int silver) {
      final board = [
        Tile.cup, Tile.cup, Tile.tin, ...List.filled(8, Tile.water),
        Tile.tin, Tile.wand, Tile.wand,
        ...List.filled(7, Tile.water),
      ]..[silver] = Tile.silver;
      final View view = (
        size: const VisibleSize(7, 3),
        board: board,
        goals: const {Tile.tin: 3, Tile.silver: 3},
        moves: 1,
        hint: null,
        optional: false,
        rank: 3,
        diamonds: false,
        sparks: false,
        anchored: const {},
      );
      return BlindPlayer(Persona.expert, 3).choose(view)!.last;
    }

    expect(chosenTin(16), 2);
    expect(chosenTin(18), 11);
  });

  test('a rejected terminal hit leaves independent traces available', () {
    final View view = (
      size: const VisibleSize(3, 2),
      board: const [
        Tile.cup,
        Tile.cup,
        Tile.tin,
        Tile.cup,
        Tile.cup,
        Tile.pope,
      ],
      goals: const {Tile.tin: 3},
      moves: 1,
      hint: null,
      optional: false,
      rank: 3,
      diamonds: false,
      sparks: false,
      anchored: const {},
    );
    final considered = <List<int>>[];
    final stroke = BlindPlayer(Persona.expert, 3).choose(
      view,
      rejected: [
        [0, 1, 2],
      ],
      considered: considered,
    );
    expect(stroke, isNotNull);
    expect(considered, isNotEmpty);
    expect(considered.any((path) => path.last == 2), isFalse);
  });

  test('blind players find every legal straight and bent band', () {
    for (final p in puzzles.where((p) => p.elements.hasElastic)) {
      final deal = ElementDeal(p);
      final view = visible(deal);
      final ends = {
        for (final (i, tile) in deal.board.indexed)
          if (tile.paired) i,
      };
      final seen = <String>{};
      final expected = deal.elasticPaths.map((path) => path.join(',')).toSet();
      var chosenBand = false;
      for (var seed = 0; seed < 512; seed++) {
        final paths = <List<int>>[];
        final chosen = BlindPlayer(
          Persona.average,
          seed,
        ).choose(view, considered: paths)!;
        for (final path in paths.where((p) => ends.contains(p.first))) {
          expect(deal.inspect(path)?.kind, ElementMove.elastic, reason: p.id);
          expect(path.length, deal.distance(path.first, path.last) + 1);
          seen.add(path.join(','));
        }
        chosenBand |= ends.contains(chosen.first);
        if (chosenBand && seen.containsAll(expected)) break;
      }
      expect(seen, expected, reason: p.id);
      expect(chosenBand, isTrue, reason: p.id);
    }
  });

  View position(
    VisibleSize size,
    List<Tile> board, {
    Map<Tile, int> goals = const {},
    int moves = 8,
  }) => (
    size: size,
    board: board,
    goals: goals,
    moves: moves,
    hint: null,
    optional: false,
    rank: 3,
    diamonds: false,
    sparks: false,
    anchored: const <int>{},
  );

  test('only exposed Mercury beside a pip threatens net growth', () {
    const size = VisibleSize(4, 1);
    const board = [Tile.mercury, Tile.water, Tile.mercury, Tile.coin];
    expect(mercurySources(position(size, board)), {2});
    expect(mercurySources(position(size, board, moves: 1)), isEmpty);
  });

  test('compact outlines compete with distant matching corners', () {
    final view = position(
      const VisibleSize(4, 2),
      [
        Tile.cup,
        Tile.cup,
        Tile.wand,
        Tile.cup,
        Tile.cup,
        Tile.cup,
        Tile.coin,
        Tile.cup,
      ],
      goals: {Tile.cup: 6},
    );
    int compact(SearchStyle style) =>
        [
              for (var seed = 0; seed < 64; seed++)
                BlindPlayer(Persona.average, seed, style: style).choose(view),
            ]
            .where(
              (path) =>
                  path != null &&
                  path.first == path.last &&
                  path.toSet().containsAll([0, 1, 4, 5]),
            )
            .length;
    expect(
      compact(SearchStyle.patterns),
      greaterThan(compact(SearchStyle.standard)),
    );
  });

  test(
    'an intended card follows its visible fall and expires on a new deal',
    () {
      const size = VisibleSize(3, 2);
      final before = position(size, [
        Tile.blank,
        Tile.coin,
        Tile.cup2,
        Tile.wand,
        Tile.wand,
        Tile.sword,
      ]);
      final after = position(size, [
        Tile.cup,
        Tile.coin,
        Tile.cup2,
        Tile.wand2,
        Tile.sword,
        Tile.sword,
      ]);
      int continued = 0, without = 0;
      for (var seed = 0; seed < 64; seed++) {
        BlindPlayer player() =>
            BlindPlayer(Persona.average, seed, style: SearchStyle.intentions);
        final active = player()
          ..accepted(before, [4, 3, 0], {}, followed: false);
        if (active.choose(after)?.join(',') == '3') continued++;
        if (player().choose(after)?.join(',') == '3') without++;
        active.beginDeal(seed);
        expect(active.choose(after), player().choose(after));
        expect(active.fork().style, SearchStyle.intentions);
      }
      expect(continued, greaterThan(without));
    },
  );

  test('a visible fall can prepare a goal square before any refill', () {
    final view = position(
      const VisibleSize(3, 3),
      [
        Tile.sword,
        Tile.coin,
        Tile.sword,
        Tile.cup,
        Tile.coin,
        Tile.coin,
        Tile.wand,
        Tile.wand,
        Tile.coin,
      ],
      goals: {Tile.coin: 4},
    );
    int count(SearchStyle style) =>
        [
              for (var seed = 0; seed < 64; seed++)
                BlindPlayer(Persona.average, seed, style: style).choose(view),
            ]
            .where(
              (p) =>
                  p != null && p.length == 2 && p.contains(6) && p.contains(7),
            )
            .length;
    expect(
      count(SearchStyle.intentions),
      greaterThan(count(SearchStyle.standard)),
    );
  });

  test('personal choices count a square once and respect rejected actions', () {
    final view = position(
      const VisibleSize(2, 2),
      List.filled(4, Tile.wand),
      goals: {Tile.wand: 4},
    );
    final player = BlindPlayer(
      Persona.average,
      41,
      style: SearchStyle.personal,
    );
    final options = <String, Candidate>{};
    final chosen = player.choose(view, candidates: options)!;
    final scores = ChoiceProfile.probabilities(options);
    expect(scores.values.reduce((a, b) => a + b), closeTo(1, 1e-10));
    expect(scores.keys.where((k) => k.startsWith('box:')), hasLength(1));
    expect(scores[ChoiceProfile.key(view, [0, 1, 3, 2, 0])], greaterThan(.5));
    expect(ChoiceProfile.key(view, [0, 1]), ChoiceProfile.key(view, [1, 0]));
    expect(player.choose(view, rejected: [chosen]), isNot(chosen));
    expect(player.fork().style, SearchStyle.personal);
  });

  test('unobserved mechanics retain the intention policy', () {
    final view = position(
      const VisibleSize(3, 2),
      [Tile.cup, Tile.cup, Tile.wand, Tile.coin, Tile.coin, Tile.cup10],
      goals: {Tile.cup: 2},
    );
    expect(ChoiceProfile.supports(view), isFalse);
    for (var seed = 0; seed < 16; seed++) {
      expect(
        BlindPlayer(
          Persona.average,
          seed,
          style: SearchStyle.personal,
        ).choose(view),
        BlindPlayer(
          Persona.average,
          seed,
          style: SearchStyle.intentions,
        ).choose(view),
      );
    }
  });

  test('personal choices respond to experience and return rust', () {
    final view = position(
      const VisibleSize(3, 2),
      [Tile.cup, Tile.cup, Tile.coin, Tile.wand, Tile.wand, Tile.sword],
      goals: {Tile.cup: 2},
    );
    int hits(Persona persona, {double rust = 0}) => [
      for (var seed = 0; seed < 128; seed++)
        (calibrationPlayer(
          persona,
          seed,
        )..beginDeal(seed, rust: rust)).choose(view),
    ].where((path) => path != null && path.contains(0)).length;
    expect(hits(Persona.beginner), hits(Persona.average));
    expect(hits(Persona.expert), greaterThan(hits(Persona.average)));
    expect(hits(Persona.average, rust: 1), lessThan(hits(Persona.average)));
  });

  test('noticed combinations teach across attempts and independent forks', () {
    final view = position(
      const VisibleSize(3, 3),
      [
        Tile.cup, Tile.wand, Tile.cup,
        Tile.blank, Tile.wand, Tile.blank,
        Tile.cup, Tile.blank, Tile.cup,
      ],
      goals: {Tile.cup: 3, Tile.wand: 2},
      moves: 1,
    );
    void attempt(BlindPlayer player, {required bool won}) {
      final path = player.choose(view)!;
      expect(path.contains(0), won);
      final left = {if (!won) Tile.cup: 3};
      player.accepted(view, path, left, followed: false);
      player.observe(left);
      player.finishAttempt(won: won, remaining: left);
    }

    final player = calibrationPlayer(Persona.average, 10);
    final fresh = player.fork();
    attempt(player, won: false);
    final timing = player.timingPriority(Tile.cup);
    final combo = player.combinationPriority(Tile.cup);
    expect(timing, isPositive);
    expect(combo, isPositive);
    expect(player.timingPriority(Tile.coin), allOf(isPositive, lessThan(timing)));
    expect(player.combinationPriority(Tile.bell), 0);
    final retry = player.fork()..beginDeal(12, retry: true);
    attempt(retry, won: false);
    expect(retry.timingPriority(Tile.cup), greaterThan(timing));
    expect(retry.combinationPriority(Tile.cup), greaterThan(combo));
    expect(player.timingPriority(Tile.cup), timing);
    expect(player.combinationPriority(Tile.cup), combo);
    player.beginDeal(10, retry: true);
    fresh.beginDeal(10, retry: true);
    expect(fresh.choose(view), isNot(contains(0)));
    attempt(player, won: true);
    player.beginDeal(0);
    expect(player.timingPriority(Tile.cup), greaterThan(timing));
    expect(player.combinationPriority(Tile.cup), greaterThan(combo));

    final covered = position(
      const VisibleSize(
        6, 3, {}, {4, 9, 11, 16}, {}, {}, {2}, {}, {}, {}, {}, false,
        {2}, {}, {2: Tile.salt}, {2: (1, -1)},
      ),
      [
        Tile.cup, Tile.cup, ...List.filled(8, Tile.water),
        Tile.wand2, ...List.filled(7, Tile.water),
      ],
      goals: {Tile.cup: 2, Tile.scroll: 1, Tile.ink: 4, Tile.salt: 3},
      moves: 1,
    );
    final learner = BlindPlayer(Persona.expert, 0);
    final noticed = <List<int>>[];
    final choice = learner.choose(covered, considered: noticed)!;
    expect(noticed, contains(equals([0, 1, 2])));
    expect(choice, [10]);
    final remaining = Map.of(covered.goals)..remove(Tile.ink);
    learner.accepted(covered, choice, remaining, followed: false);
    learner.observe(remaining);
    learner.finishAttempt(won: false, remaining: remaining);
    final urgency = learner.timingPriority(Tile.scroll);
    final pairing = learner.combinationPriority(Tile.scroll);
    expect(urgency, isPositive);
    expect(pairing, isPositive);
    expect(
      learner.timingPriority(Tile.shutter),
      allOf(isPositive, lessThan(urgency)),
    );
    expect(
      learner.combinationPriority(Tile.shutter),
      allOf(isPositive, lessThan(pairing)),
    );
    expect(learner.timingPriority(Tile.salt), 0);
    expect(learner.combinationPriority(Tile.salt), 0);
  });

  test('a targeted retry favours the unfinished suit on a fitted board', () {
    final view = position(
      const VisibleSize(3, 2),
      [Tile.cup, Tile.cup, Tile.coin, Tile.wand, Tile.wand, Tile.sword],
      goals: {Tile.cup: 3, Tile.wand: 3},
    );
    expect(ChoiceProfile.supports(view), isTrue);
    int cups(List<Tile> unfinished) {
      var count = 0;
      for (var seed = 0; seed < 128; seed++) {
        final player = calibrationPlayer(Persona.average, seed)
          ..beginDeal(seed, retry: true, unfinished: unfinished);
        if (player.choose(view)!.contains(0)) count++;
      }
      return count;
    }

    expect(cups([Tile.cup]), greaterThan(cups([])));
    expect(cups([Tile.wand]), lessThan(cups([])));
  });

  test('a continuous suit can reach home beyond ordinary search depth', () {
    final deal = ElementDeal(puzzles[138]);
    for (final (i, tile) in deal.board.indexed) {
      if (tile.pip) {
        deal.board[i] = [
          ElementTile.wand,
          ElementTile.cup,
          ElementTile.coin,
        ][i % 3];
      }
    }
    for (final label in 'A4 A3 A2 B2 C2 D2 D3 D4 E4 F4 G4 G5 G6 G7 F7 E7 D7 C7'.split(' ')) {
      final i = deal.size.parseCell(label);
      expect(deal.board[i].pip, isTrue);
      deal.board[i] = ElementTile.sword;
    }
    final view = visible(deal);
    final escort = visibleEscorts(deal).single;
    final path = RouteDistances(
      view.size,
      view.board,
    ).matchingPath(escort.start, escort.home)!;
    expect(path.length, greaterThan(12));
    expect(deal.canExtendEscort(path), isTrue);
    expect(deal.inspect(path), isNotNull);
    expect(deal.play(path), isTrue);
    expect(deal.companionHome, isTrue);
    final line = [Tile.water, ...List.filled(11, Tile.cup), Tile.water];
    final straight = position(const VisibleSize(13, 1), line);
    final route = BlindPlayer(Persona.average, 7).choose(
      straight,
      escorts: [
        (start: 0, home: 12, flight: false, elements: false, pair: false),
      ],
    );
    expect(route, List.generate(13, (i) => i));
    line[5] = Tile.sword;
    expect(RouteDistances(straight.size, line).matchingPath(0, 12), isNull);
    line[5] = Tile.cup;
    expect(
      RouteDistances(
        const VisibleSize(13, 1, {(4, 5)}),
        line,
      ).matchingPath(0, 12),
      isNull,
    );
    expect(
      RouteDistances(straight.size, line, diagonal: true).matchingPath(0, 12),
      isNull,
    );
  });

  test('a blocked magpie can prepare access without a visible Coin', () {
    final view = position(const VisibleSize(8, 1), const [
      Tile.water,
      Tile.cup,
      Tile.cup,
      Tile.water,
      Tile.sword,
      Tile.sword,
      Tile.water,
      Tile.water,
    ]);
    int near(int moves) {
      var count = 0;
      for (var seed = 0; seed < 100; seed++) {
        final path = BlindPlayer(Persona.average, seed).choose(
          position(view.size, view.board, moves: moves),
          magpie: true,
          escorts: [
            (start: 0, home: 7, flight: false, elements: false, pair: false),
          ],
        );
        if (path!.contains(1)) count++;
      }
      return count;
    }

    expect(near(8), greaterThan(near(1)));
  });

  test('an expiring Scroll competes more often than a closed one', () {
    int attempts(bool opened) {
      final view = position(
        VisibleSize(
          6,
          1,
          const {},
          const {},
          const {},
          const {},
          const {2, 5},
          const {},
          const {},
          const {},
          const {},
          false,
          {if (opened) 2},
        ),
        const [
          Tile.cup,
          Tile.cup,
          Tile.water,
          Tile.coin,
          Tile.coin,
          Tile.water,
        ],
        goals: const {Tile.scroll: 2},
      );
      return [
        for (var seed = 0; seed < 100; seed++)
          if (BlindPlayer(Persona.average, seed).choose(view)!.last == 2) seed,
      ].length;
    }

    expect(attempts(true), greaterThan(attempts(false)));
  });

  test(
    'Lead keeps delivery moves in a crowded sample without forcing them',
    () {
      final board = [
        Tile.lead,
        ...List.filled(7, Tile.water),
        ...List.filled(8, Tile.cup),
        ...List.filled(8, Tile.sword),
      ];
      bool helps(List<int> path) => path.any((i) => i % 8 == 0);
      int retained(Set<Tile> goals) {
        final view = position(
          const VisibleSize(8, 3),
          board,
          goals: {for (final goal in goals) goal: 1},
        );
        var seen = 0, selected = 0;
        for (var seed = 0; seed < 100; seed++) {
          final candidates = <List<int>>[];
          final path = BlindPlayer(
            Persona.average,
            seed,
          ).choose(view, considered: candidates);
          if (candidates.any(helps)) seen++;
          if (helps(path!)) selected++;
        }
        expect(selected, lessThan(seen));
        return seen;
      }

      final shared = retained({Tile.lead, Tile.salt, Tile.sulfur, Tile.tin});
      expect(shared, greaterThan(retained({Tile.salt})));
      expect(shared, lessThan(retained({Tile.lead})));
    },
  );

  test('containment urgency accounts for visible card alternatives', () {
    const size = VisibleSize(3, 1, {}, {}, {0});
    final pressure = GrowthPressure(size);
    double credit(Tile tile, {int moves = 5}) => pressure.credit(
      position(size, [Tile.water, Tile.cup, tile], moves: moves),
    );
    expect(credit(Tile.cup), greaterThan(credit(Tile.cup2)));
    expect(credit(Tile.blank), credit(Tile.cup2));
    expect(credit(Tile.cup, moves: 1), 0);
  });

  test('containment counts distinct Ink pools and one shared Vine spread', () {
    final growth = GrowthPressure(
      const VisibleSize(4, 3, {}, {0, 1, 4, 7, 8, 11}, {2, 3}),
    );
    expect(growth.prevented({5, 6}), 0);
    expect(growth.prevented({1, 8}), 1);
    expect(growth.prevented({2, 3}), 1);
    expect(growth.prevented({0, 7, 11}), 2);
    expect(growth.prevented({0, 2, 3, 11}), 3);
    expect(growth.prevented({7}), 1);
  });

  test('a future spread changes the comparison without forcing a cut', () {
    for (final ink in [false, true]) {
      int cuts(int moves) {
        final View view = (
          size: VisibleSize(
            3,
            2,
            const {},
            {if (ink) 2},
            {if (!ink) 2},
            const {},
            const {},
            const {},
            const {},
            const {5},
          ),
          board: const [
            Tile.cup,
            Tile.cup,
            Tile.water,
            Tile.coin,
            Tile.coin,
            Tile.water,
          ],
          goals: {ink ? Tile.ink : Tile.vine: 1, Tile.flower: 1},
          moves: moves,
          hint: null,
          optional: false,
          rank: 3,
          diamonds: false,
          sparks: false,
          anchored: const <int>{},
        );
        var cuts = 0;
        for (var seed = 0; seed < 100; seed++) {
          final path = BlindPlayer(Persona.average, seed).choose(view)!;
          if (path.last == 2) cuts++;
        }
        return cuts;
      }

      final beforeLast = cuts(2);
      expect(beforeLast, greaterThan(cuts(1)));
      expect(beforeLast, lessThan(100));
    }
  });

  test('animal travel credits detours around occupied squares', () {
    const grid = VisibleSize(4, 3);
    final board = List.filled(12, Tile.cup);
    for (final cell in [0, 1, 2, 3]) {
      board[cell] = Tile.water;
    }
    final walk = RouteDistances(grid, board);
    expect(walk.distance(0, 3), 5);
    expect(walk.distance(5, 3), 3);
    expect(walk.distance(0, 3, direct: true), 3);
    expect(walk.distance(3, 0), 5);
    expect(RouteDistances(grid, board, diagonal: true).distance(0, 3), 3);
  });

  test('a visible companion can finish when card goals are complete', () {
    for (final width in [2, 3]) {
      final View view = (
        size: VisibleSize(width, 1),
        board: [Tile.water, if (width == 3) Tile.cup, Tile.water],
        goals: const {},
        moves: 1,
        hint: null,
        optional: false,
        rank: 2,
        diamonds: false,
        sparks: false,
        anchored: const <int>{},
      );
      expect(
        BlindPlayer(Persona.average, 7).choose(
          view,
          escorts: [
            (
              start: 0,
              home: width - 1,
              flight: false,
              elements: false,
              pair: false,
            ),
          ],
        ),
        [0, if (width == 3) 1, width - 1],
      );
    }
  });

  test('Flowers only block animal routes through their own squares', () {
    List<int>? choose(
      int flower,
      int moves,
      int seed, [
      List<List<int>>? considered,
    ]) {
      final View view = (
        size: VisibleSize(
          3,
          2,
          const {},
          const {},
          const {},
          const {},
          const {},
          const {},
          const {},
          {flower},
        ),
        board: [
          Tile.water,
          flower == 1 ? Tile.water : Tile.cup,
          Tile.water,
          Tile.coin,
          Tile.coin,
          flower == 5 ? Tile.water : Tile.wand,
        ],
        goals: const {Tile.flower: 1},
        moves: moves,
        hint: null,
        optional: false,
        rank: 3,
        diamonds: false,
        sparks: false,
        anchored: const <int>{},
      );
      return BlindPlayer(Persona.average, seed).choose(
        view,
        considered: considered,
        escorts: [
          (start: 0, home: 2, flight: false, elements: false, pair: false),
        ],
      );
    }

    expect(choose(5, 2, 7), [0, 1, 2]);
    final selected = <int>{};
    for (var seed = 0; seed < 100; seed++) {
      final choices = <List<int>>[];
      final path = choose(5, 20, seed, choices)!;
      if (choices.any((p) => p.last == 2) && choices.any((p) => p.last == 5)) {
        selected.add(path.last);
      }
    }
    expect(selected, containsAll([2, 5]));
    expect(choose(1, 2, 7), isNot([0, 1, 2]));
  });

  test('either foal can reach either free harness', () {
    for (final puzzle in puzzles.where((p) => p.elements.secondStart != null)) {
      final deal = ElementDeal(puzzle);
      final routes = visibleEscorts(deal);
      expect(
        routes.map((e) => (e.start, e.home)),
        unorderedEquals([
          for (final start in [deal.animalCell!, deal.secondFoal!])
            for (final home in deal.level.harnesses) (start, home),
        ]),
      );
    }
    final View view = (
      size: const VisibleSize(5, 1),
      board: const [Tile.water, Tile.stone, Tile.water, Tile.cup, Tile.water],
      goals: const {},
      moves: 1,
      hint: null,
      optional: false,
      rank: 3,
      diamonds: false,
      sparks: false,
      anchored: const <int>{},
    );
    expect(
      BlindPlayer(Persona.average, 7).choose(
        view,
        escorts: [
          for (final start in [0, 2])
            (
              start: start,
              home: 4,
              flight: false,
              elements: false,
              pair: false,
            ),
        ],
      ),
      [2, 3, 4],
    );
  });

  test('a lone escort remains visible with unfinished quotas', () {
    final View view = (
      size: const VisibleSize(4, 1),
      board: const [Tile.cup, Tile.water, Tile.salt, Tile.water],
      goals: const {Tile.salt: 1},
      moves: 8,
      hint: null,
      optional: false,
      rank: 2,
      diamonds: false,
      sparks: false,
      anchored: const <int>{},
    );
    final player = BlindPlayer(Persona.average, 7);
    final gesture = player.choose(
      view,
      escorts: [
        (start: 1, home: 3, flight: false, elements: false, pair: true),
      ],
    );
    expect(gesture, [1, 0]);
  });

  test('learners share decisions through 015 before average play diverges', () {
    for (final seed in [0, 7, 10000]) {
      final players = [
        for (final persona in [
          Persona.beginner,
          Persona.casual,
          Persona.average,
        ])
          BlindPlayer(persona, seed),
      ];
      var diverged = false;
      for (final (i, puzzle) in puzzles.take(30).indexed) {
        List<List<int>> history(BlindPlayer player) {
          player.beginDeal(seed);
          final paths = <List<int>>[];
          playBlind(
            puzzle,
            player,
            onTurn: (_, move, _, _) => paths.add(move.path),
          );
          return paths;
        }

        final learner = history(players.first);
        expect(history(players[1]), learner, reason: puzzle.id);
        final average = history(players.last);
        if (i < 15) {
          expect(average, learner, reason: puzzle.id);
        } else if (!equals(learner).matches(average, {})) {
          diverged = true;
        }
      }
      expect(diverged, isTrue);
    }
  });

  test(
    'delayed recognition needs feedback and survives independent retry copies',
    () {
      final p = BlindPlayer(Persona.average, 21, delayedLearning: true);
      final lesson = visible(ElementDeal(puzzles.first));
      final route = lesson.hint!;
      final kind = gesture(lesson, route);
      p.choose(lesson);
      expect(p.recalls(kind), isFalse);
      p.accepted(lesson, route, lesson.goals, followed: true);
      p.observe(lesson.goals);
      p.finishAttempt(won: false, remaining: lesson.goals);
      expect(p.recalls(kind), isTrue);
      final retry = p.fork()..beginDeal(22, retry: true);
      expect(retry.recalls(kind), isTrue);
      expect(retry.timingPriority(lesson.goals.keys.first), 0);
      final free = visible(ElementDeal(puzzles[16]));
      expect(free.goals.length, greaterThanOrEqualTo(2));
      final goal = free.goals.keys.first;
      for (var i = 0; i < 3; i++) {
        expect(retry.recognition(goal), closeTo(.5 + i / 6, 1e-8));
        final path = retry.choose(free)!;
        retry.accepted(free, path, const {}, followed: false);
        retry.observe(const {});
      }
      retry.beginDeal(23);
      expect(retry.recognition(goal), 1);
      expect(retry.focusBonus, 1);
      expect(p.recognition(goal), .5);
      expect(p.focusBonus, 0);
      expect(BlindPlayer(Persona.average, 21).recognition(goal), 1);
    },
  );

  test('practice requires visible progress and retries count only once', () {
    final lesson = visible(ElementDeal(puzzles.first));
    final free = visible(ElementDeal(puzzles[11]));
    int capacity(BlindPlayer player) {
      var largest = 0;
      for (var seed = 0; seed < 32; seed++) {
        final copy = player.fork()..beginDeal(seed);
        final paths = <List<int>>[];
        copy.choose(free, considered: paths);
        if (paths.length > largest) largest = paths.length;
      }
      return largest;
    }

    final player = BlindPlayer(Persona.average, 0);
    for (var i = 0; i < 30; i++) {
      player.beginDeal(i);
      player.choose(lesson);
      player.observe(lesson.goals);
    }
    expect(capacity(player), 7);
    for (var i = 0; i < 30; i++) {
      player.beginDeal(i, retry: true);
      player.choose(lesson);
      player.observe({});
    }
    expect(capacity(player), 7);
    final trained = player.fork();
    for (var i = 0; i < 29; i++) {
      trained.beginDeal(i);
      trained.choose(lesson);
      trained.observe({});
      if (i == 14) expect(capacity(trained), 8);
    }
    expect(capacity(trained), 9);
    expect(capacity(player), 7);
  });

  test('the Press and Empress hints appear on their scheduled lessons', () {
    final practice = visible(ElementDeal(puzzles[93]));
    expect(practice.hint, isNull);
    expect(practice.optional, isFalse);
    final empress = visible(ElementDeal(puzzles[94]));
    expect(empress.hint, isNotNull);
    expect(empress.optional, isTrue);
    expect(empress.board[empress.hint!.single], Tile.empress);
    final press = visible(ElementDeal(puzzles[81]));
    expect(press.hint, isNotNull);
    expect(press.optional, isTrue);
  });

  test(
    'shape estimates include hidden Scrolls, other suits and exposed targets',
    () {
      final deal = ElementDeal(puzzles[14], refillSeed: 95);
      final at = deal.size.parseCell;
      final corners = 'A1 G1 G3 A3'.split(' ').map(at).toList();
      for (final i in corners) {
        deal.board[i] = ElementTile.wand;
      }
      final hits = shapeHits(visible(deal), corners, Tile.wand, diamond: false);
      expect(deal.scrolls, containsAll([at('B4'), at('F4')]));
      expect(hits, containsAll([at('B2'), at('F2'), at('C2'), at('D2')]));
      expect(hits.intersection({at('B4'), at('F4'), at('C5')}), isEmpty);
      expect(hits, deal.inspect([...corners, corners.first])!.firstImpact);
    },
  );

  test('013 shows both scroll strokes and stops after release', () {
    final deal = ElementDeal(puzzles[12]);
    final scroll = deal.size.parseCell('E4');
    final first = visible(deal);
    expect(first.optional, isTrue);
    expect(first.size.underScrolls, isEmpty);
    expect(first.board[scroll], Tile.water);
    expect(first.hint!.last, scroll);
    expect(gesture(first, first.hint!), 'scroll');
    expect(deal.play(first.hint!), isTrue);
    final next = visible(deal);
    expect(next.size.halfOpenScrolls, {scroll});
    expect(next.hint!.last, scroll);
    final revealed = next.size.underScrolls[scroll]!;
    expect(next.size.scrollDirections, {scroll: (1, 0)});
    expect(visible(deal, null, {scroll}).size.scrollDirections, isEmpty);
    expect(next.board[scroll], Tile.water);
    expect(visible(deal, null, {scroll}).size.underScrolls, isEmpty);
    expect(visible(deal, null, const {}, false).hint, isNull);
    expect(deal.play(next.hint!), isTrue);
    expect(
      visible(deal).size.scrolls.length + deal.pendingUnits(ElementTile.scroll),
      2,
    );
    expect(visible(deal).size.underScrolls, isEmpty);
    expect(visible(deal).board[scroll], revealed);
    expect(visible(deal).hint, isNull);
    expect(visible(ElementDeal(puzzles[13])).hint, isNull);
  });

  test('013 adapts the next hint to the first trace', () {
    final deal = ElementDeal(puzzles[12]);
    final opening = deal.level.suggestions.last;
    expect(deal.play(opening), isTrue);
    final next = visible(deal).hint!;
    expect(next.last, opening.last);
    expect(deal.play(next), isTrue);
    expect(deal.scrolls, isNot(contains(opening.last)));
    final detour = ElementDeal(puzzles[12]);
    final path = 'A5 B5'.split(' ').map(detour.size.parseCell).toList();
    expect(detour.play(path), isTrue);
    expect(visible(detour).hint, isNull);
  });

  test('the stamp example is visible once and the reserve is absent', () {
    final deal = ElementDeal(puzzles[38]);
    final view = visible(deal);
    expect(view.hint, deal.level.suggestions.first);
    expect(view.optional, isTrue);
    expect(gesture(view, view.hint!), 'stamp');
    expect(() => view.hint!.clear(), throwsUnsupportedError);
    expect(deal.play(view.hint!), isTrue);
    expect(visible(deal).hint, isNull);
    expect(visible(ElementDeal(puzzles[19])).hint, isNull);
  });

  test('a taught fill transfers to new cells, suits and ranks within the attention limit', () {
    final lesson = visible(ElementDeal(puzzles[4]));
    final fresh = BlindPlayer(Persona.beginner, 0);
    final trained = fresh.fork();
    expect(trained.choose(lesson), lesson.hint);
    final next = (
      size: const VisibleSize(6, 3),
      board: [
        ...List.filled(12, Tile.coin2),
        Tile.sword,
        Tile.sword,
        Tile.sword,
        Tile.sword,
        Tile.blank,
        Tile.water,
      ],
      goals: {Tile.sword: 4},
      moves: 6,
      hint: null,
      optional: false,
      rank: 4,
      diamonds: false,
      sparks: false,
      anchored: <int>{},
    );
    int builds(BlindPlayer player) {
      var n = 0;
      for (var seed = 0; seed < 256; seed++) {
        player.beginDeal(seed);
        final paths = <List<int>>[];
        final move = player.choose(next, considered: paths);
        expect(paths.length, lessThanOrEqualTo(7));
        if (move!.last == 16 && move.length == 5) n++;
      }
      return n;
    }

    final copy = trained.fork();
    final count = builds(trained);
    expect(builds(copy), count);
    expect(count, greaterThan(builds(fresh)));
    expect(count, lessThan(256));
    expect(builds(fresh), builds(BlindPlayer(Persona.beginner, 0)));
  });

  test('watching a diamond increases recognition without unlocking it', () {
    final player = BlindPlayer(Persona.casual, 0);
    final lesson = visible(ElementDeal(puzzles[15]));
    expect(player.choose(lesson), lesson.hint);
    const x = Tile.water, c = Tile.coin;
    int spotted(BlindPlayer bot, bool enabled) {
      final view = (
        size: const VisibleSize(3, 3),
        board: [x, c, x, c, x, c, x, c, x],
        goals: {c: 1},
        moves: 5,
        hint: null,
        optional: false,
        rank: 3,
        diamonds: enabled,
        sparks: false,
        anchored: <int>{},
      );
      var count = 0;
      for (var seed = 0; seed < 256; seed++) {
        bot.beginDeal(seed);
        final paths = <List<int>>[];
        bot.choose(view, considered: paths);
        if (paths.isNotEmpty) count++;
      }
      return count;
    }

    expect(spotted(player, false), 0);
    expect(
      spotted(player, true),
      greaterThan(spotted(BlindPlayer(Persona.casual, 0), true)),
    );
  });

  test(
    'a demonstrated blast target transfers independently of a generic tap',
    () {
      final view = (
        size: const VisibleSize(5, 5),
        board: List.filled(25, Tile.coin2)..[12] = Tile.pope,
        goals: {Tile.salt: 1},
        moves: 5,
        hint: null,
        optional: false,
        rank: 7,
        diamonds: true,
        sparks: true,
        anchored: <int>{},
      );
      int aimed(int lesson) {
        final player = BlindPlayer(Persona.casual, 0);
        player.choose(visible(ElementDeal(puzzles[lesson - 1])));
        var hits = 0;
        for (int seed = 0; seed < 256; seed++) {
          player.beginDeal(seed);
          final paths = <List<int>>[];
          player.choose(view, considered: paths);
          if (paths.any((p) => {7, 11, 13, 17}.contains(p.first))) hits++;
        }
        return hits;
      }

      expect(aimed(135), greaterThan(aimed(121)));
    },
  );

  test('journey observation leaves persistent blind decisions unchanged', () {
    final player = BlindPlayer(Persona.average, 7);
    final control = BlindPlayer(Persona.average, 7);
    var longest = 0;
    for (final puzzle in puzzles) {
      player.beginDeal(7);
      control.beginDeal(7);
      final deal = JourneyDeal();
      var growth = 0;
      final run = playBlind(
        puzzle,
        player,
        onTurn: (before, stroke, after, considered) {
          for (final goal in after.entries) {
            final previous = before.goals[goal.key] ?? 0;
            if (goal.value > previous) {
              expect(goal.key, isIn([Tile.vine, Tile.ink, Tile.flower]));
              growth += goal.value - previous;
            }
          }
          deal.record(before, stroke, after, considered);
        },
      );
      final plain = playBlind(puzzle, control);
      expect(run.left, plain.left);
      expect(run.moves, plain.moves);
      expect(run.stars, plain.stars);
      expect(run.choices.opening, plain.choices.opening);
      expect(run.choices.used, plain.choices.used);
      expect(deal.guided + deal.free, run.moves);
      expect(deal.actions.keys.toSet(), run.choices.used);
      expect(deal.actions.keys, containsAll(deal.unaided));
      if (puzzle.elements.guide.isEmpty &&
          puzzle.elements.suggestions.isEmpty) {
        expect(deal.unaided, run.choices.used);
      }
      expect(deal.triggers.values.fold(0, (a, b) => a + b), deal.combos);
      expect(deal.peak >= 3, deal.big > 0);
      expect(deal.first == 0, deal.combos == 0);
      expect(deal.productive, lessThanOrEqualTo(deal.combos));
      expect(deal.comboUnits, greaterThanOrEqualTo(deal.productive));
      expect(
        deal.comboUnits + deal.otherUnits,
        deal.progress.values.fold<int>(0, (a, b) => a + b),
      );
      if (deal.guided == 0) {
        final quota = remaining(ElementDeal(puzzle)).values
            .fold<int>(0, (a, b) => a + b);
        final left = run.left.values.fold<int>(0, (a, b) => a + b);
        expect(deal.comboUnits + deal.otherUnits, quota + growth - left);
      }
      if (deal.peak > longest) longest = deal.peak;
    }
    expect(longest, greaterThanOrEqualTo(3));
  });

  test(
    'blind snapshots collapse indistinguishable stages and hide future lessons',
    () {
      final deal = ElementDeal(
        puzzles.lastWhere(
          (p) =>
              p.elements.guide.isEmpty &&
              p.elements.suggestions.isEmpty &&
              p.masked.every((cell) => cell >= 6) &&
              List.generate(
                6,
                (i) => i,
              ).every((i) => !ElementDeal(p).covered(i)),
        ),
      );
      deal.board.setAll(0, [
        ElementTile.settling,
        ElementTile.legacyFresh,
        ElementTile.forming,
        ElementTile.legacySemi,
        ElementTile.kindling,
        ElementTile.burning,
      ]);
      final v = visible(deal);
      expect(v.board.take(6), [
        Tile.salt,
        Tile.salt,
        Tile.semi,
        Tile.semi,
        Tile.sulfur,
        Tile.kindled,
      ]);
      deal.board.setAll(0, [
        ElementTile.salt,
        ElementTile.salt,
        ElementTile.semi,
        ElementTile.semi,
        ElementTile.sulfur,
        ElementTile.kindled,
      ]);
      final equivalent = visible(deal);
      expect(v.board, equivalent.board);
      for (final persona in Persona.values) {
        expect(
          BlindPlayer(persona, 47).choose(v),
          BlindPlayer(persona, 47).choose(equivalent),
        );
      }
      expect(v.optional, isFalse);
      expect(v.hint, isNull);
      expect(() => v.anchored.clear(), throwsUnsupportedError);
    },
  );

  test(
    'Purification estimates one hit per exposed element and skips obstacles',
    () {
      final view = (
        size: const VisibleSize(5, 3),
        board: [
          Tile.cup,
          Tile.cup,
          Tile.wand,
          Tile.salt,
          Tile.semi,
          Tile.cup,
          Tile.crystal,
          Tile.cup,
          Tile.iron,
          Tile.warpedIron,
          Tile.sword,
          Tile.cup,
          Tile.stone,
          Tile.wand,
          Tile.sulfur,
        ],
        goals: {Tile.salt: 3},
        moves: 5,
        hint: null,
        optional: false,
        rank: 3,
        diamonds: true,
        sparks: false,
        anchored: {13},
      );
      expect(diamondHits(view), {3, 4, 6, 14});
      final spark = (
        size: view.size,
        board: [...view.board.take(13), Tile.salt, Tile.sulfur],
        goals: view.goals,
        moves: view.moves,
        hint: null,
        optional: false,
        rank: view.rank,
        diamonds: true,
        sparks: true,
        anchored: <int>{},
      );
      final forward = Choices()..record(spark, [13, 14]);
      final back = Choices()..record(spark, [14, 13]);
      expect(forward.used, {'spark'});
      expect(forward.opening, isNot(back.opening));
      expect(gesture(view, [1, 5, 11, 7, 1]), 'diamond');
      expect(gesture(view, [1, 7, 11, 5, 1]), 'diamond');
    },
  );

  test('a blind player can discover a Copper and Mercury spark from visible pieces', () {
    final view = (
      size: const VisibleSize(3, 3),
      board: [Tile.mercury, Tile.copperIngot, ...List.filled(7, Tile.water)],
      goals: {Tile.mercury: 1, Tile.copperOre: 1},
      moves: 3,
      hint: null,
      optional: false,
      rank: 6,
      diamonds: true,
      sparks: true,
      anchored: <int>{},
    );
    final path = BlindPlayer(Persona.average, 0).choose(view)!;
    expect(path, unorderedEquals([0, 1]));
    expect(gesture(view, path), 'spark');
  });

  test('choice statistics count attempts, merge equivalent openings and exclude forced play', () {
    final forced = visible(ElementDeal(puzzles.first));
    final v = visible(ElementDeal(puzzles[11]));
    final w = v.size.columns;
    final a = Choices()..record(forced, forced.hint!);
    expect(a.opening, isNull);
    expect(a.used, isEmpty);
    a.record(v, [1, 2, w + 2, w + 1, 1]);
    a.record(v, [2, 1, w + 1, w + 2, 2]);
    final b = Choices()..record(v, [w + 1, w + 2, 2, 1, w + 1]);
    final c = Choices()..record(v, [1, w, 2 * w + 1, w + 2, 1]);
    final stats = ChoiceStats()
      ..add(a, true, 6)
      ..add(b, false, 20);
    stats.merge(
      ChoiceStats()
        ..add(b, true, 8)
        ..add(c, true, 10),
    );
    expect(stats.columns(4, 1, 3), [
      'diamond=1 rectangle=3',
      'diamond=1 rectangle=2',
      2,
      2,
      'rectangle@B1-C1-B2-C2',
      '0.6667',
      '0.6667',
      '1.0000',
      '7.0000',
      '10.0000',
      '0.5000',
      '1.8899',
    ]);
    expect(ChoiceStats().columns(1, 0, 0).skip(5).take(5), everyElement(''));
  });

  test('forced hints are followed and snapshots survive engine turns', () {
    final deal = ElementDeal(puzzles.first);
    final snapshot = visible(deal);
    final opening = [
      for (final (i, t) in deal.board.indexed)
        deal.covered(i) ? Tile.water : t.visibleTile,
    ];
    for (final p in Persona.values) {
      expect(BlindPlayer(p, 12).choose(snapshot), deal.lesson);
    }
    expect(deal.play(snapshot.hint!), isTrue);
    expect(snapshot.board, opening);
    expect(snapshot.moves, deal.remaining + 1);
    expect(() => snapshot.board.clear(), throwsUnsupportedError);
    expect(() => snapshot.goals.clear(), throwsUnsupportedError);
    expect(() => snapshot.hint!.clear(), throwsUnsupportedError);
  });

  test(
    'deal draws preserve lessons and cannot inform free opening decisions',
    () {
      final a = blindDeals(source, 73);
      final b = blindDeals(source, 174);
      final repeat = blindDeals(source, 73);
      for (final (i, puzzle) in puzzles.indexed) {
        final first = a[i].elements;
        expect(first.seed, repeat[i].elements.seed);
        expect(first.opening, puzzle.elements.opening);
        if (first.guide.isNotEmpty) {
          expect(first.seed, puzzle.elements.seed);
          continue;
        }
        expect(first.seed, isNot(b[i].elements.seed));
        final left = visible(ElementDeal(a[i]));
        final other = ElementDeal(b[i]);
        expect(other.gilded, left.size.gilded, reason: puzzle.id);
        final right = visible(other);
        for (final profile in Persona.values) {
          expect(
            BlindPlayer(profile, 42).choose(left),
            BlindPlayer(profile, 42).choose(right),
            reason: puzzle.id,
          );
        }
      }
    },
  );

  test('a different hidden refill seed cannot change the first choice', () {
    final index = puzzles.indexWhere((p) => p.elements.guide.isEmpty);
    final data = jsonDecode(source);
    data['puzzles'][index]['seed'] += 123;
    final altered = PuzzleCatalog.parse(jsonEncode(data)).puzzles[index];
    final a = visible(ElementDeal(puzzles[index]));
    final b = visible(ElementDeal(altered));
    expect(a.hint, isNull);
    for (final profile in Persona.values) {
      for (var seed = 0; seed < 16; seed++) {
        final gesture = BlindPlayer(profile, seed).choose(a);
        expect(gesture, isNotNull);
        expect(BlindPlayer(profile, seed).choose(b), gesture);
      }
    }
  });

  test('the player finds unlockable gestures using tiles alone', () {
    List<List<int>> scan(
      List<Tile> board, {
      int rank = 0,
      bool diamonds = false,
    }) {
      final view = (
        size: const VisibleSize(3, 3),
        board: board,
        goals: {Tile.cup: 3},
        moves: 5,
        hint: null,
        optional: false,
        rank: rank,
        diamonds: diamonds,
        sparks: false,
        anchored: <int>{},
      );
      final paths = <List<int>>[];
      final player = BlindPlayer(Persona.expert, 2);
      while (paths.length < 40) {
        final next = player.choose(
          view,
          rejected: paths,
          allowOptionalPowers: true,
        );
        if (next == null) return paths;
        paths.add(next);
      }
      fail('Repeated a rejected gesture');
    }

    const c = Tile.cup, x = Tile.water;
    const diamond = [x, c, x, c, x, c, x, c, x];
    expect(scan(diamond), isEmpty);
    expect(
      scan([c, c, Tile.stampedCup, x, x, x, x, x, x], rank: 2),
      contains(equals([0, 1, 2])),
    );
    expect(
      scan([c, c, Tile.stampedWand, x, x, x, x, x, x], rank: 2),
      isNot(contains(equals([0, 1, 2]))),
    );
    expect(
      scan([Tile.lovers, x, x, x, x, x, x, x, Tile.cup8], rank: 8),
      contains(equals([0, 8])),
    );
    expect(scan(diamond, diamonds: true), [
      [1, 5, 7, 3, 1],
    ]);
    const blank = [c, c, Tile.blank, x, x, x, x, x, x];
    expect(scan(blank), isNot(contains(equals([0, 1, 2]))));
    expect(scan(blank, rank: 2), contains(equals([0, 1, 2])));
    expect(
      scan([c, c, x, c, c, x, x, x, x]),
      contains(equals([0, 1, 4, 3, 0])),
    );
    expect(scan([c, x, c, x, x, x, c, x, c]), isEmpty);
  });

  test(
    'interest preserves guides and resolves the late campaign at every skill',
    () {
      for (final p in Persona.values) {
        final player = BlindPlayer(p, 33, interest: 100);
        final opening = visible(ElementDeal(puzzles.first));
        expect(player.choose(opening), opening.hint);
        for (final puzzle in puzzles.skip(99)) {
          player.beginDeal(33);
          final run = playBlind(puzzle, player);
          expect(run.left.isEmpty && !run.away, run.stars > 0);
          if (run.stars == 0) {
            if (run.takenOver) {
              expect(
                puzzle.elements.vines.isNotEmpty ||
                    puzzle.elements.stains.isNotEmpty,
                isTrue,
              );
              expect(run.moves, lessThan(puzzle.limit));
            } else {
              expect(run.moves, puzzle.limit);
            }
          }
        }
      }
    },
  );

  test('partial interest replays with a separate seeded attention draw', () {
    final puzzle = puzzles.last;
    final player = BlindPlayer(Persona.average, 7, interest: 50);
    final a = playBlind(puzzle, player);
    final b = playBlind(puzzle, BlindPlayer(Persona.average, 7, interest: 50));
    expect(
      [a.moves, a.stars, a.left, a.rejected],
      [b.moves, b.stars, b.left, b.rejected],
    );
  });

  test('difficulty players and retries use every available trump first', () {
    for (final trump in ElementTile.values.where((t) => t.trump)) {
      final deal = ElementDeal(puzzles[190]);
      final cross = deal.board.asMap().keys.firstWhere(
        (i) => deal.canPlaceArcana(i) && deal.size.neighbours(i).where(deal.canPlaceArcana).length >= 3,
      );
      final card = deal.size.neighbours(cross).firstWhere(deal.canPlaceArcana);
      deal.board[cross] = trump;
      deal.board[card] = ElementTile.coin2;
      final player = calibrationPlayer(Persona.average, 7);
      for (final trial in [player, player.fork()]) {
        final path = trial.choose(visible(deal))!;
        final action = deal.inspect(path)!;
        expect(deal.usesOptionalPower(action), isTrue, reason: trump.name);
        if (trump == ElementTile.pope) {
          expect(path, [card]);
          expect(action.resolutions.any((wave) => wave.echoOrigin != null), isTrue);
        } else {
          expect(path.first, cross, reason: trump.name);
        }
      }
    }
  });

  test('only the compulsory Fool is used on 019', () {
    final puzzle = puzzles[18];
    for (final persona in Persona.values) {
      final uses = <int>[];
      var turns = 0;
      playBlind(
        puzzle,
        BlindPlayer(persona, 4),
        onTurn: (view, stroke, _, _) {
          if (turns == 1) {
            expect(view.optional, isTrue);
            expect(view.hint, isNotNull);
          }
          if (view.board[stroke.path.first] == Tile.fool) uses.add(turns);
          turns++;
        },
      );
      expect(uses, [0]);
    }
  });

  test('independent actions replay without any reserve stock or awards', () {
    final player = BlindPlayer(Persona.average, 4);
    for (final puzzle in puzzles) {
      player.beginDeal(4);
      final replay = ElementDeal(puzzle);
      final run = playBlind(
        puzzle,
        player,
        onTurn: (view, stroke, _, _) {
          expect(view.board, visible(replay).board, reason: puzzle.id);
          if (replay.lesson == null || replay.level.optionalGuide) {
            expect(
              view.board[stroke.path.first].trump,
              isFalse,
              reason: puzzle.id,
            );
            expect(
              stroke.resolutions.any((wave) => wave.echoOrigin != null),
              isFalse,
              reason: puzzle.id,
            );
          }
          expect(replay.play(stroke.path), isTrue, reason: puzzle.id);
        },
      );
      expect(replay.finished, isTrue, reason: puzzle.id);
      expect(replay.won, run.stars > 0, reason: puzzle.id);
      expect(replay.moves, run.moves, reason: puzzle.id);
    }
  });

  test('a Bell batch or required Salt cannot force an automatic Rite', () {
    final puzzle = puzzles[136];
    final batch = ElementDeal(puzzle, refillSeed: 8);
    final at = batch.size.parseCell;
    batch.moves = puzzle.limit - 13;
    batch.board.fillRange(0, batch.board.length, ElementTile.water);
    batch.bellMarks.clear();
    final queued = batch.pendingUnits(ElementTile.bell);
    for (final goal in batch.level.goals.entries) {
      batch.progress[goal.key] =
          goal.value - (goal.key == ElementTile.bell ? queued : 0);
    }
    batch.board[at('E1')] = ElementTile.pope;
    batch.board[at('E2')] = ElementTile.coin2;
    final pair = [at('D1'), at('D2')];
    for (final cell in pair) {
      batch.board[cell] = ElementTile.cup;
    }
    expect(batch.usesOptionalPower(batch.inspect([at('E2')])!), isTrue);
    expect(batch.play(pair), isTrue);
    expect(batch.pendingUnits(ElementTile.bell), queued);
    expect(batch.repairedMove, isTrue);
    expect(batch.suppliedCells, unorderedEquals(pair));
    expect(pair.every((i) => batch.board[i].pip), isTrue);
    expect(batch.usesOptionalPower(batch.inspect(pair)!), isFalse);
    batch.board[at('G7')] = ElementTile.cup2;
    expect(batch.play(pair), isTrue);
    expect(batch.pendingUnits(ElementTile.bell), inExclusiveRange(0, queued));
    expect(batch.suppliedCells.any((i) => batch.board[i].rings), isTrue);
    expect(batch.usesOptionalPower(batch.inspect([at('G7')])!), isFalse);

    final isolated = ElementDeal(puzzles[190], refillSeed: 0);
    isolated.board.fillRange(0, isolated.board.length, ElementTile.water);
    isolated.board[isolated.size.parseCell('F1')] = ElementTile.cup2;
    isolated.board[isolated.size.parseCell('H7')] = ElementTile.pope;
    while (!isolated.finished && isolated.pendingUnits(ElementTile.salt) == 0) {
      final stroke = isolated.options().firstWhere((a) => !isolated.usesOptionalPower(a));
      expect(isolated.play(stroke.path), isTrue);
      expect(stroke.resolutions.any((w) => w.echoOrigin != null), isFalse);
    }
    expect(isolated.repairedMove, isTrue);
    expect(isolated.pendingUnits(ElementTile.salt), 1);
    expect(isolated.board, contains(ElementTile.pope));
    expect(isolated.options().any((a) => !isolated.usesOptionalPower(a)), isTrue);

    for (final (level, seed, campaign) in [
      (137, 30, true),
      (191, 46, true),
      (191, 453, false),
      (191, 615, false),
      (191, 947, false),
      (191, 78, false),
      (191, 1249, false),
      (191, 1774, false),
    ]) {
      final history = CampaignPace();
      final player = BlindPlayer(Persona.average, seed, style: calibrationStyle);
      var observed = false;
      final deals = campaign ? puzzles.take(level) : [puzzles[level - 1]];
      for (final (i, puzzle) in deals.indexed) {
        player.beginDeal(seed);
        final refill = campaign
            ? puzzle.elements.chooseRefillSeed(Random(seed ^ (i * 0x9e3779b9)))
            : seed;
        final deal = CampaignLaunch(puzzle, history).start(refillSeed: refill);
        if (i + 1 == deals.length) {
          final reserve = stockedReserve(ElementTile.pope, seed);
          expect(reserve.placeRandomly(deal, ElementTile.pope), isNotNull);
        }
        playBlind(
          puzzle,
          player,
          history: history,
          startingDeal: deal,
          decisionSeed: seed,
          onTurn: i + 1 != deals.length ? null : (_, stroke, _, _) {
            expect(stroke.resolutions.any((w) => w.echoOrigin != null), isFalse);
            if (deal.finished) return;
            final options = deal.options(followOptionalGuide: false);
            expect(options.any((a) => !deal.usesOptionalPower(a)), isTrue);
            observed |= deal.board.contains(ElementTile.pope);
          },
        );
      }
      expect(observed, isTrue, reason: 'Pope missing on $level');
    }
  });

  test('every persona can finish every deal and replay deterministically', () {
    for (final p in Persona.values) {
      final persistent = BlindPlayer(p, 4);
      for (final puzzle in puzzles) {
        persistent.beginDeal(4);
        final run = playBlind(puzzle, persistent);
        expect(run.moves, lessThanOrEqualTo(puzzle.limit));
        expect(run.left.isEmpty && !run.away, run.stars > 0);
        if (run.stars == 0) {
          if (run.takenOver) {
            expect(
              puzzle.elements.vines.isNotEmpty ||
                  puzzle.elements.stains.isNotEmpty,
              isTrue,
            );
            expect(run.moves, lessThan(puzzle.limit));
          } else {
            expect(run.moves, puzzle.limit);
          }
        }
      }
      final a = playBlind(puzzles.last, BlindPlayer(p, 300));
      final b = playBlind(puzzles.last, BlindPlayer(p, 300));
      expect(
        [a.moves, a.stars, a.left, a.rejected],
        [b.moves, b.stars, b.left, b.rejected],
      );
    }
  });
}
