import 'dart:math';

import 'stroke.dart';

enum ElementTile {
  wand('W'),
  cup('C'),
  sword('S'),
  coin('O'),
  water('.'),
  blank('_'),
  fool('F'),
  salt('a'),
  settling('b'),
  semi('c'),
  forming('d'),
  crystal('e'),
  legacySemi('f'),
  legacyFresh('g'),
  wand2('W2', wand, 2),
  wand3('W3', wand, 3),
  wand4('W4', wand, 4),
  cup2('C2', cup, 2),
  cup3('C3', cup, 3),
  cup4('C4', cup, 4),
  sword2('S2', sword, 2),
  sword3('S3', sword, 3),
  sword4('S4', sword, 4),
  coin2('O2', coin, 2),
  coin3('O3', coin, 3),
  coin4('O4', coin, 4),
  sulfur('u'),
  kindling('v'),
  kindled('k'),
  burning('h'),
  stone('#'),
  magician('M'),
  wild('*'),
  mercury('m'),
  cracked('!'),
  popessRow('P'),
  popessColumn('Q'),
  wand5('W5', wand, 5),
  cup5('C5', cup, 5),
  sword5('S5', sword, 5),
  coin5('O5', coin, 5),
  copperOre('r'),
  moltenCopper('l'),
  copperIngot('i'),
  wand6('W6', wand, 6),
  cup6('C6', cup, 6),
  sword6('S6', sword, 6),
  coin6('O6', coin, 6),
  empress('E'),
  emperor('R'),
  press('='),
  iron('I'),
  warpedIron('J'),
  tin('t'),
  pope('V'),
  wand7('W7', wand, 7),
  cup7('C7', cup, 7),
  sword7('S7', sword, 7),
  coin7('O7', coin, 7),
  silver('z'),
  lovers('L'),
  wand8('W8', wand, 8),
  cup8('C8', cup, 8),
  sword8('S8', sword, 8),
  coin8('O8', coin, 8),
  stampedWand('H', wand),
  stampedCup('K', cup),
  stampedSword('Y', sword),
  stampedCoin('N', coin),
  lead('p'),
  chariot('T'),
  wand9('W9', wand, 9),
  cup9('C9', cup, 9),
  sword9('S9', sword, 9),
  coin9('O9', coin, 9),
  justice('U'),
  wand10('W10', wand, 10),
  cup10('C10', cup, 10),
  sword10('S10', sword, 10),
  coin10('O10', coin, 10),
  gold('q'),
  nugget('n'),
  phosphorus('~'),
  phosphorusRed('%'),
  phosphorusViolet('x'),
  phosphorusBlack('y'),
  hermit('Z'),
  antimony('@'),
  wheel('&'),
  shield('['),
  cogwheel(']'),
  mirror('?'),
  bell('|'),
  fence('fence'),
  ink('ink'),
  vine('vine'),
  zinc('+'),
  elastic(':'),
  strength(r'$'),
  scroll('scroll'),
  shutter('shutter'),
  gilding('gilding'),
  canal('canal'),
  flower('flower');

  const ElementTile(this.symbol, [this.cardSuit, this.rank = 0]);
  final ElementTile? cardSuit;
  final int rank;
  final String symbol;
  bool get trump =>
      popess ||
      switch (this) {
        fool ||
        magician ||
        empress ||
        emperor ||
        pope ||
        lovers ||
        chariot ||
        justice ||
        hermit ||
        wheel ||
        strength => true,
        _ => false,
      };
  bool get fixedObstacle =>
      isIron || this == stone || this == elastic || this == bell || directional;
  bool get tapAction =>
      numbered ||
      this == antimony ||
      trump && this != pope && this != lovers && this != wheel;
  bool get coverElement =>
      traceableElement ||
      this == tin ||
      this == silver ||
      this == gold ||
      this == lead ||
      this == antimony ||
      this == zinc;

