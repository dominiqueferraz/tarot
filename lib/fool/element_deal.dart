import 'dart:math' as math;

import 'campaign_pace.dart';
import 'deal_score.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';
import 'stroke.dart';

part 'element_cascade.dart';
part 'element_bell.dart';
part 'element_strength.dart';
part 'element_escort.dart';
part 'element_refill.dart';
part 'element_batches.dart';
part 'element_recovery.dart';
part 'element_gravity.dart';
part 'element_fence.dart';
part 'element_vine.dart';
part 'element_marks.dart';
part 'element_layers.dart';

enum ScrollSpell {
  earth(1, 1),
  water(1, 0),
  air(1, -1),
  fire(0, 1);

  const ScrollSpell(this.dx, this.dy);
  final int dx, dy;
}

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
  elastic,
  whirlwind,
}

typedef ElementRefill = ({
  List<ElementTile> board,
  Map<int, int> falls,
  Map<int, int> wallStrength,
  Map<int, int> bellMarks,
  Set<Fence> fences,
  Set<int> vines,
  Set<int> stains,
  Set<int> scrolls,
  Set<int> halfOpenScrolls,
  Map<int, ScrollSpell> inscriptions,
  Set<int> presses,
  List<int> armed,
  Map<ElementTile, int> progress,
});
typedef ElementResolution = ({
  int? origin,
  int? echoOrigin,
  bool chainedGold,
  Map<int, List<int>> seedFlights,
  List<List<int>> zincArcs,
  Set<int> pulse,
  Map<int, Set<int>> echoes,
  Map<int, int> reflections,
  List<List<int>> reflectedPaths,
  List<(ScrollSpell, List<int>)> spellPaths,
  bool blocked,
  Set<int> targets,
  Set<int> vineHits,
  Set<int> inkHits,
  Set<int> footprint,
  Set<int> disappearing,
  Map<int, ElementTile> absorbed,
  ElementRefill? refillBefore,
});
typedef MercurySpread = ({
  List<ElementTile> board,
  Map<int, int> falls,
  Set<int> converted,
  int? evaporated,
  Set<int> scrolls,
  Set<int> halfOpenScrolls,
  Map<int, ScrollSpell> inscriptions,
  Set<int> flames,
  Set<int> explosions,
  Set<int> ironHits,
});

