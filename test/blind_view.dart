typedef View = ({
  VisibleSize size,
  List<Tile> board,
  Map<Tile, int> goals,
  int moves,
  List<int>? hint,
  bool optional,
  int rank,
  bool diamonds,
  bool sparks,
  Set<int> anchored,
});

final class VisibleSize {
  const VisibleSize(
    this.columns,
    this.rows, [
    this.fences = const {},
    this.stains = const {},
    this.vines = const {},
    this.facing = const {},
    this.scrolls = const {},
    this.shutters = const {},
    this.openShutters = const {},
    this.flowers = const {},
    this.gilded = const {},
    this.gilding = false,
    this.halfOpenScrolls = const {},
    this.canalGates = const {},
    this.underScrolls = const {},
    this.scrollDirections = const {},
    this.bellMarks = const {},
    this.wallStrength = const {},
    this.lanes = const [],
    this.occupied = const {},
  ]);
  final Map<int, int> bellMarks;
  final Map<int, int> wallStrength;
  final List<List<int>> lanes;
  final Set<int> occupied;

  bool surface(int i) =>
      stains.contains(i) ||
      vines.contains(i) ||
      scrolls.contains(i) ||
      shutters.contains(i) ||
      flowers.contains(i);

  int durability(int i, Tile tile) =>
      bellMarks[i] ?? wallStrength[i] ?? tile.hits;
  final Map<int, int> facing;
  final Map<int, Tile> underScrolls;
  final Map<int, (int, int)> scrollDirections;
  final Set<int> canalGates;
  final Set<int> shutters, openShutters, flowers, gilded;
  final Set<int> scrolls, halfOpenScrolls;
  final bool gilding;
  final Set<int> vines;
  final Set<int> stains;
  final Set<(int, int)> fences;

  bool enclosed(int cell) =>
      fences.length >= 4 &&
      fences.contains((cell - columns, cell)) &&
      fences.contains((cell, cell + columns)) &&
      fences.contains((cell - 1, cell)) &&
      fences.contains((cell, cell + 1));

  bool blocked(int a, int b) {
    if (fences.isEmpty) return false;
    bool rail(int i, int j) => fences.contains(i < j ? (i, j) : (j, i));
    if (rowOf(a) == rowOf(b) || columnOf(a) == columnOf(b)) return rail(a, b);
    final across = cellAt(columnOf(b), rowOf(a))!;
    final down = cellAt(columnOf(a), rowOf(b))!;
    return (rail(a, across) || rail(across, b)) &&
        (rail(a, down) || rail(down, b));
  }

  bool crossesFence(List<int> corners) {
    if (fences.isEmpty) return false;
    for (var i = 0; i < corners.length; i++) {
      var cell = corners[i];
      final end = corners[(i + 1) % corners.length];
      final delta =
          (columnOf(end) - columnOf(cell)).sign +
          columns * (rowOf(end) - rowOf(cell)).sign;
      while (cell != end) {
        if (blocked(cell, cell + delta)) return true;
        cell += delta;
      }
    }
    return false;
  }

  final int columns;
  final int rows;

  int get cellCount => columns * rows;
  String cellLabel(int cell) {
    var column = columnOf(cell) + 1;
    var letters = '';
    while (column > 0) {
      column--;
      letters = String.fromCharCode(65 + column % 26) + letters;
      column ~/= 26;
    }
    return '$letters${rowOf(cell) + 1}';
  }

  int columnOf(int cell) => cell % columns;
  int rowOf(int cell) => cell ~/ columns;

  int? cellAt(int column, int row) {
    if (column < 0 || column >= columns || row < 0 || row >= rows) {
      return null;
    }
    return row * columns + column;
  }

  Iterable<int> neighbours(int cell) sync* {
    final column = columnOf(cell);
    final row = rowOf(cell);
    if (column > 0) yield cell - 1;
    if (column < columns - 1) yield cell + 1;
    if (row > 0) yield cell - columns;
    if (row < rows - 1) yield cell + columns;
  }
}