  bool get card => pip || numbered || blankCard || this == wild;
  bool get canHoldScroll => pip || numbered || blankCard || coverElement;
  bool get canHoldSpread => card || coverElement;
  bool get reactsOnHit => this == tin || this == silver || this == antimony;
  bool get campaignGoal =>
      pip ||
      growingObstacle ||
      boardMark ||
      goalKey == this && (fixedObstacle || coverElement && this != gold);
  bool get pulseOnTouch =>
      traceable ||
      blankCard ||
      this == wild ||
      this == elastic ||
      tapAction && !numbered ||
      this == lovers ||
      this == wheel;
  bool get traceable => pip || traceableElement;
  bool get material => coverElement || isIron;
  bool get stopsAntimony => fixedObstacle && this != elastic;
  bool get boardMark =>
      this == canal ||
      this == scroll ||
      this == shutter ||
      this == gilding ||
      this == flower;
  bool get growingObstacle => this == fence || this == ink || this == vine;
  bool get rotates => this == cogwheel || this == mirror;
  bool get directional => this == shield || rotates;
  bool get isIron => this == iron || this == warpedIron;
  bool get isCopper => index >= copperOre.index && index <= copperIngot.index;
  bool get agesAfterMove => element || isCopper || popess;
  bool get popess => this == popessRow || this == popessColumn;
  bool get stamped => index >= stampedWand.index && index <= stampedCoin.index;
  bool get blankCard =>
      this == blank || stamped || this == cracked || this == press;
  bool acceptsTrace(ElementTile suit) =>
      blankCard && (!stamped || cardSuit == suit);
  bool absorbs(ElementTile suit) =>
      this == blank || stamped && cardSuit == suit;
  bool get pip => index <= coin.index;
  bool get grain => index >= salt.index && index <= legacyFresh.index;
  bool get isSulfur => index >= sulfur.index && index <= burning.index;
  bool get element => grain || isSulfur;
  bool get isPhosphorus =>
      index >= phosphorus.index && index <= phosphorusBlack.index;
  ElementTile? get nextPhosphorus => switch (this) {
    phosphorus => phosphorusRed,
    phosphorusRed => phosphorusViolet,
    phosphorusViolet => phosphorusBlack,
    _ => null,
  };
  bool get mixes => element || isCopper || this == mercury || this == nugget;
  bool get traceableElement => mixes || isPhosphorus;
  ElementTile get base => grain
      ? salt
      : isSulfur
      ? sulfur
      : isCopper
      ? copperOre
      : isPhosphorus
      ? phosphorus
      : this;
  ElementTile get goalKey => isIron ? iron : base;
  int get hits => switch (this) {
    phosphorus => 4,
    phosphorusViolet => 2,
    phosphorusRed || crystal => 3,
    semi || forming || legacySemi || iron => 2,
    _ => 1,
  };
  ElementTile get aged => switch (this) {
    popessRow => popessColumn,
    popessColumn => popessRow,
    copperOre => moltenCopper,
    moltenCopper => copperIngot,
    copperIngot => coin,
    sulfur => kindling,
    kindling => kindled,
    kindled => burning,
    salt => settling,
    settling => semi,
    semi => forming,
    forming => crystal,
    _ => this,
  };
  bool tracesWith(ElementTile other) =>
      traceableElement ? other.base == base : pip && this == other;
  bool get numbered => rank > 0;
  ElementTile filledCard(int rank) =>
      values.firstWhere((card) => card.cardSuit == this && card.rank == rank);
  ElementTile? get grown {
    if (pip) return filledCard(2);
    if (!numbered || rank >= 10) return null;
    return cardSuit!.filledCard(rank + 1);
  }

  static ElementTile read(String value) => values.firstWhere(
    (tile) => tile.symbol == value,
    orElse: () => throw FormatException('Unknown element tile: $value'),
  );
}

enum Companion {
  puppy,
  kitten,
  owlet,
  eaglet,
  ram,
  elephant,
  serpents,
  foals,
  magpie,
  moth,
  squirrel,
  lion,
}

class BoardTurn {
  BoardTurn(this.before, {required this.clockwise, this.legacyRotation = false})
    : after = BoardSize(before.rows, before.columns);

  final BoardSize before, after;
  final bool clockwise, legacyRotation;

  static bool isChoice(List<int> path) =>
      (path.length == 2 || path.length == 3) &&
      path.every((i) => i == path.first);

  int cell(int i) {
    final x = before.columnOf(i), y = before.rowOf(i);
    return clockwise
        ? after.cellAt(before.rows - y - 1, x)!
        : after.cellAt(y, before.columns - x - 1)!;
  }

  int? position(int? i) => i == null ? null : cell(i);

  int side(int direction) => (direction + (clockwise ? 1 : -1)) % 4;

  List<T> board<T>(List<T> source) {
    final moved = List<T>.of(source);
    for (final (i, value) in source.indexed) {
      moved[cell(i)] = value;
    }
    return moved;
  }

  Map<int, T> positions<T>(Map<int, T> source) =>
      source.map((i, value) => MapEntry(cell(i), value));

  Map<int, int> directions(Map<int, int> source, List<ElementTile> tiles) =>
      source.map(
        (i, value) => MapEntry(
          cell(i),
          legacyRotation || tiles[i].rotates ? side(value) : value,
        ),
      );
}

