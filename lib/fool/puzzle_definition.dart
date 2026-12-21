import 'dart:convert';

import 'stroke.dart';
import 'element_level.dart';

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

typedef Piece = ({Suit suit, int rank});

enum BoardPower { fool, cane }

enum RefillShape { square, diamond }

enum PuzzleScene {
  ferrymansFare,
  quayAtDusk,
  brokenJetty,
  theCrossing,
  ferryBell,
  nightCord,
  lampAndLine,
  landingTable,
  twoPans,
  millBasins,
  travellerBerth,
  bankPath,
  acrossTheChannel,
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
  winter025,
  winter026,
  winter027,
  winter028,
  winter029,
  winter030,
  winter031,
  winter032,
  winter033,
  winter034,
  winter035,
  winter036,
  winter037,
  winter038,
  winter039,
  winter040,
  winter041,
  winter042,
  winter043,
  winter044,
  winter045,
  winter046,
  winter047,
  winter048,
  winter049,
  winter050,
  archive051,
  archive052,
  archive053,
  archive054,
  archive055,
  archive056,
  archive057,
  archive058,
  archive059,
  archive060,
  archive061,
  archive062,
  archive063,
  archive064,
  archive065,
  archive066,
  archive067,
  archive068,
  archive069,
  archive070,
  archive071,
  archive072,
  archive073,
  archive074,
  archive075,
  orchard076,
  orchard077,
  orchard078,
  orchard079,
  orchard080,
  orchard081,
  orchard082,
  orchard083,
  orchard084,
  orchard085,
  orchard086,
  orchard087,
  orchard088,
  orchard089,
  orchard090,
  orchard091,
  orchard092,
  orchard093,
  orchard094,
  orchard095,
  orchard096,
  orchard097,
  orchard098,
  orchard099,
  orchard100,
  bridge101,
  bridge102,
  bridge103,
  bridge104,
  bridge105,
  bridge106,
  bridge107,
  bridge108,
  bridge109,
  bridge110,
  bridge111,
  bridge112,
  bridge113,
  bridge114,
  bridge115,
  bridge116,
  bridge117,
  bridge118,
  bridge119,
  bridge120,
  foundry121,
  foundry122,
  foundry123,
  foundry124,
  foundry125,
  foundry126,
  foundry127,
  foundry128,
  foundry129,
  foundry130,
  foundry131,
  foundry132,
  foundry133,
  foundry134,
  foundry135,
  foundry136,
  foundry137,
  foundry138,
  foundry139,
  foundry140,
  lovers141,
  lovers142,
  lovers143,
  lovers144,
  lovers145,
  lovers146,
  lovers147,
  lovers148,
  lovers149,
  lovers150,
  lovers151,
  lovers152,
  lovers153,
  lovers154,
  lovers155,
  lovers156,
  lovers157,
  lovers158,
  lovers159,
  lovers160;

  bool get isArchive => index >= archive051.index && index <= archive075.index;
  bool get isOrchard => index >= orchard076.index && index <= orchard100.index;

  bool get isBridge => index >= bridge101.index && index <= bridge120.index;

  bool get isLovers => index >= lovers141.index && index <= lovers160.index;
  bool get isFoundry => index >= foundry121.index && index <= foundry140.index;
  bool get hasLandscapePainting =>
      isLovers || isFoundry || isArchive || isOrchard || isBridge;

