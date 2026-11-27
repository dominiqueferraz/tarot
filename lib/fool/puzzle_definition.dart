import 'dart:convert';

import 'stroke.dart';

enum Suit {
  wand('W'),
  cup('C'),
  sword('S'),
  coin('O');

  const Suit(this.symbol);
  final String symbol;

  static Suit read(String symbol) =>
      _named(values, symbol, (suit) => suit.symbol, 'suit');
}

enum PuzzleScene {
  ridge,
  quay,
  mill,
  dock,
  market,
  breadStall,
  sluice,
  lampPath,
  fishingLanding,
  nightFishing,
  brokenRoad,
  drawbridge,
  landingLight,
  acrossTheWeir,
  farBank,
  sharedBerth,
}

enum PuzzleTextKey {
  foolsStep,
  lamplighter,
  highWater,
  mooring,
  ferrymansFare,
  marketDay,
  fairSplit,
  fromBehind,
  keepMeAPartner,
  nightFishing,
  brokenRoad,
  drawbridge,
  landingLight,
  acrossTheWeir,
  farBank,
  sharedBerth,
  quayCord,
  twoPans,
  millBasins,
  acrossTheChannel,
  lampAndLine,
  theCrossing,
  slackWater,
  theTraveller,
  fairFare,
  ferryBell,
  upperBasin,
  nightCord,
  bankPath,
  landingTable,
}

enum TargetKind { marker, lantern, inlet, cord, pan, bell, barrel, skiff }

enum TargetLabel {
  trailMarker(TargetKind.marker),
  quayLamp(TargetKind.lantern),
  millInlet(TargetKind.inlet),
  bowCord(TargetKind.cord),
  sternCord(TargetKind.cord),
  westPan(TargetKind.pan),
  eastPan(TargetKind.pan),
  marketLamp(TargetKind.lantern),
  marketInlet(TargetKind.inlet),
  paymentPan(TargetKind.pan),
  westFloat(TargetKind.inlet),
  eastFloat(TargetKind.inlet),
  westFacingLamp(TargetKind.lantern),
  landingBasin(TargetKind.inlet),
  harbourLamp(TargetKind.lantern),
  mooringCord(TargetKind.cord),
  farBankBell(TargetKind.bell),
  nearBankBell(TargetKind.bell),
  drawbridgeInlet(TargetKind.inlet),
  floatingLantern(TargetKind.lantern),
  weirCord(TargetKind.cord),
  floatingBarrel(TargetKind.barrel),
  landingLamp(TargetKind.lantern),
  skiffFare(TargetKind.skiff),
  passageCord(TargetKind.cord),
  outerTender(TargetKind.skiff),
  innerTender(TargetKind.skiff);

  const TargetLabel(this.defaultKind);

  final TargetKind defaultKind;
}

enum PuzzleDifficulty { normal, hard, superHard }

enum LinkHand { loaned, dealt }

enum GuideCue {
  match,
  square,
  rectangle,
  diamond,
  enclose,
  aim,
  merge,
  exactAim,
  exactSquare,
  wildcard,
  linkSquare,
  linkedAim,
  waterRoute,
  waterEnclose;

  bool get createsLink => this == linkSquare;
  bool get isDiamond => this == diamond;
}

enum HintTail { top, right, bottom, left }

typedef HintPlacement = ({double x, double y, HintTail tail});

class GuideMove {
  const GuideMove(this.cue, this.path, this.hint, this.arrivals);

  final GuideCue cue;
  final List<int> path;
  final HintPlacement hint;
  final List<List<Suit>> arrivals;