typedef Fence = (int, int);

Fence fenceBetween(int a, int b) => a < b ? (a, b) : (b, a);

Set<Fence> _readFences(List? data, BoardSize size, List<ElementTile> tiles) {
  if (data == null) return const {};
  final edges = <Fence>{};
  for (final entry in data.cast<String>()) {
    final cells = entry.split(' ').map(size.parseCell).toList();
    if (cells.length != 2 ||
        !size.neighbours(cells.first).contains(cells.last) ||
        cells.any((i) => tiles[i] == ElementTile.water) ||
        !edges.add(fenceBetween(cells.first, cells.last))) {
      throw FormatException('Invalid fence $entry');
    }
  }
  return Set.unmodifiable(edges);
}

enum LessonHint {
  mercury,
  copper,
  tin,
  iron,
  silver,
  lead,
  gold,
  phosphorus,
  sulfur,
  trace,
  square,
  slide,
  blank,
  salt,
  purification,
  gilding,
  stone,
  four,
  five,
  shutter,
  six,
  canal,
  press,
  seven,
  vine,
  eight,
  rite,
  nine,
  ink,
  shield,
  ten,
  mirror,
  flower,
  cogwheel,
  zinc,
}

final class LevelTuning {
  LevelTuning(Map<String, dynamic> data)
    : followUpChances = data['followUpChances'] as int? ?? 1,
      scrollRelease = data['scrollRelease'] as bool? ?? false,
      supportedMargin = data['supportedMargin'] as double? ?? .05,
      lessonCard = switch (data['lessonCard']) {
        {
          'move': final int move,
          'arrival': final int arrival,
          'piece': final String name,
        } =>
          (
            move: move,
            arrival: arrival,
            piece: ElementTile.values.byName(name),
          ),
        null => null,
        _ => throw const FormatException('Invalid lesson card'),
      },
      lessonSupply = {
        for (final e
            in (data['lessonSupply'] as Map<String, dynamic>? ?? const {})
                .entries)
          int.parse(e.key): {
            for (final item in (e.value as Map<String, dynamic>).entries)
              item.key: ElementTile.values.byName(item.value as String),
          },
      },
      hint = data['hint'] == null
          ? null
          : LessonHint.values.byName(data['hint'] as String),
      masterFloor = data['masterFloor'] as int?,
      blazingFloor = data['blazingFloor'] as int?,
      supportMoves = data['supportMoves'] as int?,
      supportSalt = data['supportSalt'] as int? ?? 0,
      supportAfter = data['supportAfter'] as int? ?? 15,
      supportEffort = data['supportEffort'] as int?,
      supportDisabled = data['supportDisabled'] as bool? ?? false;

  final LessonHint? hint;
  final int followUpChances;
  final bool scrollRelease;
  final double supportedMargin;
  final ({int move, int arrival, ElementTile piece})? lessonCard;
  final Map<int, Map<String, ElementTile>> lessonSupply;
  final int? masterFloor, blazingFloor, supportMoves, supportEffort;
  final int supportSalt, supportAfter;
  final bool supportDisabled;
}

class ElementLevel {
  final LevelTuning tuning;
  static const stagedSupplyLimit = 15;
  static const stagedElements = {
    ElementTile.salt,
    ElementTile.sulfur,
    ElementTile.copperOre,
  };