enum Tile {
  wand,
  cup,
  sword,
  coin,
  water,
  blank,
  fool,
  salt,
  semi,
  crystal,
  wand2(wand, 2),
  wand3(wand, 3),
  wand4(wand, 4),
  cup2(cup, 2),
  cup3(cup, 3),
  cup4(cup, 4),
  sword2(sword, 2),
  sword3(sword, 3),
  sword4(sword, 4),
  coin2(coin, 2),
  coin3(coin, 3),
  coin4(coin, 4),
  sulfur,
  kindled,
  stone,
  magician,
  wild,
  mercury,
  cracked,
  popessRow,
  popessColumn,
  wand5(wand, 5),
  cup5(cup, 5),
  sword5(sword, 5),
  coin5(coin, 5),
  copperOre,
  moltenCopper,
  copperIngot,
  wand6(wand, 6),
  cup6(cup, 6),
  sword6(sword, 6),
  coin6(coin, 6),
  empress,
  emperor,
  press,
  iron,
  warpedIron,
  tin,
  pope,
  wand7(wand, 7),
  cup7(cup, 7),
  sword7(sword, 7),
  coin7(coin, 7),
  silver,
  lovers,
  wand8(wand, 8),
  cup8(cup, 8),
  sword8(sword, 8),
  coin8(coin, 8),
  stampedWand(wand),
  stampedCup(cup),
  stampedSword(sword),
  stampedCoin(coin),
  lead,
  chariot,
  wand9(wand, 9),
  cup9(cup, 9),
  sword9(sword, 9),
  coin9(coin, 9),
  justice,
  wand10(wand, 10),
  cup10(cup, 10),
  sword10(sword, 10),
  coin10(coin, 10),
  gold,
  nugget,
  phosphorus,
  phosphorusRed,
  phosphorusViolet,
  phosphorusBlack,
  hermit,
  antimony,
  wheel,
  shield,
  cogwheel,
  mirror,
  bell,
  vine,
  fence,
  ink,
  zinc,
  elastic,
  strength,
  scroll,
  shutter,
  gilding,
  canal,
  flower;

  const Tile([this.cardSuit, this.rank = 0]);
  final Tile? cardSuit;
  final int rank;
  bool get isIron => this == iron || this == warpedIron;
  bool get isCopper => index >= copperOre.index && index <= copperIngot.index;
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
  bool get popess => this == popessRow || this == popessColumn;
  bool get stamped => index >= stampedWand.index && index <= stampedCoin.index;
  bool get blankCard =>
      this == blank || stamped || this == cracked || this == press;
  bool acceptsTrace(Tile suit) => blankCard && (!stamped || cardSuit == suit);
  bool absorbs(Tile suit) => this == blank || stamped && cardSuit == suit;
  bool get pip => index <= coin.index;
  bool get grain => index >= salt.index && index <= crystal.index;
  bool get isSulfur => index >= sulfur.index && index <= kindled.index;
  bool get element => grain || isSulfur;
  bool get isPhosphorus =>
      index >= phosphorus.index && index <= phosphorusBlack.index;
  bool get traceableElement =>
      element || isCopper || this == mercury || this == nugget || isPhosphorus;
  bool get purifiable =>
      traceableElement ||
      this == tin ||
      this == silver ||
      this == lead ||
      this == gold ||
      this == antimony ||
      this == zinc;
  bool get pipTarget => purifiable || isIron || this == stone;
  Tile get base => grain
      ? salt
      : isSulfur
      ? sulfur
      : isCopper
      ? copperOre
      : isPhosphorus
      ? phosphorus
      : this;
  Tile get goalKey => isIron ? iron : base;
  int get hits => switch (this) {
    phosphorus => 4,
    crystal || phosphorusRed => 3,
    phosphorusViolet => 2,
    semi || iron => 2,
    _ => 1,
  };
  bool tracesWith(Tile other) =>
      traceableElement ? other.base == base : pip && this == other;
  bool get numbered => rank > 0;
}
