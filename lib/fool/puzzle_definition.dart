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
  lovers160,
  chariot161,
  chariot162,
  chariot163,
  chariot164,
  chariot165,
  chariot166,
  chariot167,
  chariot168,
  chariot169,
  chariot170,
  chariot171,
  chariot172,
  chariot173,
  chariot174,
  chariot175,
  chariot176,
  chariot177,
  chariot178,
  chariot179,
  chariot180,
  justice181,
  justice182,
  justice183,
  justice184,
  justice185,
  justice186,
  justice187,
  justice188,
  justice189,
  justice190,
  justice191,
  justice192,
  justice193,
  justice194,
  justice195,
  justice196,
  justice197,
  justice198,
  justice199,
  justice200,
  hermit201,
  hermit202,
  hermit203,
  hermit204,
  hermit205,
  hermit206,
  hermit207,
  hermit208,
  hermit209,
  hermit210,
  hermit211,
  hermit212,
  hermit213,
  hermit214,
  hermit215,
  hermit216,
  hermit217,
  hermit218,
  hermit219,
  hermit220,
  wheel221,
  wheel222,
  wheel223,
  wheel224,
  wheel225,
  wheel226,
  wheel227,
  wheel228,
  wheel229,
  wheel230,
  wheel231,
  wheel232,
  wheel233,
  wheel234,
  wheel235,
  wheel236,
  wheel237,
  wheel238,
  wheel239,
  wheel240;

  bool get isArchive => index >= archive051.index && index <= archive075.index;
  bool get isOrchard => index >= orchard076.index && index <= orchard100.index;

  bool get isBridge => index >= bridge101.index && index <= bridge120.index;

  bool get isWheel => index >= wheel221.index && index <= wheel240.index;
  bool get isHermit => index >= hermit201.index && index <= hermit220.index;
  bool get isJustice => index >= justice181.index && index <= justice200.index;
  bool get isChariot => index >= chariot161.index && index <= chariot180.index;
  bool get isLovers => index >= lovers141.index && index <= lovers160.index;
  bool get isFoundry => index >= foundry121.index && index <= foundry140.index;
  bool get hasLandscapePainting =>
      isWheel ||
      isHermit ||
      isJustice ||
      isChariot ||
      isLovers ||
      isFoundry ||
      isArchive ||
      isOrchard ||
      isBridge;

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
  chariot161,
  chariot162,
  chariot163,
  chariot164,
  chariot165,
  chariot166,
  chariot167,
  chariot168,
  chariot169,
  chariot170,
  chariot171,
  chariot172,
  chariot173,
  chariot174,
  chariot175,
  chariot176,
  chariot177,
  chariot178,
  chariot179,
  chariot180,
  justice181,
  justice182,
  justice183,
  justice184,
  justice185,
  justice186,
  justice187,
  justice188,
  justice189,
  justice190,
  justice191,
  justice192,
  justice193,
  justice194,
  justice195,
  justice196,
  justice197,
  justice198,
  justice199,
  justice200,
  hermit201,
  hermit202,
  hermit203,
  hermit204,
  hermit205,
  hermit206,
  hermit207,
  hermit208,
  hermit209,
  hermit210,
  hermit211,
  hermit212,
  hermit213,
  hermit214,
  hermit215,
  hermit216,
  hermit217,
  hermit218,
  hermit219,
  hermit220,
  wheel221,
  wheel222,
  wheel223,
  wheel224,
  wheel225,
  wheel226,
  wheel227,
  wheel228,
  wheel229,
  wheel230,
  wheel231,
  wheel232,
  wheel233,
  wheel234,
  wheel235,
  wheel236,
  wheel237,
  wheel238,
  wheel239,
  wheel240,
}

enum PuzzleDifficulty { normal, hard, superHard }

enum HintTail { top, right, bottom, left }

typedef HintPlacement = ({double x, double y, HintTail tail});

class PuzzleDefinition {
  const PuzzleDefinition._({
    required this.elements,
    required this.id,
    required this.scene,
    required this.textKey,
    required this.size,
    required this.masked,
    required this.limit,
    required this.difficulty,
    required this.par,
    required this.twoStarMoves,
    required this.allowsDiamonds,
  });

