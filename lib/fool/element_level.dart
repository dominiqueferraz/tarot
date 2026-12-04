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
  chipped('f'),
  fractured('g'),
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
  wild('*');

  const ElementTile(this.symbol, [this.cardSuit, this.rank = 0]);
  final ElementTile? cardSuit;
  final int rank;
  final String symbol;
  bool get pip => index <= coin.index;
  bool get grain => index >= salt.index && index <= fractured.index;
  bool get isSulfur => index >= sulfur.index && index <= burning.index;
  bool get element => grain || isSulfur;
  ElementTile get base => grain
      ? salt
      : isSulfur
      ? sulfur
      : this;
  ElementTile get goalKey => switch (rank) {
    2 => two,
    3 => three,
    4 => four,
    _ => base,
  };
  int get hits => switch (this) {
    crystal => 3,
    semi || forming || chipped => 2,
    _ => 1,
  };
  ElementTile get aged => switch (this) {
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
      element ? other.base == base : pip && this == other;
  bool get numbered => rank > 0;
  ElementTile filledCard(int rank) =>
      values.firstWhere((card) => card.cardSuit == this && card.rank == rank);
  static ElementTile read(String value) => values.firstWhere(
    (tile) => tile.symbol == value,
    orElse: () => throw FormatException('Unknown element tile: $value'),
  );
}

class ElementLevel {
  ElementLevel(
    Map<String, Object?> data,
    this.size,
    List<ElementTile> tiles, [
    this.stones = const {},
  ]) : opening = List.unmodifiable(tiles.map((tile) => tile.base)),
       goals = Map.unmodifiable(
         (data['goals'] as Map<String, dynamic>).map(
           (key, value) => MapEntry(ElementTile.read(key), value as int),
         ),
       ),
       seed = data['seed'] as int,
       maxRank = data['maxRank'] as int,
       saltEvery = data['saltEvery'] as int,
       foolArrival = data['foolArrival'] as int,
       sulfurEvery = data['sulfurEvery'] as int? ?? 0,
       magicianArrival = data['magicianArrival'] as int? ?? 0,
       sulfurLines = data['sulfurLines'] as bool? ?? false,
       guide = _paths(data['lesson'] as List, size),
       reserveLesson = _paths(
         data['reserveLesson'] as List? ?? const [],
         size,
       ) {
    if (goals.isEmpty ||
        goals.values.any((n) => n <= 0) ||
        goals.keys.any(
          (tile) =>
              !tile.pip &&
              tile != ElementTile.salt &&
              tile != ElementTile.sulfur &&
              tile != ElementTile.stone &&
              !(tile.numbered && tile.cardSuit == null && tile.rank <= maxRank),
        ) ||
        goals.containsKey(ElementTile.salt) && saltEvery == 0 ||
        opening.any((tile) => tile.grain) && saltEvery == 0 ||
        guide.any((path) => path.isEmpty) ||
        !{0, 3, 4}.contains(maxRank) ||
        saltEvery < 0 ||
        sulfurEvery < 0 ||
        magicianArrival < 0 ||
        magicianArrival > 0 && magicianArrival == foolArrival ||
        foolArrival < 0) {
      throw const FormatException('Invalid element level supply or goals.');
    }
  }
  final BoardSize size;
  final List<ElementTile> opening;
  final Map<ElementTile, int> goals;
  final Map<int, int> stones;
  final int seed, maxRank, saltEvery, foolArrival, sulfurEvery, magicianArrival;
  final bool sulfurLines;
  late final bool openingHasSulfur = opening.any((tile) => tile.isSulfur);
  final List<List<int>> guide, reserveLesson;

  static List<List<int>> _paths(List paths, BoardSize size) =>
      List.unmodifiable(
        paths.cast<String>().map(
          (path) => List<int>.unmodifiable(path.split(' ').map(size.parseCell)),
        ),
      );
}
