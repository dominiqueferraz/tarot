import 'dart:math' as math;

import 'campaign_pace.dart';
import 'deal_score.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';

enum ElementMove {
  rectangle,
  diamond,
  trace,
  make,
  tap,
  renew,
  spark,
  transmute,
  sweep,
  crackFire,
  grow,
  equalize,
  order,
  attract,
  advance,
  solitude,
  revolution,
}

typedef ElementRefill = ({
  List<ElementTile> board,
  Map<int, int> falls,
  Map<int, int> wallStrength,
  Set<int> rooted,
  Set<int> presses,
  List<int> armed,
  Map<ElementTile, int> progress,
});
typedef ElementResolution = ({
  int? origin,
  int? echoOrigin,
  Map<int, int> reflections,
  Set<int> targets,
  Set<int> footprint,
  Set<int> disappearing,
  Map<int, ElementTile> absorbed,
  ElementRefill? refillBefore,
});
typedef MercurySpread = ({
  List<ElementTile> board,
  Map<int, int> falls,
  Set<int> converted,
  Set<int> flames,
  Set<int> explosions,
  Set<int> ironHits,
});

typedef _CascadeTail = ({ElementDeal state, Set<int> cells, Set<int> ageing});

class ElementStroke {
  ElementStroke._(
    this.kind,
    this.path,
    this.cells, {
    this.resolutions = const [],
    this.burnouts = const {},
    this.sparkLines = const [],
    this.sparkHits = const {},
    this.stoneDamage = 1,
    this.charge,
    this._tail,
  });
  final _CascadeTail? _tail;
  final List<ElementResolution> resolutions;
  final Set<int> burnouts;
  final List<List<int>> sparkLines;
  final Map<int, int> sparkHits;
  final int stoneDamage;
  final int? charge;
  int get attractionHeart => resolutions.first.origin!;
  int get attractedCard =>
      path.first == attractionHeart ? path.last : path.first;
  bool get cascades => resolutions.length > 1;
  bool get isShape =>
      kind == ElementMove.rectangle || kind == ElementMove.diamond;
  bool get hasAreaEffect => kind == ElementMove.trace
      ? charge != null || cascades || cells.length > path.length
      : kind != ElementMove.make;
  Set<int> get firstImpact => resolutions.isEmpty ? cells : waveImpact(0);

  Set<int> waveImpact(int index) {
    final wave = resolutions[index];
    final impact = {
      ...wave.targets,
      ...wave.absorbed.keys,
      ...wave.disappearing,
    };
    if (index == resolutions.length - 1) impact.removeAll(burnouts);
    return impact;
  }

  final ElementMove kind;
  final List<int> path;
  final Set<int> cells;
  Set<int> get _finalClear =>
      _tail?.cells ??
      switch (kind) {
        ElementMove.tap => {...cells, path.first},
        ElementMove.order => {...cells, path.first, resolutions.first.origin!},
        _ => cells,
      };
}

class ElementOutline {
  bool onEdge(int cell) => area.contains(cell) && !inside.contains(cell);
  ElementOutline(this.path, this.area, this.inside, this.diamond, this._size);
  final List<int> path;
  final Set<int> area, inside;
  final bool diamond;
  final BoardSize _size;
  late final _perimeter = [
    for (var i = 1; i < path.length; i++)
      ..._size.alignedSteps(path[i - 1], path[i]),
  ];

  bool _startsWith(List<int> stroke) {
    final start = _perimeter.indexOf(stroke.first);
    if (start < 0 || stroke.length > _perimeter.length) return false;
    return [1, -1].any(
      (direction) => stroke.indexed.every(
        (step) =>
            _perimeter[(start + direction * step.$1) % _perimeter.length] ==
            step.$2,
      ),
    );
  }
}

typedef _Opportunities = ({
  int score,
  int squares,
  int diamonds,
  int smallSquares,
  int smallDiamonds,
});

typedef _RefillRun = ({ElementTile? tile, int count});

class ElementDeal {
  ElementDeal(
    this.puzzle, {
    int? refillBudget,
    this.pace = RefillPace.standard,
    this.legacyRefills = false,
    this.elementCooldown = true,
    this.adaptiveRecovery = true,
    this.practicedShapes = false,
    this.legacyPace = false,
    this._legacyKennel = false,
    this.persistentHome = true,
    this.puppyOnlyEscape = false,
    this.legacyPowerMoves = 0,
    this.legacyShapeMoves = 0,
    this.legacySaltMoves = 0,
    this.legacySquareMoves = 0,
    this.legacySparkMoves = 0,
    this.legacyStoneMoves = 0,
    this.legacyFireMoves = 0,
    this.legacyDiamondMoves = 0,
    this.legacyFollowUpMoves = 0,
    this.legacyMercury = false,
    this.legacyConnectedSalt = false,
    this.legacyInteractions = false,
    this.legacySquirrel = false,
    this.refillSeed,
  }) : _refillBudget = refillBudget ?? puzzle.limit,
       _level = puzzle.elements,
       _masked = puzzle.masked,
       board = [...puzzle.elements.opening],
       rooted = Set.of(puzzle.elements.roots),
       presses = Set.of(puzzle.elements.presses),
       _wallStrength = Map.of(puzzle.elements.stones),
       _seed =
           (puzzle.elements.guide.isEmpty ? refillSeed : null) ??
           puzzle.elements.seed {
    if (animalCell case final dog?) {
      board[dog] = board[level.homeCell!] = ElementTile.water;
      for (final i in [?secondFoal, ...level.harnesses]) {
        board[i] = ElementTile.water;
      }
    }
  }

  final PuzzleDefinition puzzle;
  final RefillPace pace;
  final bool adaptiveRecovery;
  final bool practicedShapes;
  final bool legacyPace;
  int combinations = 0;
  int get outstanding => _remainingGoals + (animalCell == null ? 0 : 1);
  final bool legacyRefills;
  final bool elementCooldown;
  final int legacyPowerMoves;
  final int legacyShapeMoves;
  final int legacySaltMoves;
  final int legacySquareMoves;
  final int legacySparkMoves;
  final int legacyStoneMoves;
  final int legacyFireMoves;
  final int legacyDiamondMoves;
  final int legacyFollowUpMoves;
  final bool legacyMercury;
  final bool legacyConnectedSalt;
  final bool legacyInteractions;
  final bool legacySquirrel;
  bool get straightEscort => animal == Companion.squirrel && !legacySquirrel;

  bool _mixes(ElementTile tile) =>
      legacyInteractions ? tile.mixes : tile.traceableElement;

  bool _elementTarget(ElementTile tile) =>
      tile.traceableElement ||
      tile.isIron ||
      tile == ElementTile.silver ||
      tile == ElementTile.tin ||
      tile == ElementTile.antimony ||
      !legacyInteractions &&
          (tile == ElementTile.gold || tile == ElementTile.lead);

  bool _burnsThroughSalt(ElementMove kind) =>
      legacyInteractions &&
      kind == ElementMove.spark &&
      moves >= legacyFireMoves &&
      moves >= legacySparkMoves;

  bool get _legacyPowerRules => moves < legacyPowerMoves;
  final int? refillSeed;
  final int _refillBudget;
  ElementLevel _level;
  ElementLevel get level => _level;
  Set<int> _masked;
  Set<int> get masked => _masked;
  int _quarterTurns = 0;
  int get quarterTurns => _quarterTurns;
  late final facing = Map.of(level.facing);

  final List<ElementTile> board;
  final Set<int> rooted, presses;
  final progress = <ElementTile, int>{};
  int moves = 0, arrivals = 0;
  final fallRows = <int, int>{};
  int? formedAt;
  MercurySpread? lastSpread;
  Set<ElementTile>? _aged;
  Set<ElementTile> get lastAged => _aged ?? const {};

  void _age(int cell) {
    final tile = board[cell];
    final next = tile.aged;
    if (next != tile) _aged?.add(next);
    board[cell] = next;
  }

  Set<int> get _ageingPieces => {
    for (var i = 0; i < board.length; i++)
      if (board[i].agesAfterMove) i,
  };

  Set<int> _ageBeforeFall(Set<int> survivors) {
    final expired = <int>{};
    for (final cell in survivors) {
      if (board[cell] == ElementTile.burning) {
        expired.add(cell);
      } else {
        _age(cell);
      }
    }
    return expired;
  }

  late final blankLimit = math.min(
    4,
    (board.length - masked.length + 13) ~/ 14,
  );
  final Map<int, int> _wallStrength;
  int wallStrengthAt(int cell) => _wallStrength[cell] ?? 0;
  int _seed;
  int _scorelessMoves = 0;
  int _lastRescue = -100;
  int _saltArrivals = 0;
  late final _elementSupply = {
    for (final element in ElementLevel.stagedElements)
      element: level.opening.where((tile) => tile.goalKey == element).length,
  };
  Set<int> _lastCorners = const {};
  late final _columnArrivals = List.filled(
    math.max(size.columns, size.rows),
    0,
  );
  late final _columnRuns = List<_RefillRun>.filled(
    math.max(size.columns, size.rows),
    (tile: null, count: 0),
  );
  Set<int> _previousSalt = const {};
  Set<int> _repeatedSalt = const {};
  var _saltThisMove = <int>{};
  _RefillRun _uniformMoves = (tile: null, count: 0);
  ElementTile? _waveTile;
  bool _mixedWave = false;
  bool _pairThisMove = false;
  bool _pairCooldown = false;

  BoardSize get size => level.size;
  int get remaining => puzzle.limit - moves;
  late final stains = {...level.stains};
  Iterable<int> flightSteps(int cell) sync* {
    yield* size.neighbours(cell);
    if (animal == Companion.magpie) {
      for (final x in [-1, 1]) {
        for (final y in [-1, 1]) {
          final next = size.cellAt(
            size.columnOf(cell) + x,
            size.rowOf(cell) + y,
          );
          if (next != null) yield next;
        }
      }
    }
  }

  Map<int, int> get inkWarnings {
    final result = <int, int>{};
    for (final pool in _pools()) {
      final choices = {
        for (final c in pool)
          ...size
              .neighbours(c)
              .where(
                (i) =>
                    !stains.contains(i) &&
                    board[i].pip &&
                    !rooted.contains(i) &&
                    !result.containsValue(i),
              ),
      };
      if (choices.isNotEmpty) {
        result[pool.first] = choices.elementAt(
          (level.seed + pool.first * 17 + moves * 31) % choices.length,
        );
      }
    }
    return result;
  }

  Iterable<List<int>> _pools() sync* {
    final unseen = {...stains};
    while (unseen.isNotEmpty) {
      final pool = [unseen.first];
      unseen.remove(pool.first);
      for (var i = 0; i < pool.length; i++) {
        pool.addAll(size.neighbours(pool[i]).where(unseen.remove));
      }
      yield pool;
    }
  }

  void _spreadInk(Map<int, int> warnings, Set<int> cleared) {
    final next = <int>{};
    for (final pool in _pools()) {
      var cleaned = false;
      for (final c in pool) {
        if (cleared.contains(c) || size.neighbours(c).any(cleared.contains)) {
          cleaned = true;
        } else if (board[c].pip) {
          next.add(c);
        }
      }
      final target = warnings[pool.first];
      if (!cleaned &&
          target != null &&
          board[target].pip &&
          !rooted.contains(target) &&
          pool.any(next.contains)) {
        next.add(target);
      }
    }
    stains
      ..clear()
      ..addAll(next);
  }

  late int? animalCell = level.start;
  late int? secondFoal = level.secondStart;
  final harnessed = <int, bool>{};
  bool isDestination(int start, int cell) => animal == Companion.foals
      ? level.harnesses.contains(cell) && !harnessed.containsKey(cell)
      : destination(start) == cell;
  bool occupied(int i) =>
      isAnimal(i) || i == homeCell || level.harnesses.contains(i);
  late int? _home = level.homeCell;
  bool partnerMoved = false;
  List<int>? wander;
  Companion? get animal => level.companion;
  bool isAnimal(int cell) =>
      animalCell != null &&
      (cell == animalCell ||
          cell == secondFoal ||
          animal == Companion.serpents && cell == homeCell);
  int? destination(int? start) =>
      animal == Companion.foals && start != null && !companionHome
      ? (level.harnesses.where((i) => !harnessed.containsKey(i)).toList()..sort(
              (a, b) => distance(start, a).compareTo(distance(start, b)),
            ))
            .first
      : start != null && start == homeCell && isAnimal(start)
      ? animalCell
      : homeCell;
  bool isFlight(int cell) =>
      animal == Companion.owlet &&
      (masked.contains(cell) ||
          board[cell] == ElementTile.stone ||
          board[cell].isIron);

  int distance(int a, int b) =>
      (size.columnOf(a) - size.columnOf(b)).abs() +
      (size.rowOf(a) - size.rowOf(b)).abs();

  bool get companionHome => level.hasCompanion && animalCell == null;
  bool _legacyKennel;
  final bool persistentHome;
  final bool puppyOnlyEscape;
  ElementTile? escapeTile;
  int? get homeCell =>
      animal == Companion.foals ||
          persistentHome ||
          _legacyKennel ||
          animalCell != null
      ? _home
      : null;

  bool get beforeEscapeThreshold =>
      _remainingGoals > level.goals.values.reduce((a, b) => a + b) ~/ 2;

  bool _canReturnFrom(int landing) {
    final home = homeCell!;

    bool reaches(int start, int end) {
      final queue = <List<int>>[
        [start],
      ];
      final visited =
          <
            ({int cell, ElementTile? first, bool flew, bool wild, bool metal})
          >{};
      for (var i = 0; i < queue.length; i++) {
        final path = queue[i];
        for (final cell in flightSteps(path.last)) {
          if (cell == end) {
            if (straightEscort &&
                path.length > 1 &&
                !_straightStep(path[path.length - 2], path.last, cell)) {
              continue;
            }
            if (path.skip(1).any((c) => !isFlight(c))) return true;
            continue;
          }
          final next = [...path, cell];
          if (!canExtendEscort(next)) continue;
          final cards = next
              .skip(1)
              .where((c) => !isFlight(c))
              .map((c) => board[c]);
          if (visited.add((
            cell: cell,
            first: cards.firstOrNull?.base,
            flew: next.skip(1).any(isFlight),
            wild: cards.contains(ElementTile.wild),
            metal: cards.any(
              (t) =>
                  t.isCopper ||
                  t == ElementTile.nugget ||
                  t == ElementTile.mercury,
            ),
          ))) {
            queue.add(next);
          }
        }
      }
      return false;
    }

    return reaches(landing, home) ||
        animal == Companion.serpents && reaches(home, landing);
  }

  Iterable<ElementStroke> _mothOpenings() sync* {
    for (final (i, tile) in board.indexed) {
      if (!tile.pip || stains.contains(i)) continue;
      for (final j in size.neighbours(i)) {
        if (board[j].pip && board[j] != tile && !stains.contains(j)) {
          yield ElementStroke._(ElementMove.trace, [i, j], {i, j});
        }
      }
    }
  }

  void _escapeCompanion(int version) {
    if (version < 17) {
      _replayEscape(version);
      return;
    }
    final home = homeCell!;
    final routes = <int, List<int>>{
      home: [home],
    };
    final queue = [home];
    for (var i = 0; i < queue.length; i++) {
      final route = routes[queue[i]]!;
      if (route.length > 6) continue;
      for (final cell in size.neighbours(queue[i])) {
        if (masked.contains(cell) || routes.containsKey(cell)) continue;
        if (board[cell].isIron ||
            board[cell].directional ||
            board[cell] == ElementTile.stone) {
          continue;
        }
        routes[cell] = [...route, cell];
        queue.add(cell);
      }
    }
    var best = -1;
    int? landing;
    final openings = animal == Companion.moth
        ? _mothOpenings()
        : options(traceDepth: 2, includeShapes: false);
    for (final trace in openings) {
      if (trace.kind != ElementMove.trace || !board[trace.path.first].pip) {
        continue;
      }
      if (animal == Companion.magpie &&
          trace.path.any((i) => board[i] != ElementTile.coin)) {
        continue;
      }
      for (final cell in flightSteps(trace.path.first)) {
        if (stains.contains(cell)) continue;
        if (straightEscort &&
            !_straightStep(cell, trace.path.first, trace.path.last)) {
          continue;
        }
        final steps = distance(cell, home);
        if (!routes.containsKey(cell) ||
            steps < 4 ||
            !board[cell].pip ||
            trace.path.contains(cell) ||
            distance(trace.path.last, home) >= steps ||
            rooted.contains(cell) ||
            _canReturnFrom(cell)) {
          continue;
        }
        final score = (board[cell] == ElementTile.cup ? 0 : 4) + steps;
        if (score > best) {
          best = score;
          landing = cell;
        }
      }
    }
    if (landing == null) return;
    wander = routes[landing];
    escapeTile = board[landing];
    animalCell = landing;
    board[landing] = ElementTile.water;
    fallRows.remove(landing);
  }