  factory GuideMove._read(Map<String, Object?> data, BoardSize size) {
    final cue = _field<String>(data, 'cue');
    final route = _field<String>(data, 'path').trim().split(RegExp(r'\s+'));
    final hint = _field<List<Object?>>(data, 'hint');
    if (route.length < 2 ||
        hint.length != 3 ||
        hint[0] is! num ||
        hint[1] is! num ||
        hint[2] is! String) {
      throw const FormatException(
        'A guide needs a path and a hint [x, y, tail].',
      );
    }
    final x = (hint[0] as num).toDouble();
    final y = (hint[1] as num).toDouble();
    if (x <= 0 || x >= size.columns || y <= 0 || y >= size.rows) {
      throw const FormatException(
        'Guide hint coordinates must be inside the board.',
      );
    }
    return GuideMove(
      _named(GuideCue.values, cue, (value) => value.name, 'guide cue'),
      List.unmodifiable(route.map(size.parseCell)),
      (
        x: x,
        y: y,
        tail: _named(
          HintTail.values,
          hint[2] as String,
          (value) => value.name,
          'hint tail',
        ),
      ),
      _columns(
        _field<List<Object?>>(data, 'arrivals'),
        size.columns,
        allowEmpty: true,
      ),
    );
  }
}

sealed class Refill {
  const Refill();

  factory Refill._read(Map<String, Object?> data, int width) {
    return switch (_field<String>(data, 'type')) {
      'ribbons' => RibbonRefill(
        _columns(_field<List<Object?>>(data, 'columns'), width),
      ),
      'guided' => GuidedRefill(
        _field<int>(data, 'seed'),
        List.unmodifiable([
          for (final entry in _field<Map<String, Object?>>(
            data,
            'weights',
          ).entries)
            ...List<Suit>.filled(
              _boundedInt(entry.value, 1, 32, 'suit weight'),
              Suit.read(entry.key),
            ),
        ]),
      ),
      final type => throw FormatException('Unknown refill type: $type.'),
    };
  }
}

class RibbonRefill extends Refill {
  const RibbonRefill(this.columns);
  final List<List<Suit>> columns;
}

class GuidedRefill extends Refill {
  GuidedRefill(this.seed, this.supply) {
    if (supply.isEmpty) {
      throw const FormatException('Guided refill needs suit weights.');
    }
  }
  final int seed;
  final List<Suit> supply;
}

class PuzzleRules {
  PuzzleRules._read(Map<String, Object?> data)
    : shapeProgress = _boundedInt(
        data['shapeProgress'],
        1,
        99,
        'shapeProgress',
      ),
      cornerProgressPerPiece = _boundedInt(
        data['cornerProgressPerPiece'],
        1,
        99,
        'cornerProgressPerPiece',
      ),
      refillSamples = _boundedInt(
        data['refillSamples'],
        1,
        32,
        'refillSamples',
      ),
      refillLowerRow = _boundedInt(
        data['refillLowerRow'],
        1,
        _refillReferenceRows,
        'refillLowerRow',
      ),
      refillLowerPairWeight = _boundedInt(
        data['refillLowerPairWeight'],
        0,
        99,
        'refillLowerPairWeight',
      ),
      refillOtherPairWeight = _boundedInt(
        data['refillOtherPairWeight'],
        0,
        99,
        'refillOtherPairWeight',
      ),
      refillAimWeight = _boundedInt(
        data['refillAimWeight'],
        0,
        99,
        'refillAimWeight',
      );

  final int shapeProgress;
  final int cornerProgressPerPiece;
  final int refillSamples;
  final int refillLowerRow;
  final int refillLowerPairWeight;
  final int refillOtherPairWeight;
  final int refillAimWeight;

  static const _refillReferenceRows = 6;

  int firstLowerRow(BoardSize size) =>
      (refillLowerRow - 1) * size.rows ~/ _refillReferenceRows;
}

class PuzzleTarget {
  const PuzzleTarget(
    this.suit,
    this.quota,
    this.fading,
    this.label,
    this.kind, {
    this.aimDirection,
    this.requirements = const {},
  });

  final Suit suit;
  final int quota;
  final int fading;
  final TargetLabel label;
  final TargetKind kind;
  final BoardDirection? aimDirection;
  final Map<Suit, int> requirements;
  bool get isExact => requirements.isNotEmpty;
  int get rank => requirements.values.singleOrNull ?? 1;

  bool acceptsCard(Suit cardSuit, int cardRank) =>
      suit == cardSuit && rank == cardRank;

  Iterable<Suit> get scoringSuits => isExact ? requirements.keys : [suit];
}

sealed class MovingMarker {
  const MovingMarker(this.start);

  final int start;
}

final class MarkerDrift extends MovingMarker {
  const MarkerDrift._(super.start, this.shelter, this.eddy, this.seed);

