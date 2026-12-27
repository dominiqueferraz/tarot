import 'package:flutter/widgets.dart';

import 'puzzle_definition.dart';

abstract interface class ChapterPalette {
  Color get tint;
  Color get ink;
  Color get accent;
  Color get mist;
}

enum ChapterPainting implements ChapterPalette {
  fool(
    1,
    24,
    Color(0xFFF0DED7),
    Color(0xFF633E34),
    Color(0xFF9B604E),
    Color(0xFFF8EFEB),
    Color(0xFFF8F2F0),
    Color(0xFFEBD5CE),
  ),
  magician(
    25,
    50,
    Color(0xFFEBDDEE),
    Color(0xFF503959),
    Color(0xFF805988),
    Color(0xFFF6EFF8),
    Color(0xFFF7EFF8),
    Color(0xFFE7D7E8),
  ),
  popess(
    51,
    75,
    Color(0xFFE1ECEC),
    Color(0xFF294649),
    Color(0xFF4C7678),
    Color(0xFFEDF5F4),
    Color(0xFFF1F6F6),
    Color(0xFFD6E4E4),
  ),
  empress(
    76,
    100,
    Color(0xFFE9EBDE),
    Color(0xFF41492E),
    Color(0xFF6B794C),
    Color(0xFFF4F5EB),
    Color(0xFFF6F6EF),
    Color(0xFFE0E2D4),
  ),
  emperor(
    101,
    120,
    Color(0xFFE1DFE6),
    Color(0xFF3E3C49),
    Color(0xFF686579),
    Color(0xFFF1F0F4),
    Color(0xFFF0EFF2),
    Color(0xFFD4D3D9),
  ),
  pope(
    121,
    140,
    Color(0xFFEFDEE0),
    Color(0xFF61363E),
    Color(0xFF9C5A65),
    Color(0xFFF8EAED),
    Color(0xFFF7ECEF),
    Color(0xFFE6D3D7),
  ),
  lovers(
    141,
    160,
    Color(0xFFEFD9DF),
    Color(0xFF50142B),
    Color(0xFF872441),
    Color(0xFFFAEEF2),
    Color(0xFFFFF8F9),
    Color(0xFFEED6DE),
  ),
  chariot(
    161,
    180,
    Color(0xFFDCE8F5),
    Color(0xFF203E62),
    Color(0xFF416995),
    Color(0xFFF1F6FB),
    Color(0xFFF6F8FC),
    Color(0xFFD0E1F2),
  ),
  justice(
    181,
    200,
    Color(0xFFFFEABF),
    Color(0xFF59340E),
    Color(0xFF965900),
    Color(0xFFFFF4DC),
    Color(0xFFFFF6E4),
    Color(0xFFF8DEA4),
  ),
  hermit(
    201,
    220,
    Color(0xFFCFEDEC),
    Color(0xFF083C50),
    Color(0xFF086575),
    Color(0xFFE6F8F6),
    Color(0xFFEEF9F7),
    Color(0xFFB8DED9),
  ),
  wheel(
    221,
    240,
    Color(0xFFFFE3C7),
    Color(0xFF493B32),
    Color(0xFF914719),
    Color(0xFFFFF2E5),
    Color(0xFFFFF7EF),
    Color(0xFFF7CFA8),
  ),
  strength(
    241,
    260,
    Color(0xFFFCEAE6),
    Color(0xFF5B1337),
    Color(0xFF982354),
    Color(0xFFFFF5F4),
    Color(0xFFFFFAF7),
    Color(0xFFF4D8DA),
  );

  const ChapterPainting(
    this.first,
    this.last,
    this.tint,
    this.ink,
    this.accent,
    this.mist,
    this.sky,
    this.ground,
  );

  final int first, last;
  @override
  final Color tint, ink, accent, mist;
  final Color sky, ground;

  String get pathAsset => 'assets/art/path/$name.webp';
  static const aspectRatio = 2.0;

  static ChapterPainting? forLevel(int level) {
    for (final chapter in values) {
      if (level >= chapter.first && level <= chapter.last) return chapter;
    }
    return null;
  }

  static int? levelFor(PuzzleDefinition puzzle) => int.tryParse(puzzle.id);

  String setting(int level) {
    assert(level >= first && level <= last);
    final start = level == last ? last : level - (level - first) % 5;
    return start.toString().padLeft(3, '0');
  }

  String asset(int level) => 'assets/art/chapters/${setting(level)}.webp';
}

class PathBlend implements ChapterPalette {
  PathBlend(this.from, this.to, this.amount);
  final ChapterPainting from, to;
  final double amount;

  static PathBlend? at(List<PuzzleDefinition> puzzles, double position) {
    final lower = position.floor();
    final upper = position.ceil();
    if (lower == upper) return null;
    ChapterPainting? chapter(int i) =>
        ChapterPainting.forLevel(ChapterPainting.levelFor(puzzles[i]) ?? 0);
    final from = chapter(lower);
    final to = chapter(upper);
    if (from == null || to == null || from == to) return null;
    final t = position - lower;
    return PathBlend(from, to, t * t * (3 - 2 * t));
  }

  @override
  late final Color ink = Color.lerp(from.ink, to.ink, amount)!;
  @override
  late final Color accent = Color.lerp(from.accent, to.accent, amount)!;
  @override
  late final Color tint = Color.lerp(from.tint, to.tint, amount)!;
  @override
  late final Color mist = Color.lerp(from.mist, to.mist, amount)!;
}

class ChapterTheme extends InheritedTheme {
  const ChapterTheme({
    required this.chapter,
    this.blend,
    required super.child,
    super.key,
  });

  final ChapterPainting chapter;
  final PathBlend? blend;

  static ChapterTheme? themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ChapterTheme>();

  static ChapterPalette? paletteOf(BuildContext context) {
    final theme = themeOf(context);
    return theme?.blend ?? theme?.chapter;
  }

  static ChapterPainting? maybeOf(BuildContext context) =>
      themeOf(context)?.chapter;

  static ChapterPainting of(BuildContext context) =>
      maybeOf(context) ?? ChapterPainting.fool;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ChapterTheme(chapter: chapter, child: child);

  @override
  bool updateShouldNotify(ChapterTheme oldWidget) =>
      oldWidget.chapter != chapter || oldWidget.blend != blend;
}