typedef _CascadeTail = ({
  ElementDeal state,
  Set<int> cells,
  Set<int> ageing,
  Set<int> gaps,
});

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
    this.lionLanding,
    this._power,
    this._beforeZinc,
    this._tail,
  });
  final _CascadeTail? _tail;
  final List<ElementResolution> resolutions;
  final Set<int> burnouts;
  final List<List<int>> sparkLines;
  final Map<int, int> sparkHits;
  final int stoneDamage;
  final int? charge, lionLanding;
  final ElementStroke? _power, _beforeZinc;
  ElementStroke get effect => _power ?? this;
  bool? get clockwise {
    final action = _power ?? this;
    return action.kind == ElementMove.revolution
        ? action.path.length == 2
        : null;
  }

  int get attractionHeart => resolutions.first.origin!;
  int get attractedCard =>
      path.first == attractionHeart ? path.last : path.first;
  bool get cascades => resolutions.length > 1;
  bool get isShape =>
      kind == ElementMove.rectangle || kind == ElementMove.diamond;
  bool get hasAreaEffect => kind == ElementMove.trace
      ? charge != null ||
            cascades ||
            cells.length > path.length ||
            resolutions.firstOrNull?.spellPaths.isNotEmpty == true
      : kind != ElementMove.make;
  Set<int> get firstImpact => resolutions.isEmpty ? cells : waveImpact(0);

  Set<int> waveImpact(int index) {
    final wave = resolutions[index];
    final impact = {
      ...wave.targets,
      ...wave.vineHits,
      ...wave.inkHits,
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

class PreparedMove {
  PreparedMove._(this._deal, this.stroke)
    : _moves = _deal.moves,
      _board = List.of(_deal.board);

  final ElementDeal _deal;
  final ElementStroke stroke;
  final int _moves;
  final List<ElementTile> _board;
}

abstract interface class ReplayPolicy {
  bool blocks(ElementDeal deal, int a, int b);
  bool enclosed(ElementDeal deal, int cell);
  void extendFence(ElementDeal deal);

  bool get legacyRefills;
  bool get legacyPace;
  bool get legacyKennel;
  bool get persistentHome;
  bool get puppyOnlyEscape;
  int get legacyPowerMoves;
  int get legacyShapeMoves;
  int get legacySaltMoves;
  int get legacySquareMoves;
  int get legacySparkMoves;
  int get legacyStoneMoves;
  int get legacyFireMoves;
  int get legacyDiamondMoves;
  int get legacyFollowUpMoves;
  bool get legacyMercury;
  bool get legacyConnectedSalt;
  bool get legacyOpeningRules;
  bool get legacyAdjacency;
  bool get legacyObstacleHits;
  bool get legacyGoalSupply;
  bool get legacyRotation;
  bool get legacyIntervals;
  bool get legacySupply;
  bool get legacyRefillChoices;
  bool get legacySpreadRecovery;
  bool get legacyLion;
  bool get legacyBands;
  bool get legacyShapeInterior;
  bool get legacyBell;
  bool get legacyCardSupply;
  bool get legacyShapeRefill;
  bool get fixedScrolls;
  bool get plainScrolls;
  bool get legacyInteractions;
  bool get legacySquirrel;
}

final class _DealRules {
  const _DealRules({
    this.replay,
    required this.pace,
    required this.refillBudget,
    required this.elementCooldown,
    required this.adaptiveRecovery,
    required this.practicedShapes,
    required this.refillSeed,
  });

  final ReplayPolicy? replay;
  final RefillPace pace;
  final int refillBudget;
  final bool elementCooldown;
  final bool adaptiveRecovery;
  final bool practicedShapes;
  final int? refillSeed;
}

class ElementDeal {
  final _DealRules _rules;

  static const _landingVersion = 17;

  ElementDeal(
    PuzzleDefinition puzzle, {
    ReplayPolicy? replay,
    int? refillBudget,
    RefillPace pace = RefillPace.standard,
    bool elementCooldown = true,
    bool adaptiveRecovery = true,
    bool practicedShapes = false,
    int? refillSeed,
    bool settleOpening = true,
  }) : this._configured(
         puzzle,
         _DealRules(
           replay: replay,
           pace: pace,
           refillBudget: refillBudget ?? puzzle.limit,
           elementCooldown: elementCooldown,
           adaptiveRecovery: adaptiveRecovery,
           practicedShapes: practicedShapes,
           refillSeed: refillSeed,
         ),
         legacyKennel: replay?.legacyKennel ?? false,
         settleOpening: settleOpening,
       );

  ElementDeal._configured(
    this.puzzle,
    this._rules, {
    required this._legacyKennel,
    required bool settleOpening,
  }) : _level = puzzle.elements,
       _masked = puzzle.masked,
       board = [...puzzle.elements.opening],
       fences = Set.of(puzzle.elements.fences),
       presses = Set.of(puzzle.elements.presses),
       _wallStrength = Map.of(puzzle.elements.stones),
       _seed =
           (_rules.replay?.legacySupply != true ||
                   puzzle.elements.guide.isEmpty ||
                   puzzle.elements.optionalGuide &&
                       _rules.replay?.legacyOpeningRules != true
               ? _rules.refillSeed
               : null) ??
           puzzle.elements.seed {
    if (level.spreadsByContact) {
      if (homeCell case final home?) gilded.add(home);
      gilded.add(size.parseCell(level.tuning.gildedCell!));
      progress[ElementTile.gilding] = gilded.length;
    }
    if (animalCell case final dog?) {
      board[dog] = board[level.homeCell!] = ElementTile.water;
      for (final i in [?secondFoal, ...level.harnesses]) {
        board[i] = ElementTile.water;
      }
    }
    if (settleOpening && level.tuning.reserve.isNotEmpty) _prepareBatches();
    if (settleOpening && level.hasZinc) {
      _discharge(<int>{}, <int>{}, openingWaves);
      if (level.spreadsByContact && openingWaves.isNotEmpty) {
        gilded.addAll(_strokeGold(openingStroke!));
        progress[ElementTile.gilding] = gilded.length;
      }
      fallRows.clear();
      _brokenWalls.clear();
      _zincDraws = 0;
    }
  }

  final _brokenWalls = <int>{};
  final _pending = <ElementTile, List<int>>{};
  final _landed = <int>{};
  final _deferred = <ElementTile>[];
  _TargetTrace? _targetTrace;
  Map<int, int> _strandedTurns = const {};
  int _shapeChances = 3;
  ShapeRefillRoll get shapeRoll =>
      ShapeRefillRoll(puzzle, refillSeed!, moves, chances: _shapeChances);
  Map<int, int> get strandedTurns => Map.unmodifiable(_strandedTurns);
  int? localRescue;
  final _shapeSupport = <int>{};
  final _forcedCards = <int>{};
  Set<int> get forcedCards => Set.unmodifiable(_forcedCards);
  Set<int> get shapeSupport => Set.unmodifiable(_shapeSupport);
  Set<int> get suppliedCells => Set.unmodifiable(_landed);

  int pendingUnits(ElementTile goal) {
    if (goal.type.supply == SupplyKind.collectible) {
      return _deferred.where((t) => t.goalKey == goal).length;
    }
    final count = _pending[goal]?.length ?? 0;
    return goal.rings
        ? count * 3
        : goal.paired
        ? count ~/ 2
        : count;
  }

  Iterable<int> get wallCells => _wallStrength.keys;
  final openingWaves = <ElementResolution>[];
  ElementStroke? get openingStroke => openingWaves.isEmpty
      ? null
      : ElementStroke._(
          ElementMove.trace,
          [openingWaves.first.zincArcs.first.first],
          openingWaves.first.targets,
          resolutions: openingWaves,
        );
  int? _lionTarget;
  int _zincDraws = 0;
  final PuzzleDefinition puzzle;
  RefillPace get pace => _rules.pace;
  bool get adaptiveRecovery => _rules.adaptiveRecovery;
  bool get practicedShapes => _rules.practicedShapes;
  bool get legacyPace => _rules.replay?.legacyPace ?? false;
  int combinations = 0;
  int get outstanding => _remainingGoals + (animalCell == null ? 0 : 1);
  bool get legacyRefills => _rules.replay?.legacyRefills ?? false;
  bool get elementCooldown => _rules.elementCooldown;
  int get legacyPowerMoves => _rules.replay?.legacyPowerMoves ?? 0;
  int get legacyShapeMoves => _rules.replay?.legacyShapeMoves ?? 0;
  int get legacySaltMoves => _rules.replay?.legacySaltMoves ?? 0;
  int get legacySquareMoves => _rules.replay?.legacySquareMoves ?? 0;
  int get legacySparkMoves => _rules.replay?.legacySparkMoves ?? 0;
  int get legacyStoneMoves => _rules.replay?.legacyStoneMoves ?? 0;
  int get legacyFireMoves => _rules.replay?.legacyFireMoves ?? 0;
  int get legacyDiamondMoves => _rules.replay?.legacyDiamondMoves ?? 0;
  int get legacyFollowUpMoves => _rules.replay?.legacyFollowUpMoves ?? 0;
  bool get legacyMercury => _rules.replay?.legacyMercury ?? false;
  bool get legacyConnectedSalt => _rules.replay?.legacyConnectedSalt ?? false;
  bool get legacyOpeningRules => _rules.replay?.legacyOpeningRules ?? false;
  bool get legacyAdjacency => _rules.replay?.legacyAdjacency ?? false;
  bool get legacyObstacleHits => _rules.replay?.legacyObstacleHits ?? false;
  bool get legacyGoalSupply => _rules.replay?.legacyGoalSupply ?? false;
  bool get legacyRotation => _rules.replay?.legacyRotation ?? false;
  bool get legacyIntervals => _rules.replay?.legacyIntervals ?? false;
  bool get legacySupply => _rules.replay?.legacySupply ?? false;
  bool get legacyRefillChoices => _rules.replay?.legacyRefillChoices ?? false;
  bool get legacyLion => _rules.replay?.legacyLion ?? false;
  bool get legacyBands => _rules.replay?.legacyBands ?? false;
  bool get legacyShapeInterior => _rules.replay?.legacyShapeInterior ?? false;
  bool get legacyBell => _rules.replay?.legacyBell ?? false;
  bool get legacyCardSupply => _rules.replay?.legacyCardSupply ?? false;
  bool get _modernSupply => _randomSupply && puzzle.id.compareTo("011") >= 0;
  bool get legacyShapeRefill => _rules.replay?.legacyShapeRefill ?? false;
  int _substantialRefills = 0;
  bool get legacyInteractions => _rules.replay?.legacyInteractions ?? false;
  bool get legacySquirrel => _rules.replay?.legacySquirrel ?? false;
  bool get straightEscort => animal == Companion.squirrel && !legacySquirrel;

  bool _mixes(ElementTile tile) =>
      legacyInteractions ? tile.mixes : tile.traceableElement;

  bool _elementTarget(ElementTile tile) =>
      tile.material &&
      !(legacyInteractions &&
          (tile.reaction == Reaction.scatter || tile.delivery));

  bool _obstacleEnd(int from, int to) {
    if (legacyObstacleHits || legacyAdjacency) return false;
    final tile = board[to];
    return tile.removal == Removal.wear ||
        facing.containsKey(to) &&
            tile.needsEntrySide &&
            _exposed(to, from, null);
  }

  bool endsOnElement(List<int> path) =>
      path.length >= 3 &&
      board[path.first].pip &&
      (covered(path.last) ||
          _elementTarget(board[path.last]) ||
          _obstacleEnd(path[path.length - 2], path.last));

  bool _burnsThroughSalt(ElementMove kind) =>
      legacyInteractions &&
      kind == ElementMove.spark &&
      moves >= legacyFireMoves &&
      moves >= legacySparkMoves;

  bool get _legacyPowerRules => moves < legacyPowerMoves;
  int? get refillSeed => _rules.refillSeed;
  int get _refillBudget => _rules.refillBudget;
  ElementLevel _level;
  ElementLevel get level => _level;
  Set<int> _masked;
  Set<int> get masked => _masked;
  int _quarterTurns = 0;
  int get quarterTurns => _quarterTurns;
  late final facing = Map.of(level.facing);

  final List<ElementTile> board;
  final Set<Fence> fences;
  late final scrolls = _layerByTile[ElementTile.scroll]!.cells;
  bool get fixedScrolls => _rules.replay?.fixedScrolls ?? false;
  late Map<int, ScrollSpell> inscriptions = {
    if (_rules.replay?.plainScrolls != true)
      for (final (index, cell) in puzzle.elements.scrolls.indexed)
        cell: ScrollSpell
            .values[(int.parse(puzzle.id) + index) % ScrollSpell.values.length],
  };
  late final _revealedScrolls = _layerByTile[ElementTile.scroll]!.revealed!;
  late final halfOpenScrolls = _layerByTile[ElementTile.scroll]!.open!;
  int? reclosedScroll;
  late final _struckScrolls = _layerByTile[ElementTile.scroll]!.struck!;
  late final shutters = _layerByTile[ElementTile.shutter]!.cells;
  late final openShutters = _layerByTile[ElementTile.shutter]!.open!;
  late final flowers = _layerByTile[ElementTile.flower]!.cells;
  final filledCanalCells = <int>{};
  Iterable<int> get canalGates sync* {
    for (final route in level.canals) {
      for (final cell in route.skip(2)) {
        if (!filledCanalCells.contains(cell)) {
          yield cell;
          break;
        }
      }
    }
  }

  bool hasWater(int cell) =>
      filledCanalCells.contains(cell) ||
      level.canals.any((route) => route[0] == cell || route[1] == cell);
  final gilded = <int>{};
  late final vines = _layerByTile[ElementTile.vine]!.cells;
  final Set<int> presses;
  final progress = <ElementTile, int>{};
  int moves = 0, arrivals = 0;
  bool practiceFoolArrived = false;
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
      if (board[i].agesAfterMove && !heldByCover(i)) i,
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
  final _arrivingStuds = <int, int>{};
  int startingStudsAt(int cell) =>
      _arrivingStuds[cell] ?? level.stones[cell] ?? wallStrengthAt(cell);
  int wallStrengthAt(int cell) => _wallStrength[cell] ?? 0;

  int hitsRemaining(int cell) => switch (surfaceAt(cell).stages) {
    Stages.studs => wallStrengthAt(cell),
    Stages.rings => bellMarks[cell]!,
    Stages.consecutive ||
    Stages.separate => _surfaceLayer(cell)!.open!.contains(cell) ? 1 : 2,
    Stages.damage || Stages.harden => board[cell].hits,
    Stages.none || Stages.age || Stages.alternate => 1,
  };
  int _seed;
  int _scorelessMoves = 0;
  int _lastRescue = -100;
  int? _behindSince;
  int? stalledRescue;
  int? emergencyCard;
  bool repairedMove = false;
  int? growthResponse;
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
  bool heldByCover(int cell) =>
      legacyObstacleHits ? vines.contains(cell) : covered(cell);
  late final _layerByTile = {
    for (final entry in level.layers.entries)
      entry.key: _Layer(entry.key, entry.value),
  };
  late final _layers = _layerByTile.values
      .where((layer) => layer.type.interceptsHits)
      .toList(growable: false);
  late final _fallLayers = [
    for (var phase = 0; phase <= 3; phase++)
      for (final layer in _layers)
        if (layer.fallPhase == phase) layer,
  ];
  _Layer? _propagator(Propagation mode) {
    for (final layer in _layers) {
      if (layer.type.propagation == mode && layer.cells.isNotEmpty) {
        return layer;
      }
    }
    return null;
  }

  late final _seedLayers = _layers
      .where((layer) => layer.type.reaction == Reaction.seeds)
      .toList();
  Set<int> get _seedSources => switch (_seedLayers.length) {
    0 => const {},
    1 => _seedLayers.first.cells,
    _ => {for (final layer in _seedLayers) ...layer.cells},
  };
  bool get hasCovers => _layers.any((layer) => layer.cells.isNotEmpty);
  bool covered(int cell) => _surfaceLayer(cell) != null;
  late final stains = _layerByTile[ElementTile.ink]!.cells;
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

  Iterable<List<int>> _pools(Set<int> cells) sync* {
    final unseen = {...cells};
    while (unseen.isNotEmpty) {
      final pool = [unseen.first];
      unseen.remove(pool.first);
      for (var i = 0; i < pool.length; i++) {
        pool.addAll(size.neighbours(pool[i]).where(unseen.remove));
      }
      yield pool;
    }
  }

  Set<int>? _legacyClears;
  Map<int, int> get _legacyInkTargets {
    final result = <int, int>{};
    for (final pool in _pools(stains)) {
      final choices = {
        for (final c in pool)
          ...size
              .neighbours(c)
              .where(
                (i) =>
                    !vines.contains(i) &&
                    !stains.contains(i) &&
                    board[i].pip &&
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

  void _legacySpreadInk(Map<int, int> warnings, Set<int> cleared) {
    final next = <int>{};
    for (final pool in _pools(stains)) {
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
          pool.any(next.contains)) {
        next.add(target);
      }
    }
    stains
      ..clear()
      ..addAll(next);
  }

  Iterable<int> _coverOrder(List<int> cells) sync* {
    final others = <int>[], pips = <int>[], rest = <int>[];
    for (final i in cells) {
      final tile = board[i];
      if (tile.coverElement && !covered(i)) {
        if (_owed(tile.objective) > 0) {
          yield i;
        } else {
          others.add(i);
        }
      } else if (tile.pip && !covered(i)) {
        pips.add(i);
      } else {
        rest.add(i);
      }
    }
    yield* others;
    yield* pips;
    yield* rest;
  }

  bool _canSpread(int i) =>
      board[i].canHoldSpread &&
      !covered(i) &&
      !occupied(i) &&
      !masked.contains(i);

  void _spreadPools(Set<int> cells, List<List<int>> pools, Set<int> exits) {
    for (final pool in pools) {
      if (!pool.every(cells.contains)) continue;
      final choices = pool
          .expand(size.neighbours)
          .where(_canSpread)
          .toSet()
          .toList();
      if (choices.isEmpty) continue;
      final offset =
          ((refillSeed ?? level.seed) + pool.first * 17 + moves * 31) %
          choices.length;
      final next = _coverOrder([
        ...choices.skip(offset),
        ...choices.take(offset),
      ]).where((i) => !exits.contains(i)).firstOrNull;
      if (next != null) cells.add(next);
    }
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
      (masked.contains(cell) || board[cell].hasStuds || board[cell].isIron);

  int distance(int a, int b) =>
      (size.columnOf(a) - size.columnOf(b)).abs() +
      (size.rowOf(a) - size.rowOf(b)).abs();

  bool get companionHome => level.hasCompanion && animalCell == null;
  bool _legacyKennel;
  bool get persistentHome => _rules.replay?.persistentHome ?? true;
  bool get puppyOnlyEscape => _rules.replay?.puppyOnlyEscape ?? false;
  ElementTile? escapeTile;
  bool _escaped = false;
  int? get homeCell =>
      animal == Companion.foals ||
          persistentHome ||
          _legacyKennel ||
          animalCell != null
      ? _home
      : null;

  bool get beforeEscapeThreshold =>
      !_escaped &&
      _remainingGoals > level.goals.values.reduce((a, b) => a + b) ~/ 2;

  bool get won =>
      (!level.hasCompanion || companionHome) &&
      level.goals.entries.every((e) => (progress[e.key] ?? 0) >= e.value);
  bool _offeredControl = false;
  bool _takenOver = false;
  bool get takenOver => _takenOver;
  bool get finished => won || remaining == 0 || _takenOver;

  bool get _hasMove =>
      options(traceDepth: 2, followOptionalGuide: false).isNotEmpty;

  bool usesOptionalPower(ElementStroke stroke) =>
      (lesson == null || level.optionalGuide) &&
      (board[stroke.lionLanding ?? stroke.path.first].trump ||
          stroke.kind == ElementMove.attract ||
          stroke.resolutions.any((wave) => wave.echoOrigin != null));

  bool get _hasRefillMove => legacyRefillChoices
      ? _hasMove
      : options(
          traceDepth: 2,
          followOptionalGuide: false,
        ).any((stroke) => !usesOptionalPower(stroke));

  void _takeOver(Set<int> cover) {
    for (var i = 0; i < board.length; i++) {
      if (_canSpread(i)) cover.add(i);
    }
    _takenOver = true;
    _countObstacles();
  }

  bool canPlaceArcana(int cell) =>
      !finished &&
      (lesson == null || level.optionalGuide) &&
      cell >= 0 &&
      cell < board.length &&
      board[cell].pip &&
      !covered(cell);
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

  bool get _diamondPractice => level.diamondPractice && !_randomSupply;

  bool get _randomSupply => refillSeed != null && !legacySupply;
  bool get teachesScroll =>
      level.tuning.scrollRelease && level.suggestions.length == 2;

  ElementStroke? get scrollReleaseHint {
    if (!teachesScroll || moves != 1 || halfOpenScrolls.isEmpty || finished) {
      return null;
    }
    final planned = level.suggestions.last;
    if (halfOpenScrolls.contains(planned.last)) {
      final stroke = inspect(planned);
      if (stroke != null) return stroke;
    }
    return options(traceDepth: 2, includeShapes: false)
        .where(
          (stroke) =>
              stroke.kind == ElementMove.trace &&
              halfOpenScrolls.contains(stroke.path.last),
        )
        .firstOrNull;
  }

  bool get _guidedSupply =>
      !_randomSupply &&
      lesson != null &&
      (legacyOpeningRules || !level.optionalGuide);

  ElementStroke? get suggestedStroke {
    if (level.practiceFool && moves == 1) return practiceDiamond;
    if (moves >= level.suggestions.length) return null;
    if (teachesScroll && moves == 1) return scrollReleaseHint;
    final move = inspect(level.suggestions[moves]);
    if (level.tuning.hint != LessonHint.salt ||
        moves < puzzle.compulsoryMoves) {
      return move;
    }
    if (moves == puzzle.compulsoryMoves) {
      if (move != null && endsOnElement(move.path)) return move;
      return options(includeShapes: false)
          .where(
            (candidate) =>
                candidate.kind == ElementMove.trace &&
                endsOnElement(candidate.path),
          )
          .firstOrNull;
    }
    if (move != null &&
        move.kind == ElementMove.rectangle &&
        board[move.path.first].grain) {
      return move;
    }
    return options()
        .where(
          (candidate) =>
              candidate.kind == ElementMove.rectangle &&
              board[candidate.path.first].grain,
        )
        .firstOrNull;
  }

  ElementStroke? get practiceDiamond {
    if (!level.practiceFool || moves != 1) return null;
    return options()
        .where(
          (move) =>
              move.kind == ElementMove.diamond && board[move.path.first].grain,
        )
        .firstOrNull;
  }

  bool _missedTurn = false;
  List<int>? get tutorialStep => _missedTurn ? null : lesson;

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

  late final bellMarks = {for (final i in level.bellCells) i: 3};
  bool get hasBell => bellMarks.isNotEmpty;

  ObjectType surfaceAt(int i) {
    if (occupied(i)) return ObjectType.companion;
    return _surfaceLayer(i)?.type ?? board[i].type;
  }

  bool _blocked(ElementOutline shape) {
    if (fences.isNotEmpty && _crossesFence(shape._perimeter, closed: true)) {
      return true;
    }
    for (final cell in shape._perimeter) {
      if (surfaceAt(cell).border == ShapeBorder.block) return true;
    }
    return false;
  }

  bool _matching(ElementOutline shape, [List<int>? traced]) {
    var mark = board[shape.path.first];
    if (mark.type.border == ShapeBorder.inherit) {
      for (final i in shape.path.take(4)) {
        if (board[i].type.border != ShapeBorder.inherit) {
          mark = board[i];
          break;
        }
      }
    }
    if (mark.type.border != ShapeBorder.match) return false;
    for (final i in shape.path.take(4)) {
      final tile = board[i];
      if (tile.type.border == ShapeBorder.inherit) {
        if (traced != null && !mark.tracesWith(inheritedTile(traced, i))) {
          return false;
        }
      } else if (tile.type.border != ShapeBorder.match ||
          !mark.tracesWith(tile)) {
        return false;
      }
    }
    return !_blocked(shape);
  }

  ElementTile inheritedTile(List<int> path, int cell) {
    if (!board[cell].isWildcard) return board[cell];
    if (path.length >= 5 && path.first == path.last) {
      final corners = size.rectangleCorners(path) ?? size.diamondCorners(path);
      if (corners != null) {
        final corner = corners.indexOf(cell);
        if (corner < 0) return ElementTile.wild;
        for (var distance = 1; distance < corners.length; distance++) {
          final previous = board[corners[(corner - distance) % corners.length]];
          if (!previous.isWildcard) return previous.base;
        }
        return ElementTile.wild;
      }
    }
    var previous = path.indexOf(cell) - 1;
    while (previous >= 0 && board[path[previous]].isWildcard) {
      previous--;
    }
    return previous < 0 ? ElementTile.wild : board[path[previous]].base;
  }

  List<int> _shapePath(ElementOutline shape) {
    if (!board[shape.path.first].isWildcard) return shape.path;
    final corners = shape.path.take(4).toList();
    final start = corners.indexWhere((i) => !board[i].isWildcard);
    return [...corners.skip(start), ...corners.take(start), corners[start]];
  }

  bool _extends(List<int> path, int cell) {
    if (covered(cell)) return false;
    final first = board[path.first], next = board[cell];
    if (next.isWildcard) return first.traceable;
    return first.tracesWith(next) ||
        level.sulfurLines && _mixes(first) && _mixes(next);
  }

  bool _endsAtMirror(List<int> path, int index) =>
      index >= 2 &&
      (legacyAdjacency || board[path.first].pip) &&
      index == path.length - 1 &&
      board[path[index]].reflects;

  bool canContinueElementStroke(List<int> path) {
    if (_crossesFence(path)) return false;
    if (hasCovers && path.any(covered)) {
      return endsOnElement(path) && inspect(path) != null;
    }
    final first = board[path.first];
    if (first.paired) return canExtendElastic(path);
    if (board[path.last].rings) return inspect(path) != null;
    if (first.pip &&
        path.length > 2 &&
        path
            .skip(1)
            .take(path.length - 2)
            .any((i) => _elementTarget(board[i]))) {
      return outlines.any(
        (shape) => shape._startsWith(path) && _matching(shape),
      );
    }
    if (!first.traceableElement) {
      return true;
    }
    if (path.indexed
        .skip(1)
        .every(
          (step) =>
              (_extends(path, step.$2) || _endsAtMirror(path, step.$1)) &&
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
    if (!legacyAdjacency) {
      for (final (i, tile) in board.indexed) {
        if (!covered(i) && tile.coverElement && _elementTarget(tile)) yield i;
      }
      return;
    }
    yield* _wallStrength.keys;
    yield* bellMarks.keys;
    for (var i = 0; i < board.length; i++) {
      final tile = board[i];
      if (legacyInteractions ? tile.damageable : _elementTarget(tile)) {
        yield i;
      }
    }
  }

  bool _canMatchAt(int cell) => !covered(cell);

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
          if (index != null && board[index].pip && _canMatchAt(index)) {
            return board[index];
          }
          x += direction.dx;
          y += direction.dy;
        }
      }
    }
    return null;
  }

  bool _interiorHit(int cell) => switch (surfaceAt(cell).interior) {
    ShapeInterior.hit => covered(cell) || _canHit(board[cell]),
    ShapeInterior.arm => true,
    ShapeInterior.fill || ShapeInterior.ignore || ShapeInterior.floor => false,
  };

  ElementStroke _shape(ElementOutline o, List<int> path) {
    final mark = inheritedTile(path, o.path.first);
    final legacy = moves < legacyShapeMoves || _legacyPowerRules;
    final fills = <int, ElementTile>{
      if (!legacy)
        for (final i in o.area)
          if (board[i].type.interior == ShapeInterior.fill && _canMatchAt(i))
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
        if (legacyShapeInterior)
          ...bellMarks.keys.where(o.inside.contains)
        else
          for (final i in o.area)
            if (_interiorHit(i)) i,
        for (final (i, tile) in board.indexed)
          if ((mark.tracesWith(tile) ||
                  tile.isWildcard && o.path.contains(i)) &&
              _canMatchAt(i))
            i,
      },
      {
        for (final (i, tile) in board.indexed)
          if (tile.type.interior == ShapeInterior.arm &&
              _canMatchAt(i) &&
              (tile.cardSuit == mark ||
                  !legacyShapeInterior && o.area.contains(i)))
            i,
      },
      shapeAbsorption: fills,
    );
  }

  static final _traceFamilies = ElementTile.values
      .where((tile) => tile.traceable && tile.base == tile)
      .toList();
  static final _mixedMark = 1 << _traceFamilies.length;
  static final _wildMarks = _mixedMark - 1;
  static final _traceMarks = [
    for (final tile in ElementTile.values)
      tile.traceable
          ? 1 << _traceFamilies.indexOf(tile.base)
          : tile.isWildcard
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
    final wild = level.sulfurLines ? _wildMarks | _mixedMark : _wildMarks;
    if (level.sulfurLines) {
      for (var i = 0; i < marks.length; i++) {
        if (_mixes(tiles[i]) || tiles[i].isWildcard) {
          marks[i] |= _mixedMark;
        }
      }
    }
    for (final layer in _layers) {
      for (final cell in layer.cells) {
        marks[cell] = 0;
      }
    }
    int trace(int first, int middle, int last) {
      final common = first & middle & last;
      return common != 0 && common != wild && (first != wild || last != wild)
          ? 1
          : 0;
    }

    for (var i = 0; i < marks.length; i++) {
      final center = marks[i];
      if (center == 0) continue;
      final x = size.columnOf(i), width = size.columns;
      final right = x + 1 < width ? marks[i + 1] : 0;
      final below = i + width < marks.length ? marks[i + width] : 0;
      if ((center & right) != 0 && (center & right) != wild) score++;
      if ((center & below) != 0 && (center & below) != wild) score++;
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
      if (covered(i) || presses.contains(i)) {
        continue;
      }
      if (tile.pip) {
        pips.add(i);
      } else if (tile != ElementTile.water &&
          !tile.fixedObstacle &&
          !tile.delivery &&
          tile.reaction != Reaction.scatter &&
          tile != ElementTile.nugget &&
          !tile.isWildcard) {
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
          !board[i].fixedObstacle &&
          !board[i].delivery &&
          !heldByCover(i) &&
          !enclosedByFence(i) &&
          !presses.contains(i))
        i,
  ];

  void _shuffleBoard(Set<int> ageing, Set<int> incoming) {
    final cells = _shuffleCells;
    final random = math.Random(_seed ^ moves);
    final teaching = puzzle.awardsFool && lesson != null;
    if (teaching) random.nextBool();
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

    (int, int) bestGain() {
      var gain = 0, gold = 0;
      for (final shape in shapes) {
        if (preview._matching(shape)) {
          final move = preview._shape(shape, preview._shapePath(shape));
          gain = math.max(gain, preview.gains(move));
          if (level.spreadsByContact) {
            gold = math.max(
              gold,
              preview._strokeGold(move).difference(preview.gilded).length,
            );
          }
        }
      }
      return (gain, gold);
    }

    int isolated() => preview.solitudeTargets.length;

    final base = evaluate();
    final initialGain = bestGain();
    final initialIsolation = isolated();
    var bestScore = -1, bestGold = initialGain.$2;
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
      if (!mark.traceable) return;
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
      final disconnected = isolated();
      if (!teaching && disconnected > initialIsolation) return false;
      final (gain, gold) = bestGain();
      if (gain < initialGain.$1 || gold < bestGold) return false;
      final score =
          result.score +
          4 * (initialIsolation - disconnected) +
          4 * gain +
          (extra ? 12 : 0);
      if (!teaching && gold == bestGold && score <= bestScore) return false;
      bestGold = gold;
      bestScore = score;
      best = List.of(sources);
      return teaching && result.smallSquares > 0 && result.smallDiamonds > 0;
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
      } else if (sample < 48) {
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
    if (_strandedTurns.isNotEmpty) {
      _strandedTurns = {
        for (final (i, source) in sources.indexed) i: ?_strandedTurns[source],
      };
    }
    for (final set in [ageing, incoming, _landed]) {
      final moved = remap(set);
      set
        ..clear()
        ..addAll(moved);
    }
  }

  Iterable<int> get solitudeTargets sync* {
    for (final (i, tile) in board.indexed) {
      if (tile.pip &&
          !covered(i) &&
          !size.neighbours(i).any((j) => board[j] == tile)) {
        yield i;
      }
    }
  }

  ElementStroke? inspect(List<int> path) {
    final action = _inspect(path);
    return action == null || !level.hasZinc ? action : _withZinc(action);
  }

  ElementStroke? _inspect(List<int> path) {
    if (path.isEmpty || path.any((i) => i < 0 || i >= board.length)) {
      return null;
    }
    if (isAnimal(path.first) && animal == Companion.lion) return _jump(path);
    if (hasCovers && path.any(covered)) {
      if (legacyAdjacency ||
          !endsOnElement(path) ||
          !covered(path.last) ||
          path.take(path.length - 1).any(covered) ||
          occupied(path.last) ||
          isAnimal(path.first) ||
          path.toSet().length != path.length ||
          _crossesFence(path)) {
        return null;
      }
      for (var i = 1; i < path.length; i++) {
        if (!size.neighbours(path[i - 1]).contains(path[i]) ||
            i < path.length - 1 && !_extends(path, path[i])) {
          return null;
        }
      }
      return _trace(path);
    }
    if (isAnimal(path.first)) return _escort(path);
    if (occupied(path.last)) return null;
    final start = path.first, tile = board[start];
    if (tile.paired) return _contract(path);
    if (tile == ElementTile.strength && path.length == 1) {
      return _whirlwind(path);
    }
    if (tile == ElementTile.wheel && BoardTurn.isChoice(path)) {
      return _simple(ElementMove.revolution, path, {start}, start);
    }
    if (tile == ElementTile.justice && path.length == 1) {
      final upgrades = {
        for (final (i, card) in board.indexed)
          if (card.numbered && card.rank < level.maxRank && !covered(i))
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
      if (enclosedByFence(start) || enclosedByFence(path.last)) return null;
      final heart = tile.numbered ? path.last : start;
      final card = tile.numbered ? start : path.last;
      final ready = _previewDeal().._copySupplyAndBoard(this);
      ready._lionTarget = _lionTarget;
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
        final targets = _purificationTargets.toSet();
        return _resolve(ElementMove.advance, path, {start, ...targets}, {});
      }
      if (tile == ElementTile.emperor) {
        final cards = {
          for (var i = 0; i < board.length; i++)
            if (board[i].numbered && !covered(i)) i,
        };
        return cards.isEmpty
            ? null
            : _resolve(ElementMove.order, path, {}, cards);
      }
      if (tile == ElementTile.empress) {
        final targets = {
          for (final cell in size.neighbours(start))
            if (!covered(cell) &&
                board[cell].rank < math.max(6, level.maxRank) &&
                board[cell].grown != null)
              cell,
        };
        return targets.isEmpty
            ? null
            : _simple(ElementMove.grow, path, targets, start);
      }
      if (tile.popess) {
        final row = tile == ElementTile.popessRow;
        if (_hasMirror) {
          final paths = _RayFeedback(true);
          final dx = row ? 1 : 0;
          final dy = row ? 0 : 1;
          return _resolve(
            ElementMove.sweep,
            path,
            {
              start,
              ..._beam(start, dx, dy, paths: paths),
              ..._beam(start, -dx, -dy, paths: paths),
            },
            {},
            sweepPaths: paths,
          );
        }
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
      if (!tile.numbered && tile.reaction != Reaction.upward) return null;
      return _resolve(ElementMove.tap, path, <int>{}, {start});
    }
    if (path.last == start) {
      final corners = size.rectangleCorners(path) ?? size.diamondCorners(path);
      if (corners == null || tile.type.border == ShapeBorder.inherit) {
        return null;
      }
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
    if (_crossesFence(path)) return null;
    final fillsCard = board[path.last].blankCard;
    final rings = board[path.last].rings;
    final hitsElement =
        tile.pip &&
        (_elementTarget(board[path.last]) ||
            path.length >= 2 && _obstacleEnd(path[path.length - 2], path.last));
    final pipCount = path.length - (fillsCard || rings || hitsElement ? 1 : 0);
    if ((rings || hitsElement) &&
        (!legacyAdjacency && !tile.pip || pipCount < 2)) {
      return null;
    }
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
              !_endsAtMirror(path, i)) ||
          !size.neighbours(path[i - 1]).contains(path[i])) {
        return null;
      }
    }
    return fillsCard ? _fill(path) : _trace(path);
  }

  ElementStroke _fill(List<int> path) {
    if (board[path.last].removal != Removal.fillAndFire) {
      final cells = path.toSet();
      if (legacyAdjacency && level.hasPhosphorus) {
        cells.addAll(_legacyPhosphorus(path.take(path.length - 1)));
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
            if ((legacyAdjacency || !covered(next)) &&
                _mixes(board[next]) &&
                cells.add(next)) {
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
                  tile.reaction == Reaction.opposite ||
                  tile.reaction == Reaction.cross ||
                  tile.pip ||
                  tile.numbered ||
                  tile.isIron ||
                  tile.hasStuds ||
                  tile.isWildcard)) {
            ray.add(i);
          }
          if (tile.hasStuds || tile.isIron) break;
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
    return _surfaceLayer(path.last)?.type.reaction == Reaction.spell ||
            board[path.last].rings ||
            endsOnElement(path) ||
            level.hasPhosphorus ||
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
                chainedGold: false,
                zincArcs: const [],
                pulse: const {},
                echoes: const {},
                reflections: const {},
                reflectedPaths: const [],
                seedFlights: const {},
                spellPaths: const [],
                blocked: false,
                targets: kind == ElementMove.renew
                    ? _shuffleCells.toSet()
                    : cells,
                vineHits: const {},
                inkHits: const {},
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

  Iterable<int> cardDestinations(List<int> pips) sync* {
    if (pips.length < 2 ||
        !board[pips.first].pip ||
        board[pips.last].reflects ||
        pips.length > level.maxRank) {
      return;
    }
    for (final i in size.neighbours(pips.last)) {
      if (!covered(i) &&
          !fenced(pips.last, i) &&
          board[i].acceptsTrace(board[pips.first])) {
        yield i;
      }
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
    bool includeElementEnds = true,
  }) {
    final actions = _options(
      traceDepth,
      followOptionalGuide,
      includeShapes,
      includeElementEnds,
    );
    return level.hasZinc ? actions.map(_withZinc) : actions;
  }

  Iterable<ElementStroke> _options(
    int traceDepth,
    bool followOptionalGuide,
    bool includeShapes,
    bool includeElementEnds,
  ) sync* {
    if (finished) return;
    if (lesson case final route?
        when !level.optionalGuide || followOptionalGuide && !_missedTurn) {
      final action = _inspect(route);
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
    if (hasElastic) {
      for (final path in elasticPaths) {
        yield _contract(path)!;
      }
    }
    if (includeShapes) {
      for (final shape in outlines) {
        if (_matching(shape)) yield _shape(shape, _shapePath(shape));
      }
    }
    for (var i = 0; i < board.length; i++) {
      if (covered(i)) continue;
      final tile = board[i];
      if (tile == ElementTile.wheel) {
        yield _inspect([i, i])!;
        yield _inspect([i, i, i])!;
      }
      if (tile == ElementTile.lovers) {
        for (var target = 0; target < board.length; target++) {
          if (board[target].numbered &&
              !vines.contains(i) &&
              !enclosedByFence(i) &&
              !covered(target) &&
              !enclosedByFence(target)) {
            yield _inspect([i, target])!;
          }
        }
      }
      if (tile.tapAction) {
        final action = _inspect([i]);
        if (action != null) yield action;
      }
      if (tile.traceable) {
        yield* _traces([i], traceDepth, includeElementEnds);
      }
    }
  }

  Iterable<ElementStroke> _traces(
    List<int> path,
    int depth,
    bool includeElementEnds,
  ) sync* {
    for (final end in cardDestinations(path)) {
      final next = [...path, end];
      yield _fill(next);
    }
    if (includeElementEnds && board[path.first].pip && path.length >= 2) {
      for (final end in size.neighbours(path.last)) {
        if ((covered(end)
                ? !legacyAdjacency
                : _elementTarget(board[end]) || _obstacleEnd(path.last, end)) &&
            !occupied(end) &&
            !fenced(path.last, end)) {
          yield _trace([...path, end]);
        }
      }
    }
    if (hasBell &&
        (legacyAdjacency || board[path.first].pip) &&
        path.length >= 2) {
      for (final cell in bellMarks.keys) {
        if (!covered(cell) &&
            size.neighbours(path.last).contains(cell) &&
            !fenced(path.last, cell)) {
          yield _trace([...path, cell]);
        }
      }
    }
    if (path.length >= depth) return;
    for (final i in size.neighbours(path.last)) {
      if (covered(i) || fenced(path.last, i)) continue;
      if ((legacyAdjacency || board[path.first].pip) &&
          path.length >= 2 &&
          board[i].reflects) {
        yield _trace([...path, i]);
        continue;
      }
      if (!_extends(path, i) || path.contains(i)) continue;
      final next = [...path, i];
      final trace = _trace(next);
      yield trace;
      yield* _traces(next, depth, includeElementEnds);
    }
  }

  int _owed(ElementTile goal) =>
      (level.goals[goal] ?? 0) - (progress[goal] ?? 0);

  bool get _mixedRefill => level.stagedRefills && !_guidedSupply;
  int get _saltStock {
    if (_guidedSupply) return (board.length - masked.length) ~/ 3;
    return _goalCapacity(
      ElementTile.salt,
      level.saltStock ?? (_mixedRefill ? 4 : 6),
    );
  }

  int _goalCapacity(ElementTile goal, int capacity) {
    if (!_randomSupply || _owed(goal) <= 0) return capacity;
    return math.max(capacity, refillTarget(goal, level.goals[goal]!));
  }

  int? get _sulfurStock {
    final stock = level.sulfurStock ?? (_mixedRefill ? 3 : null);
    return stock == null ? null : _goalCapacity(ElementTile.sulfur, stock);
  }

  int _remainingElementSupply(ElementTile element) =>
      level.stagedRefills && _elementSupply.containsKey(element)
      ? ElementLevel.stagedSupplyLimit - _elementSupply[element]!
      : board.length;
  int get dropRank => _rules.replay?.legacySpreadRecovery == true
      ? level.maxRank
      : puzzle.dropRank;

  late final _ranksInRefill = [
    for (var rank = 2; rank <= dropRank; rank++) rank,
  ];

  late final _rankSupply = RankSupply(_ranksInRefill);
  late final _cardPhase = int.parse(puzzle.id);

  bool canExtendEscort(List<int> path) => _validEscort(path);

  void paceGoalSupply(Set<int> incoming, Map<ElementTile, int> before) =>
      _paceGoalSupply(incoming, before);

  void supportNextMove(Set<int> incoming) => _supportNextMove(incoming);

  ({double margin, int scoreless, int cooldown, double value}) get refillPace =>
      _standardRefillPace;

  double refillNeed(ElementTile tile, int cell) => _refillNeed(tile, cell);

  bool rescueRefill(Set<int> incoming, ElementStroke previous) =>
      _rescueRefill(incoming, previous);

  PreparedMove? prepareMove(List<int> path) {
    if (finished) return null;
    final stroke = inspect(List.unmodifiable(path));
    return stroke == null ? null : PreparedMove._(this, stroke);
  }

  bool playPrepared(PreparedMove move, {bool showSpread = false}) {
    if (!identical(this, move._deal) || moves != move._moves || finished) {
      return false;
    }
    for (var i = 0; i < board.length; i++) {
      if (board[i] != move._board[i]) return false;
    }
    return _play(move.stroke, showSpread, _landingVersion);
  }

  bool play(
    List<int> path, {
    bool showSpread = false,
    int landingVersion = _landingVersion,
  }) {
    if (finished) return false;
    return _play(inspect(path), showSpread, landingVersion);
  }

  bool _play(ElementStroke? stroke, bool showSpread, int landingVersion) {
    if (stroke == null || !followsLesson(stroke)) return false;
    final path = stroke.path;
    final guide = lesson;
    final arrivalsBefore = arrivals;
    final adaptRefill = !_guidedSupply;
    final trackRecovery =
        puzzle.difficulty == PuzzleDifficulty.normal && adaptRefill;
    final hasSuitGoals = level.goals.keys.any((tile) => tile.pip);
    final scarceSuits = trackRecovery && hasSuitGoals
        ? _unfinishedSuits.where((suit) => _pipCount(suit) < 2).toList()
        : const <ElementTile>[];
    final before = adaptRefill ? _remainingGoals : 0;
    final partialBefore = _partialHits;
    final watching = _modernSupply && _behindSince != null;
    final setupBefore = watching ? outlines.where(_matching).toSet() : null;
    final worked =
        watching &&
        stroke.firstImpact.any(
          (i) =>
              !occupied(i) &&
              hitsRemaining(i) > 1 &&
              (_owed(board[i].goalKey) > 0 || covered(i)),
        );
    final counters =
        adaptRefill &&
            (!legacyObstacleHits || level.hasObstacleCounter || level.hasMarks)
        ? {for (final key in level.goals.keys) key: _owed(key)}
        : null;
    final playedCompanion = isAnimal(path.first);
    final canEscape =
        companionHome &&
        (legacyObstacleHits || !_escaped) &&
        (!puppyOnlyEscape || animal == Companion.puppy) &&
        persistentHome &&
        beforeEscapeThreshold;
    escapeTile = null;
    wander = null;
    _aged = showSpread ? <ElementTile>{} : null;
    final beforeSquare =
        adaptRefill &&
            !_modernSupply &&
            moves >= legacySquareMoves &&
            !_diamondPractice &&
            stroke.kind == ElementMove.rectangle
        ? List.of(board)
        : null;
    _score.record(
      enclosed: stroke.isShape ? DealScore.enclosedCells(size, stroke.path) : 0,
      traced: stroke.lionLanding != null
          ? 0
          : switch (stroke.kind) {
              ElementMove.trace || ElementMove.spark =>
                path.length -
                    (board[path.last].rings ? 1 : 0) -
                    (isAnimal(path.first) ? 1 : 0) -
                    (isDestination(path.first, path.last) ? 1 : 0) -
                    (isAnimal(path.first) && path.any(isFlight) ? 1 : 0),
              ElementMove.make || ElementMove.crackFire => path.length - 1,
              _ => 0,
            },
      waves: stroke.resolutions.length,
    );
    if (adaptRefill &&
        moves >= puzzle.compulsoryMoves &&
        (stroke.isShape || stroke.cascades)) {
      combinations++;
    }
    final poolCells = _propagator(Propagation.pool)?.cells;
    final branches = _propagator(Propagation.branch)?.cells;
    final turn = stroke.clockwise != null && poolCells != null
        ? BoardTurn(size, clockwise: stroke.clockwise!)
        : null;
    final prior = legacyAdjacency && stains.isNotEmpty
        ? _legacyInkTargets
        : null;
    final pools = poolCells == null || legacyAdjacency
        ? null
        : _pools(poolCells)
              .map((pool) => turn == null ? pool : pool.map(turn.cell).toList())
              .toList();
    final marks = level.hasMarks ? _markHits(stroke) : null;
    final branchCount = branches?.length;
    final railCount = fences.length;
    _landed.clear();
    _shapeSupport.clear();
    stalledRescue = null;
    localRescue = null;
    emergencyCard = null;
    repairedMove = false;
    growthResponse = null;
    _forcedCards.clear();
    final priorSalt = _previousSalt;

    final incoming = _settleStroke(stroke, showSpread: showSpread);
    if (_substantialRefills < 3) {
      for (final wave in stroke.resolutions) {
        final falls = wave.refillBefore?.falls;
        if (falls != null &&
            falls.entries.where((e) => e.value > size.rowOf(e.key)).length >=
                3) {
          _substantialRefills++;
        }
      }
      if (incoming.length >= 3) _substantialRefills++;
    }
    if (marks != null) _applyMarks(stroke, marks);
    if (railCount > 0 && fences.length == railCount) {
      _rules.replay?.extendFence(this);
    }
    if (stroke.resolutions.any(
      (wave) => wave.inkHits.isNotEmpty || wave.vineHits.isNotEmpty,
    )) {
      _offeredControl = false;
    }
    final beforeGrowth = poolCells?.length;
    if (pools != null) {
      _growSafely(
        poolCells!,
        _modernSupply ? _landed : incoming,
        (exit) => _spreadPools(poolCells, pools, exit),
      );
    }
    final poolGrew = poolCells != null && poolCells.length > beforeGrowth!;
    if (prior != null) {
      if (turn != null) {
        _legacySpreadInk(
          prior.map(
            (source, target) => MapEntry(turn.cell(source), turn.cell(target)),
          ),
          {turn.cell(stroke.lionLanding ?? path.first)},
        );
      } else {
        _legacySpreadInk(
          prior,
          legacyOpeningRules
              ? {
                  if (stroke.kind != ElementMove.equalize &&
                      stroke.kind != ElementMove.grow &&
                      stroke.kind != ElementMove.transmute)
                    ...stroke.cells,
                  for (final wave in stroke.resolutions) ...wave.disappearing,
                }
              : _legacyClears ?? const {},
        );
      }
      _legacyClears = null;
    }
    if (level.hasObstacleCounter) _countObstacles();
    if (facing.isNotEmpty) {
      facing.updateAll(
        (i, side) =>
            !heldByCover(i) && board[i].rotates ? (side + 1) % 4 : side,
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
    final scoreless =
        partialBefore >= _partialHits &&
        (counters == null
            ? adaptRefill && _remainingGoals == before
            : !counters.entries.any(
                (e) => e.value > 0 && _owed(e.key) < e.value,
              ));
    _scorelessMoves = scoreless ? _scorelessMoves + 1 : 0;
    moves++;
    _zincDraws = 0;
    final rescue = adaptRefill && _behindPace;
    final trackTargets =
        _modernSupply && !finished && moves >= puzzle.compulsoryMoves;
    if (trackTargets) {
      final previous = _strandedTurns;
      final stillBlocked = _stranded(_localTargets.where(previous.containsKey));
      _strandedTurns = {for (final i in stillBlocked) i: previous[i]!};
      _shapeChances = _strandedTurns.values.any((age) => age >= 3)
          ? 12
          : stillBlocked.isNotEmpty
          ? 8
          : rescue
          ? 5
          : 3;
    }
    if (_modernSupply) {
      if (!rescue ||
          moves <= puzzle.compulsoryMoves ||
          !scoreless ||
          worked ||
          stroke.kind == ElementMove.make ||
          setupBefore != null &&
              outlines.any(
                (o) =>
                    !setupBefore.contains(o) &&
                    _matching(o) &&
                    !o.path.any(_landed.contains),
              )) {
        _behindSince = null;
      }
      if (rescue && moves > puzzle.compulsoryMoves) _behindSince ??= moves;
    }
    final challenge = adaptRefill && !rescue
        ? _activePace
        : RefillPace.standard;
    final skilled = challenge.index >= RefillPace.skilled.index;
    final blazing = challenge.usesBlazingRefills;
    final helpRefill =
        rescue ||
        !blazing &&
            trackRecovery &&
            _scorelessMoves == 1 &&
            moves % 3 == 2 &&
            !_diamondPractice &&
            hasSuitGoals;
    final due =
        stroke.kind == ElementMove.renew || stroke.kind == ElementMove.transmute
        ? const <int>{}
        : _dueArrivals(_modernSupply ? _landed : incoming)?.slots ??
              const <int>{};
    final optional = due.isEmpty ? incoming : incoming.difference(due);
    if (!finished && !_guidedSupply) {
      if (stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        if (rescue &&
            moves - _lastRescue >= refillPace.cooldown &&
            rescueRefill(optional, stroke)) {
          _lastRescue = moves;
        } else if (_diamondPractice || helpRefill) {
          guideRefill(
            incoming,
            stroke,
            helpRefill: helpRefill,
            practiceDiamonds: _diamondPractice,
          );
        }
        if (scarceSuits.isNotEmpty) {
          _restoreScarceSuits(incoming, scarceSuits);
        }
      }
      if (adaptRefill &&
          !legacyObstacleHits &&
          counters != null &&
          stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        paceGoalSupply(incoming, counters);
        _supportLessonFinish(optional);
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
      if (adaptRefill && stroke.kind != ElementMove.renew) {
        final ahead = _easeOffRefillHelp;
        final reduce =
            challenge != RefillPace.standard &&
            (blazing || _scorelessMoves == 0);
        if (!ahead && !reduce) supportNextMove(optional);
      }
    }
    void Function()? finishShapes;
    _SupplyEdit? edit;
    if (adaptRefill) {
      if (!finished &&
          !helpRefill &&
          !_diamondPractice &&
          stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        _reduceReadyShapes(
          incoming,
          stroke,
          skilled || practicedShapes && !puzzle.tutorial,
        );
        _supportShortTraces(incoming);
      }
      if (!legacyGoalSupply &&
          (!puzzle.tutorial ||
              _randomSupply && moves >= puzzle.compulsoryMoves) &&
          !level.stagedRefills &&
          !finished &&
          stroke.kind != ElementMove.renew &&
          stroke.kind != ElementMove.transmute) {
        _balanceGoalStock(incoming);
      }

      final returned = _deferred.isEmpty || finished ? null : <int>{};
      final availableForEdit = _modernSupply ? _landed : incoming;
      if (!finished && availableForEdit.isNotEmpty) {
        edit = _supplyEdit(availableForEdit);
        finishShapes = _shapeRefill(availableForEdit, edit);
      }
      if (stroke.kind != ElementMove.renew) {
        if (!finished &&
            moves >= puzzle.compulsoryMoves &&
            incoming.isNotEmpty) {
          _ensureMove(incoming, beforeLimits: true);
        }
        _limitRefills(incoming, returned: returned);
      }
      if (!finished && moves >= puzzle.compulsoryMoves && _pending.isNotEmpty) {
        final available = _modernSupply ? _landed : incoming;
        _deliverBatches(
          returned == null ? available : available.difference(returned),
        );
      }
      if (!finished && beforeSquare != null) {
        _reduceFollowUpSquares(beforeSquare, incoming);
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
    if (legacyAdjacency && stains.isNotEmpty) {
      stains.removeWhere((i) => !board[i].pip);
      if (level.hasObstacleCounter) _countObstacles();
    }
    if (animal != Companion.foals &&
        canEscape &&
        !finished &&
        remaining >= 6 &&
        !beforeEscapeThreshold) {
      _escapeCompanion(landingVersion);
      if (escapeTile != null) _escaped = true;
    }
    if (animal == Companion.kitten &&
        escapeTile == null &&
        animalCell != null &&
        !finished &&
        !playedCompanion) {
      _followHighestCard();
    }
    if (level.spreadsByContact &&
        wander != null &&
        gilded.contains(wander!.first)) {
      gilded.add(wander!.last);
      progress[ElementTile.gilding] = gilded.length;
    }
    if ((_randomSupply || !legacyCardSupply) &&
        moves < puzzle.compulsoryMoves) {
      _prepareLesson(incoming);
    }
    if (!finished && poolGrew) {
      _afterGrowth(poolCells, _modernSupply ? _landed : incoming);
    }
    final shuffle = stroke.kind == ElementMove.renew;
    final arrivalsForRepair = _modernSupply ? _landed : incoming;
    _ensureMove(arrivalsForRepair, shuffle: shuffle);
    if (!finished && branches != null && branches.length == branchCount) {
      _growSafely(
        branches,
        arrivalsForRepair,
        (exit) => _extendBranch(branches, exit),
      );
      if (!finished && !legacyObstacleHits && branches.length != branchCount) {
        _afterGrowth(branches, arrivalsForRepair);
      }
      if (!legacyRefillChoices) {
        _ensureMove(arrivalsForRepair, shuffle: shuffle);
      }
      if (level.hasObstacleCounter) _countObstacles();
    }
    finishShapes?.call();
    _revealScrolls();
    if (_modernSupply &&
        !finished &&
        moves >= puzzle.compulsoryMoves &&
        _landed.isNotEmpty) {
      _checkSuppliedShapes(_landed, priorSalt);
    }
    if (adaptRefill &&
        !finished &&
        !shuffle &&
        moves > puzzle.compulsoryMoves &&
        halfOpenScrolls.isNotEmpty &&
        arrivalsForRepair.isNotEmpty) {
      _supportHalfOpenScroll(arrivalsForRepair);
    }
    if (trackTargets &&
        !shuffle &&
        stroke.kind != ElementMove.transmute &&
        _strandedTurns.isNotEmpty) {
      _supportLocalTargets(arrivalsForRepair.difference(due));
    }
    if (edit != null &&
        !finished &&
        !shuffle &&
        stroke.kind != ElementMove.transmute &&
        moves >= puzzle.compulsoryMoves &&
        !legacyRefillChoices) {
      if (_randomSupply) _connectArrival(arrivalsForRepair, edit);
      _offerSecondChoice(arrivalsForRepair, edit);
    }
    _ensureMove(
      arrivalsForRepair,
      shuffle: shuffle,
      finalCheck: true,
      edit: edit,
    );
    if (trackTargets && !finished) {
      _strandedTurns = {
        for (final i in _stranded(_localTargets))
          i: (_strandedTurns[i] ?? 0) + 1,
      };
    }
    if (moves == legacySaltMoves) {
      for (var i = 0; i < board.length; i++) {
        if (board[i] == ElementTile.legacySemi) board[i] = ElementTile.semi;
        if (board[i] == ElementTile.legacyFresh) board[i] = ElementTile.salt;
      }
    }
    _brokenWalls.clear();
    practiceFoolArrived =
        level.practiceFool &&
        arrivalsBefore < level.foolArrival &&
        arrivals >= level.foolArrival;
    if (!adaptRefill && !_guidedSupply && refillSeed != null) {
      _seed = refillSeed!;
    }
    return true;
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
    final roll = _modernSupply ? shapeRoll : null;
    final allowDiamond = roll?.diamond ?? _canDealDiamond(previous);
    for (final o in outlines) {
      final corners = o.path.take(4);
      if (o.diamond ? !allowDiamond : roll?.square == false) continue;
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
                scoringSuits.contains(suit);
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

  int gains(ElementStroke action, {bool includeLeadTravel = false}) {
    if (action.kind == ElementMove.elastic ||
        level.hasObstacleCounter ||
        level.hasMarks ||
        level.hasZinc ||
        animal == Companion.lion ||
        level.hasLead ||
        level.goals.containsKey(ElementTile.iron) &&
            board.any((tile) => tile.converts) &&
            board.contains(ElementTile.burning)) {
      final poolGoal = level.goals.keys.any(
        (g) => g.type.propagation == Propagation.pool,
      );
      final settled = _previewDeal().._copySupplyAndBoard(this);
      if (poolGoal) {
        settled
          .._scorelessMoves = _scorelessMoves
          .._behindSince = _behindSince
          .._lastRescue = _lastRescue
          .._lastCorners = _lastCorners
          .._play(action, false, _landingVersion);
      } else {
        final marks = level.hasMarks ? settled._markHits(action) : null;
        settled._settleStroke(action, showSpread: false);
        if (marks != null) settled._applyMarks(action, marks);
        if (level.hasObstacleCounter) settled._countObstacles();
      }
      var travel = 0;
      if (includeLeadTravel &&
          level.hasLead &&
          action.kind != ElementMove.revolution) {
        for (final lane in level.refillLanes) {
          final start = lane.indexWhere((i) => board[i].delivery);
          if (start <= 0) continue;
          final finish = lane.indexWhere((i) => settled.board[i].delivery);
          if (finish >= 0 && finish < start) travel++;
        }
      }
      return level.goals.entries.fold(travel, (total, goal) {
        final before = goal.key.growingObstacle
            ? goal.value - _stock(goal.key)
            : math.min(progress[goal.key] ?? 0, goal.value);
        final after = math.min(settled.progress[goal.key] ?? 0, goal.value);
        return total + math.max(0, after - before);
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
      if (t.isPhosphorus && t.hits > 1 ||
          t.grain && t.hits > 1 && !_burnsThroughSalt(action.kind) ||
          t.isIron && t.hits > (ironSparks[cell] ?? 1)) {
        continue;
      }
      if (t.hasStuds &&
          (tail?.state ?? this).wallStrengthAt(cell) > action.stoneDamage) {
        continue;
      }
      final key = t.isWildcard && tail == null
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