  static bool archiveLevel(Map<String, Object?> data) =>
      (int.tryParse(data['id'] as String? ?? '') ?? 0) >= 51;
  ElementLevel(
    Map<String, Object?> data,
    this.size,
    List<ElementTile> tiles, [
    this.stones = const {},
    this.triangles = const {},
  ]) : scrolls = Set.unmodifiable(
         ((data['scrolls'] as List?) ?? const []).cast<String>().map(
           size.parseCell,
         ),
       ),
       shutters = Set.unmodifiable(
         ((data['shutters'] as List?) ?? const []).cast<String>().map(
           size.parseCell,
         ),
       ),
       flowers = Set.unmodifiable(
         data['flowers'] == null
             ? {
                 for (final (i, tile) in tiles.indexed)
                   if (tile == ElementTile.flower) i,
               }
             : (data['flowers'] as List).cast<String>().map(size.parseCell),
       ),
       canals = _canals(data['canals'] as List?, size, tiles, triangles),
       gilding = data['gilding'] == true,
       fences = _readFences(data['fences'] as List?, size, tiles),
       vines = Set.unmodifiable({
         for (final label in data['vines'] as List? ?? const [])
           size.parseCell(label as String),
       }),
       opening = List.unmodifiable(
         tiles.map(
           (tile) => tile.grain || (tile.isSulfur && !archiveLevel(data))
               ? tile.base
               : tile,
         ),
       ),
       goals = Map.unmodifiable(
         (data['goals'] as Map<String, dynamic>).map(
           (key, value) => MapEntry(ElementTile.read(key), value as int),
         ),
       ),
       stains = Set.unmodifiable(
         ((data['ink'] as List?) ?? const []).cast<String>().map(
           size.parseCell,
         ),
       ),
       _harnesses = null,
       companion = data['activeCompanion'] as Companion?,
       start = data['activeCompanion'] == null
           ? null
           : size.parseCell((data['companion'] as Map)['start'] as String),
       secondStart = data['activeCompanion'] == Companion.foals
           ? size.parseCell((data['companion'] as Map)['second'] as String)
           : null,
       homeCell = data['activeCompanion'] == null
           ? null
           : size.parseCell((data['companion'] as Map)['home'] as String),
       archive = archiveLevel(data),
       diamondPractice = data['diamondPractice'] as bool? ?? false,
       optionalGuide = data['optionalGuide'] as bool? ?? false,
       reduceSetup = data['reduceSetup'] as bool? ?? false,
       stagedRefills = data['stagedRefills'] as bool? ?? false,
       copperEvery = data['copperEvery'] as int? ?? 0,
       popeArrival = data['popeArrival'] as int? ?? 0,
       facing = _directions(data['facing'], size),
       zincEvery = data['zincEvery'] as int? ?? 0,
       antimonyEvery = data['antimonyEvery'] as int? ?? 0,
       phosphorusEvery = data['phosphorusEvery'] as int? ?? 0,
       silverEvery = data['silverEvery'] as int? ?? 0,
       loversArrival = data['loversArrival'] as int? ?? 0,
       tinEvery = data['tinEvery'] as int? ?? 0,
       emperorArrival = data['emperorArrival'] as int? ?? 0,
       empressArrival = data['empressArrival'] as int? ?? 0,
       popessArrival = data['popessArrival'] as int? ?? 0,
       tuning = LevelTuning(
         data['tuning'] as Map<String, dynamic>? ?? const {},
       ),
       seed = data['seed'] as int,
       randomIntervals = Map.unmodifiable({
         for (final entry
             in (data['randomIntervals'] as Map? ?? const {}).entries)
           ElementTile.values.byName(entry.key as String): entry.value as int,
       }),
       maxRank = data['maxRank'] as int,
       saltEvery = data['saltEvery'] as int,
       saltStock = data['saltStock'] as int?,
       practiceFool = data['practiceFool'] == true,
       foolArrival = data['foolArrival'] as int,
       sulfurEvery = data['sulfurEvery'] as int? ?? 0,
       sulfurStock = data['sulfurStock'] as int?,
       magicianArrival = data['magicianArrival'] as int? ?? 0,
       sulfurLines = data['sulfurLines'] as bool? ?? false,
       guide = _paths(data['lesson'] as List, size),
       suggestions = _paths(
         data['afterLesson'] is List
             ? [...data['lesson'] as List, ...data['afterLesson'] as List]
             : data['suggestions'] as List? ?? const [],
         size,
       ) {
    final bands = goals[ElementTile.elastic];
    if (elasticEnds.length.isOdd ||
        bands != null && !legacyElastic && bands * 2 != elasticEnds.length) {
      throw const FormatException('Each elastic band needs two ends.');
    }
    final bells = tiles.where((t) => t == ElementTile.bell).length;
    if ((goals[ElementTile.bell] ?? 0) != 3 * bells) {
      throw const FormatException('A Bell requires exactly three hits.');
    }
    if (tiles.indexed.any(
          (p) => p.$2.directional != facing.containsKey(p.$1),
        ) ||
        facing.values.any((side) => side < 0 || side > 3)) {
      throw const FormatException(
        'Each directional obstacle needs one opening.',
      );
    }
    for (final tile in [
      ElementTile.shield,
      ElementTile.cogwheel,
      ElementTile.mirror,
      if (zincEvery == 0) ElementTile.zinc,
      if (antimonyEvery == 0) ElementTile.antimony,
    ]) {
      if ((goals[tile] ?? 0) > tiles.where((t) => t == tile).length) {
        throw const FormatException('Insufficient pieces for the goal.');
      }
    }
    if (shutters.length != ((data['shutters'] as List?)?.length ?? 0) ||
        data['flowers'] != null &&
            flowers.length != (data['flowers'] as List).length ||
        flowers.intersection(shutters).isNotEmpty ||
        scrolls.length != ((data['scrolls'] as List?)?.length ?? 0) ||
        scrolls.any(
          (i) =>
              !tiles[i].canHoldScroll ||
              flowers.contains(i) ||
              shutters.contains(i) ||
              vines.contains(i) ||
              stains.contains(i),
        ) ||
        [...flowers, ...shutters, ...scrolls].any(
          (i) =>
              tiles[i] == ElementTile.water ||
              i == start ||
              i == secondStart ||
              i == homeCell ||
              harnesses.contains(i),
        ) ||
        (goals[ElementTile.canal] ?? 0) != canalTarget ||
        (goals[ElementTile.scroll] ?? 0) != scrolls.length ||
        (goals[ElementTile.shutter] ?? shutters.length) != shutters.length ||
        (goals[ElementTile.flower] ?? flowers.length) != flowers.length ||
        (goals[ElementTile.gilding] ?? 0) > 0 &&
            (!gilding ||
                goals[ElementTile.gilding] !=
                    tiles.where((t) => t != ElementTile.water).length)) {
      throw const FormatException('Invalid board mark supply');
    }
    if (tiles.any(
          (t) => t.boardMark && t != ElementTile.flower || t.growingObstacle,
        ) ||
        (goals[ElementTile.vine] ?? vines.length) != vines.length ||
        (goals[ElementTile.fence] ?? fences.length) != fences.length ||
        (goals[ElementTile.ink] ?? stains.length) != stains.length) {
      throw const FormatException('Obstacle goals must match the opening.');
    }
    bool blocked(int i) =>
        scrolls.contains(i) ||
        flowers.contains(i) ||
        shutters.contains(i) ||
        i == start ||
        i == homeCell ||
        i == secondStart ||
        harnesses.contains(i);
    if (vines.length != ((data['vines'] as List?)?.length ?? 0) ||
        vines.any(
          (i) => !tiles[i].canHoldSpread || blocked(i) || stains.contains(i),
        )) {
      throw const FormatException('Vines need distinct exposed pieces.');
    }
    if (stains.length != ((data['ink'] as List?)?.length ?? 0) ||
        stains.any((i) => !tiles[i].canHoldSpread || blocked(i))) {
      throw const FormatException('Ink needs distinct exposed pieces.');
    }
    for (final entry in triangles.entries) {
      final cell = entry.key;
      final outlet = size.cellAt(
        size.columnOf(cell) + entry.value,
        size.rowOf(cell),
      );
      if (outlet == null ||
          opening[outlet] == ElementTile.water ||
          outlets.length != triangles.length) {
        throw const FormatException(
          'A triangle needs a distinct playable outlet.',
        );
      }
    }
    if (companion == Companion.foals &&
        ({start, secondStart, homeCell, ...harnesses}.length != 5 ||
            !tiles[secondStart!].pip ||
            harnesses.any(
              (i) => !size.neighbours(homeCell!).contains(i) || !tiles[i].pip,
            ))) {
      throw const FormatException(
        'Two foals need free harnesses beside the carriage.',
      );
    }
    final ingots = [
      for (final (i, t) in opening.indexed)
        if (t == ElementTile.lead) i,
    ];
    if ((goals[ElementTile.nugget] ?? 0) >
            2 * opening.where((t) => t == ElementTile.gold).length ||
        hasGold && maxRank == 0) {
      throw const FormatException(
        'Gold needs numbered cards and enough ingots.',
      );
    }
    if ((goals[ElementTile.lead] ?? 0) != ingots.length ||
        ingots.any(
          (i) =>
              size.rowOf(i) != 0 ||
              !refillLanes.any(
                (lane) =>
                    lane.last == i &&
                    lane.length == size.rows &&
                    !lane.contains(homeCell) &&
                    !lane.any(harnesses.contains),
              ),
        )) {
      throw const FormatException(
        'Lead needs a full column from the top to the exit.',
      );
    }
    if (hasCompanion && (!roomForCompanion || !_connectedAroundCompanion())) {
      throw const FormatException('Companions need space and connected paths.');
    }
    if (hasCompanion &&
        (guide.isNotEmpty ||
            start == homeCell ||
            !tiles[start!].pip ||
            !tiles[homeCell!].pip)) {
      throw const FormatException(
        'Companions need two distinct free suit cells.',
      );
    }
    if (randomIntervals.entries.any(
      (e) => e.key.pip || !refills(e.key) || e.value <= 0,
    )) {
      throw const FormatException(
        'Only supplied elements can change interval.',
      );
    }
    if (goals.isEmpty ||
        goals.values.any((n) => n <= 0) ||
        goals.keys.any((tile) => !tile.campaignGoal) ||
        goals.containsKey(ElementTile.salt) && saltEvery == 0 ||
        opening.any((tile) => tile.grain) && saltEvery == 0 ||
        stagedRefills &&
            stagedElements.any(
              (element) =>
                  (goals[element] ?? 0) > stagedSupplyLimit ||
                  opening.where((tile) => tile.goalKey == element).length >
                      stagedSupplyLimit,
            ) ||
        guide.any((path) => path.isEmpty) ||
        !{0, 3, 4, 5, 6, 7, 8, 9, 10}.contains(maxRank) ||
        saltEvery < 0 ||
        saltStock != null &&
            (saltEvery == 0 || stagedRefills || saltStock! < 2) ||
        sulfurEvery < 0 ||
        (sulfurStock ?? 1) <= 0 ||
        sulfurStock != null && sulfurEvery == 0 ||
        copperEvery < 0 ||
        tinEvery < 0 ||
        zincEvery < 0 ||
        antimonyEvery < 0 ||
        phosphorusEvery < 0 ||
        silverEvery < 0 ||
        loversArrival < 0 ||
        loversArrival > 0 &&
            {
              foolArrival,
              magicianArrival,
              popessArrival,
              empressArrival,
              emperorArrival,
              popeArrival,
            }.contains(loversArrival) ||
        popeArrival < 0 ||
        popeArrival > 0 &&
            {
              foolArrival,
              magicianArrival,
              popessArrival,
              empressArrival,
              emperorArrival,
            }.contains(popeArrival) ||
        emperorArrival < 0 ||
        emperorArrival > 0 &&
            {
              foolArrival,
              magicianArrival,
              popessArrival,
              empressArrival,
            }.contains(emperorArrival) ||
        empressArrival < 0 ||
        empressArrival > 0 &&
            {
              foolArrival,
              magicianArrival,
              popessArrival,
            }.contains(empressArrival) ||
        popessArrival < 0 ||
        popessArrival > 0 &&
            (popessArrival == magicianArrival ||
                popessArrival == foolArrival) ||
        magicianArrival < 0 ||
        magicianArrival > 0 && magicianArrival == foolArrival ||
        foolArrival < 0) {
      throw const FormatException('Invalid element level supply or goals.');
    }
  }

