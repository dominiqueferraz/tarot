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
  wheel240,
  strength241,
  strength242,
  strength243,
  strength244,
  strength245,
  strength246,
  strength247,
  strength248,
  strength249,
  strength250,
  strength251,
  strength252,
  strength253,
  strength254,
  strength255,
  strength256,
  strength257,
  strength258,
  strength259,
  strength260;

  bool get isArchive => index >= archive051.index && index <= archive075.index;
  bool get isOrchard => index >= orchard076.index && index <= orchard100.index;

  bool get isBridge => index >= bridge101.index && index <= bridge120.index;

  bool get isStrength =>
      index >= strength241.index && index <= strength260.index;
  bool get isWheel => index >= wheel221.index && index <= wheel240.index;
  bool get isHermit => index >= hermit201.index && index <= hermit220.index;
  bool get isJustice => index >= justice181.index && index <= justice200.index;
  bool get isChariot => index >= chariot161.index && index <= chariot180.index;
  bool get isLovers => index >= lovers141.index && index <= lovers160.index;
  bool get isFoundry => index >= foundry121.index && index <= foundry140.index;
  bool get hasLandscapePainting =>
      isStrength ||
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
  strength241,
  strength242,
  strength243,
  strength244,
  strength245,
  strength246,
  strength247,
  strength248,
  strength249,
  strength250,
  strength251,
  strength252,
  strength253,
  strength254,
  strength255,
  strength256,
  strength257,
  strength258,
  strength259,
  strength260,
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

  int get dropRank => elements.maxRank > 0
      ? elements.maxRank
      : switch (int.parse(id)) {
          >= 189 => 10,
          >= 149 => 9,
          >= 109 => 8,
          >= 86 => 7,
          >= 67 => 6,
          >= 43 => 5,
          >= 34 => 4,
          >= 5 => 3,
          _ => 0,
        };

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
    >= 241 && <= 260 => ElementTile.strength,
    >= 221 && <= 240 => ElementTile.wheel,
    >= 201 && <= 220 => ElementTile.hermit,
    >= 181 && <= 200 => ElementTile.justice,
    >= 141 && <= 160 => ElementTile.lovers,
    _ => null,
  };

  bool get awardsPopess => id == "070";
  bool get awardsStrength => id == "255";
  bool get awardsWheel => id == "235";
  bool get awardsHermit => id == "215";
  bool get awardsJustice => id == "195";
  bool get awardsChariot => id == "175";
  bool get awardsLovers => id == "155";
  bool get awardsPope => id == "135";
  bool get awardsEmperor => id == "115";
  bool get awardsEmpress => id == "095";
  bool get awardsMagician => id == "045";

  bool get awardsFool => id == "019";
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

  factory PuzzleDefinition.fromSavedBoard(
    Map<String, dynamic> data, {
    required bool allowsDiamonds,
    bool companions = true,
  }) {
    if (data.containsKey('knots') && !data.containsKey('scrolls')) {
      final goals = _object(data['goals'], 'goals');
      data = {
        ...data,
        'scrolls': data['knots'],
        'goals': {
          for (final entry in goals.entries)
            (entry.key == 'knot' ? 'scroll' : entry.key): entry.value,
        },
      };
    }
    final base = PuzzleDefinition.readBoard(
      data,
      allowsDiamonds: allowsDiamonds,
    );
    return companions && data['companion'] != null
        ? readCompanionBoard(data, base)
        : base;
  }

  factory PuzzleDefinition.readBoard(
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
            : symbol == '✿'
            ? ElementTile.flower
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

PuzzleDefinition readCompanionBoard(
  Map<String, dynamic> board,
  PuzzleDefinition puzzle,
) {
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
    ElementTile.strength => Companion.lion,
    _ => null,
  };
  if (animal != expected) {
    throw const FormatException('Companion outside its chapter.');
  }
  return PuzzleDefinition.readBoard({
    ...board,
    'activeCompanion': animal,
    'moves': settings['moves'] ?? board['moves'],
    if (settings['difficulty'] case final String tier) 'difficulty': tier,
    if (settings['saltEvery'] case final int interval) 'saltEvery': interval,
    if (settings['suggestions'] case final List routes) 'suggestions': routes,
    if (settings['saltStock'] case final int stock) 'saltStock': stock,
    if (settings['goals'] case final Map overrides)
      'goals': <String, dynamic>{
        ..._object(board['goals'], 'goals'),
        ...overrides.cast<String, dynamic>(),
      },
  }, allowsDiamonds: puzzle.allowsDiamonds);
}

class PuzzleCatalog {
  PuzzleCatalog._(this.puzzles);

  static const boardVersion = 120;
  static const assetPath = 'assets/puzzles/elements.json';
  static const _clearedPrefix = 'cleared:';
  final List<PuzzleDefinition> puzzles;
  factory PuzzleCatalog.parse(String source) {
    final data = _object(jsonDecode(source), 'catalog');
    if (data['version'] != 3) {
      throw const FormatException('Unknown puzzle format version.');
    }
    final puzzles = <PuzzleDefinition>[];
    final ids = <String>{};
    final diamondFrom = data['diamondFrom'] == null
        ? null
        : _field<String>(data, 'diamondFrom');
    var allowsDiamonds = false;
    for (final entry in _field<List<Object?>>(data, 'puzzles')) {
      final currentBoard = _object(entry, 'puzzle');

      final id = _field<String>(currentBoard, 'id');
      if (id.isEmpty || !ids.add(id)) {
        throw const FormatException('Puzzle IDs must be unique and nonempty.');
      }
      allowsDiamonds = allowsDiamonds || id == diamondFrom;
      try {
        final base = PuzzleDefinition.fromSavedBoard(
          currentBoard,
          allowsDiamonds: allowsDiamonds,
        );
        final level = base.elements;
        if (currentBoard['flowers'] != null) {
          throw const FormatException(
            'Place each flower in its own board square.',
          );
        }
        level.validateObjectMix();
        if (base.size.columns < 5 || base.size.rows < 5) {
          throw const FormatException(
            'Campaign boards need at least 5 columns and 5 rows.',
          );
        }
        for (final cell in base.elements.triangles.keys) {
          if (cell < base.size.columns ||
              base.masked.contains(cell - base.size.columns)) {
            throw const FormatException(
              'A triangular hatch needs a playable feeder.',
            );
          }
        }
        puzzles.add(base);
      } on FormatException catch (error) {
        throw FormatException('Puzzle $id: ${error.message}');
      }
    }
    if (diamondFrom != null && !allowsDiamonds) {
      throw const FormatException('The first diamond puzzle is missing.');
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