  final String id;
  final PuzzleScene scene;
  final PuzzleTextKey textKey;
  final BoardSize size;
  final Set<int> masked;
  final int limit;
  final PuzzleDifficulty difficulty;
  final int par;
  final int twoStarMoves;
  final bool allowsDiamonds;

  final ElementLevel elements;

  PuzzleDefinition oriented(ElementLevel level, Set<int> gaps) =>
      identical(level, elements)
      ? this
      : PuzzleDefinition._(
          elements: level,
          id: id,
          scene: scene,
          textKey: textKey,
          size: level.size,
          masked: gaps,
          limit: limit,
          difficulty: difficulty,
          par: par,
          twoStarMoves: twoStarMoves,
          allowsDiamonds: allowsDiamonds,
        );

  PuzzleDefinition withTargets(int moves, Map<ElementTile, int> goals) =>
      PuzzleDefinition._(
        elements: ElementLevel.withGoals(elements, goals),
        id: id,
        scene: scene,
        textKey: textKey,
        size: size,
        masked: masked,
        limit: moves,
        difficulty: difficulty,
        par: moves * 2 ~/ 3,
        twoStarMoves: moves * 4 ~/ 5,
        allowsDiamonds: allowsDiamonds,
      );

  bool get tutorial => (int.tryParse(id) ?? 0) <= 11 || compulsoryMoves > 0;

  int get compulsoryMoves =>
      !elements.optionalGuide ? elements.guide.length : 0;

  ElementTile? get chapterArcana => switch (int.tryParse(id) ?? 0) {
    >= 1 && <= 24 => ElementTile.fool,
    >= 25 && <= 50 => ElementTile.magician,
    >= 51 && <= 75 => ElementTile.popessRow,
    >= 76 && <= 100 => ElementTile.empress,
    >= 101 && <= 120 => ElementTile.emperor,
    >= 121 && <= 140 => ElementTile.pope,
    >= 161 && <= 180 => ElementTile.chariot,
    >= 221 && <= 240 => ElementTile.wheel,
    >= 201 && <= 220 => ElementTile.hermit,
    >= 181 && <= 200 => ElementTile.justice,
    >= 141 && <= 160 => ElementTile.lovers,
    _ => null,
  };

  bool get awardsPopess => id == "066";
  bool get awardsWheel => id == "231";
  bool get awardsHermit => id == "211";
  bool get awardsJustice => id == "191";
  bool get awardsChariot => id == "171";
  bool get awardsLovers => id == "151";
  bool get awardsPope => id == "131";
  bool get awardsEmperor => id == "111";
  bool get awardsEmpress => id == "091";
  bool get awardsMagician => id == "046";