  ElementLevel.withGoals(ElementLevel source, Map<ElementTile, int> targets)
    : this._copy(source, Map.unmodifiable(targets));

  ElementLevel.turned(ElementLevel source, BoardTurn turn)
    : this._copy(source, source.goals, turn);

  ElementLevel._copy(ElementLevel source, this.goals, [BoardTurn? turn])
    : _harnesses = turn == null
          ? source._harnesses
          : source.harnesses.map(turn.cell).toSet(),
      size = turn?.after ?? source.size,
      opening = turn?.board(source.opening) ?? source.opening,
      scrolls = turn == null
          ? source.scrolls
          : source.scrolls.map(turn.cell).toSet(),
      flowers = turn == null
          ? source.flowers
          : source.flowers.map(turn.cell).toSet(),
      shutters = turn == null
          ? source.shutters
          : source.shutters.map(turn.cell).toSet(),
      canals = turn == null
          ? source.canals
          : List.unmodifiable([
              for (final route in source.canals)
                List<int>.unmodifiable(route.map(turn.cell)),
            ]),
      gilding = source.gilding,
      stains = turn == null
          ? source.stains
          : source.stains.map(turn.cell).toSet(),
      companion = source.companion,
      start = turn?.position(source.start) ?? source.start,
      homeCell = turn?.position(source.homeCell) ?? source.homeCell,
      secondStart = turn?.position(source.secondStart) ?? source.secondStart,
      stones = turn?.positions(source.stones) ?? source.stones,
      triangles = turn == null
          ? source.triangles
          : source.triangles.map(
              (i, direction) => MapEntry(
                turn.cell(i),
                turn.legacyRotation ? -direction : direction,
              ),
            ),
      tuning = source.tuning,
      seed = source.seed,
      randomIntervals = source.randomIntervals,
      maxRank = source.maxRank,
      saltEvery = source.saltEvery,
      practiceFool = source.practiceFool,
      foolArrival = source.foolArrival,
      sulfurEvery = source.sulfurEvery,
      magicianArrival = source.magicianArrival,
      saltStock = source.saltStock,
      sulfurStock = source.sulfurStock,
      sulfurLines = source.sulfurLines,
      archive = source.archive,
      diamondPractice = source.diamondPractice,
      optionalGuide = source.optionalGuide,
      reduceSetup = source.reduceSetup,
      stagedRefills = source.stagedRefills,
      tinEvery = source.tinEvery,
      popeArrival = source.popeArrival,
      facing = turn?.directions(source.facing, source.opening) ?? source.facing,
      zincEvery = source.zincEvery,
      antimonyEvery = source.antimonyEvery,
      phosphorusEvery = source.phosphorusEvery,
      silverEvery = source.silverEvery,
      loversArrival = source.loversArrival,
      popessArrival = source.popessArrival,
      copperEvery = source.copperEvery,
      empressArrival = source.empressArrival,
      emperorArrival = source.emperorArrival,
      fences = turn == null
          ? source.fences
          : {
              for (final (a, b) in source.fences)
                fenceBetween(turn.cell(a), turn.cell(b)),
            },
      vines = turn == null ? source.vines : source.vines.map(turn.cell).toSet(),
      guide = source.guide,
      suggestions = source.suggestions;