  final int shelter;
  final int eddy;
  final int seed;

  factory MarkerDrift._read(
    Map<String, Object?> data,
    BoardSize size,
    List<String> symbols,
    Map<int, PuzzleTarget> targets,
  ) {
    final start = size.parseCell(_field<String>(data, 'start'));
    final shelter = size.parseCell(_field<String>(data, 'shelter'));
    final eddy = size.parseCell(_field<String>(data, 'eddy'));
    final target = targets[start];
    if (targets.length != 1 ||
        target == null ||
        target.fading != 0 ||
        shelter == eddy ||
        !Suit.values.any((suit) => suit.symbol == symbols[shelter]) ||
        !Suit.values.any((suit) => suit.symbol == symbols[eddy]) ||
        !size.neighbours(start).contains(shelter) ||
        !size.neighbours(shelter).contains(eddy)) {
      throw const FormatException('A drift needs three connected berths.');
    }
    return MarkerDrift._(start, shelter, eddy, _field<int>(data, 'seed'));
  }
}

final class MarkerCircuit extends MovingMarker {
  const MarkerCircuit._(super.start, this.gate, this.cells);

  final int? gate;
  final List<int> cells;

  factory MarkerCircuit._read(
    Map<String, Object?> data,
    BoardSize size,
    List<String> symbols,
    Map<int, PuzzleTarget> targets,
  ) {
    final cells = _field<String>(
      data,
      'cells',
    ).trim().split(RegExp(r'\s+')).map(size.parseCell).toList();
    final start = cells.first;
    final gate = data.containsKey('gate')
        ? size.parseCell(_field<String>(data, 'gate'))
        : null;
    final prerequisite = targets[gate];
    final marker = targets[start];
    if (marker == null ||
        marker.fading != 0 ||
        (gate != null && (prerequisite == null || prerequisite.fading != 0)) ||
        gate == start ||
        cells.length < 2 ||
        cells.toSet().length != cells.length ||
        cells
            .skip(1)
            .any(
              (cell) =>
                  symbols[cell] != 'L' &&
                  !Suit.values.any((suit) => suit.symbol == symbols[cell]),
            )) {
      throw const FormatException(
        'A circuit needs a target and a closed route or a pair of berths.',
      );
    }
    for (var i = 0; i < cells.length; i++) {
      if (!size.neighbours(cells[i]).contains(cells[(i + 1) % cells.length])) {
        throw const FormatException(
          'Each circuit step must reach an adjacent cell.',
        );
      }
    }
    return MarkerCircuit._(start, gate, List.unmodifiable(cells));
  }
}

class PuzzleDefinition {
  const PuzzleDefinition._({
    required this.id,
    required this.scene,
    required this.textKey,
    required this.size,
    required this.opening,
    required this.openingValues,
    required this.targets,
    required this.masked,
    required this.rocks,
    required this.movingMarkers,
    required this.fillTogether,
    required this.scoringSuits,
    required this.limit,
    required this.difficulty,
    required this.par,
    required this.refill,
    required this.guide,
    required this.linkHand,
    required this.allowsDiamonds,
    required this.allowsMixedSquares,
    required this.rules,
  });

  final String id;
  final PuzzleScene scene;
  final PuzzleTextKey textKey;
  final BoardSize size;
  final List<Suit?> opening;
  final Map<int, int> openingValues;
  final Map<int, PuzzleTarget> targets;
  final Set<int> masked;
  final Set<int> rocks;
  final Map<int, MovingMarker> movingMarkers;
  final bool fillTogether;
  final Set<Suit> scoringSuits;
  final int limit;
  final PuzzleDifficulty difficulty;
  final int par;
  final Refill refill;
  final List<GuideMove> guide;
  final LinkHand? linkHand;
  final bool allowsDiamonds;
  final bool allowsMixedSquares;
  final PuzzleRules rules;

  bool get groupsTraces => targets.values.any((target) => target.isExact);

  bool hasFixedTarget(int cell) =>
      targets.containsKey(cell) && !movingMarkers.containsKey(cell);

  bool holdsPiece(int cell, Set<int> occupied) =>
      !masked.contains(cell) &&
      !occupied.contains(cell) &&
      !hasFixedTarget(cell);