  bool get awardsFool => id == "021";
  bool isWaterGap(int cell) => masked.contains(cell);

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
    Map<String, Object?> data, {
    required bool allowsDiamonds,
  }) {
    final id = _field<String>(data, 'id');
    final scene = _field<String>(data, 'scene');
    final difficulty = data.containsKey('difficulty')
        ? _field<String>(data, 'difficulty')
        : 'normal';
    final rawRows = _field<List<Object?>>(data, 'board');
    final stonePattern = RegExp(r'#[0-9]+');
    final rows = _boardRows([
      for (final row in rawRows)
        row is String ? row.replaceAll(stonePattern, '#') : row,
    ]);
    final size = BoardSize(rows.first.length, rows.length);
    final symbols = rows.join().split('');
    final triangles = <int, int>{
      for (final (cell, symbol) in symbols.indexed)
        if (symbol == '<' || symbol == '>') cell: symbol == '<' ? -1 : 1,
    };
    final tiles = [
      for (final (cell, symbol) in symbols.indexed)
        triangles.containsKey(cell)
            ? ElementTile.water
            : ElementTile.read(symbol),
    ];
    final values = _openingValues(data, size, _field<int>(data, 'maxRank'));
    for (final entry in values.entries) {
      final tile = tiles[entry.key];
      if (!tile.pip) {
        throw const FormatException('A formed card needs a suit.');
      }
      tiles[entry.key] = tile.filledCard(entry.value);
    }
    if (data['companion'] case {'swap': [String a, String b]}
        when data['activeCompanion'] != null) {
      final first = size.parseCell(a), second = size.parseCell(b);
      final tile = tiles[first];
      tiles[first] = tiles[second];
      tiles[second] = tile;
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
    final level = ElementLevel(
      data,
      size,
      tiles,
      Map.unmodifiable(stones),
      Map.unmodifiable(triangles),
    );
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
      masked: Set.unmodifiable(
        level.opening.indexed
            .where((e) => e.$2 == ElementTile.water)
            .map((e) => e.$1),
      ),
      allowsDiamonds: allowsDiamonds,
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

  static const assetPath = 'assets/puzzles/elements.json';
  static const _clearedPrefix = 'cleared:';
  final List<PuzzleDefinition> puzzles;
  final Map<(int, String), PuzzleDefinition> _savedDeals;

  PuzzleDefinition savedDealPuzzle(PuzzleDefinition current, int version) =>
      _savedDeals[(version, current.id)] ?? current;

  factory PuzzleCatalog.parse(String source, {bool companions = true}) {
    final data = _object(jsonDecode(source), 'catalog');
    if (data['version'] != 3) {
      throw const FormatException('Unknown puzzle format version.');
    }
    final puzzles = <PuzzleDefinition>[];
    final savedDeals = <(int, String), PuzzleDefinition>{};
    final savedDealOverrides = data['savedDealOverrides'] == null
        ? const <String, Object?>{}
        : _object(data['savedDealOverrides'], 'saved deal overrides');
    final beforePowerFreeLessons = _object(
      savedDealOverrides['58'] ?? const <String, dynamic>{},
      'previous lesson layouts',
    );
    final beforeDirectionalObstacles = _object(
      savedDealOverrides['56'] ?? const <String, dynamic>{},
      'previous directional obstacle layouts',
    );
    final beforeCompanionOpenings = _object(
      savedDealOverrides['54'] ?? const <String, dynamic>{},
      'previous chapter openings',
    );
    final beforeElementReturn = _object(
      savedDealOverrides['52'] ?? const <String, dynamic>{},
      'previous element rotation',
    );
    final beforeInteractions = _object(
      savedDealOverrides['50'] ?? const <String, dynamic>{},
      'previous interactions',
    );
    final beforeSaltTraces = _object(
      savedDealOverrides['48'] ?? const <String, dynamic>{},
      'previous Salt trace boards',
    );
    final beforeGold = _object(
      savedDealOverrides['46'] ?? const <String, dynamic>{},
      'before Gold',
    );
    final beforeOpening = _object(
      savedDealOverrides['44'] ?? const <String, dynamic>{},
      'previous opening budgets',
    );
    final beforePlan = _object(
      savedDealOverrides['42'] ?? const <String, dynamic>{},
      'previous mechanic plans',
    );
    final beforeEqualRotation = _object(
      savedDealOverrides['40'] ?? const <String, dynamic>{},
      'previous element boards',
    );
    final beforeRebalance = _object(
      savedDealOverrides['38'] ?? const <String, dynamic>{},
      'previous chapter boards',
    );
    final beforeRotation = _object(
      savedDealOverrides['36'] ?? const <String, dynamic>{},
      'pre-rotation boards',
    );
    final beforeInk = _object(
      savedDealOverrides['34'] ?? const <String, dynamic>{},
      'pre-Ink boards',
    );
    final slideOverrides = _object(
      savedDealOverrides['31'] ?? const <String, dynamic>{},
      'previous hatch layouts',
    );
    final beforeCooldown = _object(
      savedDealOverrides['32'] ?? const <String, dynamic>{},
      'previous refill boards',
    );
    final suitOverrides = _object(
      savedDealOverrides['27'] ?? const <String, dynamic>{},
      'previous suit goals',
    );
    final openingOverrides = _object(
      savedDealOverrides['26'] ?? const <String, dynamic>{},
      'previous opening boards',
    );
    final previousDeals = _object(
      savedDealOverrides['24'] ?? const <String, dynamic>{},
      'previous Salt boards',
    );
    final versions =
        savedDealOverrides.keys.map(int.parse).where((v) => v < 24).toList()
          ..sort((a, b) => b.compareTo(a));
    final ids = <String>{};
    final diamondFrom = data['diamondFrom'] == null
        ? null
        : _field<String>(data, 'diamondFrom');
    var allowsDiamonds = false;
    for (final entry in _field<List<Object?>>(data, 'puzzles')) {
      final currentBoard = _object(entry, 'puzzle');
      final previousLesson = beforePowerFreeLessons[currentBoard['id']];
      final directional = previousLesson == null
          ? currentBoard
          : _object(previousLesson, 'previous lesson');
      final previousBoard = beforeDirectionalObstacles[currentBoard['id']];
      final opening = previousBoard == null
          ? directional
          : _object(previousBoard, 'previous board');
      if (directional['id'] != currentBoard['id'] ||
          opening['id'] != currentBoard['id']) {
        throw const FormatException('Saved board ID differs from its puzzle.');
      }
      final previousOpening = beforeCompanionOpenings[opening['id']];
      final livePlan = previousOpening == null
          ? opening
          : _object(previousOpening, 'previous chapter opening');
      final returnOverride = beforeElementReturn[livePlan['id']];
      final reactionPlan = returnOverride == null
          ? livePlan
          : {
              ...livePlan,
              ..._object(returnOverride, 'previous rotation board'),
            };
      final interactionOverride = beforeInteractions[livePlan['id']];
      final currentPlan = interactionOverride == null
          ? reactionPlan
          : {
              ...reactionPlan,
              ..._object(interactionOverride, 'previous reaction board'),
            };
      final saltOverride = beforeSaltTraces[currentPlan['id']];
      final beforeSalt = saltOverride == null
          ? currentPlan
          : {
              ...currentPlan,
              ..._object(saltOverride, 'previous Salt trace board'),
            };
      final goldOverride = beforeGold[currentPlan['id']];
      final planned = goldOverride == null
          ? beforeSalt
          : {...beforeSalt, ..._object(goldOverride, 'previous mint board')};
      final budgetOverride = beforeOpening[planned['id']];
      final previousBudget = budgetOverride == null
          ? planned
          : {...planned, ..._object(budgetOverride, 'previous opening budget')};
      final planOverride = beforePlan[planned['id']];
      final authored = planOverride == null
          ? previousBudget
          : {...previousBudget, ..._object(planOverride, 'previous plan')};
      final previousElements = beforeEqualRotation[authored['id']];
      final live = previousElements == null
          ? authored
          : {...authored, ..._object(previousElements, 'previous elements')};
      final balanceOverride = beforeRebalance[live['id']];
      final current = balanceOverride == null
          ? live
          : {...live, ..._object(balanceOverride, 'previous chapter board')};
      final rotationOverride = beforeRotation[current['id']];
      final priorToRotation = rotationOverride == null
          ? current
          : {...current, ..._object(rotationOverride, 'pre-rotation board')};
      final inkOverride = beforeInk[current['id']];
      final priorToInk = inkOverride == null
          ? priorToRotation
          : {...priorToRotation, ..._object(inkOverride, 'pre-Ink board')};
      final priorBoard = beforeCooldown[current['id']];
      final definition = priorBoard == null
          ? priorToInk
          : {...priorToInk, ..._object(priorBoard, 'previous refill board')};
      try {
        if (!definition.containsKey('goals')) {
          throw const FormatException(
            'Level goals do not match the catalog version.',
          );
        }
        allowsDiamonds = allowsDiamonds || definition['id'] == diamondFrom;
        final puzzle = PuzzleDefinition._read(
          definition,
          allowsDiamonds: allowsDiamonds,
        );
        if (puzzle.id.isEmpty || !ids.add(puzzle.id)) {
          throw const FormatException(
            'Puzzle IDs must be unique and nonempty.',
          );
        }
        final priorSlide = slideOverrides[puzzle.id];
        final beforeSlides = priorSlide == null
            ? definition
            : {...definition, ..._object(priorSlide, 'previous hatch layout')};
        final original = priorSlide == null
            ? puzzle
            : PuzzleDefinition._read(
                beforeSlides,
                allowsDiamonds: allowsDiamonds,
              );
        if (priorSlide != null) {
          for (var version = 1; version <= 31; version++) {
            savedDeals[(version, puzzle.id)] = original;
          }
        }
        final priorSuit = suitOverrides[puzzle.id];
        final priorOpening = priorSuit ?? openingOverrides[puzzle.id];
        final oldDefinition = priorOpening == null
            ? beforeSlides
            : {...beforeSlides, ..._object(priorOpening, 'previous opening')};
        final oldPuzzle = priorOpening == null
            ? original
            : PuzzleDefinition._read(
                oldDefinition,
                allowsDiamonds: allowsDiamonds,
              );
        final override = previousDeals[puzzle.id];
        final changed = override != null || priorOpening != null;
        final previousDefinition = override == null
            ? oldDefinition
            : {...oldDefinition, ..._object(override, 'previous Salt board')};
        final previousPuzzle = override == null
            ? oldPuzzle
            : PuzzleDefinition._read(
                previousDefinition,
                allowsDiamonds: allowsDiamonds,
              );
        PuzzleDefinition withCompanion(Map<String, dynamic> board) {
          final settings = _object(board['companion'], 'companion');
          final animal = Companion.values.byName(settings['animal'] as String);
          final expected = switch (puzzle.chapterArcana) {
            ElementTile.fool => Companion.puppy,
            ElementTile.magician => Companion.kitten,
            ElementTile.popessRow => Companion.owlet,
            ElementTile.empress => Companion.eaglet,
            ElementTile.emperor => Companion.ram,
            ElementTile.pope => Companion.elephant,
            ElementTile.lovers => Companion.serpents,
            ElementTile.chariot => Companion.foals,
            ElementTile.justice => Companion.magpie,
            ElementTile.hermit => Companion.moth,
            ElementTile.wheel => Companion.squirrel,
            _ => null,
          };
          if (animal != expected) {
            throw const FormatException('Companion outside its chapter.');
          }
          return PuzzleDefinition._read({
            ...board,
            'activeCompanion': animal,
            'moves': settings['moves'] ?? board['moves'],
            if (settings['difficulty'] case final String tier)
              'difficulty': tier,
            if (settings['saltEvery'] case final int interval)
              'saltEvery': interval,
            if (settings['suggestions'] case final List routes)
              'suggestions': routes,
            if (settings['saltStock'] case final int stock) 'saltStock': stock,
            if (settings['goals'] case final Map overrides)
              'goals': <String, dynamic>{
                ..._object(board['goals'], 'goals'),
                ...overrides.cast<String, dynamic>(),
              },
          }, allowsDiamonds: allowsDiamonds);
        }

        if (currentPlan['companion'] case final Map settings when companions) {
          final animal = Companion.values.byName(settings['animal'] as String);
          final previousCompanion = _object(
            previousDefinition['companion'],
            'companion',
          )['beforeEscapes'];
          final beforeEscapes = {
            ...previousDefinition,
            if (previousCompanion != null)
              'companion': _object(previousCompanion, 'previous companion'),
          };
          final previousFire = _object(
            savedDealOverrides['20'] ?? const <String, dynamic>{},
            'previous fire boards',
          )[puzzle.id];
          final beforeFire = {
            ...beforeEscapes,
            if (previousFire != null)
              ..._object(previousFire, 'previous fire board'),
          };
          final prior = _object(
            savedDealOverrides['15'] ?? const <String, dynamic>{},
            'previous wall boards',
          )[puzzle.id];
          final past = {
            ...beforeFire,
            if (prior != null) ..._object(prior, 'previous wall board'),
          };
          final previous = _object(
            savedDealOverrides['14'] ?? const <String, dynamic>{},
            'previous boards',
          )[puzzle.id];
          final pastSettings = _object(past['companion'], 'previous companion');
          if (pastSettings['previousMoves'] case final int moves) {
            savedDeals[(18, puzzle.id)] = PuzzleDefinition._read({
              ...past,
              'activeCompanion': animal,
              'moves': moves,
            }, allowsDiamonds: allowsDiamonds);
          }
          savedDeals[(17, puzzle.id)] = PuzzleDefinition._read({
            ...past,
            if (previous != null) ..._object(previous, 'previous board'),
            if (pastSettings['previousHome'] case final String cell)
              'companion': {...pastSettings, 'home': cell},
            'activeCompanion': animal,
          }, allowsDiamonds: allowsDiamonds);
          puzzles.add(withCompanion(livePlan));
          if (settings['beforeStraightMoves'] case final int moves) {
            savedDeals[(55, puzzle.id)] = withCompanion({
              ...livePlan,
              'companion': {
                ...settings.cast<String, dynamic>(),
                'moves': moves,
              },
            });
          }
          if (goldOverride != null) {
            final prior = withCompanion(planned);
            for (final v in [43, 45]) {
              savedDeals[(v, puzzle.id)] = prior;
            }
          }
          savedDeals[(54, puzzle.id)] = PuzzleDefinition._read(
            livePlan,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(52, puzzle.id)] = returnOverride == null
              ? savedDeals[(54, puzzle.id)]!
              : PuzzleDefinition._read(
                  reactionPlan,
                  allowsDiamonds: allowsDiamonds,
                );
          savedDeals[(50, puzzle.id)] = PuzzleDefinition._read(
            currentPlan,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(48, puzzle.id)] = PuzzleDefinition._read(
            beforeSalt,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(46, puzzle.id)] = PuzzleDefinition._read(
            planned,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(44, puzzle.id)] = PuzzleDefinition._read(
            previousBudget,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(42, puzzle.id)] = PuzzleDefinition._read(
            authored,
            allowsDiamonds: allowsDiamonds,
          );
          if (previousElements != null) {
            final prior = withCompanion(live);
            for (final version in [
              18,
              19,
              21,
              23,
              24,
              26,
              28,
              30,
              33,
              35,
              37,
              39,
            ]) {
              savedDeals.putIfAbsent((version, puzzle.id), () => prior);
            }
          }
          savedDeals[(40, puzzle.id)] = PuzzleDefinition._read(
            live,
            allowsDiamonds: allowsDiamonds,
          );
          if (balanceOverride != null) {
            final previous = withCompanion(current);
            for (final version in [33, 35, 37]) {
              savedDeals[(version, puzzle.id)] = previous;
            }
          }
          if (rotationOverride != null) {
            final previous = withCompanion(priorToRotation);
            savedDeals[(35, puzzle.id)] = previous;
            savedDeals[(33, puzzle.id)] = previous;
          }
          if (inkOverride != null) {
            savedDeals[(33, puzzle.id)] = withCompanion(priorToInk);
          }
          savedDeals[(36, puzzle.id)] = PuzzleDefinition._read(
            priorToRotation,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[(38, puzzle.id)] = PuzzleDefinition._read(
            current,
            allowsDiamonds: allowsDiamonds,
          );
          if (priorBoard != null ||
              rotationOverride != null ||
              balanceOverride != null) {
            final priorDeal = withCompanion(definition);
            for (final version in [18, 19, 21, 23, 24, 26, 28, 30]) {
              savedDeals[(version, puzzle.id)] = priorDeal;
            }
          }
          if (priorOpening != null) {
            savedDeals[(26, puzzle.id)] = withCompanion(oldDefinition);
          }
          if (changed) {
            savedDeals[(24, puzzle.id)] = withCompanion(previousDefinition);
          }
          if (previousCompanion != null || changed) {
            savedDeals[(23, puzzle.id)] = withCompanion(beforeEscapes);
          }
          if (previousFire != null || previousCompanion != null || changed) {
            savedDeals[(21, puzzle.id)] = withCompanion(beforeFire);
          }
          if (changed ||
              prior != null ||
              previousFire != null ||
              previousCompanion != null) {
            final old = withCompanion(past);
            savedDeals[(18, puzzle.id)] ??= old;
            savedDeals[(19, puzzle.id)] = old;
          }
          savedDeals[(34, puzzle.id)] = inkOverride != null
              ? PuzzleDefinition._read(
                  priorToInk,
                  allowsDiamonds: allowsDiamonds,
                )
              : priorBoard == null
              ? puzzle
              : PuzzleDefinition._read(
                  priorToRotation,
                  allowsDiamonds: allowsDiamonds,
                );
          savedDeals[(32, puzzle.id)] = puzzle;
          savedDeals[(31, puzzle.id)] = original;
          savedDeals[(29, puzzle.id)] = puzzle;
          savedDeals[(27, puzzle.id)] = puzzle;
          savedDeals[(25, puzzle.id)] = oldPuzzle;
          savedDeals[(22, puzzle.id)] = previousPuzzle;
          savedDeals[(20, puzzle.id)] = previousPuzzle;
          for (var version = 1; version <= 15; version++) {
            savedDeals[(version, puzzle.id)] = previousPuzzle;
          }
          if (planOverride != null) {
            final previous = withCompanion(authored);
            for (final version in [
              18,
              19,
              21,
              23,
              24,
              26,
              28,
              30,
              33,
              35,
              37,
              39,
              41,
            ]) {
              savedDeals.putIfAbsent((version, puzzle.id), () => previous);
            }
          }
          if (saltOverride != null) {
            final prior = withCompanion(beforeSalt);
            for (final version in [
              18,
              19,
              21,
              23,
              24,
              26,
              28,
              30,
              33,
              35,
              37,
              39,
              41,
              43,
              45,
              47,
            ]) {
              savedDeals.putIfAbsent((version, puzzle.id), () => prior);
            }
          }
          if (interactionOverride != null) {
            final prior = withCompanion(currentPlan);
            for (var v = 1; v <= 49; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
          }
          if (returnOverride != null) {
            final prior = withCompanion(reactionPlan);
            for (var v = 1; v <= 51; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
          }
        } else {
          if (inkOverride != null) {
            savedDeals[(34, puzzle.id)] = PuzzleDefinition._read(
              priorToInk,
              allowsDiamonds: allowsDiamonds,
            );
          }
          if (rotationOverride != null) {
            final previous = PuzzleDefinition._read(
              priorToRotation,
              allowsDiamonds: allowsDiamonds,
            );
            savedDeals[(36, puzzle.id)] = previous;
            savedDeals[(34, puzzle.id)] ??= previous;
          }
          if (balanceOverride != null) {
            final previous = PuzzleDefinition._read(
              current,
              allowsDiamonds: allowsDiamonds,
            );
            for (final version in [34, 36, 38]) {
              savedDeals.putIfAbsent((version, puzzle.id), () => previous);
            }
          }
          final changedEarlier =
              priorBoard != null ||
              balanceOverride != null ||
              inkOverride != null ||
              rotationOverride != null;
          if (changedEarlier || previousElements != null) {
            for (var version = 1; version <= 32; version++) {
              savedDeals.putIfAbsent((version, puzzle.id), () => puzzle);
            }
          }
          if (previousElements != null) {
            final prior = changedEarlier
                ? PuzzleDefinition._read(live, allowsDiamonds: allowsDiamonds)
                : puzzle;
            for (final version in [34, 36, 38, 40]) {
              savedDeals.putIfAbsent((version, puzzle.id), () => prior);
            }
          }
          final previousPlan = changedEarlier || previousElements != null
              ? PuzzleDefinition._read(authored, allowsDiamonds: allowsDiamonds)
              : puzzle;
          if (planOverride != null) {
            for (var version = 1; version <= 42; version++) {
              savedDeals.putIfAbsent((version, puzzle.id), () => previousPlan);
            }
          }
          if (goldOverride != null) {
            final prior = PuzzleDefinition._read(
              planned,
              allowsDiamonds: allowsDiamonds,
            );
            for (var v = 1; v <= 46; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
          }
          if (budgetOverride != null) {
            final prior = PuzzleDefinition._read(
              previousBudget,
              allowsDiamonds: allowsDiamonds,
            );
            for (var version = 1; version <= 44; version++) {
              savedDeals.putIfAbsent((version, puzzle.id), () => prior);
            }
          }
          if (saltOverride != null) {
            final prior = PuzzleDefinition._read(
              beforeSalt,
              allowsDiamonds: allowsDiamonds,
            );
            for (var version = 1; version <= 48; version++) {
              savedDeals.putIfAbsent((version, puzzle.id), () => prior);
            }
          }
          if (interactionOverride != null) {
            final prior = PuzzleDefinition._read(
              currentPlan,
              allowsDiamonds: allowsDiamonds,
            );
            for (var v = 1; v <= 50; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
          }
          if (returnOverride != null) {
            final prior = PuzzleDefinition._read(
              reactionPlan,
              allowsDiamonds: allowsDiamonds,
            );
            for (var v = 1; v <= 52; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
          }
          puzzles.add(
            returnOverride == null &&
                    interactionOverride == null &&
                    saltOverride == null &&
                    goldOverride == null &&
                    planOverride == null &&
                    budgetOverride == null
                ? previousPlan
                : PuzzleDefinition._read(
                    livePlan,
                    allowsDiamonds: allowsDiamonds,
                  ),
          );
          if (priorSuit != null) savedDeals[(27, puzzle.id)] = oldPuzzle;
          if (priorOpening != null) savedDeals[(25, puzzle.id)] = oldPuzzle;
          if (changed) {
            for (var version = 1; version <= 22; version++) {
              savedDeals[(version, puzzle.id)] = previousPuzzle;
            }
          }
        }
        var saved = previousPuzzle;
        var earlier = previousDefinition;
        for (final version in versions) {
          final overrides = _object(
            savedDealOverrides['$version'],
            'saved deal version',
          );
          if (overrides[puzzle.id] case final override?) {
            earlier = {...earlier, ..._object(override, 'saved deal puzzle')};
            saved = PuzzleDefinition._read(
              earlier,
              allowsDiamonds: allowsDiamonds,
            );
          }
          if (saved != previousPuzzle) savedDeals[(version, puzzle.id)] = saved;
        }
        if (previousOpening != null) {
          final prior = puzzles.removeLast();
          for (var version = 1; version <= 54; version++) {
            savedDeals.putIfAbsent((version, puzzle.id), () => prior);
          }
          puzzles.add(
            companions && opening['companion'] != null
                ? withCompanion(opening)
                : PuzzleDefinition._read(
                    opening,
                    allowsDiamonds: allowsDiamonds,
                  ),
          );
        }
        if (puzzles.last.elements.hasCompanion) {
          savedDeals[(56, puzzle.id)] = previousOpening == null
              ? savedDeals[(54, puzzle.id)]!
              : PuzzleDefinition._read(opening, allowsDiamonds: allowsDiamonds);
        }
        for (final (version, changed, board) in [
          (58, previousBoard != null, directional),
          (60, previousLesson != null, currentBoard),
        ]) {
          if (changed) {
            final prior = puzzles.removeLast();
            for (var v = 1; v < version; v++) {
              savedDeals.putIfAbsent((v, puzzle.id), () => prior);
            }
            final ordinary = PuzzleDefinition._read(
              board,
              allowsDiamonds: allowsDiamonds,
            );
            if (companions && board['companion'] != null) {
              savedDeals[(version, puzzle.id)] = ordinary;
              puzzles.add(withCompanion(board));
            } else {
              puzzles.add(ordinary);
            }
          } else if (puzzles.last.elements.hasCompanion) {
            savedDeals[(version, puzzle.id)] =
                savedDeals[(version - 2, puzzle.id)]!;
          }
        }
      } on FormatException catch (error) {
        throw FormatException('Puzzle ${definition['id']}: ${error.message}');
      }
    }
    if (diamondFrom != null && !allowsDiamonds) {
      throw const FormatException('The first diamond puzzle is missing.');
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