  final BoardSize size;
  final List<ElementTile> opening;
  final Set<int> scrolls;
  final Set<int> shutters, flowers;
  final List<List<int>> canals;
  late final Set<int> canalCells = Set.unmodifiable(
    canals.expand((route) => route),
  );
  int get canalTarget =>
      canals.fold<int>(0, (total, r) => total + r.length - 2);
  final bool gilding;
  late final hasMarks =
      scrolls.isNotEmpty ||
      shutters.isNotEmpty ||
      flowers.isNotEmpty ||
      gilding ||
      canals.isNotEmpty;
  final Set<int> stains;
  final Companion? companion;
  final int? start;
  final int? homeCell, secondStart;
  final Set<int>? _harnesses;
  late final harnesses =
      _harnesses ??
      <int>{
        if (companion == Companion.foals) ...[homeCell! - 1, homeCell! + 1],
      };
  late final hasGold = opening.contains(ElementTile.gold);
  late final hasLead = opening.contains(ElementTile.lead);
  Iterable<int> get _companionSpace sync* {
    for (final (cell, tile) in opening.indexed) {
      if (tile != ElementTile.water &&
          tile != ElementTile.bell &&
          tile != ElementTile.elastic &&
          tile != ElementTile.stone &&
          !tile.directional &&
          !tile.isIron) {
        yield cell;
      }
    }
  }

