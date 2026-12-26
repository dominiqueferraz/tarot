import 'dart:math';

import 'stroke.dart';

enum ElementTile {
  wand('W'),
  cup('C'),
  sword('S'),
  coin('O'),
  water('.'),
  blank('_'),
  two('2', null, 2),
  three('3', null, 3),
  four('4', null, 4),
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
  frozenWand('w', wand),
  frozenCup('j', cup),
  frozenSword('s', sword),
  frozenCoin('o', coin),
  five('5', null, 5),
  wand5('W5', wand, 5),
  cup5('C5', cup, 5),
  sword5('S5', sword, 5),
  coin5('O5', coin, 5),
  copperOre('r'),
  moltenCopper('l'),
  copperIngot('i'),
  rootedWand('A', wand),
  rootedCup('B', cup),
  rootedSword('D', sword),
  rootedCoin('G', coin),
  six('6', null, 6),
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
  seven('7', null, 7),
  wand7('W7', wand, 7),
  cup7('C7', cup, 7),
  sword7('S7', sword, 7),
  coin7('O7', coin, 7),
  silver('z'),
  lovers('L'),
  eight('8', null, 8),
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
  nine('9', null, 9),
  wand9('W9', wand, 9),
  cup9('C9', cup, 9),
  sword9('S9', sword, 9),
  coin9('O9', coin, 9),
  justice('U'),
  ten('X', null, 10),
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
  hermit('Z');

  const ElementTile(this.symbol, [this.cardSuit, this.rank = 0]);
  final ElementTile? cardSuit;
  final int rank;
  final String symbol;
  bool get frozen => index >= frozenWand.index && index <= frozenCoin.index;
  bool get rooted => index >= rootedWand.index && index <= rootedCoin.index;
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
  ElementTile get goalKey => switch (rank) {
    2 => two,
    3 => three,
    4 => four,
    5 => five,
    6 => six,
    7 => seven,
    8 => eight,
    9 => nine,
    10 => ten,
    _ => isIron ? iron : base,
  };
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
    if (cardSuit case final suit?) return suit.filledCard(rank + 1);
    return values.firstWhere(
      (tile) => tile.cardSuit == null && tile.rank == rank + 1,
    );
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
}