  bool get isWinter => index >= winter025.index && index <= winter050.index;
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
  quayAtDusk,
  brokenJetty,
  gatedCrossing,
  firstEmber,
  powderFold,
  fourMeasures,
  painterBasin,
  twoClocks,
  quietBench,
  stoneMortar,
  stoneSill,
  pigmentPress,
  inkChannels,
  heavyPress,
  sulfurLine,
  pastTheBend,
  dryChannel,
  secondProof,
  crossGrain,
  looseType,
  backRoom,
  theSill,
  visitor,
  tray,
  printerLamp,
  oneWayIn,
  twoDoors,
  printersError,
  signPainter,
  archive051,
  archive052,
  archive053,
  archive054,
  archive055,
  archive056,
  archive057,
  archive058,
  archive059,
  archive060,
  archive061,
  archive062,
  archive063,
  archive064,
  archive065,
  archive066,
  archive067,
  archive068,
  archive069,
  archive070,
  archive071,
  archive072,
  archive073,
  archive074,
  archive075,
  orchard076,
  orchard077,
  orchard078,
  orchard079,
  orchard080,
  orchard081,
  orchard082,
  orchard083,
  orchard084,
  orchard085,
  orchard086,
  orchard087,
  orchard088,
  orchard089,
  orchard090,
  orchard091,
  orchard092,
  orchard093,
  orchard094,
  orchard095,
  orchard096,
  orchard097,
  orchard098,
  orchard099,
  orchard100,
  bridge101,
  bridge102,
  bridge103,
  bridge104,
  bridge105,
  bridge106,
  bridge107,
  bridge108,
  bridge109,
  bridge110,
  bridge111,
  bridge112,
  bridge113,
  bridge114,
  bridge115,
  bridge116,
  bridge117,
  bridge118,
  bridge119,
  bridge120,
  foundry121,
  foundry122,
  foundry123,
  foundry124,
  foundry125,
  foundry126,
  foundry127,
  foundry128,
  foundry129,
  foundry130,
  foundry131,
  foundry132,
  foundry133,
  foundry134,
  foundry135,
  foundry136,
  foundry137,
  foundry138,
  foundry139,
  foundry140,
  lovers141,
  lovers142,
  lovers143,
  lovers144,
  lovers145,
  lovers146,
  lovers147,
  lovers148,
  lovers149,
  lovers150,
  lovers151,
  lovers152,
  lovers153,
  lovers154,
  lovers155,
  lovers156,
  lovers157,
  lovers158,
  lovers159,
  lovers160,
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
  suitAim,
  exactSquare,
  wildcard,
  rankCorners,
  jump,
  pivot,
  power,
  linkSquare,
  linkedAim,
  waterRoute,
  waterEnclose,
  fool,
  cane,
  moving;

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
  final List<List<Piece>> arrivals;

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
  const Refill(this.seed);

  final int seed;

  factory Refill._read(Map<String, Object?> data, int width) {
    return switch (_field<String>(data, 'type')) {
      'ribbons' => RibbonRefill(
        _columns(_field<List<Object?>>(data, 'columns'), width),
        seed: data['seed'] == null ? 0 : _field<int>(data, 'seed'),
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
        ranks: data['ranks'] == null
            ? null
            : List.unmodifiable([
                for (final entry in _field<Map<String, Object?>>(
                  data,
                  'ranks',
                ).entries)
                  ...List<int>.filled(
                    _boundedInt(entry.value, 1, 32, 'rank weight'),
                    _boundedInt(int.tryParse(entry.key), 1, 5, 'rank'),
                  ),
              ]),
        diamonds: data['diamonds'] == null
            ? null
            : _boundedInt(data['diamonds'], 0, 99, 'diamonds'),
        shapePractice: data['shapePractice'] == null
            ? null
            : _named<RefillShape>(
                RefillShape.values,
                _field<String>(data, 'shapePractice'),
                (shape) => shape.name,
                'refill practice shape',
              ),
      ),
      final type => throw FormatException('Unknown refill type: $type.'),
    };
  }
}

class RibbonRefill extends Refill {
  const RibbonRefill(this.columns, {int seed = 0}) : super(seed);
  final List<List<Piece>> columns;
}

class GuidedRefill extends Refill {
  GuidedRefill(
    super.seed,
    this.supply, {
    this.ranks,
    this.diamonds,
    this.shapePractice,
  }) {
    if (supply.isEmpty) {
      throw const FormatException('Guided refill needs suit weights.');
    }
  }
  final List<Suit> supply;
  final List<int>? ranks;
  final int? diamonds;
  final RefillShape? shapePractice;
}