  bool isWaterGap(int cell) => masked.contains(cell) && !rocks.contains(cell);

  factory PuzzleDefinition._read(
    Map<String, Object?> data,
    PuzzleRules rules, {
    required bool allowsDiamonds,
    required bool allowsMixedSquares,
  }) {
    final id = _field<String>(data, 'id');
    final scene = _field<String>(data, 'scene');
    final difficulty = data.containsKey('difficulty')
        ? _field<String>(data, 'difficulty')
        : 'normal';
    final rows = _boardRows(_field<List<Object?>>(data, 'board'));
    final size = BoardSize(rows.first.length, rows.length);
    final symbols = rows.join().split('');
    final entries = data.containsKey('targets')
        ? _field<List<Object?>>(
            data,
            'targets',
          ).map((value) => _object(value, 'target'))
        : [_field<Map<String, Object?>>(data, 'target')];
    final targets = <int, PuzzleTarget>{};
    for (final entry in entries) {
      final cell = size.parseCell(_field<String>(entry, 'cell'));
      if (symbols[cell] != 'L' || targets.containsKey(cell)) {
        throw const FormatException('Each L needs exactly one target.');
      }
      final label = _named(
        TargetLabel.values,
        _field<String>(entry, 'label'),
        (value) => value.name,
        'target label',
      );
      final requirements = <Suit, int>{};
      if (entry.containsKey('requirements')) {
        final requiredValues = _field<Map<String, Object?>>(
          entry,
          'requirements',
        );
        if (requiredValues.length != 1 ||
            entry.containsKey('suit') ||
            entry.containsKey('light') ||
            entry.containsKey('fade')) {
          throw const FormatException(
            'A ranked target needs one suit and rank and cannot fade.',
          );
        }
        final requirement = requiredValues.entries.single;
        requirements[Suit.read(requirement.key)] = _boundedInt(
          requirement.value,
          1,
          5,
          'target requirement',
        );
      }
      targets[cell] = PuzzleTarget(
        requirements.keys.firstOrNull ??
            Suit.read(_field<String>(entry, 'suit')),
        _boundedInt(
          entry['quota'] ?? entry['light'] ?? (requirements.isEmpty ? null : 1),
          1,
          999,
          'target.quota',
        ),
        _boundedInt(entry['fade'] ?? 0, 0, 999, 'target.fade'),
        label,
        entry.containsKey('kind')
            ? _named(
                TargetKind.values,
                _field<String>(entry, 'kind'),
                (value) => value.name,
                'target kind',
              )
            : label.defaultKind,
        aimDirection: entry.containsKey('aimDirection')
            ? _named<BoardDirection>(
                BoardDirection.values,
                _field<String>(entry, 'aimDirection'),
                (value) => value.name,
                'target aim direction',
              )
            : null,
        requirements: Map.unmodifiable(requirements),
      );
    }
    if (targets.isEmpty ||
        symbols.where((value) => value == 'L').length != targets.length) {
      throw const FormatException(
        'The board needs at least one target and one L per target.',
      );
    }
    final fillTogether =
        data.containsKey('fillTogether') && _field<bool>(data, 'fillTogether');
    if (fillTogether &&
        (targets.length != 2 ||
            targets.values.any((target) => target.isExact))) {
      throw const FormatException(
        'Filling together requires two quota targets.',
      );
    }
    final masked = {
      for (var cell = 0; cell < symbols.length; cell++)
        if (symbols[cell] == '.' || symbols[cell] == '#') cell,
    };
    final openingValues = <int, int>{};
    if (data.containsKey('openingValues')) {
      for (final entry in _field<Map<String, Object?>>(
        data,
        'openingValues',
      ).entries) {
        final cell = size.parseCell(entry.key);
        if (masked.contains(cell) || targets.containsKey(cell)) {
          throw const FormatException('An opening value needs a piece.');
        }
        openingValues[cell] = _boundedInt(entry.value, 2, 5, 'opening value');
      }
    }
    final moveLimit = _boundedInt(data['moves'], 1, 999, 'moves');
    final guide = data['guide'] == null
        ? const <GuideMove>[]
        : List<GuideMove>.unmodifiable(
            _field<List<Object?>>(
              data,
              'guide',
            ).map((move) => GuideMove._read(_object(move, 'guide move'), size)),
          );
    if (guide.length >= moveLimit) {
      throw const FormatException('The guide must leave free-play moves.');
    }
    final linkHand = data['link'] == null
        ? null
        : _named(
            LinkHand.values,
            _field<String>(data, 'link'),
            (hand) => hand.name,
            'Link hand',
          );
    if (linkHand == null &&
        guide.any(
          (move) => move.cue.createsLink || move.cue == GuideCue.linkedAim,
        )) {
      throw const FormatException('A Link guide needs the Fool in hand.');
    }
    if (!allowsDiamonds && guide.any((move) => move.cue.isDiamond)) {
      throw const FormatException('A diamond guide needs diamonds enabled.');
    }
    final drift = data['markerDrift'];
    final circuit = data['markerCircuit'];
    final circuits = data['markerCircuits'];
    if ([drift, circuit, circuits].whereType<Object>().length > 1) {
      throw const FormatException('Use one moving-marker route format.');
    }
    final markers = [
      if (drift != null)
        MarkerDrift._read(
          _object(drift, 'marker drift'),
          size,
          symbols,
          targets,
        ),
      for (final route
          in circuit != null
              ? [circuit]
              : circuits == null
              ? const []
              : _field<List<Object?>>(data, 'markerCircuits'))
        MarkerCircuit._read(
          _object(route, 'marker circuit'),
          size,
          symbols,
          targets,
        ),
    ];
    final movingMarkers = {for (final marker in markers) marker.start: marker};
    if (movingMarkers.length != markers.length ||
        movingMarkers.keys.any((start) => targets[start]!.isExact) ||
        (markers.isNotEmpty && guide.isNotEmpty) ||
        markers.whereType<MarkerCircuit>().any(
          (marker) =>
              movingMarkers.containsKey(marker.gate) ||
              marker.cells.any(
                (cell) =>
                    targets.containsKey(cell) &&
                    !movingMarkers.containsKey(cell),
              ),
        )) {
      throw const FormatException(
        'Moving markers need separate starts, fixed gates and free play.',
      );
    }
    return PuzzleDefinition._(
      id: id,
      scene: _named(PuzzleScene.values, scene, (value) => value.name, 'scene'),
      textKey: _named(
        PuzzleTextKey.values,
        _field<String>(data, 'textKey'),
        (value) => value.name,
        'puzzle text key',
      ),
      size: size,
      opening: List<Suit?>.unmodifiable([
        for (final symbol in symbols)
          switch (symbol) {
            'L' || '.' || '#' => null,
            _ => Suit.read(symbol),
          },
      ]),
      openingValues: Map.unmodifiable(openingValues),
      targets: Map.unmodifiable(targets),
      masked: Set.unmodifiable(masked),
      rocks: Set.unmodifiable(masked.where((cell) => symbols[cell] == '#')),
      movingMarkers: Map.unmodifiable(movingMarkers),
      fillTogether: fillTogether,
      scoringSuits: Set.unmodifiable(
        targets.values.expand((target) => target.scoringSuits),
      ),
      limit: moveLimit,
      difficulty: _named(
        PuzzleDifficulty.values,
        difficulty,
        (value) => value.name,
        'difficulty',
      ),
      par: _boundedInt(data['par'], 1, moveLimit, 'par'),
      refill: Refill._read(
        _field<Map<String, Object?>>(data, 'refill'),
        size.columns,
      ),
      guide: guide,
      linkHand: linkHand,
      allowsDiamonds: allowsDiamonds,
      allowsMixedSquares: allowsMixedSquares,
      rules: rules,
    );
  }
}