  void _followCard(int target) {
    final from = animalCell!;
    for (final cell in size.neighbours(from)) {
      if (!board[cell].pip ||
          rooted.contains(cell) ||
          distance(cell, target) >= distance(from, target)) {
        continue;
      }
      board[from] = board[cell];
      board[cell] = ElementTile.water;
      animalCell = cell;
      if (_escorts([cell], 2).any((move) => move.cells.length >= 2)) {
        wander = [from, cell];
        fallRows.remove(cell);
        return;
      }
      animalCell = from;
      board[cell] = board[from];
      board[from] = ElementTile.water;
    }
  }

  void _replayEscape(int version) {
    final home = homeCell!;
    int? landing;
    var best = -1;
    for (final trace in options(traceDepth: 2, includeShapes: false)) {
      if (trace.kind != ElementMove.trace) continue;
      final returnsHome = size.neighbours(home).contains(trace.path.last);
      for (final cell in size.neighbours(trace.path.first)) {
        if (trace.path.contains(cell) || !board[cell].pip) continue;
        final distance =
            (size.columnOf(home) - size.columnOf(cell)).abs() +
            (size.rowOf(home) - size.rowOf(cell)).abs();
        if (distance > 3 || (version == 16 && distance < 2)) continue;
        final score =
            (returnsHome ? 10 : 0) +
            (board[cell] != ElementTile.cup ? 4 : 0) +
            distance;
        if (score > best) {
          best = score;
          landing = cell;
        }
      }
    }
    if (landing == null) return;
    escapeTile = board[landing];
    animalCell = landing;
    board[landing] = ElementTile.water;
    fallRows.remove(landing);
  }

  bool releaseLegacyKennel() {
    if (!_legacyKennel) return false;
    _legacyKennel = false;
    if (!companionHome) return false;
    _clearAndDrop(
      ElementMove.trace,
      const [],
      const {},
      expired: {level.homeCell!},
      stoneDamage: 1,
      traceForms: const {},
    );
    return true;
  }

  bool leadsCompanion(ElementStroke? stroke) =>
      stroke != null && isAnimal(stroke.path.first);

  bool canReachHome(ElementStroke? stroke) =>
      leadsCompanion(stroke) &&
      flightSteps(stroke!.path.last).contains(destination(stroke.path.first));

  bool canEnterHome(List<int> path) =>
      path.isNotEmpty &&
      isAnimal(path.first) &&
      flightSteps(path.last).contains(destination(path.first)) &&
      canExtendEscort([...path, destination(path.first)!]);

  bool _straightStep(int previous, int current, int next) =>
      next - current == current - previous;

  bool canExtendEscort(List<int> path) {
    final cards = <int>[];
    var flown = false;
    for (var i = 1; i < path.length; i++) {
      final cell = path[i];
      if (straightEscort &&
          i > 1 &&
          !_straightStep(path[i - 2], path[i - 1], cell)) {
        return false;
      }
      if (!flightSteps(path[i - 1]).contains(cell) ||
          stains.contains(cell) ||
          path.indexOf(cell) != i) {
        return false;
      }
      if (isDestination(path.first, cell)) {
        return i == path.length - 1 && (i == 1 || cards.isNotEmpty);
      }
      if (animal == Companion.magpie && board[cell] != ElementTile.coin) {
        return false;
      }
      if (isFlight(cell) && !flown) {
        flown = true;
        continue;
      }
      if (cards.isEmpty) {
        if (!board[cell].pip &&
            !(animal == Companion.eaglet && board[cell].traceableElement)) {
          return false;
        }
      } else if (animal == Companion.moth
          ? !board[cell].pip || board[cell] == board[cards.last]
          : !_extends(cards, cell)) {
        return false;
      }
      cards.add(cell);
    }
    return true;
  }

  ElementStroke? _escort(List<int> path) {
    if (path.length < 2 || !canExtendEscort(path) || isFlight(path.last)) {
      return null;
    }
    final home = destination(path.first);
    final cards = path
        .skip(1)
        .where((i) => !isDestination(path.first, i) && !isFlight(i))
        .toList();
    if (cards.isNotEmpty && board[cards.first].traceableElement) {
      final result = _trace(cards);
      if (board[path.last].hits > 1 && !_burnsThroughSalt(result.kind)) {
        return null;
      }
      return ElementStroke._(
        result.kind,
        path,
        result.cells,
        resolutions: result.resolutions,
        burnouts: result.burnouts,
        tail: result._tail,
      );
    }
    final cells = cards.toSet();
    if (animal == Companion.elephant) {
      final numbers = {
        for (final cell in size.neighbours(path.last))
          if (board[cell].numbered) cell,
      };
      if (numbers.isNotEmpty) {
        return _resolve(ElementMove.trace, path, cells, numbers);
      }
    }
    if (animal == Companion.ram && path.last != home) {
      final step = path[1] - path.first;
      final wall = path.last + step;
      if (path.indexed.every((p) => p.$2 == path.first + p.$1 * step) &&
          size.neighbours(path.last).contains(wall) &&
          (board[wall].isIron || board[wall] == ElementTile.stone)) {
        return ElementStroke._(
          ElementMove.trace,
          path,
          {...cells, wall},
          stoneDamage: moves < legacyStoneMoves ? wallStrengthAt(wall) : 1,
          charge: wall,
        );
      }
    }
    if (level.hasPhosphorus) {
      return _resolve(ElementMove.trace, path, cells, {});
    }
    return ElementStroke._(ElementMove.trace, path, cells);
  }

  Iterable<ElementStroke> _escorts(List<int> path, int remaining) sync* {
    for (final cell in flightSteps(path.last)) {
      final next = [...path, cell];
      if (!canExtendEscort(next)) continue;
      if (isDestination(path.first, cell)) {
        yield _escort(next)!;
      } else if (remaining > 0 || isFlight(cell)) {
        final action = _escort(next);
        if (action != null) yield action;
        yield* _escorts(next, remaining - (isFlight(cell) ? 0 : 1));
      }
    }
  }

  bool get won =>
      (!level.hasCompanion || companionHome) &&
      level.goals.entries.every((e) => (progress[e.key] ?? 0) >= e.value);
  bool get finished => won || remaining == 0;
  bool canPlaceArcana(int cell) =>
      !finished &&
      (lesson == null || level.optionalGuide) &&
      cell >= 0 &&
      cell < board.length &&
      board[cell].pip &&
      !stains.contains(cell) &&
      !rooted.contains(cell);
  int get freeMoves => math.max(0, moves - puzzle.compulsoryMoves);
  final _score = DealScore();
  int get points => _score.total(stars: stars, movesLeft: remaining);
  int get stars => won ? starsForClear(puzzle, moves) : 0;

  static int starsForClear(PuzzleDefinition puzzle, int moves) {
    if (moves <= puzzle.par) return 3;
    if (moves <= puzzle.twoStarMoves) return 2;
    return 1;
  }

  List<int>? get lesson =>
      moves < level.guide.length ? level.guide[moves] : null;

  bool _missedTurn = false;
  List<int>? get tutorialStep =>
      puzzle.id == '095' || _missedTurn ? null : lesson;

  static final _layoutOutlines = Expando<List<ElementOutline>>();
  List<ElementOutline>? _outlinesForTurn;
  List<ElementOutline> get outlines => _outlinesForTurn ??= quarterTurns == 0
      ? _layoutOutlines[puzzle] ??= _outlines().toList()
      : _outlines().toList();
  Iterable<ElementOutline> _outlines() sync* {
    for (var y = 0; y < size.rows; y++) {
      for (var x = 0; x < size.columns; x++) {
        for (var right = x + 1; right < size.columns; right++) {
          for (var bottom = y + 1; bottom < size.rows; bottom++) {
            final shape = _outline([
              size.cellAt(x, y)!,
              size.cellAt(right, y)!,
              size.cellAt(right, bottom)!,
              size.cellAt(x, bottom)!,
            ], false);
            if (shape != null) yield shape;
          }
        }
        if (!puzzle.allowsDiamonds) continue;
        for (
          var r = 1;
          x - r >= 0 && x + r < size.columns && y + 2 * r < size.rows;
          r++
        ) {
          final c = [
            size.cellAt(x, y)!,
            size.cellAt(x + r, y + r)!,
            size.cellAt(x, y + 2 * r)!,
            size.cellAt(x - r, y + r)!,
          ];
          final shape = _outline(c, true);
          if (shape != null) yield shape;
        }
      }
    }
  }

  ElementOutline? _outline(List<int> corners, bool diamond) {
    final area = <int>{}, inside = <int>{};
    for (var cell = 0; cell < board.length; cell++) {
      final covered = diamond
          ? size.coversDiamond(corners, cell)
          : size.coversCell(corners, cell);
      if (!covered) continue;
      final edge = diamond
          ? size.onDiamondPerimeter(corners, cell)
          : size.onRectanglePerimeter(corners, cell);
      if (edge && masked.contains(cell)) return null;
      if (!edge) inside.add(cell);
      area.add(cell);
    }
    return ElementOutline(
      [...corners, corners.first],
      area,
      inside,
      diamond,
      size,
    );
  }

  bool _blocked(ElementOutline shape) =>
      stains.any(shape.onEdge) ||
      secondFoal != null && shape.onEdge(secondFoal!) ||
      level.harnesses.any(shape.onEdge) ||
      facing.keys.any(shape.onEdge) ||
      animalCell != null && shape.onEdge(animalCell!) ||
      homeCell != null && shape.onEdge(homeCell!) ||
      _wallStrength.isNotEmpty &&
          _wallStrength.keys.any(
            (cell) => shape.area.contains(cell) && !shape.inside.contains(cell),
          ) ||
      level.ironCells.isNotEmpty &&
          level.ironCells.any(
            (cell) =>
                board[cell].isIron &&
                shape.area.contains(cell) &&
                !shape.inside.contains(cell),
          );

  bool _matching(ElementOutline shape, [List<int>? traced]) {
    if (_blocked(shape)) return false;
    var mark = board[shape.path.first];
    if (mark == ElementTile.wild) {
      for (final i in shape.path.take(4)) {
        if (board[i] != ElementTile.wild) {
          mark = board[i];
          break;
        }
      }
    }
    if (!mark.pip && !mark.traceableElement) return false;
    for (final i in shape.path.take(4)) {
      final tile = board[i];
      if (tile == ElementTile.wild) {
        if (!mark.pip && !mark.element) return false;
        if (traced != null && !mark.tracesWith(inheritedTile(traced, i))) {
          return false;
        }
      } else if (!mark.tracesWith(tile)) {
        return false;
      }
    }
    return true;
  }

  ElementTile inheritedTile(List<int> path, int cell) {
    if (board[cell] != ElementTile.wild) return board[cell];
    if (path.length >= 5 && path.first == path.last) {
      final corners = size.rectangleCorners(path) ?? size.diamondCorners(path);
      if (corners != null) {
        final corner = corners.indexOf(cell);
        if (corner < 0) return ElementTile.wild;
        for (var distance = 1; distance < corners.length; distance++) {
          final previous = board[corners[(corner - distance) % corners.length]];
          if (previous != ElementTile.wild) return previous.base;
        }
        return ElementTile.wild;
      }
    }
    var previous = path.indexOf(cell) - 1;
    while (previous >= 0 && board[path[previous]] == ElementTile.wild) {
      previous--;
    }
    return previous < 0 ? ElementTile.wild : board[path[previous]].base;
  }

  List<int> _shapePath(ElementOutline shape) {
    if (board[shape.path.first] != ElementTile.wild) return shape.path;
    final corners = shape.path.take(4).toList();
    final start = corners.indexWhere((i) => board[i] != ElementTile.wild);
    return [...corners.skip(start), ...corners.take(start), corners[start]];
  }

  bool _extends(List<int> path, int cell) {
    if (stains.contains(cell)) return false;
    final first = board[path.first], next = board[cell];
    if (next == ElementTile.wild) {
      return first.pip ||
          first.element &&
              !path.any(
                (i) =>
                    board[i].isCopper ||
                    board[i].isPhosphorus ||
                    board[i] == ElementTile.nugget ||
                    board[i] == ElementTile.mercury,
              );
    }
    if (first.tracesWith(next)) return true;
    return level.sulfurLines &&
        _mixes(first) &&
        _mixes(next) &&
        (next.element || !path.any((i) => board[i] == ElementTile.wild));
  }

  bool canContinueElementStroke(List<int> path) {
    final first = board[path.first];
    if (!first.traceableElement) {
      return true;
    }
    if (path.indexed
        .skip(1)
        .every(
          (step) =>
              _extends(path, step.$2) &&
              size.neighbours(path[step.$1 - 1]).contains(step.$2),
        )) {
      return true;
    }
    return outlines.any(
      (outline) =>
          outline.area.contains(path.first) &&
          !outline.inside.contains(path.first) &&
          outline._startsWith(path) &&
          _matching(outline),
    );
  }