  bool get roomForCompanion =>
      size.columns >= 6 &&
      size.rows >= 6 &&
      size.cellCount >= 42 &&
      _companionSpace.length >= 36;

  bool _connectedAroundCompanion() {
    final remaining = _companionSpace.toSet()
      ..remove(start)
      ..remove(homeCell)
      ..remove(secondStart)
      ..removeAll(harnesses);
    final pending = [remaining.first];
    remaining.remove(pending.first);
    while (pending.isNotEmpty) {
      for (final next in size.neighbours(pending.removeLast())) {
        if (remaining.remove(next)) pending.add(next);
      }
    }
    return remaining.isEmpty;
  }

  bool get hasCompanion => companion != null;
  int? refillInterval(ElementTile tile) => switch (tile) {
    ElementTile.salt => saltEvery,
    ElementTile.sulfur => sulfurEvery,
    ElementTile.copperOre => copperEvery,
    ElementTile.tin => tinEvery,
    ElementTile.silver => silverEvery,
    ElementTile.phosphorus => phosphorusEvery,
    ElementTile.antimony => antimonyEvery,
    ElementTile.zinc => zincEvery,
    _ => null,
  };

  bool refills(ElementTile tile) => tile.pip || (refillInterval(tile) ?? 0) > 0;

  final Map<ElementTile, int> goals;
  late final hasObstacleCounter = goals.keys.any((t) => t.growingObstacle);
  late final bellCells = {
    for (final (i, t) in opening.indexed)
      if (t == ElementTile.bell) i,
  };
  final Map<int, int> stones;
  final Map<int, int> triangles;
  late final outlets = Map<int, int>.unmodifiable({
    for (final entry in triangles.entries)
      if (size.cellAt(
            size.columnOf(entry.key) + entry.value,
            size.rowOf(entry.key),
          )
          case final destination?
          when opening[destination] != ElementTile.water)
        destination: entry.value,
  });

  int upstream(int cell) => cell - size.columns - (outlets[cell] ?? 0);

  late final refillLanes = _lanes();

  List<List<int>> _lanes() {
    final lanes = <List<int>>[];
    final visited = <int>{};
    for (var row = size.rows - 1; row >= 0; row--) {
      for (var x = 0; x < size.columns; x++) {
        final lane = <int>[];
        for (
          var i = row * size.columns + x;
          i >= 0 && visited.add(i);
          i = upstream(i)
        ) {
          if (triangles.containsKey(i)) break;
          if (opening[i] != ElementTile.water) lane.add(i);
        }
        if (lane.isNotEmpty) lanes.add(List.unmodifiable(lane));
      }
    }
    return List.unmodifiable(lanes);
  }