class PuzzleRules {
  PuzzleRules._read(Map<String, Object?> data)
    : stockRefill = data['stockRefill'] == null
          ? false
          : _field<bool>(data, 'stockRefill'),
      shapeProgress = _boundedInt(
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

  final bool stockRefill;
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
    this.requestSuits = const [],
  });

  final Suit suit;
  final int quota;
  final int fading;
  final TargetLabel label;
  final TargetKind kind;
  final BoardDirection? aimDirection;
  final Map<Suit, int> requirements;
  final List<Suit> requestSuits;

  bool get switchesSuit => requestSuits.isNotEmpty;

  Suit? suitAt(int progress) => switchesSuit
      ? (progress < requestSuits.length ? requestSuits[progress] : null)
      : suit;

  bool get isExact => requirements.isNotEmpty;
  int get rank => requirements.values.singleOrNull ?? 1;

  bool acceptsCard(Suit cardSuit, int cardRank) =>
      suit == cardSuit && rank == cardRank;

  Iterable<Suit> get scoringSuits => switchesSuit ? requestSuits : [suit];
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
    final onWater = marker?.kind == TargetKind.skiff;
    if (marker == null ||
        marker.fading != 0 ||
        (gate != null && (prerequisite == null || prerequisite.fading != 0)) ||
        gate == start ||
        cells.length < 2 ||
        cells.toSet().length != cells.length ||
        (onWater
            ? cells.any((cell) => symbols[cell] != '.')
            : cells
                  .skip(1)
                  .any(
                    (cell) =>
                        symbols[cell] != 'L' &&
                        !Suit.values.any(
                          (suit) => suit.symbol == symbols[cell],
                        ),
                  ))) {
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
    this.elements,
    required this.id,
    required this.scene,
    required this.textKey,
    required this.size,
    required this.opening,
    required this.openingValues,
    required this.openingPowers,
    required this.targets,
    required this.masked,
    required this.rocks,
    required this.movingMarkers,
    required this.fillTogether,
    required this.scoringSuits,
    required this.limit,
    required this.difficulty,
    required this.par,
    required this.twoStarMoves,
    required this.refill,
    required this.guide,
    required this.linkHand,
    required this.allowsDiamonds,
    required this.allowsMixedSquares,
    required this.rules,
    required this.rankLimit,
    required this.markerPowers,
    required this.pivots,
  });

  final String id;
  final PuzzleScene scene;
  final PuzzleTextKey textKey;
  final BoardSize size;
  final List<Suit?> opening;
  final Map<int, int> openingValues;
  final Map<int, BoardPower> openingPowers;
  final Map<int, PuzzleTarget> targets;
  final Set<int> masked;
  final Set<int> rocks;
  final Map<int, MovingMarker> movingMarkers;
  final bool fillTogether;
  final Set<Suit> scoringSuits;
  final int limit;
  final PuzzleDifficulty difficulty;
  final int par;
  final int twoStarMoves;
  final Refill refill;
  final List<GuideMove> guide;
  final LinkHand? linkHand;
  final bool allowsDiamonds;
  final bool allowsMixedSquares;
  final PuzzleRules rules;
  final int? rankLimit;
  final bool markerPowers;
  final bool pivots;

  final ElementLevel? elements;

  int get compulsoryMoves =>
      elements?.optionalGuide == false ? elements!.guide.length : 0;

  ElementTile? get chapterArcana => switch (int.tryParse(id) ?? 0) {
    >= 1 && <= 24 => ElementTile.fool,
    >= 25 && <= 50 => ElementTile.magician,
    >= 51 && <= 75 => ElementTile.popessRow,
    >= 76 && <= 100 => ElementTile.empress,
    >= 101 && <= 120 => ElementTile.emperor,
    >= 121 && <= 140 => ElementTile.pope,
    >= 141 && <= 160 => ElementTile.lovers,
    _ => null,
  };

  bool get awardsPopess => elements != null && id == "066";
  bool get awardsLovers => elements != null && id == "151";
  bool get awardsPope => elements != null && id == "131";
  bool get awardsEmperor => elements != null && id == "111";
  bool get awardsEmpress => elements != null && id == "091";
  bool get awardsMagician => elements != null && id == "046";

  bool get awardsFool =>
      (elements != null && id == "021") ||
      guide.any((move) => move.cue == GuideCue.fool);

  bool get showsRanks => rankLimit != null || groupsTraces;

  bool requestsCard(PuzzleTarget target) =>
      rankLimit == null ? groupsTraces : target.switchesSuit;

  bool get groupsTraces => targets.values.any((target) => target.isExact);

  bool hasFixedTarget(int cell) =>
      targets.containsKey(cell) && !movingMarkers.containsKey(cell);

  bool holdsPiece(int cell, Set<int> occupied) =>
      !masked.contains(cell) &&
      !occupied.contains(cell) &&
      !hasFixedTarget(cell);

  bool isWaterGap(int cell) => masked.contains(cell) && !rocks.contains(cell);

  static Map<int, int> _openingValues(
    Map<String, Object?> data,
    BoardSize size,
    int limit,
  ) {
    if (!data.containsKey('openingValues')) return {};
    return {
      for (final entry in _field<Map<String, Object?>>(
        data,
        'openingValues',
      ).entries)
        size.parseCell(entry.key): _boundedInt(
          entry.value,
          2,
          limit,
          'opening value',
        ),
    };
  }

  factory PuzzleDefinition._read(
    Map<String, Object?> data,
    PuzzleRules rules, {
    required bool allowsDiamonds,
    required bool allowsMixedSquares,
    required int? rankLimit,
  }) {
    final id = _field<String>(data, 'id');
    final scene = _field<String>(data, 'scene');
    final difficulty = data.containsKey('difficulty')
        ? _field<String>(data, 'difficulty')
        : 'normal';
    final rawRows = _field<List<Object?>>(data, 'board');
    final stonePattern = RegExp(r'#[0-9]+');
    final elementBoard = data.containsKey('goals');
    final rows = _boardRows(
      elementBoard
          ? [
              for (final row in rawRows)
                row is String ? row.replaceAll(stonePattern, '#') : row,
            ]
          : rawRows,
    );
    final size = BoardSize(rows.first.length, rows.length);
    final symbols = rows.join().split('');
    if (data.containsKey('goals')) {
      final tiles = symbols.map(ElementTile.read).toList();
      final values = _openingValues(data, size, _field<int>(data, 'maxRank'));
      for (final entry in values.entries) {
        final tile = tiles[entry.key];
        if (!tile.pip) {
          throw const FormatException('A formed card needs a suit.');
        }
        tiles[entry.key] = tile.filledCard(entry.value);
      }
      final stones = <int, int>{};
      final token = RegExp(r'#[0-9]*|.');
      for (final (y, row) in rawRows.cast<String>().indexed) {
        for (final (x, match) in token.allMatches(row).indexed) {
          final value = match[0]!;
          if (!value.startsWith('#')) continue;
          final strength = int.tryParse(value.substring(1));
          if (strength == null || strength <= 0) {
            throw const FormatException(
              'A wall needs a positive starting strength.',
            );
          }
          stones[size.cellAt(x, y)!] = strength;
        }
      }
      final level = ElementLevel(data, size, tiles, Map.unmodifiable(stones));
      final limit = _boundedInt(data['moves'], 1, 99, 'moves');
      return PuzzleDefinition._(
        elements: level,
        id: id,
        size: size,
        limit: limit,
        scene: PuzzleScene.values.byName(scene),
        textKey: PuzzleTextKey.values.byName(_field<String>(data, 'textKey')),
        difficulty: PuzzleDifficulty.values.byName(difficulty),
        par: limit * 2 ~/ 3,
        twoStarMoves: limit * 4 ~/ 5,
        opening: List.unmodifiable(
          level.opening.map(
            (t) => t.pip || t.cardSuit != null
                ? Suit.read((t.cardSuit ?? t).symbol)
                : null,
          ),
        ),
        masked: Set.unmodifiable(
          level.opening.indexed
              .where((e) => e.$2 == ElementTile.water)
              .map((e) => e.$1),
        ),
        scoringSuits: Set.unmodifiable(
          level.goals.keys.where((t) => t.pip).map((t) => Suit.read(t.symbol)),
        ),
        openingValues: Map.unmodifiable(values),
        openingPowers: const {},
        targets: const {},
        rocks: const {},
        movingMarkers: const {},
        fillTogether: false,
        refill: RibbonRefill(const [], seed: level.seed),
        guide: const [],
        linkHand: null,
        allowsDiamonds: allowsDiamonds,
        allowsMixedSquares: false,
        rules: rules,
        rankLimit: null,
        markerPowers: false,
        pivots: false,
      );
    }
    final entries = data.containsKey('targets')
        ? _field<List<Object?>>(
            data,
            'targets',
          ).map((value) => _object(value, 'target'))
        : [_field<Map<String, Object?>>(data, 'target')];
    final targets = <int, PuzzleTarget>{};
    for (final entry in entries) {
      final cell = size.parseCell(_field<String>(entry, 'cell'));
      final label = _named(
        TargetLabel.values,
        _field<String>(entry, 'label'),
        (value) => value.name,
        'target label',
      );
      final kind = entry.containsKey('kind')
          ? _named(
              TargetKind.values,
              _field<String>(entry, 'kind'),
              (value) => value.name,
              'target kind',
            )
          : label.defaultKind;
      if (symbols[cell] != (kind == TargetKind.skiff ? '.' : 'L') ||
          targets.containsKey(cell)) {
        throw const FormatException('Targets need distinct placements.');
      }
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
          rankLimit ?? 5,
          'target requirement',
        );
      }
      final requests = entry.containsKey('requests')
          ? _field<String>(
              entry,
              'requests',
            ).trim().split(RegExp(r'\s+')).map(Suit.read).toList()
          : const <Suit>[];
      if (rankLimit == null
          ? requests.isNotEmpty
          : requirements.isNotEmpty ||
                requests.isNotEmpty &&
                    ['suit', 'quota', 'light'].any(entry.containsKey)) {
        throw const FormatException(
          'A ranked target needs pips or suit requests.',
        );
      }
      if (requests.indexed
          .skip(1)
          .any((request) => request.$2 == requests[request.$1 - 1])) {
        throw const FormatException('Consecutive requests must switch suits.');
      }
      targets[cell] = PuzzleTarget(
        requests.firstOrNull ??
            requirements.keys.firstOrNull ??
            Suit.read(_field<String>(entry, 'suit')),
        _boundedInt(
          requests.isNotEmpty
              ? requests.length
              : entry['quota'] ??
                    entry['light'] ??
                    (requirements.isEmpty ? null : 1),
          1,
          999,
          'target.quota',
        ),
        _boundedInt(entry['fade'] ?? 0, 0, 999, 'target.fade'),
        label,
        kind,
        aimDirection: entry.containsKey('aimDirection')
            ? _named<BoardDirection>(
                BoardDirection.values,
                _field<String>(entry, 'aimDirection'),
                (value) => value.name,
                'target aim direction',
              )
            : null,
        requirements: Map.unmodifiable(requirements),
        requestSuits: List.unmodifiable(requests),
      );
    }
    if (targets.isEmpty ||
        symbols.indexed.any(
          (entry) => entry.$2 == 'L' && !targets.containsKey(entry.$1),
        )) {
      throw const FormatException('The board needs a target for each L.');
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
    final openingPowers = {
      for (final (cell, symbol) in symbols.indexed)
        if (symbol == 'F') cell: BoardPower.fool,
    };
    if (openingPowers.isNotEmpty && rankLimit == null) {
      throw const FormatException('The Fool needs a ranked board.');
    }
    final openingValues = _openingValues(data, size, rankLimit ?? 5);
    if (openingValues.keys.any(
      (cell) =>
          masked.contains(cell) ||
          targets.containsKey(cell) ||
          openingPowers.containsKey(cell),
    )) {
      throw const FormatException('An opening value needs a piece.');
    }
    if (data['ranks'] case final List<Object?> ranks) {
      final digits = _boardRows(ranks).join();
      if (digits.length != symbols.length) {
        throw const FormatException('Ranks must match the board.');
      }
      for (var cell = 0; cell < symbols.length; cell++) {
        if (symbols[cell] == 'L' ||
            masked.contains(cell) ||
            openingPowers.containsKey(cell)) {
          continue;
        }
        final rank = _boundedInt(
          int.tryParse(digits[cell]),
          1,
          rankLimit ?? 5,
          'rank',
        );
        if (rank > 1) openingValues[cell] = rank;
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
    if (targets.entries.any(
          (entry) =>
              entry.value.kind == TargetKind.skiff &&
              movingMarkers[entry.key] is! MarkerCircuit,
        ) ||
        movingMarkers.length != markers.length ||
        movingMarkers.keys.any(
          (start) => targets[start]!.isExact || targets[start]!.switchesSuit,
        ) ||
        (rankLimit == null && markers.isNotEmpty && guide.isNotEmpty) ||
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
    final refill = Refill._read(
      _field<Map<String, Object?>>(data, 'refill'),
      size.columns,
    );
    if (refill case GuidedRefill(:final shapePractice, :final diamonds)
        when shapePractice != null &&
            (rankLimit == null ||
                shapePractice == RefillShape.diamond &&
                    (!allowsDiamonds || diamonds != null))) {
      throw const FormatException(
        'Refill shape practice requires an enabled ranked shape.',
      );
    }
    final par = _boundedInt(data['par'], 1, moveLimit, 'par');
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
            'L' || '.' || '#' || 'F' => null,
            _ => Suit.read(symbol),
          },
      ]),
      openingValues: Map.unmodifiable(openingValues),
      openingPowers: Map.unmodifiable(openingPowers),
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
      par: par,
      twoStarMoves: (par + moveLimit + 1) ~/ 2,
      refill: refill,
      guide: guide,
      linkHand: linkHand,
      allowsDiamonds: allowsDiamonds,
      allowsMixedSquares: allowsMixedSquares,
      rules: rules,
      rankLimit: rankLimit,
      markerPowers: data.containsKey('powers') && _field<bool>(data, 'powers'),
      pivots: data.containsKey('pivots') && _field<bool>(data, 'pivots'),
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
  if (first.length > 8 || rows.length > 8) {
    throw const FormatException(
      'Boards may have at most 8 columns and 8 rows.',
    );
  }
  return rows.cast<String>();
}