  Iterable<int> get _purificationTargets sync* {
    yield* _wallStrength.keys;
    yield* rooted;
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (tile.frozen ||
          (legacyInteractions
              ? tile.grain || tile.isPhosphorus || tile.isIron
              : _elementTarget(tile))) {
        yield i;
      }
    }
  }

  ElementTile? _nearestPip(int cell) {
    final column = size.columnOf(cell);
    final row = size.rowOf(cell);
    final limit = math.max(size.columns, size.rows);
    for (var radius = 1; radius < limit; radius++) {
      var x = column;
      var y = row - radius;
      for (final (direction, steps) in [
        (BoardDirection.east, radius),
        (BoardDirection.south, 2 * radius),
        (BoardDirection.west, 2 * radius),
        (BoardDirection.north, 2 * radius),
        (BoardDirection.east, radius),
      ]) {
        for (var step = 0; step < steps; step++) {
          final index = size.cellAt(x, y);
          if (index != null && board[index].pip) return board[index];
          x += direction.dx;
          y += direction.dy;
        }
      }
    }
    return null;
  }

  ElementStroke _shape(ElementOutline o, List<int> path) {
    final mark = inheritedTile(path, o.path.first);
    final legacy = moves < legacyShapeMoves || _legacyPowerRules;
    final fills = <int, ElementTile>{
      if (!legacy)
        for (final i in o.inside)
          if (board[i].blankCard)
            if ((mark.pip ? mark : _nearestPip(i)) case final suit?)
              if (board[i].absorbs(suit)) i: suit.filledCard(2),
    };
    if (legacy && o.diamond) {
      final targets = _purificationTargets.toSet();
      if (targets.isEmpty && !_legacyPowerRules) {
        targets.addAll(o.path.take(4));
      }
      return _resolve(ElementMove.diamond, path, targets, {});
    }
    return _resolve(
      o.diamond ? ElementMove.diamond : ElementMove.rectangle,
      path,
      {
        if (o.diamond) ..._purificationTargets,
        for (final (i, tile) in board.indexed)
          if (mark.tracesWith(tile) ||
              tile == ElementTile.wild && o.path.contains(i))
            i,
      },
      {
        for (final (i, tile) in board.indexed)
          if (tile.numbered && tile.cardSuit == mark) i,
      },
      shapeAbsorption: fills,
    );
  }

  static const _saltMark = 1 << 4, _sulfurMark = 1 << 5;
  static const _elementMarks = _saltMark | _sulfurMark;
  static const _mixedMark = 1 << 8;
  static const _wildMarks = (1 << 6) - 1;
  static const _copperMark = 1 << 6, _mercuryMark = 1 << 7;
  static final _traceMarks = [
    for (final tile in ElementTile.values)
      tile.pip
          ? 1 << tile.index
          : tile.grain
          ? _saltMark
          : tile.isSulfur
          ? _sulfurMark
          : tile.isCopper
          ? _copperMark
          : tile == ElementTile.nugget
          ? 1 << 9
          : tile == ElementTile.mercury
          ? _mercuryMark
          : tile.isPhosphorus
          ? 1 << 9
          : tile == ElementTile.wild
          ? _wildMarks
          : 0,
  ];

  _Opportunities _opportunities(
    List<ElementTile> tiles,
    List<ElementOutline> shapes,
  ) {
    final marks = [for (final tile in tiles) _traceMarks[tile.index]];
    var score = 0,
        squares = 0,
        diamonds = 0,
        smallSquares = 0,
        smallDiamonds = 0;
    for (final shape in shapes) {
      final p = shape.path;
      final match = marks[p[0]] & marks[p[1]] & marks[p[2]] & marks[p[3]];
      if (match == 0 || match == _wildMarks) continue;
      final square =
          size.columnOf(p[1]) - size.columnOf(p[0]) ==
          size.rowOf(p[2]) - size.rowOf(p[1]);
      if (shape.diamond) {
        diamonds++;
        if (shape.area.length == 5) smallDiamonds++;
      } else if (square) {
        squares++;
        if (shape.area.length == 4) smallSquares++;
      }
      score += shape.diamond
          ? 12
          : square
          ? 9
          : 6;
    }
    if (level.sulfurLines) {
      for (var i = 0; i < marks.length; i++) {
        if (_mixes(tiles[i])) marks[i] |= _mixedMark;
        if (tiles[i].element) marks[i] |= _elementMarks;
      }
    }
    int trace(int first, int middle, int last) {
      final common = first & middle & last;
      return common != 0 &&
              common != _wildMarks &&
              (first != _wildMarks || last != _wildMarks)
          ? 1
          : 0;
    }

    for (var i = 0; i < marks.length; i++) {
      final center = marks[i];
      if (center == 0) continue;
      final x = size.columnOf(i), width = size.columns;
      final right = x + 1 < width ? marks[i + 1] : 0;
      final below = i + width < marks.length ? marks[i + width] : 0;
      if ((center & right) != 0 && (center & right) != _wildMarks) score++;
      if ((center & below) != 0 && (center & below) != _wildMarks) score++;
      final left = x > 0 ? marks[i - 1] : 0;
      final above = i >= width ? marks[i - width] : 0;
      score += 2 * (trace(left, center, right) + trace(above, center, below));
      score +=
          trace(left, center, above) +
          trace(left, center, below) +
          trace(right, center, above) +
          trace(right, center, below);
    }
    return (
      score: score,
      squares: squares,
      diamonds: diamonds,
      smallSquares: smallSquares,
      smallDiamonds: smallDiamonds,
    );
  }

  Set<int> _ballTargets(int start) {
    final pips = <int>[], spare = <int>[];
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (rooted.contains(i) || presses.contains(i)) continue;
      if (tile.pip) {
        pips.add(i);
      } else if (tile != ElementTile.water &&
          tile != ElementTile.stone &&
          tile != ElementTile.lead &&
          tile != ElementTile.gold &&
          tile != ElementTile.nugget &&
          !tile.isIron &&
          !tile.directional &&
          tile != ElementTile.wild) {
        spare.add(i);
      }
    }
    if (pips.length + spare.length < 4) return {};
    final random = math.Random(_seed ^ start ^ moves);
    final shapes = outlines.where((o) => !_blocked(o)).toList();
    var best = <int>{}, fewestContacts = 7, bestScore = -1;
    bool touching(int i, int j) =>
        (size.columnOf(i) - size.columnOf(j)).abs() <= 1 &&
        (size.rowOf(i) - size.rowOf(j)).abs() <= 1;
    final preview = _previewDeal();
    for (var sample = 0; sample < 24; sample++) {
      pips.shuffle(random);
      final candidates = [
        ...pips,
        if (pips.length < 4) ...(spare..shuffle(random)),
      ];
      final chosen = <int>{};
      var contacts = 0;
      while (chosen.length < 4) {
        var lowest = 5, next = -1;
        for (final i in candidates) {
          if (chosen.contains(i)) continue;
          final count = chosen.where((j) => touching(i, j)).length;
          if (count < lowest) {
            lowest = count;
            next = i;
            if (lowest == 0) break;
          }
        }
        chosen.add(next);
        contacts += lowest;
      }
      if (contacts > fewestContacts) continue;
      preview._copySupplyAndBoard(this);
      preview._clearAndDrop(
        ElementMove.transmute,
        [start],
        chosen,
        expired: preview._ageBeforeFall(
          preview._ageingPieces.difference(chosen),
        ),
        stoneDamage: 1,
        traceForms: const {},
      );
      final score = _opportunities(preview.board, shapes).score;
      if (contacts < fewestContacts || score > bestScore) {
        best = chosen;
        bestScore = score;
        fewestContacts = contacts;
      }
    }
    if (fewestContacts == 0) return best;
    final candidates = [...pips, ...spare];
    final separated = <int>[];
    bool place(int from, int sparesLeft) {
      if (separated.length == 4) return true;
      for (var j = from; j <= candidates.length - (4 - separated.length); j++) {
        final cell = candidates[j];
        final cost = board[cell].pip ? 0 : 1;
        if (cost > sparesLeft) break;
        if (separated.any((other) => touching(cell, other))) continue;
        separated.add(cell);
        if (place(j + 1, sparesLeft - cost)) return true;
        separated.removeLast();
      }
      return false;
    }

    for (
      var allowance = 0;
      allowance <= math.min(4, spare.length);
      allowance++
    ) {
      if (place(0, allowance)) return separated.toSet();
    }
    return best;
  }

  List<int> get _shuffleCells => [
    for (var i = 0; i < board.length; i++)
      if (board[i] != ElementTile.water &&
          board[i] != ElementTile.stone &&
          !board[i].isIron &&
          !board[i].directional &&
          board[i] != ElementTile.lead &&
          !rooted.contains(i) &&
          !presses.contains(i))
        i,
  ];

  void _shuffleBoard(Set<int> ageing, Set<int> incoming) {
    final cells = _shuffleCells;
    final random = math.Random(_seed ^ moves);
    final teaching = puzzle.awardsFool && lesson != null;
    final improve = random.nextBool() || teaching;
    final shapes = outlines.where((o) => !_blocked(o)).toList();
    final preview = _previewDeal();
    final sources = List.generate(board.length, (i) => i);

    Set<int> remap(Set<int> original) => {
      for (var i = 0; i < sources.length; i++)
        if (original.contains(sources[i])) i,
    };

    _Opportunities evaluate() {
      preview._copySupplyAndBoard(this);
      for (final i in cells) {
        preview.board[i] = board[sources[i]];
      }
      if (level.archive) {
        preview._finishArchiveMove(
          remap(ageing),
          remap(incoming),
          false,
          shuffled: true,
        );
      }
      preview.moves++;
      return _opportunities(preview.board, shapes);
    }

    int bestGain() {
      var gain = 0;
      for (final shape in shapes) {
        if (preview._matching(shape)) {
          final move = preview._shape(shape, preview._shapePath(shape));
          gain = math.max(gain, preview.gains(move));
        }
      }
      return gain;
    }

    final base = evaluate();
    final initialGain = bestGain();
    final compact = [
      for (final shape in shapes)
        if ((shape.area.length == 4 ||
                shape.diamond && shape.area.length == 5) &&
            shape.path.every(cells.contains))
          shape,
    ];
    final diamonds = compact.where((o) => o.diamond).toList();
    final squares = compact.where((o) => !o.diamond).toList();
    final pieces = List.of(cells);
    void complete(List<ElementOutline> shapes) {
      if (shapes.isEmpty) return;
      final shape = shapes[random.nextInt(shapes.length)];
      final mark = teaching && shape.diamond
          ? ElementTile.salt
          : board[sources[shape.path.first]].base;
      if (!mark.pip && !mark.traceableElement) return;
      for (final corner in shape.path.take(4)) {
        if (mark.tracesWith(board[sources[corner]])) continue;
        final donor = pieces
            .where(
              (i) =>
                  !shape.path.contains(i) && mark.tracesWith(board[sources[i]]),
            )
            .firstOrNull;
        if (donor == null) return;
        final swap = sources[corner];
        sources[corner] = sources[donor];
        sources[donor] = swap;
      }
    }

    List<int>? best;
    bool consider() {
      if (cells.every((i) => board[i] == board[sources[i]])) return false;
      final result = evaluate();
      if (result.score < base.score ||
          result.squares < base.squares ||
          result.diamonds < base.diamonds ||
          result.smallSquares < base.smallSquares ||
          result.smallDiamonds < base.smallDiamonds) {
        return false;
      }
      final extra =
          result.smallSquares > base.smallSquares ||
          result.smallDiamonds > base.smallDiamonds;
      if (!improve && extra || bestGain() < initialGain) return false;
      best = List.of(sources);
      return teaching
          ? result.smallSquares > 0 && result.smallDiamonds > 0
          : !improve || extra;
    }

    for (var sample = 0; sample < 64; sample++) {
      pieces.shuffle(random);
      final count = teaching || sample < 12
          ? cells.length
          : math.min(cells.length, 2 + sample % 4);
      for (final i in cells) {
        sources[i] = i;
      }
      for (var j = 0; j < count; j++) {
        sources[pieces[j]] = pieces[(j + 1) % count];
      }
      if (teaching) {
        complete(squares);
        complete(diamonds);
      } else if (improve) {
        complete(compact);
      }
      if (consider()) break;
    }
    if (best == null) {
      for (final i in cells) {
        sources[i] = i;
      }
      for (final a in cells) {
        for (final b in cells) {
          if (a >= b || board[a] == board[b]) continue;
          sources[a] = b;
          sources[b] = a;
          consider();
          sources[a] = a;
          sources[b] = b;
          if (best != null) break;
        }
        if (best != null) break;
      }
    }
    fallRows.clear();
    if (best == null) return;
    sources.setAll(0, best!);
    board.setAll(0, [for (final i in sources) board[i]]);
    for (final set in [ageing, incoming]) {
      final moved = remap(set);
      set
        ..clear()
        ..addAll(moved);
    }
  }

  Iterable<int> get solitudeTargets sync* {
    for (final (i, tile) in board.indexed) {
      if (tile.pip &&
          !rooted.contains(i) &&
          !stains.contains(i) &&
          !size.neighbours(i).any((j) => board[j] == tile)) {
        yield i;
      }
    }
  }

  ElementStroke? inspect(List<int> path) {
    if (path.isEmpty || path.any((i) => i < 0 || i >= board.length)) {
      return null;
    }
    if (stains.isNotEmpty &&
        path.any((i) => stains.contains(i) && board[i].pip)) {
      return null;
    }
    if (isAnimal(path.first)) return _escort(path);
    if (occupied(path.last)) return null;
    final start = path.first, tile = board[start];
    if (tile == ElementTile.wheel && BoardTurn.isChoice(path)) {
      return _simple(ElementMove.revolution, path, {start}, start);
    }
    if (tile == ElementTile.justice && path.length == 1) {
      final upgrades = {
        for (final (i, card) in board.indexed)
          if (card.numbered && card.rank < level.maxRank && !rooted.contains(i))
            i: card.grown!,
      };
      return upgrades.isEmpty
          ? null
          : _simple(
              ElementMove.equalize,
              path,
              upgrades.keys.toSet(),
              start,
              upgrades,
            );
    }
    if (path.length == 2 &&
        (tile == ElementTile.lovers && board[path.last].numbered ||
            tile.numbered && board[path.last] == ElementTile.lovers)) {
      final heart = tile.numbered ? path.last : start;
      final card = tile.numbered ? start : path.last;
      final ready = _previewDeal().._copySupplyAndBoard(this);
      ready.board[heart] = board[card];
      ready.board[card] = ElementTile.lovers;
      return ready._resolve(
        ElementMove.attract,
        path,
        {card},
        {heart},
        prepared: true,
      );
    }
    if (path.length == 1) {
      if (tile == ElementTile.hermit) {
        final isolated = solitudeTargets.toSet();
        if (isolated.isEmpty) return null;
        return _resolve(ElementMove.solitude, path, {start, ...isolated}, {});
      }
      if (tile == ElementTile.chariot) {
        final targets = {
          for (final (i, t) in board.indexed)
            if (_elementTarget(t)) i,
        };
        if (targets.isEmpty && !board.contains(ElementTile.lead)) return null;
        return _resolve(ElementMove.advance, path, {start, ...targets}, {});
      }
      if (tile == ElementTile.emperor) {
        final cards = {
          for (var i = 0; i < board.length; i++)
            if (board[i].numbered) i,
        };
        return cards.isEmpty
            ? null
            : _resolve(ElementMove.order, path, {}, cards);
      }
      if (tile == ElementTile.empress) {
        final targets = {
          for (final cell in size.neighbours(start))
            if (!rooted.contains(cell) &&
                (board[cell].rank < 6 || board[cell].rank < level.maxRank) &&
                board[cell].grown != null)
              cell,
        };
        return targets.isEmpty
            ? null
            : _simple(ElementMove.grow, path, targets, start);
      }
      if (tile.popess) {
        final row = tile == ElementTile.popessRow;
        return _resolve(ElementMove.sweep, path, {
          for (var i = 0; i < board.length; i++)
            if ((row
                    ? size.rowOf(i) == size.rowOf(start)
                    : size.columnOf(i) == size.columnOf(start)) &&
                board[i] != ElementTile.water)
              i,
        }, {});
      }
      if (tile == ElementTile.magician) {
        final targets = _ballTargets(start);
        if (targets.length < 4) return null;
        return _simple(ElementMove.transmute, path, targets, start);
      }
      if (tile == ElementTile.fool) {
        return _simple(ElementMove.renew, path, {}, start);
      }
      if (!tile.numbered && tile != ElementTile.antimony) return null;
      return _resolve(ElementMove.tap, path, <int>{}, {start});
    }
    if (path.last == start) {
      final corners = size.rectangleCorners(path) ?? size.diamondCorners(path);
      if (corners == null || tile == ElementTile.wild) return null;
      for (final shape in outlines) {
        if (shape.path.take(4).every(corners.contains) &&
            _matching(shape, path)) {
          return _shape(shape, path);
        }
      }
      return null;
    }
    if ((!tile.pip && !tile.traceableElement) ||
        path.toSet().length != path.length) {
      return null;
    }
    final fillsCard = board[path.last].blankCard;
    final pipCount = path.length - (fillsCard ? 1 : 0);
    if (fillsCard &&
        (!tile.pip ||
            !board[path.last].acceptsTrace(tile) ||
            pipCount < 2 ||
            pipCount > level.maxRank)) {
      return null;
    }
    for (var i = 1; i < path.length; i++) {
      if ((i < pipCount &&
              !_extends(path, path[i]) &&
              !(i == path.length - 1 &&
                  board[path[i]].frozen &&
                  board[path[i]].cardSuit == tile)) ||
          !size.neighbours(path[i - 1]).contains(path[i])) {
        return null;
      }
    }
    return fillsCard ? _fill(path) : _trace(path);
  }

  ElementStroke _fill(List<int> path) {
    if (board[path.last] != ElementTile.cracked) {
      final cells = path.toSet();
      if (level.hasPhosphorus) {
        cells.addAll(_nearbyPhosphorus(path.take(path.length - 1)));
      }
      return _simple(ElementMove.make, path, cells, null);
    }
    final ready = _previewDeal().._copySupplyAndBoard(this);
    ready.board[path.last] = board[path.first].filledCard(path.length - 1);
    return ready._resolve(
      ElementMove.crackFire,
      path,
      path.take(path.length - 1).toSet(),
      {path.last},
      prepared: true,
    );
  }

  ElementStroke _trace(List<int> path) {
    final cells = path.toSet();
    if (level.sulfurLines &&
        board[path.first].traceableElement &&
        path.any(
          (i) =>
              board[i].traceableElement &&
              board[i].base != board[path.first].base,
        )) {
      if (moves >= legacySparkMoves) {
        final queue = path.where((i) => board[i].traceableElement).toList();
        for (var i = 0; i < queue.length; i++) {
          for (final next in size.neighbours(queue[i])) {
            if (_mixes(board[next]) && cells.add(next)) {
              queue.add(next);
            }
          }
        }
        return _resolve(ElementMove.spark, path, cells, {});
      }
      final rays = <List<int>>[];
      final hits = <int, int>{};
      final cards = <int>{};
      final random = math.Random(
        path.fold<int>(_seed, (seed, i) => ((seed * 31) ^ i) & 0xffffffff),
      );
      for (var n = 1; n < path.length; n++) {
        final end = path[n], before = path[n - 1];
        final dx = size.columnOf(end) - size.columnOf(before);
        final dy = size.rowOf(end) - size.rowOf(before);
        if (n + 1 < path.length && end - before == path[n + 1] - end) continue;
        final ray = [end];
        var x = size.columnOf(end) + dx, y = size.rowOf(end) + dy;
        while (true) {
          final i = size.cellAt(x, y);
          if (i == null) break;
          final tile = board[i];
          if (tile == ElementTile.water) break;
          if (!path.contains(i) &&
              (tile.traceableElement ||
                  tile == ElementTile.silver ||
                  tile == ElementTile.tin ||
                  tile.pip ||
                  tile.numbered ||
                  tile.isIron ||
                  tile == ElementTile.stone ||
                  tile == ElementTile.wild)) {
            ray.add(i);
          }
          if (tile == ElementTile.stone || tile.isIron) break;
          x += dx;
          y += dy;
        }
        rays.add(ray);
        if (ray.length == 1) continue;
        final hit = ray[1 + random.nextInt(ray.length - 1)];
        hits[end] = hit;
        if (board[hit].numbered) {
          cards.add(hit);
        } else {
          cells.add(hit);
        }
      }
      return _resolve(
        ElementMove.spark,
        path,
        cells,
        cards,
        rays: rays,
        sparkHits: hits,
      );
    }
    return level.hasPhosphorus ||
            board[path.first].element ||
            board[path.first].isCopper
        ? _resolve(ElementMove.trace, path, cells, {})
        : _simple(ElementMove.trace, path, cells, null);
  }

  Set<int> _expiring(Set<int> cleared, Set<int>? ageing) {
    if (level.archive || level.sulfurEvery == 0 && !level.openingHasSulfur) {
      return const {};
    }
    return {
      for (var i = 0; i < board.length; i++)
        if (board[i] == ElementTile.burning &&
            !cleared.contains(i) &&
            (ageing == null || ageing.contains(i)))
          i,
    };
  }

  ElementStroke _simple(
    ElementMove kind,
    List<int> path,
    Set<int> cells,
    int? origin, [
    Map<int, ElementTile> upgrades = const {},
  ]) {
    final expire = _expiring(cells, null);
    return ElementStroke._(
      kind,
      path,
      cells,
      burnouts: expire,
      resolutions: expire.isNotEmpty || origin != null
          ? [
              (
                origin: origin,
                echoOrigin: null,
                reflections: const {},
                targets: kind == ElementMove.renew
                    ? _shuffleCells.toSet()
                    : cells,
                footprint: cells,
                absorbed: upgrades,
                disappearing: {
                  if (origin != null) origin else ...cells,
                  ...expire,
                },
                refillBefore: null,
              ),
            ]
          : const [],
    );
  }

  bool _exposed(int cell, int? source) {
    final side = facing[cell];
    if (side == null) return true;
    if (source == null) return false;
    final dx = (size.columnOf(source) - size.columnOf(cell)).sign;
    final dy = (size.rowOf(source) - size.rowOf(cell)).sign;
    final opening = BoardDirection.values[side];
    return dx == opening.dx && dy == opening.dy;
  }

  Iterable<int> _upward(int origin) sync* {
    for (var i = origin - size.columns; i >= 0; i -= size.columns) {
      final tile = board[i];
      if (tile == ElementTile.water) break;
      yield i;
      if (tile == ElementTile.stone || tile.isIron || tile.directional) break;
    }
  }

  Set<int> _cardFootprint(int origin) {
    if (board[origin] == ElementTile.antimony) return _upward(origin).toSet();
    final cells = <int>{};
    final rank = board[origin].rank;
    final reach = rank == 10
        ? math.max(size.columns, size.rows)
        : rank >= 8
        ? 3
        : 2;
    for (var dy = -reach; dy <= reach; dy++) {
      for (var dx = -reach; dx <= reach; dx++) {
        final reaches = switch (rank) {
          2 => dx.abs() + dy.abs() == 1,
          3 => dx.abs() == 1 && dy.abs() == 1,
          5 => math.max(dx.abs(), dy.abs()) == 1,
          6 || 9 => dx != 0 && dx.abs() == dy.abs(),
          7 => ((dx == 0) != (dy == 0)) || dx.abs() == 1 && dy.abs() == 1,
          _ => (dx == 0) != (dy == 0),
        };
        if (!reaches) continue;
        final i = size.cellAt(
          size.columnOf(origin) + dx,
          size.rowOf(origin) + dy,
        );
        if (i != null && board[i] != ElementTile.water) cells.add(i);
      }
    }
    return cells;
  }

  Map<int, int> _ironSparkHits(Map<int, int> sparks) {
    if (sparks.isEmpty || level.ironCells.isEmpty) return const {};
    final hits = <int, int>{};
    for (final cell in sparks.values) {
      if (board[cell].isIron) {
        hits.update(cell, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return hits;
  }

  int reflectionOf(int cell) =>
      cell + size.columns - 1 - 2 * size.columnOf(cell);

  Set<int> _nearbyPhosphorus(Iterable<int> cleared) => {
    for (final cell in cleared)
      for (final next in size.neighbours(cell))
        if (board[next].isPhosphorus) next,
  };

  Set<int> _connectedSalt(Set<int> hits) {
    final pending = [
      for (final i in hits)
        if (board[i].grain) i,
    ];
    if (pending.isEmpty) return hits;
    final result = {...hits};
    while (pending.isNotEmpty) {
      for (final cell in size.neighbours(pending.removeLast())) {
        if (board[cell].grain && result.add(cell)) pending.add(cell);
      }
    }
    return result;
  }

  bool _canHit(ElementTile tile) =>
      _elementTarget(tile) ||
      tile.numbered ||
      tile.frozen ||
      tile.pip ||
      tile == ElementTile.stone ||
      tile.directional ||
      tile == ElementTile.wild;

  Set<int> _react(
    Set<int> direct,
    int? origin,
    void Function(int, int) reflect,
  ) {
    if (!level.hasSilver && !level.hasTin && !level.hasAntimony) return direct;
    bool reacts(int i) =>
        board[i] == ElementTile.tin ||
        board[i] == ElementTile.silver ||
        board[i] == ElementTile.antimony;
    final queue = direct.where(reacts).toList();
    if (queue.isEmpty) return direct;
    final reached = {...direct};
    for (var index = 0; index < queue.length; index++) {
      final source = queue[index];
      if (board[source] == ElementTile.antimony) {
        for (final i in _upward(source)) {
          if (i == origin || !_canHit(board[i]) || !_exposed(i, source)) {
            continue;
          }
          if (reached.add(i) && reacts(i)) queue.add(i);
        }
        continue;
      }
      final mirror = board[source] == ElementTile.silver;
      for (final (i, tile) in board.indexed) {
        if (i == source || i == origin) continue;
        if (mirror) {
          if (i != reflectionOf(source)) continue;
        } else if (size.columnOf(i) != size.columnOf(source) &&
            size.rowOf(i) != size.rowOf(source)) {
          continue;
        }
        if (!_canHit(tile) || !_exposed(i, source)) continue;
        if (mirror) reflect(source, i);
        if (reached.add(i) && reacts(i)) queue.add(i);
      }
    }
    return reached;
  }

  Set<int> _legacyResonance(Set<int> hits) {
    if (!level.hasTin) return hits;
    final tin = hits.where((i) => board[i] == ElementTile.tin).toList();
    if (tin.isEmpty) return hits;
    return {
      ...hits,
      for (var i = 0; i < board.length; i++)
        if ((board[i].isCopper || board[i] == ElementTile.tin) &&
            tin.any(
              (source) =>
                  size.rowOf(source) == size.rowOf(i) ||
                  size.columnOf(source) == size.columnOf(i),
            ))
          i,
    };
  }

  ElementStroke? finishCascade() {
    if (!won) return null;
    final cards = _numberedCells.toSet();
    if (cards.isEmpty) return null;
    return _resolve(ElementMove.tap, [cards.first], {}, cards, finishing: true);
  }

  Iterable<int> get _numberedCells => board.indexed
      .where((entry) => entry.$2.numbered)
      .map((entry) => entry.$1);

  ElementRefill _refillFrame(List<int> armed, Map<int, int> falls) => (
    board: List.of(board),
    falls: Map.of(falls),
    wallStrength: Map.of(_wallStrength),
    rooted: Set.of(rooted),
    presses: Set.of(presses),
    armed: List.of(armed),
    progress: Map.of(progress),
  );

  void _scatterGold(Set<int> hits, int rank, Map<int, ElementTile> changes) {
    final extra = rank >= 8
        ? 3
        : rank >= 5
        ? 2
        : 1;
    final ingots = hits.where((i) => board[i] == ElementTile.gold).toList()
      ..sort();
    for (final cell in ingots) {
      hits.remove(cell);
      int distance(int i) =>
          (size.columnOf(cell) - size.columnOf(i)).abs() +
          (size.rowOf(cell) - size.rowOf(i)).abs();
      final space =
          [
            for (final (i, tile) in board.indexed)
              if (tile.pip &&
                  !hits.contains(i) &&
                  !changes.containsKey(i) &&
                  !occupied(i) &&
                  !rooted.contains(i) &&
                  !stains.contains(i))
                i,
          ]..sort((a, b) {
            final delta = distance(a) - distance(b);
            return delta == 0 ? a.compareTo(b) : delta;
          });
      if (space.length < extra) continue;
      changes[cell] = ElementTile.nugget;
      for (final i in space.take(extra)) {
        changes[i] = ElementTile.nugget;
      }
    }
  }

  ElementStroke _resolve(
    ElementMove kind,
    List<int> path,
    Set<int> shapeCells,
    Set<int> cards, {
    Map<int, ElementTile> shapeAbsorption = const {},
    bool prepared = false,
    bool finishing = false,
    List<List<int>> rays = const [],
    Map<int, int> sparkHits = const {},
  }) {
    final stages = <ElementResolution>[];
    final ironSparks = _ironSparkHits(sparkHits);
    var pending = cards.toList();
    ({int origin, ElementTile card, Set<int> cells})? echo;
    var active = this;
    var ageing = <int>{};
    ElementRefill? refill = finishing ? _refillFrame(pending, const {}) : null;
    var isShape =
        kind != ElementMove.tap &&
        kind != ElementMove.crackFire &&
        kind != ElementMove.attract &&
        kind != ElementMove.order;
    while (true) {
      final repeat = echo;
      echo = null;
      final origin = isShape || repeat != null ? null : pending.removeAt(0);
      final blast =
          repeat?.cells ??
          (origin == null
              ? {...shapeCells, ...cards}
              : active._cardFootprint(origin));
      final direct = isShape
          ? kind == ElementMove.sweep
                ? blast
                      .where(
                        (i) =>
                            active.board[i] != ElementTile.pope &&
                            active.board[i] != ElementTile.lovers &&
                            active.board[i] != ElementTile.justice &&
                            active.board[i] != ElementTile.wheel &&
                            active.board[i] != ElementTile.hermit &&
                            active.board[i] != ElementTile.chariot &&
                            (!legacyInteractions ||
                                active.board[i] != ElementTile.gold &&
                                    active.board[i] != ElementTile.lead),
                      )
                      .toSet()
                : blast
          : blast.where((cell) {
              final tile = active.board[cell];
              return (tile == ElementTile.pope &&
                      repeat == null &&
                      active.board[origin!].numbered) ||
                  tile == ElementTile.gold ||
                  _canHit(tile);
            }).toSet();
      if (active.facing.isNotEmpty) {
        final source = isShape && kind == ElementMove.sweep
            ? path.first
            : repeat?.origin ?? origin;
        direct.removeWhere((i) => !active._exposed(i, source));
      }
      final firingCard =
          repeat?.card ?? (origin == null ? null : active.board[origin]);
      if (origin != null &&
          direct.any((i) => active.board[i] == ElementTile.pope)) {
        echo = (origin: origin, card: active.board[origin], cells: blast);
      }
      Map<int, int>? reflections;
      if (legacyInteractions && level.hasSilver) {
        for (final cell in direct) {
          if (active.board[cell] != ElementTile.silver) continue;
          final other = reflectionOf(cell);
          final tile = active.board[other];
          if (other != cell &&
              other != origin &&
              (tile.traceableElement ||
                  tile.isIron ||
                  tile.numbered ||
                  tile.frozen ||
                  tile.pip ||
                  tile == ElementTile.silver ||
                  tile == ElementTile.tin ||
                  tile == ElementTile.stone ||
                  tile == ElementTile.wild)) {
            (reflections ??= {})[cell] = other;
          }
        }
        if (reflections != null) direct.addAll(reflections.values);
      }
      final resonant = legacyInteractions
          ? active._legacyResonance(direct)
          : active._react(direct, origin, (source, target) {
              (reflections ??= {})[source] = target;
            });
      final targets = legacyConnectedSalt
          ? active._connectedSalt(resonant)
          : resonant;
      final footprint = reflections == null && identical(resonant, direct)
          ? blast
          : {...blast, ...resonant};
      final absorbed = <int, ElementTile>{
        if (isShape) ...shapeAbsorption,
        if (firingCard?.cardSuit case final suit?)
          for (final cell in footprint)
            if (active.board[cell].absorbs(suit))
              cell: firingCard!.rank == 2
                  ? suit
                  : suit.filledCard(firingCard.rank - 1),
      };
      if (level.hasGold && (firingCard != null || !legacyInteractions)) {
        active._scatterGold(targets, firingCard?.rank ?? 2, absorbed);
      }
      if (prepared && stages.isEmpty) targets.addAll(shapeCells);
      final clear = <int>{
        ?origin,
        if (kind == ElementMove.order && stages.isEmpty) path.first,
      };
      for (final cell in targets) {
        if (active.board[cell].numbered) {
          if (!pending.contains(cell)) pending.add(cell);
        } else {
          clear.add(cell);
        }
      }
      final damage = moves < legacyStoneMoves
          ? firingCard?.rank ?? math.max(1, rays.length)
          : 1;
      final expire = !finishing && pending.isEmpty && echo == null
          ? active._expiring(clear, identical(active, this) ? null : ageing)
          : const <int>{};
      final disappearing = <int>{
        for (final cell in clear)
          if (active.board[cell] != ElementTile.lead &&
              (active.board[cell] == ElementTile.stone
                  ? active.wallStrengthAt(cell) <= damage
                  : active.board[cell].grain && _burnsThroughSalt(kind) ||
                        active.board[cell].hits <=
                                (isShape ? ironSparks[cell] ?? 1 : 1) &&
                            !active.board[cell].frozen))
            cell,
        ...expire,
      };
      if (level.hasPhosphorus) {
        final adjacent = active._nearbyPhosphorus(disappearing);
        targets.addAll(adjacent);
        clear.addAll(adjacent);
        disappearing.addAll(
          adjacent.where((i) => active.board[i] == ElementTile.phosphorusBlack),
        );
      }
      stages.add((
        echoOrigin: repeat?.origin,
        reflections: reflections ?? const {},
        origin: kind == ElementMove.sweep && isShape ? path.first : origin,
        targets: targets,
        footprint: footprint,
        absorbed: absorbed,
        disappearing: disappearing,
        refillBefore: refill,
      ));
      if (!finishing && pending.isEmpty && echo == null) {
        return ElementStroke._(
          kind,
          path,
          stages.first.targets,
          resolutions: stages,
          burnouts: expire,
          sparkLines: rays,
          sparkHits: sparkHits,
          stoneDamage: damage,
          tail: identical(active, this) && !prepared
              ? null
              : (
                  state: active,
                  cells: clear,
                  ageing: prepared && identical(active, this)
                      ? _ageingPieces
                      : ageing,
                ),
        );
      }
      if (!finishing && identical(active, this)) {
        active = _previewDeal().._copySupplyAndBoard(this);
        ageing = _ageingPieces;
      }
      final destinations = <int, int>{};
      final drawn = active._clearAndDrop(
        kind,
        path,
        clear,
        escortEnd: isShape && isAnimal(path.first) ? path.last : null,
        absorbed: absorbed,
        ironHits: isShape ? ironSparks : const {},
        stoneDamage: damage,
        refill: !finishing || stages.length <= 3,
        score: !finishing,
        traceForms: isShape || prepared && stages.length == 1
            ? active._wildForms(path)
            : const {},
        destinations: destinations,
      );
      if (lesson == null) active._limitRefills(drawn);
      pending = [for (final cell in pending) destinations[cell]!];
      if (finishing) {
        pending = {...pending, ..._numberedCells}.toList();
        if (pending.isEmpty && echo == null) {
          return ElementStroke._(
            kind,
            path,
            stages.first.targets,
            resolutions: stages,
          );
        }
      }
      ageing = {
        for (final cell in ageing)
          if (!clear.contains(cell)) destinations[cell]!,
      };
      refill = active._refillFrame(pending, active.fallRows);
      isShape = false;
    }
  }

  ElementDeal _previewDeal() => ElementDeal(
    puzzle,
    refillBudget: _refillBudget,
    elementCooldown: elementCooldown,
    persistentHome: persistentHome,
    legacyPowerMoves: legacyPowerMoves,
    legacyShapeMoves: legacyShapeMoves,
    legacySaltMoves: legacySaltMoves,
    legacySparkMoves: legacySparkMoves,
    legacyStoneMoves: legacyStoneMoves,
    legacyFireMoves: legacyFireMoves,
    legacyDiamondMoves: legacyDiamondMoves,
    legacyFollowUpMoves: legacyFollowUpMoves,
    legacyMercury: legacyMercury,
    legacyConnectedSalt: legacyConnectedSalt,
    legacyInteractions: legacyInteractions,
    legacySquirrel: legacySquirrel,
  );

  void _copySupplyAndBoard(ElementDeal other) {
    _level = other.level;
    _masked = other.masked;
    _quarterTurns = other.quarterTurns;
    _missedTurn = other._missedTurn;
    _outlinesForTurn = other._outlinesForTurn;
    facing
      ..clear()
      ..addAll(other.facing);
    stains
      ..clear()
      ..addAll(other.stains);
    animalCell = other.animalCell;
    secondFoal = other.secondFoal;
    harnessed
      ..clear()
      ..addAll(other.harnessed);
    _home = other._home;
    partnerMoved = other.partnerMoved;
    board.setAll(0, other.board);
    rooted
      ..clear()
      ..addAll(other.rooted);
    presses
      ..clear()
      ..addAll(other.presses);
    _wallStrength
      ..clear()
      ..addAll(other._wallStrength);
    _seed = other._seed;
    arrivals = other.arrivals;
    _saltArrivals = other._saltArrivals;
    if (level.stagedRefills) _elementSupply.addAll(other._elementSupply);
    _columnArrivals.setAll(0, other._columnArrivals);
    _columnRuns.setAll(0, other._columnRuns);
    _previousSalt = other._previousSalt;
    _repeatedSalt = other._repeatedSalt;
    _saltThisMove
      ..clear()
      ..addAll(other._saltThisMove);
    _uniformMoves = other._uniformMoves;
    _waveTile = other._waveTile;
    _mixedWave = other._mixedWave;
    _pairCooldown = other._pairCooldown;
    _pairThisMove = other._pairThisMove;
    moves = other.moves;
    progress
      ..clear()
      ..addAll(other.progress);
  }

  Iterable<int> cardDestinations(List<int> pips) sync* {
    if (pips.length < 2 ||
        !board[pips.first].pip ||
        board[pips.last].frozen ||
        pips.length > level.maxRank) {
      return;
    }
    for (final i in size.neighbours(pips.last)) {
      if (board[i].acceptsTrace(board[pips.first])) yield i;
    }
  }

  bool followsLesson(ElementStroke stroke) {
    final expected = lesson;
    if (expected == null || level.optionalGuide) {
      return true;
    }
    if (expected.length >= 5 && expected.first == expected.last) {
      final corners =
          size.rectangleCorners(stroke.path) ??
          size.diamondCorners(stroke.path);
      return corners != null && expected.take(4).every(corners.contains);
    }
    if (stroke.kind == ElementMove.trace &&
        expected.length == stroke.path.length &&
        expected.indexed.every(
          (p) => p.$2 == stroke.path[expected.length - 1 - p.$1],
        )) {
      return true;
    }
    return expected.length == stroke.path.length &&
        expected.indexed.every((p) => p.$2 == stroke.path[p.$1]);
  }

  Iterable<ElementStroke> options({
    int traceDepth = 4,
    bool followOptionalGuide = true,
    bool includeShapes = true,
  }) sync* {
    if (finished) return;
    if (lesson case final route?
        when !level.optionalGuide || followOptionalGuide && !_missedTurn) {
      final action = inspect(route);
      if (action != null) yield action;
      return;
    }
    if (animalCell case final start?) {
      yield* _escorts([start], traceDepth);
      if (secondFoal case final second?) yield* _escorts([second], traceDepth);
      if (animal == Companion.serpents) {
        yield* _escorts([homeCell!], traceDepth);
      }
    }
    if (includeShapes) {
      for (final shape in outlines) {
        if (_matching(shape)) yield _shape(shape, _shapePath(shape));
      }
    }
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (tile == ElementTile.wheel) {
        yield inspect([i, i])!;
        yield inspect([i, i, i])!;
      }
      if (tile == ElementTile.lovers) {
        for (var target = 0; target < board.length; target++) {
          if (board[target].numbered) yield inspect([i, target])!;
        }
      }
      if (tile.numbered ||
          tile.popess ||
          tile == ElementTile.fool ||
          tile == ElementTile.antimony) {
        yield inspect([i])!;
      }
      if (tile == ElementTile.magician ||
          tile == ElementTile.empress ||
          tile == ElementTile.emperor ||
          tile == ElementTile.justice ||
          tile == ElementTile.hermit ||
          tile == ElementTile.chariot) {
        final action = inspect([i]);
        if (action != null) yield action;
      }
      if (!stains.contains(i) && (tile.pip || tile.traceableElement)) {
        yield* _traces([i], traceDepth);
      }
    }
  }

  Iterable<ElementStroke> _traces(List<int> path, int depth) sync* {
    for (final end in cardDestinations(path)) {
      final next = [...path, end];
      yield _fill(next);
    }
    if (path.length >= depth) return;
    for (final i in size.neighbours(path.last)) {
      if (board[i].frozen && board[i].cardSuit == board[path.first]) {
        yield _trace([...path, i]);
        continue;
      }
      if (!_extends(path, i) || path.contains(i)) continue;
      final next = [...path, i];
      final trace = _trace(next);
      yield trace;
      yield* _traces(next, depth);
    }
  }

  int _goalRefillInterval(ElementTile goal, int interval) =>
      lesson == null &&
          !level.stagedRefills &&
          level.goals.containsKey(goal) &&
          _owed(goal) <= 0
      ? 0
      : interval;

  int _owed(ElementTile goal) =>
      (level.goals[goal] ?? 0) - (progress[goal] ?? 0);

  bool get _mixedRefill => level.stagedRefills && lesson == null;
  int get _saltStock {
    if (lesson != null) return (board.length - masked.length) ~/ 3;
    return level.saltStock ?? (_mixedRefill ? 4 : 6);
  }

  int? get _sulfurStock => level.sulfurStock ?? (_mixedRefill ? 3 : null);
  int _remainingElementSupply(ElementTile element) => level.stagedRefills
      ? ElementLevel.stagedSupplyLimit - _elementSupply[element]!
      : board.length;
  late final _ranksInRefill = [
    for (var rank = 2; rank <= level.maxRank; rank++)
      if (!level.goals.keys.any((goal) => goal.rank == rank)) rank,
  ];

  bool _saltLane(int column) {
    if (_mixedRefill) {
      final leftBank = column * 2 < size.columns;
      return leftBank == (level.seed + _saltArrivals ~/ 2).isEven;
    }
    final lane = column % 4;
    return lane == 1 || lane == 2;
  }

  ElementTile _refillTile(ElementTile element, int slot) {
    if (level.stagedRefills) {
      _elementSupply.update(element, (count) => count + 1);
    }
    if (!_mixedRefill) return element;
    if (element == ElementTile.salt) _saltArrivals++;
    final draw = ((_seed >>> 24) + slot * 3) % 8;
    return switch (element) {
      ElementTile.salt when draw == 0 => ElementTile.crystal,
      ElementTile.salt when draw <= 3 => ElementTile.semi,
      ElementTile.sulfur when draw == 0 => ElementTile.kindled,
      ElementTile.sulfur when draw <= 2 => ElementTile.kindling,
      ElementTile.copperOre when draw == 0 => ElementTile.copperIngot,
      ElementTile.copperOre when draw <= 2 => ElementTile.moltenCopper,
      _ => element,
    };
  }

  ElementTile _arrival(int x, int grains, int blanks, int sulfur, int copper) {
    arrivals++;
    final columnDraw = _columnArrivals[x]++;

    _seed = (1664525 * _seed + 1013904223) & 0xffffffff;
    if (_legacyPowerRules) {
      if (arrivals == level.foolArrival) return ElementTile.fool;
      if (arrivals == level.popessArrival) return ElementTile.popessRow;
      if (arrivals == level.loversArrival) return ElementTile.lovers;
      if (arrivals == level.popeArrival) return ElementTile.pope;
      if (arrivals == level.emperorArrival) return ElementTile.emperor;
      if (arrivals == level.empressArrival) return ElementTile.empress;
      if (arrivals == level.magicianArrival) return ElementTile.magician;
    }
    final sulfurEvery = _goalRefillInterval(
      ElementTile.sulfur,
      level.sulfurEvery,
    );
    final sulfurStock = _sulfurStock;
    if (sulfurEvery > 0 &&
        _remainingElementSupply(ElementTile.sulfur) > 0 &&
        (sulfurStock == null || sulfur < sulfurStock) &&
        (columnDraw + x * 2) % sulfurEvery == 0) {
      return _refillTile(ElementTile.sulfur, x);
    }
    final saltLane = _saltLane(x);
    final saltEvery = _goalRefillInterval(ElementTile.salt, level.saltEvery);
    if (saltEvery > 0 &&
        _remainingElementSupply(ElementTile.salt) > 0 &&
        saltLane &&
        grains < _saltStock &&
        (columnDraw + x) % saltEvery < (_mixedRefill ? 1 : 2)) {
      return _refillTile(ElementTile.salt, x);
    }
    final phosphorusEvery = _goalRefillInterval(
      ElementTile.phosphorus,
      level.phosphorusEvery,
    );
    if (phosphorusEvery > 0 &&
        (columnDraw + 3 * x + 2) % phosphorusEvery == 0) {
      return ElementTile.phosphorus;
    }
    final antimonyEvery = _goalRefillInterval(
      ElementTile.antimony,
      level.antimonyEvery,
    );
    if (antimonyEvery > 0 && (columnDraw + x + 1) % antimonyEvery == 0) {
      return ElementTile.antimony;
    }
    if (level.silverEvery > 0 &&
        (columnDraw + 2 * x + 2) % level.silverEvery == 0) {
      return ElementTile.silver;
    }
    if (level.tinEvery > 0 && (columnDraw + 3 * x + 1) % level.tinEvery == 0) {
      return ElementTile.tin;
    }
    if (level.copperEvery > 0 &&
        _remainingElementSupply(ElementTile.copperOre) > 0 &&
        (!_mixedRefill || copper < 3) &&
        (columnDraw + x) % level.copperEvery == 0) {
      return _refillTile(ElementTile.copperOre, x);
    }
    final suit = ElementTile.values[(_seed >> 16) % 4];
    if (level.maxRank > 0) {
      if (arrivals % 23 == 17 && _ranksInRefill.isNotEmpty) {
        final draw = _seed >> 20;
        return suit.filledCard(_ranksInRefill[draw % _ranksInRefill.length]);
      }
      final needsBlank =
          lesson == null &&
          blanks == 0 &&
          level.goals.keys.any((g) => _owed(g) > 0 && g.numbered);
      if (blanks < blankLimit &&
          (needsBlank ||
              (level.saltEvery == 0 || saltLane) && arrivals % 11 == 5)) {
        return ElementTile.blank;
      }
    }
    if (level.saltEvery > 0 && !saltLane && columnDraw % 6 != 5) {
      return ElementTile.values[(level.seed + x ~/ 4) % 4];
    }
    return suit;
  }

  void _reduceReadyShapes(
    Set<int> incoming,
    ElementStroke previous,
    bool strict,
  ) {
    if (incoming.isEmpty) return;
    for (final shape in outlines) {
      if (!strict && !shape.diamond && !previous.isShape && moves % 3 == 0) {
        continue;
      }
      final first = board[shape.path.first];
      if (!first.pip ||
          !shape.path.every((i) => board[i] == first) ||
          _blocked(shape)) {
        continue;
      }
      for (final cell in shape.path.take(4)) {
        if (!incoming.contains(cell)) continue;
        board[cell] =
            ElementTile.values[(first.index + 1 + (_seed + cell) % 3) % 4];
        break;
      }
    }
  }

  void _reduceFollowUpSquares(List<ElementTile> before) {
    final exceptions = moves <= legacyFollowUpMoves
        ? 1
        : switch (puzzle.id) {
            '003' => 8,
            '005' || '008' => 4,
            '009' => 6,
            final id when id.compareTo('010') <= 0 => 5,
            _ => 1,
          };
    if ((_seed >>> 8) % 20 < exceptions) return;
    for (final shape in outlines) {
      if (shape.diamond || !_matching(shape)) continue;
      for (final cell in shape.path.take(4)) {
        final pip = board[cell];
        if (!pip.pip || pip == before[cell] || rooted.contains(cell)) continue;
        for (var step = 1; step <= 3; step++) {
          board[cell] = ElementTile.values[(pip.index + step) % 4];
          if (!outlines.any((o) => o.path.contains(cell) && _matching(o))) {
            break;
          }
          board[cell] = pip;
        }
        if (board[cell] != pip) break;
      }
    }
  }

  void _supportShortTraces(Set<int> incoming) {
    if (!incoming.any((i) => board[i].pip)) return;
    var pairs = 0;
    for (final (i, tile) in board.indexed) {
      if (!tile.pip && !tile.traceableElement) continue;
      for (final j in size.neighbours(i)) {
        if (j > i && _extends([i], j) && ++pairs >= 4) return;
      }
    }
    if (outlines.any(_matching)) return;
    for (final cell in incoming) {
      final original = board[cell];
      if (!original.pip || rooted.contains(cell)) continue;
      final adjacent = size.neighbours(cell);
      if (adjacent.any((i) => _extends([cell], i))) continue;
      for (final i in adjacent) {
        if (!board[i].pip) continue;
        board[cell] = board[i];
        if (!outlines.any(_matching)) return;
        board[cell] = original;
      }
    }
  }

  bool _joinsElement(int cell) {
    final tile = board[cell].base;
    return (tile.traceableElement ||
            tile == ElementTile.silver ||
            tile == ElementTile.tin ||
            tile == ElementTile.antimony) &&
        size.neighbours(cell).any((i) => board[i].base == tile);
  }

  void _limitRefills(Set<int> incoming) {
    for (final cell in incoming) {
      final x = size.columnOf(cell);
      final run = _columnRuns[x];
      var tile = board[cell].base;
      final avoid =
          !_mixedWave &&
              _uniformMoves.count >= 2 &&
              (_waveTile == null || _waveTile == _uniformMoves.tile) &&
              cell == incoming.last
          ? _uniformMoves.tile
          : null;
      final repeatsSalt =
          tile == ElementTile.salt && _repeatedSalt.contains(cell);
      final repeated =
          (tile.pip ||
              tile.element ||
              tile.isPhosphorus ||
              tile.isCopper ||
              tile == ElementTile.silver ||
              tile == ElementTile.tin ||
              tile == ElementTile.antimony) &&
          (repeatsSalt || tile == avoid || run.tile == tile && run.count >= 4);
      if (repeated || _pairCooldown && _joinsElement(cell)) {
        if (level.stagedRefills && _elementSupply.containsKey(tile)) {
          _elementSupply.update(tile, (n) => n - 1);
          if (tile == ElementTile.salt) _saltArrivals--;
        }
        var next = (_seed + cell + moves) % 4;
        while (ElementTile.values[next] == tile ||
            ElementTile.values[next] == avoid ||
            run.count >= 4 && run.tile == ElementTile.values[next]) {
          next = (next + 1) % 4;
        }
        board[cell] = tile = ElementTile.values[next];
      }
      if (tile == ElementTile.salt) _saltThisMove.add(cell);
      _columnRuns[x] = (
        tile: tile,
        count: run.tile == tile ? run.count + 1 : 1,
      );
      _waveTile ??= tile;
      if (_waveTile != tile) _mixedWave = true;
    }
    if (elementCooldown && !_pairCooldown && !_pairThisMove) {
      _pairThisMove = incoming.any(_joinsElement);
    }
  }

  bool play(
    List<int> path, {
    bool showSpread = false,
    int landingVersion = 17,
  }) {
    if (finished) return false;
    final stroke = inspect(path);
    if (stroke == null || !followsLesson(stroke)) return false;
    final guide = lesson;
    final freePlay = guide == null;
    final trackRecovery =
        puzzle.difficulty == PuzzleDifficulty.normal && freePlay;
    final hasSuitGoals = level.goals.keys.any((tile) => tile.pip);
    final scarceSuits = trackRecovery && hasSuitGoals
        ? _unfinishedSuits.where((suit) => _pipCount(suit) < 2).toList()
        : const <ElementTile>[];
    final before = freePlay ? _remainingGoals : 0;
    final canEscape =
        companionHome &&
        (!puppyOnlyEscape || animal == Companion.puppy) &&
        persistentHome &&
        beforeEscapeThreshold;
    escapeTile = null;
    wander = null;
    _aged = showSpread ? <ElementTile>{} : null;
    final beforeSquare =
        freePlay &&
            moves >= legacySquareMoves &&
            !level.diamondPractice &&
            stroke.kind == ElementMove.rectangle
        ? List.of(board)
        : null;
    _score.record(
      enclosed: stroke.isShape ? DealScore.enclosedCells(size, stroke.path) : 0,
      traced: switch (stroke.kind) {
        ElementMove.trace || ElementMove.spark =>
          path.length -
              (isAnimal(path.first) ? 1 : 0) -
              (isDestination(path.first, path.last) ? 1 : 0) -
              (isAnimal(path.first) && path.any(isFlight) ? 1 : 0),
        ElementMove.make || ElementMove.crackFire => path.length - 1,
        _ => 0,
      },
      waves: stroke.resolutions.length,
    );
    if (freePlay && (stroke.isShape || stroke.cascades)) combinations++;
    final turn = stroke.kind == ElementMove.revolution && stains.isNotEmpty
        ? BoardTurn(size, clockwise: path.length == 2)
        : null;
    final warnings = stains.isEmpty ? null : inkWarnings;
    final incoming = _settleStroke(stroke, showSpread: showSpread);
    if (turn != null && warnings != null) {
      _spreadInk(
        warnings.map(
          (source, target) => MapEntry(turn.cell(source), turn.cell(target)),
        ),
        {turn.cell(path.first)},
      );
    } else if (warnings != null) {
      _spreadInk(warnings, {
        if (stroke.kind != ElementMove.equalize &&
            stroke.kind != ElementMove.grow &&
            stroke.kind != ElementMove.transmute)
          ...stroke.cells,
        for (final wave in stroke.resolutions) ...wave.disappearing,
      });
    }
    if (facing.isNotEmpty) {
      facing.updateAll(
        (i, side) => board[i] == ElementTile.cogwheel ? (side + 1) % 4 : side,
      );
    }
    if (level.optionalGuide &&
        guide != null &&
        BoardTurn.isChoice(guide) &&
        (stroke.kind != ElementMove.revolution ||
            path.first != guide.first ||
            path.length != guide.length)) {
      _missedTurn = true;
    }
    _scorelessMoves = freePlay && _remainingGoals == before
        ? _scorelessMoves + 1
        : 0;
    moves++;
    final rescue = freePlay && _behindPace;
    final challenge = freePlay && !rescue ? _activePace : RefillPace.standard;
    final skilled = challenge.index >= RefillPace.skilled.index;
    final blazing = challenge.usesBlazingRefills;
    final helpRefill =
        rescue ||
        !blazing &&
            trackRecovery &&
            _scorelessMoves == 1 &&
            moves % 3 == 2 &&
            !level.diamondPractice &&
            hasSuitGoals;
    if (!finished && lesson == null) {
      if (stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        if (rescue &&
            moves - _lastRescue >= refillPace.cooldown &&
            rescueRefill(incoming, stroke)) {
          _lastRescue = moves;
        } else if (level.diamondPractice || helpRefill) {
          guideRefill(
            incoming,
            stroke,
            helpRefill: helpRefill,
            practiceDiamonds: level.diamondPractice,
          );
        }
        if (scarceSuits.isNotEmpty) {
          _restoreScarceSuits(incoming, scarceSuits);
        }
      }
      if (level.saltEvery > 0 && stroke.kind == ElementMove.rectangle) {
        final corners = size.rectangleCorners(stroke.path)!;
        if (corners.every(_lastCorners.contains) &&
            corners.every(
              (i) => board[i].pip && board[i] == board[corners.first],
            )) {
          final change = corners.where(incoming.contains).firstOrNull;
          if (change != null) {
            board[change] =
                ElementTile.values[(board[change].index + 1 + _seed % 3) % 4];
          }
        }
      }
      _lastCorners = stroke.kind == ElementMove.rectangle
          ? size.rectangleCorners(stroke.path)!.toSet()
          : const {};
      if (freePlay && stroke.kind != ElementMove.renew) {
        final ahead = _easeOffRefillHelp;
        final reduce =
            challenge != RefillPace.standard &&
            (blazing || _scorelessMoves == 0);
        if (!ahead && !reduce) supportNextMove(incoming);
        if ((!ahead || !level.reduceSetup) &&
            (!(skilled && reduce && (blazing || freeMoves.isEven)) ||
                _openingSalt && _rankBehind)) {
          supportCardTrace(incoming);
        }
      }
    }
    if (freePlay) {
      if (!finished &&
          !helpRefill &&
          !level.diamondPractice &&
          stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        _reduceReadyShapes(
          incoming,
          stroke,
          skilled || practicedShapes && !puzzle.tutorial,
        );
        _supportShortTraces(incoming);
      }
      if (stroke.kind != ElementMove.renew) _limitRefills(incoming);
      if (!finished && beforeSquare != null) {
        _reduceFollowUpSquares(beforeSquare);
        _supportShortTraces(incoming);
      }
      _pairCooldown = _pairThisMove;
      _pairThisMove = false;
      _repeatedSalt = _saltThisMove.intersection(_previousSalt);
      _previousSalt = _saltThisMove;
      _saltThisMove = <int>{};
      final uniform = _mixedWave ? null : _waveTile;
      _uniformMoves = (
        tile: uniform,
        count: uniform == null
            ? 0
            : _uniformMoves.tile == uniform
            ? _uniformMoves.count + 1
            : 1,
      );
      _waveTile = null;
      _mixedWave = false;
    }
    if (stains.isNotEmpty) stains.removeWhere((i) => !board[i].pip);
    if (animal != Companion.foals &&
        canEscape &&
        !finished &&
        remaining >= 6 &&
        !beforeEscapeThreshold) {
      _escapeCompanion(landingVersion);
    }
    if (animal == Companion.kitten &&
        escapeTile == null &&
        animalCell != null &&
        !finished &&
        stroke.kind == ElementMove.make &&
        formedAt != null) {
      _followCard(formedAt!);
    }
    if (!finished && lesson == null && options(traceDepth: 2).isEmpty) {
      if (stroke.kind == ElementMove.renew) {
        _restorePair(preservePieces: true);
      } else {
        _restoreMove(incoming);
      }
    }
    if (moves == legacySaltMoves) {
      for (var i = 0; i < board.length; i++) {
        if (board[i] == ElementTile.legacySemi) board[i] = ElementTile.semi;
        if (board[i] == ElementTile.legacyFresh) board[i] = ElementTile.salt;
      }
    }
    if (!freePlay && lesson == null && refillSeed != null) {
      _seed = refillSeed!;
    }
    return true;
  }

  void supportNextMove(Set<int> incoming) {
    final refillMoves = math.max(1, _refillBudget - moves);
    final needed = <ElementTile, int>{
      for (final goal in level.goals.keys)
        if (_owed(goal) > 0 &&
            (_breakable(goal) ||
                goal == ElementTile.salt && level.saltEvery > 0 ||
                goal == ElementTile.sulfur && level.sulfurEvery > 0 ||
                goal == ElementTile.copperOre && level.copperEvery > 0))
          goal: _breakable(goal)
              ? 1
              : _mixedRefill && goal == ElementTile.salt
              ? math.min(2, _owed(goal))
              : math.min(3, (_owed(goal) / refillMoves).ceil()),
    };
    if (needed.isEmpty) return;
    final slots = incoming.where((i) => board[i].pip).toSet();
    if (slots.isEmpty) return;

    final strongest = <ElementTile, int>{};
    for (final stroke in options(traceDepth: 3, includeShapes: false)) {
      if (stroke.kind == ElementMove.equalize ||
          stroke.kind == ElementMove.grow ||
          stroke.kind == ElementMove.renew ||
          stroke.kind == ElementMove.transmute) {
        continue;
      }
      final advances = <ElementTile, int>{};
      void credit(ElementTile tile) {
        final goal = tile.goalKey;
        if (needed.containsKey(goal) &&
            !tile.frozen &&
            tile != ElementTile.burning &&
            (!tile.grain || tile.hits == 1 || _mixedRefill) &&
            (!tile.numbered || stroke.kind == ElementMove.tap)) {
          advances.update(goal, (n) => n + 1, ifAbsent: () => 1);
        }
      }

      for (final cell in {...stroke.cells, ...stroke.sparkHits.values}) {
        credit(board[cell]);
      }
      if (stroke.kind == ElementMove.tap) credit(board[stroke.path.first]);
      for (final entry in advances.entries) {
        strongest.update(
          entry.key,
          (n) => math.max(n, entry.value),
          ifAbsent: () => entry.value,
        );
      }
      if (needed.entries.every((e) => (strongest[e.key] ?? 0) >= e.value)) {
        return;
      }
    }
    final dry =
        needed.keys
            .where((goal) => (strongest[goal] ?? 0) < needed[goal]!)
            .toList()
          ..sort((a, b) {
            final score = (strongest[a] ?? 0).compareTo(strongest[b] ?? 0);
            if (score != 0) return score;
            final load = (_owed(b) * level.goals[a]!).compareTo(
              _owed(a) * level.goals[b]!,
            );
            return load != 0 ? load : a.index.compareTo(b.index);
          });

    for (final goal in dry) {
      if (_breakable(goal)) {
        final targets = goal == ElementTile.stone
            ? _wallStrength.keys.toSet()
            : level.ironCells.where((i) => board[i].isIron).toSet();
        if (_dropBreaker(slots, targets)) return;
        continue;
      }
      final supply = _remainingElementSupply(goal);
      if (supply < 1) continue;
      final stock = switch (goal) {
        ElementTile.sulfur => _sulfurStock,
        ElementTile.salt => _saltStock,
        ElementTile.copperOre when _mixedRefill => 3,
        _ => null,
      };
      final limit = stock ?? (board.length - masked.length) ~/ 2;
      final available = board
          .where(
            (tile) =>
                tile.goalKey == goal &&
                (stock == null || tile != ElementTile.burning),
          )
          .length;
      if (available >= limit) continue;
      final candidates = _mixedRefill && goal == ElementTile.salt
          ? slots.where((i) => _saltLane(size.columnOf(i))).toSet()
          : slots;
      for (final cell in candidates) {
        if (size.neighbours(cell).any((i) {
          final tile = board[i];
          return tile != ElementTile.burning && tile.goalKey == goal;
        })) {
          board[cell] = _refillTile(goal, cell);
          return;
        }
      }
      if (available + 2 > limit) continue;
      if (_mixedRefill && goal == ElementTile.salt && _saltArrivals.isOdd) {
        if (candidates.firstOrNull case final cell?) {
          board[cell] = _refillTile(goal, cell);
          return;
        }
      }
      if (supply < 2) continue;
      for (final cell in candidates) {
        final neighbour = size
            .neighbours(cell)
            .where(candidates.contains)
            .firstOrNull;
        if (neighbour != null) {
          board[cell] = _refillTile(goal, cell);
          board[neighbour] = _refillTile(goal, neighbour);
          return;
        }
      }
    }
  }

  void supportCardTrace(Set<int> incoming) {
    if (incoming.isEmpty || level.goals.keys.every((g) => g.rank < 3)) return;
    final ranks = [
      for (final goal in level.goals.keys)
        if (goal.numbered &&
            _owed(goal) > 0 &&
            !board.any((tile) => tile.rank == goal.rank))
          goal.rank,
    ];
    if (ranks.isEmpty) return;
    final slots = incoming.where((i) => board[i].pip).toSet();
    if (slots.isEmpty) return;
    final blanks = [
      for (var i = 0; i < board.length; i++)
        if (board[i].blankCard) i,
    ];
    final path = <int>[];
    bool extend(int cell, int length, ElementTile? suit) {
      if (length == 0) {
        for (final i in path) {
          if (slots.contains(i)) board[i] = suit ?? board[path.first];
        }
        return true;
      }
      for (final i in size.neighbours(cell)) {
        if (!board[i].pip || path.contains(i)) continue;
        final fixed = !slots.contains(i);
        if (fixed && suit != null && board[i] != suit) continue;
        path.add(i);
        if (extend(i, length - 1, fixed ? board[i] : suit)) return true;
        path.removeLast();
      }
      return false;
    }

    for (final rank in ranks) {
      var found = false;
      for (final blank in blanks) {
        if (!extend(blank, rank, board[blank].cardSuit)) continue;
        if (found || !_longStall || !_rankBehind) return;
        found = true;
        slots.removeAll(path);
        path.clear();
      }

      if (blanks.length < blankLimit) {
        for (final cell in slots) {
          final tile = board[cell];
          board[cell] = ElementTile.blank;
          if (extend(cell, rank, null)) return;
          board[cell] = tile;
        }
      }
    }
  }

  bool _breakable(ElementTile goal) =>
      _ranksInRefill.isNotEmpty &&
      (goal == ElementTile.stone || goal == ElementTile.iron);

  bool _dropBreaker(Set<int> slots, Set<int> targets) {
    for (final cell in slots) {
      final pip = board[cell];
      for (final rank in _ranksInRefill) {
        board[cell] = pip.filledCard(rank);
        if (_cardFootprint(cell).any(targets.contains)) return true;
      }
      board[cell] = pip;
    }
    return false;
  }

  ({double margin, int scoreless, int cooldown, double value}) get refillPace =>
      switch (puzzle.difficulty) {
        PuzzleDifficulty.normal => (
          margin: .05,
          scoreless: 2,
          cooldown: 1,
          value: 2,
        ),
        PuzzleDifficulty.hard => (
          margin: pace == RefillPace.supported
              ? (puzzle.id == '017' ? .10 : .05)
              : .15,
          scoreless: pace == RefillPace.supported ? 2 : 3,
          cooldown: pace == RefillPace.supported ? 1 : 2,
          value: pace == RefillPace.supported ? 2 : 3,
        ),
        PuzzleDifficulty.superHard => (
          margin: .25,
          scoreless: 3,
          cooldown: 3,
          value: 3,
        ),
      };

  bool get _behindPace {
    if (_scorelessMoves >= refillPace.scoreless) return true;
    return _goalCompletion + refillPace.margin < moves / _refillBudget;
  }

  double get _goalCompletion =>
      level.goals.entries.fold(
        0.0,
        (sum, goal) =>
            sum + math.min(1.0, (progress[goal.key] ?? 0) / goal.value),
      ) /
      level.goals.length;

  bool get _allGoalsOnPace => level.goals.entries.every(
    (goal) => (progress[goal.key] ?? 0) / goal.value >= moves / _refillBudget,
  );

  RefillPace get _activePace {
    if (pace == RefillPace.standard ||
        pace == RefillPace.supported ||
        finished ||
        moves >= _refillBudget - 2) {
      return RefillPace.standard;
    }
    final challenge = puzzle.compulsoryMoves > 0
        ? RefillPace.confident
        : pace.refillPressure(freeMoves, puzzle.difficulty);
    if (challenge.usesBlazingRefills) return challenge;
    final lead = legacyPace || puzzle.tutorial
        ? (challenge == RefillPace.confident ? .15 : .05)
        : (challenge == RefillPace.confident
              ? (practicedShapes ? .10 : .15)
              : 0.0);
    return _allGoalsOnPace && _goalCompletion >= moves / _refillBudget + lead
        ? challenge
        : RefillPace.standard;
  }

  bool get _easeOffRefillHelp =>
      !legacyRefills &&
      !level.diamondPractice &&
      !level.stagedRefills &&
      freeMoves >= 4 &&
      (level.reduceSetup || freeMoves % 4 == 0) &&
      _scorelessMoves == 0 &&
      _goalCompletion - moves / _refillBudget > .25 &&
      _allGoalsOnPace;

  double refillNeed(ElementTile tile, int cell) {
    if (tile == ElementTile.burning || tile.frozen || tile.blankCard) return 0;
    final key = tile.goalKey;
    if (_owed(key) <= 0) return 0;
    if (tile == ElementTile.stone) return 1 / math.max(1, wallStrengthAt(cell));
    return tile.grain || tile.isIron || tile.isPhosphorus ? 1 / tile.hits : 1;
  }

  bool get _oneInTwenty => (_seed >>> 8) % 20 == 0;

  bool get _rankBehind => level.goals.entries.any(
    (e) =>
        e.key.numbered &&
        (progress[e.key] ?? 0) * _refillBudget < e.value * moves,
  );

  bool get _longStall =>
      _openingSalt && _scorelessMoves >= 2 * refillPace.scoreless;

  bool get _saltStall =>
      _longStall &&
      puzzle.compulsoryMoves == 0 &&
      _owed(ElementTile.salt) > 0 &&
      board.where((tile) => tile.grain).length >= _saltStock &&
      board.indexed.any((e) => _isolatedCrystal(e.$1));

  bool _isolatedCrystal(int i) =>
      board[i] == ElementTile.crystal &&
      !size.neighbours(i).any((j) => board[j].grain);

  bool _canDealDiamond(ElementStroke previous) =>
      level.diamondPractice ||
      !previous.isShape &&
          (moves <= legacyDiamondMoves
              ? moves % 3 == 0
              : _oneInTwenty || _saltStall);

  bool get _openingSalt =>
      adaptiveRecovery &&
      level.goals.containsKey(ElementTile.salt) &&
      !level.goals.containsKey(ElementTile.sulfur);

  bool rescueRefill(Set<int> incoming, ElementStroke previous) {
    final slots = incoming
        .where((i) => board[i].pip && !rooted.contains(i))
        .toSet();
    if (slots.isEmpty) return false;
    final previousCorners = switch (previous.kind) {
      ElementMove.rectangle => size.rectangleCorners(previous.path),
      ElementMove.diamond => size.diamondCorners(previous.path),
      _ => null,
    };
    final saltReady =
        level.saltEvery > 0 &&
        _owed(ElementTile.salt) > 0 &&
        _remainingElementSupply(ElementTile.salt) > 0;
    final grains = [
      for (var i = 0; i < board.length; i++)
        if (board[i].grain) i,
    ];
    if (!puzzle.allowsDiamonds && _saltStall) {
      final isolated = grains.where(_isolatedCrystal).toSet();
      final reachable = board.indexed.any(
        (e) => e.$2.numbered && _cardFootprint(e.$1).any(isolated.contains),
      );
      if (!reachable && _dropBreaker(slots, isolated)) return true;
    }
    final saltRoom = math.min(
      _remainingElementSupply(ElementTile.salt),
      _saltStock - grains.length,
    );
    final obstacles = _purificationTargets.toList();
    ElementOutline? best;
    ElementTile? bestMark;
    var bestValue = refillPace.value;
    final allowDiamond = _canDealDiamond(previous);
    for (final o in outlines) {
      if (o.diamond && !allowDiamond) continue;
      final corners = o.path.take(4).toList();
      if (_blocked(o) ||
          !corners.any(slots.contains) ||
          corners.any((i) => !slots.contains(i) && rooted.contains(i)) ||
          previousCorners != null && corners.every(previousCorners.contains)) {
        continue;
      }
      final fixed = {
        for (final i in corners)
          if (!slots.contains(i)) board[i].grain ? ElementTile.salt : board[i],
      };
      if (fixed.length > 1) continue;
      final marks = fixed.isEmpty
          ? [..._unfinishedSuits, if (saltReady) ElementTile.salt]
          : [fixed.single];
      for (final mark in marks) {
        if (!mark.pip && (mark != ElementTile.salt || !saltReady)) continue;
        final changes = corners
            .where((i) => slots.contains(i) && board[i] != mark)
            .length;
        if (mark == ElementTile.salt && changes > saltRoom) continue;
        double value = -.25 * changes;
        double add(int cell) {
          final tile = corners.contains(cell) && slots.contains(cell)
              ? mark
              : board[cell];
          final hit =
              o.diamond && (obstacles.contains(cell) || tile.grain) ||
              (!o.diamond || moves > legacyShapeMoves) &&
                  (mark.tracesWith(tile) ||
                      tile.numbered && tile.cardSuit == mark);
          return hit ? refillNeed(tile, cell) : 0;
        }

        for (var cell = 0; cell < board.length; cell++) {
          value += add(cell);
        }
        if (value > bestValue) {
          bestValue = value;
          best = o;
          bestMark = mark;
        }
      }
    }
    if (best != null) {
      for (final cell in best.path.take(4).where(slots.contains)) {
        if (board[cell] == bestMark ||
            bestMark == ElementTile.salt && board[cell].grain) {
          continue;
        }
        board[cell] = bestMark == ElementTile.salt
            ? _refillTile(ElementTile.salt, cell)
            : bestMark!;
      }
      return true;
    }
    if (_ranksInRefill.isEmpty || board.any((tile) => tile.numbered)) {
      return false;
    }
    int? cardCell;
    var cardRank = 0;
    var cardValue = refillPace.value;
    for (final cell in slots) {
      final pip = board[cell];
      for (final rank in _ranksInRefill) {
        board[cell] = pip.filledCard(rank);
        var value = refillNeed(board[cell], cell);
        for (final i in _cardFootprint(cell)) {
          value += refillNeed(board[i], i);
        }
        if (value > cardValue) {
          cardValue = value;
          cardCell = cell;
          cardRank = rank;
        }
      }
      board[cell] = pip;
    }
    if (cardCell == null) return false;
    board[cardCell] = board[cardCell].filledCard(cardRank);
    return true;
  }

  MercurySpread? previewSpread(ElementStroke stroke) {
    if (!level.archive) return null;
    final copy = _previewDeal().._copySupplyAndBoard(this);
    copy._settleStroke(stroke, showSpread: true);
    return copy.lastSpread;
  }

  void _turn(BoardTurn turn) {
    for (final cells in [rooted, presses, stains]) {
      final moved = cells.map(turn.cell).toList();
      cells
        ..clear()
        ..addAll(moved);
    }
    final barriers = turn.directions(facing);
    facing
      ..clear()
      ..addAll(barriers);
    final strengths = turn.positions(_wallStrength);
    _wallStrength
      ..clear()
      ..addAll(strengths);
    final stable = turn.positions(harnessed);
    harnessed
      ..clear()
      ..addAll(stable);
    animalCell = turn.position(animalCell);
    secondFoal = turn.position(secondFoal);
    _home = turn.position(_home);
    board.setAll(0, turn.board(board));
    _previousSalt = _previousSalt.map(turn.cell).toSet();
    _repeatedSalt = _repeatedSalt.map(turn.cell).toSet();
    _level = ElementLevel.turned(level, turn);
    _masked = masked.map(turn.cell).toSet();
    _quarterTurns = turn.side(quarterTurns);
    _outlinesForTurn = null;
  }

  Set<int> _settleStroke(ElementStroke stroke, {required bool showSpread}) {
    var path = stroke.path;
    if (stroke.kind == ElementMove.revolution) {
      final turn = BoardTurn(size, clockwise: path.length == 2);
      _turn(turn);
      path = [turn.cell(path.first)];
    }
    final tail = stroke._tail;
    final traceForms =
        tail == null || stroke.kind == ElementMove.crackFire && !stroke.cascades
        ? _wildForms(path)
        : const <int, ElementTile>{};
    if (tail != null) _copySupplyAndBoard(tail.state);
    final clear = stroke.kind == ElementMove.revolution
        ? {path.first}
        : stroke._finalClear;
    final survivors = (tail?.ageing ?? _ageingPieces).difference(clear);
    final destinations = level.archive ? <int, int>{} : null;
    final incoming = _clearAndDrop(
      stroke.kind,
      path,
      clear,
      escortEnd: tail == null && leadsCompanion(stroke) ? path.last : null,
      absorbed: stroke.resolutions.lastOrNull?.absorbed ?? const {},
      expired: level.archive ? const {} : _ageBeforeFall(survivors),
      destinations: destinations,
      stoneDamage: stroke.stoneDamage,
      ironHits: stroke.charge != null
          ? {stroke.charge!: 2}
          : tail == null
          ? _ironSparkHits(stroke.sparkHits)
          : const {},
      traceForms: traceForms,
    );
    final ages = {for (final i in survivors) ?destinations?[i]};
    if (stroke.kind == ElementMove.renew) {
      if (lesson == null) _limitRefills(incoming);
      _shuffleBoard(ages, incoming);
    }
    if (level.archive) {
      _finishArchiveMove(
        ages,
        incoming,
        showSpread,
        shuffled: stroke.kind == ElementMove.renew,
      );
    }
    return incoming;
  }

  void _finishArchiveMove(
    Set<int> ageing,
    Set<int> incoming,
    bool showSpread, {
    required bool shuffled,
  }) {
    final converted = <int>{};
    int? firstPip;
    final burning = <int>{};
    var touchesSalt = false;
    final ironHits = <int, int>{};
    for (var i = 0; i < board.length; i++) {
      if (board[i] != ElementTile.mercury) continue;
      int? pip;
      for (final j in size.neighbours(i)) {
        if (board[j].pip && !rooted.contains(j)) pip ??= j;
        if (legacyInteractions &&
            board[j].grain &&
            (legacyMercury || !touchesSalt)) {
          touchesSalt = true;
          converted.add(j);
        }
        if (board[j] == ElementTile.burning) burning.add(j);
      }
      firstPip ??= pip;
      if (legacyMercury && pip != null) converted.add(pip);
    }
    if (!touchesSalt && firstPip != null) converted.add(firstPip);
    if (touchesSalt) {
      for (final center in burning) {
        for (var dx = -1; dx <= 1; dx++) {
          for (var dy = -1; dy <= 1; dy++) {
            final i = size.cellAt(
              size.columnOf(center) + dx,
              size.rowOf(center) + dy,
            );
            if (i != null && board[i].isIron) {
              ironHits.update(i, (n) => n + 1, ifAbsent: () => 1);
            }
            if (legacyMercury &&
                i != null &&
                board[i].pip &&
                !rooted.contains(i)) {
              converted.add(i);
            }
          }
        }
      }
    }
    if (!shuffled && lesson == null && incoming.any(converted.contains)) {
      final columns = incoming
          .where(converted.contains)
          .map(size.columnOf)
          .toSet();
      final exposed = incoming
          .where((cell) => columns.contains(size.columnOf(cell)))
          .toSet();
      _limitRefills(exposed);
      incoming.removeAll(exposed);
      return _finishArchiveMove(ageing, incoming, showSpread, shuffled: false);
    }
    final expire = {
      if (touchesSalt) ...burning,
      for (final i in ageing)
        if (board[i] == ElementTile.burning) i,
    };
    lastSpread = showSpread && (converted.isNotEmpty || expire.isNotEmpty)
        ? (
            board: List.of(board),
            falls: Map.of(fallRows),
            converted: converted,
            flames: expire,
            explosions: touchesSalt ? burning : const <int>{},
            ironHits: ironHits.keys.toSet(),
          )
        : null;
    for (final i in converted) {
      board[i] = ElementTile.mercury;
    }
    for (final i in ageing) {
      _age(i);
    }
    if (expire.isEmpty) {
      if (lastSpread != null) fallRows.clear();
      return;
    }
    final destinations = <int, int>{};
    final priorFalls = Map.of(fallRows);
    final formed = formedAt;
    final drawn = _clearAndDrop(
      ElementMove.trace,
      const [],
      {
        ...expire,
        ...ironHits.keys,
        if (level.hasPhosphorus) ..._nearbyPhosphorus(expire),
      },
      ironHits: ironHits,
      stoneDamage: 0,
      traceForms: const {},
      destinations: destinations,
      collect: false,
    );
    if (shuffled && lesson == null) _limitRefills(drawn);
    formedAt = destinations[formed];
    if (lastSpread == null) {
      for (final entry in destinations.entries) {
        if (entry.value == animalCell || entry.value == homeCell) continue;
        fallRows[entry.value] =
            (fallRows[entry.value] ?? 0) + (priorFalls[entry.key] ?? 0);
      }
    }
    final moved = {for (final i in incoming) ?destinations[i]};
    incoming
      ..clear()
      ..addAll(moved)
      ..addAll(drawn);
  }

  Map<int, ElementTile> _wildForms(List<int> path) => {
    for (final i in path)
      if (board[i] == ElementTile.wild) i: inheritedTile(path, i),
  };

  Set<int> _clearAndDrop(
    ElementMove kind,
    List<int> path,
    Set<int> clear, {
    required int stoneDamage,
    required Map<int, ElementTile> traceForms,
    int? escortEnd,
    bool collect = true,
    bool refill = true,
    bool score = true,
    Map<int, ElementTile> absorbed = const {},
    Map<int, int> ironHits = const {},
    Set<int> expired = const {},
    Map<int, int>? destinations,
  }) {
    final holes = {
          ...expired,
          if (!refill)
            for (final (cell, tile) in board.indexed)
              if (tile == ElementTile.water) cell,
        },
        held = <int>{};
    final pushesLead =
        kind == ElementMove.advance &&
        board[path.first] == ElementTile.chariot &&
        clear.contains(path.first);
    final transmute = kind == ElementMove.transmute;
    for (final entry in absorbed.entries) {
      board[entry.key] = entry.value;
    }
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (!clear.contains(i)) continue;
      if (kind == ElementMove.equalize || tile == ElementTile.lead) continue;
      if (kind == ElementMove.grow) {
        board[i] = tile.grown!;
        continue;
      }
      if (transmute) {
        board[i] = ElementTile.wild;
        held.add(i);
        continue;
      }
      if (tile.frozen) {
        board[i] = tile.cardSuit!;
        continue;
      }
      if (tile.isIron && tile.hits > (ironHits[i] ?? 1)) {
        board[i] = ElementTile.warpedIron;
        continue;
      }
      if (tile == ElementTile.stone) {
        final remaining = _wallStrength[i]! - stoneDamage;
        if (remaining > 0) {
          _wallStrength[i] = remaining;
          continue;
        }
        _wallStrength.remove(i);
      }
      if (tile.nextPhosphorus case final next?) {
        board[i] = next;
      } else if (tile.grain && tile.hits > 1 && !_burnsThroughSalt(kind)) {
        board[i] = moves < legacySaltMoves
            ? (tile.hits == 3
                  ? ElementTile.legacySemi
                  : ElementTile.legacyFresh)
            : (tile.hits == 3 ? ElementTile.semi : ElementTile.salt);
      } else {
        holes.add(i);
        final key = traceForms[i] ?? tile.goalKey;
        if (score &&
            (collect || tile.isIron || tile.isPhosphorus) &&
            level.goals.containsKey(key)) {
          progress.update(key, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    if (kind == ElementMove.renew ||
        kind == ElementMove.equalize ||
        kind == ElementMove.grow ||
        transmute && !held.contains(path.first)) {
      holes.add(path.first);
    }
    if (escortEnd != null && animal == Companion.foals) {
      final second = path.first == secondFoal;
      holes.add(path.first);
      if (level.harnesses.contains(escortEnd)) {
        harnessed[escortEnd] = second || partnerMoved;
        if (!second) {
          animalCell = secondFoal;
          partnerMoved = true;
        }
        secondFoal = null;
      } else {
        if (second) {
          secondFoal = escortEnd;
        } else {
          animalCell = escortEnd;
        }
        board[escortEnd] = ElementTile.water;
      }
    } else if (escortEnd != null) {
      if (path.first == homeCell) {
        partnerMoved = !partnerMoved;
        _home = animalCell;
        animalCell = path.first;
      }
      holes.add(animalCell!);
      if (escortEnd == homeCell) {
        if (!persistentHome && !_legacyKennel) holes.add(escortEnd);
        animalCell = null;
      } else {
        animalCell = escortEnd;
        board[escortEnd] = ElementTile.water;
      }
    }
    if (animalCell case final dog?) held.add(dog);
    if (homeCell case final home?) held.add(home);
    held.addAll(level.harnesses);
    if (secondFoal case final second?) held.add(second);
    held.addAll(_wallStrength.keys);
    facing.removeWhere((cell, _) => holes.contains(cell));
    held.addAll(facing.keys);
    held.addAll(
      level.ironCells.where((i) => board[i].isIron && !holes.contains(i)),
    );
    formedAt = null;
    if (kind == ElementMove.make) {
      final end = path.last;
      holes.remove(end);
      board[end] = board[path.first].filledCard(path.length - 1);
      if (presses.contains(end)) formedAt = end;
    }
    rooted.removeAll(holes);
    presses.removeAll(holes);
    held.addAll(rooted);
    held.addAll(presses);
    fallRows.clear();
    for (final cell in held) {
      destinations?[cell] = cell;
      if (presses.contains(cell)) fallRows[cell] = 0;
    }
    final incoming = <int>{};
    var grains = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2.grain)
        .length;
    var blanks = board.indexed
        .where((p) => !holes.contains(p.$1) && p.$2.blankCard)
        .length;
    var sulfur = _sulfurStock == null
        ? 0
        : board.indexed
              .where(
                (p) =>
                    !holes.contains(p.$1) &&
                    p.$2.isSulfur &&
                    p.$2 != ElementTile.burning,
              )
              .length;
    var copper = _mixedRefill
        ? board.indexed
              .where((p) => !holes.contains(p.$1) && p.$2.isCopper)
              .length
        : 0;
    for (final lane in level.refillLanes) {
      final cells = lane.where((i) => !held.contains(i)).toList();
      final sources = cells.where((i) => !holes.contains(i)).toList();
      if (level.hasLead && sources.isNotEmpty) {
        for (var index = 1; index < sources.length; index++) {
          final lead = sources[index], below = sources[index - 1];
          if (board[lead] == ElementTile.lead &&
              (pushesLead || !legacyInteractions && clear.contains(lead)) &&
              below - lead == size.columns) {
            sources[index] = below;
            sources[index - 1] = lead;
          }
        }
        while (sources.isNotEmpty &&
            board[sources.first] == ElementTile.lead &&
            size.rowOf(cells.first) == size.rows - 1) {
          sources.removeAt(0);
          if (score) {
            progress.update(ElementTile.lead, (n) => n + 1, ifAbsent: () => 1);
          }
        }
      }
      if (kind == ElementMove.renew) {
        cells.setAll(0, [...sources, ...cells.where(holes.contains)]);
      }
      final pieces = [for (final i in sources) board[i]];
      for (var j = 0; j < cells.length; j++) {
        if (j < pieces.length) {
          board[cells[j]] = pieces[j];
          destinations?[sources[j]] = cells[j];
          if (kind == ElementMove.make && sources[j] == path.last) {
            formedAt = cells[j];
          }
          fallRows[cells[j]] = size.rowOf(cells[j]) - size.rowOf(sources[j]);
        } else if (refill) {
          final tile = _arrival(
            size.columnOf(cells[j]),
            grains,
            blanks,
            sulfur,
            copper,
          );
          board[cells[j]] = tile;
          fallRows[cells[j]] = size.rowOf(cells[j]) + 1 + j - pieces.length;
          if (tile.grain) grains++;
          if (tile.isSulfur) sulfur++;
          if (tile.isCopper) copper++;
          if (tile == ElementTile.blank) blanks++;
          incoming.add(cells[j]);
        } else {
          board[cells[j]] = ElementTile.water;
        }
      }
    }
    if (lesson == null && !level.stagedRefills && _repeatedSalt.isNotEmpty) {
      final blocked = incoming.where(
        (i) => _repeatedSalt.contains(i) && board[i].grain,
      );
      for (final cell in blocked) {
        final targets = [
          for (final i in incoming)
            if (board[i].pip && !_previousSalt.contains(i)) i,
        ];
        if (targets.isEmpty) break;
        final target =
            targets[math.Random(_seed ^ cell).nextInt(targets.length)];
        board[cell] = board[target];
        board[target] = ElementTile.salt;
      }
    }
    return incoming;
  }

  int get _remainingGoals => level.goals.entries.fold(
    0,
    (sum, goal) => sum + math.max(0, goal.value - (progress[goal.key] ?? 0)),
  );

  Iterable<ElementTile> get _unfinishedSuits => level.goals.entries
      .where((goal) => goal.key.pip && (progress[goal.key] ?? 0) < goal.value)
      .map((goal) => goal.key);

  int _pipCount(ElementTile suit) => board.where((tile) => tile == suit).length;

  void _restoreScarceSuits(Set<int> incoming, List<ElementTile> scarce) {
    final needed = _unfinishedSuits.toSet();
    for (final suit in scarce.where(needed.contains)) {
      final count = _pipCount(suit);
      if (count >= 2) continue;
      final donors = incoming.where((cell) {
        final pip = board[cell];
        return pip.pip &&
            pip != suit &&
            (!needed.contains(pip) || _pipCount(pip) > 2);
      }).toSet();
      final besideSuit = donors
          .where((cell) => size.neighbours(cell).any((i) => board[i] == suit))
          .firstOrNull;
      if (besideSuit != null) {
        board[besideSuit] = suit;
        continue;
      }
      final pair = [
        for (final cell in donors)
          for (final next in size.neighbours(cell))
            if (donors.contains(next) &&
                (board[cell] != board[next] ||
                    !needed.contains(board[cell]) ||
                    _pipCount(board[cell]) > 3))
              (cell, next),
      ].firstOrNull;
      if (pair != null) {
        final (first, second) = pair;
        board[first] = board[second] = suit;
      } else if (donors.firstOrNull case final spare? when count == 0) {
        board[spare] = suit;
      }
    }
  }

  void guideRefill(
    Set<int> incoming,
    ElementStroke previous, {
    required bool helpRefill,
    required bool practiceDiamonds,
  }) {
    ElementOutline? best;
    ElementTile? mark;
    var bestScore = -100, bestPriority = 0;
    final onlyDiamonds = moves % 3 == 0 && !helpRefill;
    final scoringSuits = practiceDiamonds || helpRefill
        ? _unfinishedSuits.toList()
        : const <ElementTile>[];
    final previousCorners = switch (previous.kind) {
      ElementMove.rectangle => size.rectangleCorners(previous.path),
      ElementMove.diamond => size.diamondCorners(previous.path),
      _ => null,
    };
    final allowDiamond = _canDealDiamond(previous);
    for (final o in outlines) {
      final corners = o.path.take(4);
      if (o.diamond && !allowDiamond) continue;
      if (onlyDiamonds && !o.diamond ||
          _blocked(o) ||
          !corners.any(incoming.contains) ||
          corners.any((i) => !board[i].pip)) {
        continue;
      }
      final fixed = corners
          .where((i) => !incoming.contains(i))
          .map((i) => board[i])
          .toSet();
      if (fixed.length > 1) continue;
      final suit =
          fixed.firstOrNull ??
          (o.diamond || helpRefill ? scoringSuits.firstOrNull : null) ??
          board[o.path.first];
      final salt = o.diamond ? board.where((tile) => tile.grain).length : 0;
      final repeated =
          level.saltEvery > 0 &&
          previousCorners != null &&
          o.path.take(4).every(previousCorners.contains);
      if (repeated) continue;
      final score = salt * 8 + ((_seed ^ o.path.first ^ o.path[2]) % 9);
      var priority = 0;
      if (helpRefill) {
        final advancesGoal =
            o.diamond &&
                _purificationTargets.any(
                  (cell) => _owed(board[cell].goalKey) > 0,
                ) ||
            (!o.diamond || moves > legacyShapeMoves) &&
                (scoringSuits.contains(suit) ||
                    board.any(
                      (tile) =>
                          tile.numbered &&
                          tile.cardSuit == suit &&
                          _owed(tile.goalKey) > 0,
                    ));
        if (advancesGoal) priority += 2;
        final preferDiamond = practiceDiamonds ? moves % 3 == 0 : allowDiamond;
        if (puzzle.allowsDiamonds && o.diamond == preferDiamond) priority++;
      } else if (practiceDiamonds && o.diamond) {
        priority = scoringSuits.contains(suit) ? 2 : 1;
      }
      if (priority > bestPriority ||
          priority == bestPriority && score > bestScore) {
        bestPriority = priority;
        bestScore = score;
        best = o;
        mark = suit;
      }
    }
    if (helpRefill && scoringSuits.isNotEmpty && bestPriority < 2) {
      for (final cell in incoming) {
        if (!board[cell].pip) continue;
        for (final neighbour in size.neighbours(cell)) {
          if (scoringSuits.contains(board[neighbour])) {
            board[cell] = board[neighbour];
            return;
          }
        }
      }
      for (final cell in incoming) {
        if (!board[cell].pip) continue;
        for (final neighbour in size.neighbours(cell)) {
          if (incoming.contains(neighbour) && board[neighbour].pip) {
            board[cell] = board[neighbour] = scoringSuits.first;
            return;
          }
        }
      }
    }
    if (best != null) {
      for (final cell in best.path.where(incoming.contains)) {
        board[cell] = mark!;
      }
    }
  }

  void _restoreMove(Set<int> incoming) {
    final candidates = outlines
        .where(
          (o) =>
              !o.diamond &&
              !_blocked(o) &&
              o.path.take(4).every((i) => board[i].pip),
        )
        .toList();
    int cost(ElementOutline o, ElementTile suit) => o.path
        .take(4)
        .fold(
          0,
          (n, i) =>
              n +
              (board[i] == suit
                  ? 0
                  : incoming.contains(i)
                  ? 1
                  : 10),
        );
    ElementOutline? best;
    var suit = ElementTile.wand, score = 100;
    for (final o in candidates) {
      for (final t in ElementTile.values.take(4)) {
        if (rooted.isNotEmpty &&
            o.path.any((i) => rooted.contains(i) && board[i] != t)) {
          continue;
        }
        final n = cost(o, t);
        if (n < score) {
          score = n;
          best = o;
          suit = t;
        }
      }
    }
    if (best != null) {
      for (final i in best.path) {
        board[i] = suit;
      }
      return;
    }
    for (var i = 0; i < board.length; i++) {
      if (!board[i].pip || stains.contains(i)) continue;
      for (final j in size.neighbours(i)) {
        if (!stains.contains(j) &&
            !rooted.contains(j) &&
            (board[j].pip || board[j] == ElementTile.blank)) {
          board[j] = board[i];
          return;
        }
      }
    }
    _restorePair(preservePieces: false);
  }

  void _restorePair({required bool preservePieces}) {
    for (var i = 0; i < board.length; i++) {
      if (!board[i].pip && !(preservePieces && board[i].traceableElement)) {
        continue;
      }
      final adjacent = size
          .neighbours(i)
          .where(
            (j) =>
                !masked.contains(j) &&
                j != animalCell &&
                j != homeCell &&
                board[j] != ElementTile.stone &&
                !board[j].isIron &&
                !board[j].directional &&
                !rooted.contains(j) &&
                !presses.contains(j),
          )
          .firstOrNull;
      final donor = board.indexed
          .where(
            (p) =>
                p.$1 != i &&
                !rooted.contains(p.$1) &&
                (preservePieces ? board[i].tracesWith(p.$2) : p.$2.pip),
          )
          .firstOrNull;
      if (adjacent != null && donor != null) {
        stains.removeAll([i, adjacent, donor.$1]);
        board[donor.$1] = board[adjacent];
        board[adjacent] = preservePieces ? donor.$2 : board[i];
        return;
      }
    }
    throw StateError('No connected pair of playable cells in ${puzzle.id}');
  }

  int gains(ElementStroke action, {bool includeLeadTravel = false}) {
    if (level.hasLead ||
        level.goals.containsKey(ElementTile.iron) &&
            board.contains(ElementTile.mercury) &&
            board.contains(ElementTile.burning)) {
      final settled = _previewDeal().._copySupplyAndBoard(this);
      settled._settleStroke(action, showSpread: false);
      var travel = 0;
      if (includeLeadTravel &&
          level.hasLead &&
          action.kind != ElementMove.revolution) {
        for (final lane in level.refillLanes) {
          final start = lane.indexWhere((i) => board[i] == ElementTile.lead);
          if (start <= 0) continue;
          final finish = lane.indexWhere(
            (i) => settled.board[i] == ElementTile.lead,
          );
          if (finish >= 0 && finish < start) travel++;
        }
      }
      return level.goals.entries.fold(travel, (total, goal) {
        final before = math.min(progress[goal.key] ?? 0, goal.value);
        final after = math.min(settled.progress[goal.key] ?? 0, goal.value);
        return total + after - before;
      });
    }
    if (action.kind == ElementMove.renew ||
        action.kind == ElementMove.transmute ||
        action.kind == ElementMove.equalize ||
        action.kind == ElementMove.grow) {
      return 0;
    }
    final counts = <ElementTile, int>{};
    final tail = action._tail;
    if (tail != null) {
      for (final goal in level.goals.keys) {
        counts[goal] = (tail.state.progress[goal] ?? 0) - (progress[goal] ?? 0);
      }
    }
    final ironSparks = action.charge != null
        ? {action.charge!: 2}
        : tail == null
        ? _ironSparkHits(action.sparkHits)
        : const <int, int>{};
    for (final cell in action._finalClear) {
      final t = (tail?.state.board ?? board)[cell];
      if (t.frozen ||
          t.isPhosphorus && t.hits > 1 ||
          t.grain && t.hits > 1 && !_burnsThroughSalt(action.kind) ||
          t.isIron && t.hits > (ironSparks[cell] ?? 1)) {
        continue;
      }
      if (t == ElementTile.stone &&
          (tail?.state ?? this).wallStrengthAt(cell) > action.stoneDamage) {
        continue;
      }
      final key = t == ElementTile.wild && tail == null
          ? inheritedTile(action.path, cell)
          : t.goalKey;
      counts.update(key, (v) => v + 1, ifAbsent: () => 1);
    }
    return level.goals.entries.fold(
      0,
      (n, e) =>
          n +
          math.min(
            counts[e.key] ?? 0,
            math.max(0, e.value - (progress[e.key] ?? 0)),
          ),
    );
  }
}