  late final Set<int> ironCells = Set.unmodifiable({
    for (final (cell, tile) in opening.indexed)
      if (tile.isIron) cell,
  });
  final Map<ElementTile, int> randomIntervals;
  final int seed, maxRank, saltEvery, foolArrival, sulfurEvery, magicianArrival;
  final bool practiceFool;
  final int? saltStock, sulfurStock;
  final bool sulfurLines,
      archive,
      diamondPractice,
      optionalGuide,
      reduceSetup,
      stagedRefills;
  final int tinEvery, popeArrival, silverEvery, loversArrival;
  final Map<int, int> facing;
  final int antimonyEvery, phosphorusEvery, zincEvery;
  late final hasZinc = zincEvery > 0 || opening.contains(ElementTile.zinc);
  late final elasticEnds = {
    for (final (i, tile) in opening.indexed)
      if (tile == ElementTile.elastic) i,
  };
  bool get legacyElastic =>
      elasticEnds.length == 2 && goals[ElementTile.elastic] == 2;
  bool get hasElastic => elasticEnds.isNotEmpty;
  late final hasReactions =
      opening.any((t) => t.reactsOnHit) ||
      ElementTile.values.any((t) => t.reactsOnHit && refills(t));
  late final bool hasAntimony =
      antimonyEvery > 0 || opening.contains(ElementTile.antimony);
  late final bool hasPhosphorus =
      phosphorusEvery > 0 || opening.any((t) => t.isPhosphorus);
  late final bool hasSilver =
      silverEvery > 0 || opening.contains(ElementTile.silver);
  final int popessArrival, copperEvery, empressArrival, emperorArrival;
  final Set<Fence> fences;
  final Set<int> vines;
  late final Set<int> presses = Set.unmodifiable({
    for (final (cell, tile) in opening.indexed)
      if (tile == ElementTile.press) cell,
  });
  late final bool hasTin = tinEvery > 0 || opening.contains(ElementTile.tin);
  late final bool openingHasSulfur = opening.any((tile) => tile.isSulfur);
  final List<List<int>> guide, suggestions;

  int chooseRefillSeed(Random random) => random.nextInt(0x100000000);

  static Map<int, int> _directions(Object? value, BoardSize size) {
    if (value == null) return const {};
    if (value is! Map<String, dynamic> ||
        value.values.any((side) => side is! int)) {
      throw const FormatException(
        'Expected an obstacle direction for each cell.',
      );
    }
    return Map.unmodifiable(
      value.map((label, side) => MapEntry(size.parseCell(label), side as int)),
    );
  }

  static List<List<int>> _canals(
    List? data,
    BoardSize size,
    List<ElementTile> tiles,
    Map<int, int> triangles,
  ) {
    if (data == null || data.isEmpty) return const [];
    final capacity = switch (size.cellCount) {
      >= 64 => 3,
      >= 49 => 2,
      _ => 1,
    };
    if (data.length > capacity) {
      throw const FormatException('Too many canals for this board.');
    }
    final assigned = <int>{};
    final routes = <List<int>>[];
    for (final text in data) {
      if (text is! String) {
        throw const FormatException('Expected a canal route.');
      }
      final route = List<int>.unmodifiable(text.split(' ').map(size.parseCell));
      if (route.length < 3) {
        throw const FormatException('A canal needs two seeds and a gate.');
      }
      for (final (j, cell) in route.indexed) {
        if (!assigned.add(cell)) {
          throw FormatException(
            'Canal routes overlap at ${size.cellLabel(cell)}.',
          );
        }
        if (tiles[cell] == ElementTile.water || triangles.containsKey(cell)) {
          throw const FormatException('A canal needs playable squares.');
        }
        if (j > 0 && !size.neighbours(route[j - 1]).contains(cell)) {
          throw const FormatException('Canal squares must share an edge.');
        }
      }
      routes.add(route);
    }
    return List.unmodifiable(routes);
  }

  static List<List<int>> _paths(List paths, BoardSize size) {
    final routes = <List<int>>[];
    for (final text in paths.cast<String>()) {
      final path = List<int>.unmodifiable(text.split(' ').map(size.parseCell));
      routes.add(path);
      if (BoardTurn.isChoice(path)) {
        size = BoardSize(size.rows, size.columns);
      }
    }
    return List.unmodifiable(routes);
  }
}