class PuzzleCatalog {
  const PuzzleCatalog._(this.puzzles, this._savedDeals);

  static const assetPath = String.fromEnvironment(
    'PUZZLE_CATALOG',
    defaultValue: 'assets/puzzles/elements.json',
  );
  static const _clearedPrefix = 'cleared:';
  final List<PuzzleDefinition> puzzles;
  final Map<(int, String), PuzzleDefinition> _savedDeals;

  PuzzleDefinition savedDealPuzzle(PuzzleDefinition current, int version) =>
      _savedDeals[(version, current.id)] ?? current;

  factory PuzzleCatalog.parse(String source) {
    final data = _object(jsonDecode(source), 'catalog');
    final elements = data['version'] == 3;
    if (!elements && data['version'] != 2) {
      throw const FormatException('Unknown puzzle format version.');
    }
    final rules = PuzzleRules._read(
      _field<Map<String, Object?>>(data, 'rules'),
    );
    final rankLimit = data['rankLimit'] == null
        ? null
        : _boundedInt(data['rankLimit'], 2, 5, 'rankLimit');
    if (rankLimit != null && data['mixedSquaresFrom'] != null) {
      throw const FormatException(
        'Ranked catalogs use the same corner rule for all levels.',
      );
    }
    final puzzles = <PuzzleDefinition>[];
    final savedDeals = <(int, String), PuzzleDefinition>{};
    final savedDealOverrides = data['savedDealOverrides'] == null
        ? const <String, Object?>{}
        : _object(data['savedDealOverrides'], 'saved deal overrides');
    final versions = savedDealOverrides.keys.map(int.parse).toList()
      ..sort((a, b) => b.compareTo(a));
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
        if (elements != definition.containsKey('goals')) {
          throw const FormatException(
            'Level goals do not match the catalog version.',
          );
        }
        allowsDiamonds = allowsDiamonds || definition['id'] == diamondFrom;
        allowsMixedSquares =
            allowsMixedSquares || definition['id'] == mixedSquaresFrom;
        final puzzle = PuzzleDefinition._read(
          definition,
          rules,
          allowsDiamonds: allowsDiamonds,
          allowsMixedSquares: allowsMixedSquares,
          rankLimit: rankLimit,
        );
        if (puzzle.id.isEmpty || !ids.add(puzzle.id)) {
          throw const FormatException(
            'Puzzle IDs must be unique and nonempty.',
          );
        }
        puzzles.add(puzzle);
        var saved = puzzle;
        var earlier = definition;
        for (final version in versions) {
          final overrides = _object(
            savedDealOverrides['$version'],
            'saved deal version',
          );
          if (overrides[puzzle.id] case final override?) {
            earlier = {...earlier, ..._object(override, 'saved deal puzzle')};
            saved = PuzzleDefinition._read(
              earlier,
              rules,
              allowsDiamonds: allowsDiamonds,
              allowsMixedSquares: allowsMixedSquares,
              rankLimit: rankLimit,
            );
          }
          if (saved != puzzle) savedDeals[(version, puzzle.id)] = saved;
        }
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
    return PuzzleCatalog._(
      List.unmodifiable(puzzles),
      Map.unmodifiable(savedDeals),
    );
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

List<List<Piece>> _columns(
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
    for (final column in values.cast<String>()) _pieces(column),
  ]);
}

final _piecePattern = RegExp('[A-Z][1-5]?');

List<Piece> _pieces(String column) {
  if (column.replaceAll(_piecePattern, '').isNotEmpty) {
    throw FormatException('Invalid supply column: $column.');
  }
  return List.unmodifiable([
    for (final match in _piecePattern.allMatches(column))
      (
        suit: Suit.read(match[0]![0]),
        rank: match[0]!.length > 1 ? int.parse(match[0]![1]) : 1,
      ),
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