class ElementLevel {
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
  ]) : roots = Set.unmodifiable({
         for (final (cell, tile) in tiles.indexed)
           if (tile.rooted) cell,
       }),
       opening = List.unmodifiable(
         tiles.map(
           (tile) => tile.grain || (tile.isSulfur && !archiveLevel(data))
               ? tile.base
               : tile.rooted
               ? tile.cardSuit!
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
       phosphorusEvery = data['phosphorusEvery'] as int? ?? 0,
       silverEvery = data['silverEvery'] as int? ?? 0,
       loversArrival = data['loversArrival'] as int? ?? 0,
       tinEvery = data['tinEvery'] as int? ?? 0,
       emperorArrival = data['emperorArrival'] as int? ?? 0,
       empressArrival = data['empressArrival'] as int? ?? 0,
       popessArrival = data['popessArrival'] as int? ?? 0,
       seed = data['seed'] as int,
       refillSeeds = List.unmodifiable(
         (data['refillSeeds'] as List? ?? const []).cast<int>(),
       ),
       maxRank = data['maxRank'] as int,
       saltEvery = data['saltEvery'] as int,
       saltStock = data['saltStock'] as int?,
       foolArrival = data['foolArrival'] as int,
       sulfurEvery = data['sulfurEvery'] as int? ?? 0,
       sulfurStock = data['sulfurStock'] as int?,
       magicianArrival = data['magicianArrival'] as int? ?? 0,
       sulfurLines = data['sulfurLines'] as bool? ?? false,
       guide = _paths(data['lesson'] as List, size),
       suggestions = _paths(data['suggestions'] as List? ?? const [], size) {
    if (stains.any((i) => !tiles[i].pip || i == start || i == homeCell)) {
      throw const FormatException('Ink needs a free suit card.');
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
    if (refillSeeds.any((seed) => seed < 0 || seed >= 0x100000000) ||
        refillSeeds.toSet().length != refillSeeds.length ||
        refillSeeds.length == 1 ||
        goals.isEmpty ||
        goals.values.any((n) => n <= 0) ||
        goals.keys.any(
          (tile) =>
              !tile.pip &&
              tile != ElementTile.salt &&
              tile != ElementTile.sulfur &&
              tile != ElementTile.stone &&
              tile != ElementTile.iron &&
              tile != ElementTile.tin &&
              tile != ElementTile.phosphorus &&
              tile != ElementTile.silver &&
              tile != ElementTile.nugget &&
              tile != ElementTile.lead &&
              tile != ElementTile.mercury &&
              tile != ElementTile.copperOre &&
              !(tile.numbered && tile.cardSuit == null && tile.rank <= maxRank),
        ) ||
        goals.containsKey(ElementTile.salt) && saltEvery == 0 ||
        opening.any((tile) => tile.grain) && saltEvery == 0 ||
        stagedRefills &&
            (opening.any(
                  (tile) => tile.numbered && goals.containsKey(tile.goalKey),
                ) ||
                stagedElements.any(
                  (element) =>
                      (goals[element] ?? 0) > stagedSupplyLimit ||
                      opening.where((tile) => tile.goalKey == element).length >
                          stagedSupplyLimit,
                )) ||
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
    : goals = Map.unmodifiable(targets),
      size = source.size,
      opening = source.opening,
      stains = source.stains,
      companion = source.companion,
      start = source.start,
      homeCell = source.homeCell,
      secondStart = source.secondStart,
      refillSeeds = source.refillSeeds,
      stones = source.stones,
      triangles = source.triangles,
      seed = source.seed,
      maxRank = source.maxRank,
      saltEvery = source.saltEvery,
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
      phosphorusEvery = source.phosphorusEvery,
      silverEvery = source.silverEvery,
      loversArrival = source.loversArrival,
      popessArrival = source.popessArrival,
      copperEvery = source.copperEvery,
      empressArrival = source.empressArrival,
      emperorArrival = source.emperorArrival,
      roots = source.roots,
      guide = source.guide,
      suggestions = source.suggestions;

  final BoardSize size;
  final List<ElementTile> opening;
  final Set<int> stains;
  final Companion? companion;
  final int? start;
  final int? homeCell, secondStart;
  late final harnesses = <int>{
    if (companion == Companion.foals) ...[homeCell! - 1, homeCell! + 1],
  };
  late final hasGold = opening.contains(ElementTile.gold);
  late final hasLead = opening.contains(ElementTile.lead);
  Iterable<int> get _companionSpace sync* {
    for (final (cell, tile) in opening.indexed) {
      if (tile != ElementTile.water &&
          tile != ElementTile.stone &&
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
  final Map<ElementTile, int> goals;
  final List<int> refillSeeds;
  final Map<int, int> stones;
  final Map<int, int> triangles;
  late final outlets = Map<int, int>.unmodifiable({
    for (final entry in triangles.entries) entry.key + entry.value: entry.value,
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
  final int seed, maxRank, saltEvery, foolArrival, sulfurEvery, magicianArrival;
  final int? saltStock, sulfurStock;
  final bool sulfurLines,
      archive,
      diamondPractice,
      optionalGuide,
      reduceSetup,
      stagedRefills;
  final int tinEvery, popeArrival, silverEvery, loversArrival;
  final int phosphorusEvery;
  late final bool hasPhosphorus =
      phosphorusEvery > 0 || opening.any((t) => t.isPhosphorus);
  late final bool hasSilver =
      silverEvery > 0 || opening.contains(ElementTile.silver);
  final int popessArrival, copperEvery, empressArrival, emperorArrival;
  final Set<int> roots;
  late final Set<int> presses = Set.unmodifiable({
    for (final (cell, tile) in opening.indexed)
      if (tile == ElementTile.press) cell,
  });
  late final bool hasTin = tinEvery > 0 || opening.contains(ElementTile.tin);
  late final bool openingHasSulfur = opening.any((tile) => tile.isSulfur);
  final List<List<int>> guide, suggestions;

  int chooseRefillSeed(Random random) => refillSeeds.isEmpty
      ? random.nextInt(0x100000000)
      : refillSeeds[random.nextInt(refillSeeds.length)];

  static List<List<int>> _paths(List paths, BoardSize size) =>
      List.unmodifiable(
        paths.cast<String>().map(
          (path) => List<int>.unmodifiable(path.split(' ').map(size.parseCell)),
        ),
      );
}