List<String> _boardRows(List<Object?> rows) {
  final first = rows.firstOrNull;
  if (first is! String ||
      first.isEmpty ||
      rows.any((row) => row is! String || row.length != first.length)) {
    throw const FormatException(
      'The board needs nonempty rows of equal width.',
    );
  }
  return rows.cast<String>();
}

class PuzzleCatalog {
  const PuzzleCatalog._(this.puzzles);

  static const assetPath = 'assets/puzzles/fool.json';
  static const _clearedPrefix = 'cleared:';
  final List<PuzzleDefinition> puzzles;

  factory PuzzleCatalog.parse(String source) {
    final data = _object(jsonDecode(source), 'catalog');
    if (data['version'] != 2) {
      throw const FormatException('Unknown puzzle format version.');
    }
    final rules = PuzzleRules._read(
      _field<Map<String, Object?>>(data, 'rules'),
    );
    final puzzles = <PuzzleDefinition>[];
    final ids = <String>{};
    final diamondFrom = data['diamondFrom'] == null
        ? null
        : _field<String>(data, 'diamondFrom');
    final mixedSquaresFrom = data['mixedSquaresFrom'] == null
        ? null
        : _field<String>(data, 'mixedSquaresFrom');
    var allowsDiamonds = false;
    var allowsMixedSquares = false;
    for (final entry in _field<List<Object?>>(data, 'puzzles')) {
      final definition = _object(entry, 'puzzle');
      try {
        allowsDiamonds = allowsDiamonds || definition['id'] == diamondFrom;
        allowsMixedSquares =
            allowsMixedSquares || definition['id'] == mixedSquaresFrom;
        final puzzle = PuzzleDefinition._read(
          definition,
          rules,
          allowsDiamonds: allowsDiamonds,
          allowsMixedSquares: allowsMixedSquares,
        );
        if (puzzle.id.isEmpty || !ids.add(puzzle.id)) {
          throw const FormatException(
            'Puzzle IDs must be unique and nonempty.',
          );
        }
        puzzles.add(puzzle);
      } on FormatException catch (error) {
        throw FormatException('Puzzle ${definition['id']}: ${error.message}');
      }
    }
    if (diamondFrom != null && !allowsDiamonds) {
      throw const FormatException('The first diamond puzzle is missing.');
    }
    if (mixedSquaresFrom != null && !allowsMixedSquares) {
      throw const FormatException('The first mixed-square puzzle is missing.');
    }
    if (puzzles.isEmpty) {
      throw const FormatException('The catalog needs a puzzle.');
    }
    return PuzzleCatalog._(List.unmodifiable(puzzles));
  }

