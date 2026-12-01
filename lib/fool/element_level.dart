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
  coin4('O4', coin, 4);

  const ElementTile(this.symbol, [this.cardSuit, this.rank = 0]);
  final ElementTile? cardSuit;
  final int rank;
  final String symbol;
  bool get pip => index <= coin.index;
  bool get grain => index >= salt.index && index <= fractured.index;
  int get hits => switch (this) {
    crystal => 3,
    semi || forming || chipped => 2,
    _ => 1,
  };
  ElementTile get aged => switch (this) {
    salt => settling,
    settling => semi,
    semi => forming,
    forming => crystal,
    _ => this,
  };
  bool tracesWith(ElementTile other) =>
      grain ? other.grain : pip && this == other;
  bool get numbered => rank > 0;
  ElementTile filledCard(int rank) =>
      values.firstWhere((card) => card.cardSuit == this && card.rank == rank);
  static ElementTile read(String value) => values.firstWhere(
    (tile) => tile.symbol == value,
    orElse: () => throw FormatException('Unknown element tile: $value'),
  );
}

class ElementLevel {
  ElementLevel(Map<String, Object?> data, this.size, List<ElementTile> tiles)
    : opening = List.unmodifiable(
        tiles.map((tile) => tile.grain ? ElementTile.salt : tile),
      ),
      goals = Map.unmodifiable(
        (data['goals'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(ElementTile.read(key), value as int),
        ),
      ),
      seed = data['seed'] as int,
      maxRank = data['maxRank'] as int,
      saltEvery = data['saltEvery'] as int,
      foolArrival = data['foolArrival'] as int,
      guide = List.unmodifiable(
        (data['lesson'] as List).cast<String>().map(
          (path) => List<int>.unmodifiable(path.split(' ').map(size.parseCell)),
        ),
      ) {
    if (goals.isEmpty ||
        goals.values.any((n) => n <= 0) ||
        goals.keys.any((tile) => !tile.pip && tile != ElementTile.salt) ||
        goals.containsKey(ElementTile.salt) && saltEvery == 0 ||
        opening.any((tile) => tile.grain) && saltEvery == 0 ||
        guide.any((path) => path.isEmpty) ||
        !{0, 3, 4}.contains(maxRank) ||
        saltEvery < 0 ||
        foolArrival < 0) {
      throw const FormatException('Invalid element level supply or goals.');
    }
  }
  final BoardSize size;
  final List<ElementTile> opening;
  final Map<ElementTile, int> goals;
  final int seed, maxRank, saltEvery, foolArrival;
  final List<List<int>> guide;
}