  PuzzleDefinition? next(PuzzleDefinition puzzle) {
    final index = puzzles.indexOf(puzzle);
    return index >= 0 && index + 1 < puzzles.length ? puzzles[index + 1] : null;
  }

  String progressAfter(PuzzleDefinition puzzle) =>
      next(puzzle)?.id ?? '$_clearedPrefix${puzzle.id}';

  int unlockedIndex(String? progress) {
    final cleared = progress?.startsWith(_clearedPrefix) ?? false;
    final id = cleared ? progress!.substring(_clearedPrefix.length) : progress;
    final index = puzzles.indexWhere((puzzle) => puzzle.id == id);
    return index < 0 ? 0 : index + (cleared ? 1 : 0);
  }
}

List<List<Suit>> _columns(
  List<Object?> values,
  int width, {
  bool allowEmpty = false,
}) {
  if (values.length != width ||
      values.any(
        (value) => value is! String || (!allowEmpty && value.isEmpty),
      )) {
    throw FormatException('Supply must list $width column strings.');
  }
  return List.unmodifiable([
    for (final column in values.cast<String>())
      List<Suit>.unmodifiable(column.split('').map(Suit.read)),
  ]);
}

T _field<T>(Map<String, Object?> data, String key) {
  final value = data[key];
  if (value is! T) throw FormatException('Missing or invalid $key.');
  return value;
}

Map<String, Object?> _object(Object? value, String label) {
  if (value is! Map<String, Object?>) {
    throw FormatException('Expected a $label object.');
  }
  return value;
}

int _boundedInt(Object? value, int min, int max, String label) {
  if (value is! int || value < min || value > max) {
    throw FormatException('$label must be an integer between $min and $max.');
  }
  return value;
}

T _named<T>(
  Iterable<T> choices,
  String name,
  String Function(T) nameOf,
  String label,
) => choices.firstWhere(
  (choice) => nameOf(choice) == name,
  orElse: () => throw FormatException('Unknown $label: $name.'),
);
