import 'package:flutter/widgets.dart';

import '../display_card.dart';

enum FragmentSeries {
  fool(DisplayCard.fool, 1, 19),
  magician(DisplayCard.magician, 25, 45),
  popess(DisplayCard.popess, 51, 70),
  empress(DisplayCard.empress, 76, 95),
  emperor(DisplayCard.emperor, 101, 115),
  pope(DisplayCard.pope, 121, 135),
  lovers(DisplayCard.lovers, 141, 155),
  chariot(DisplayCard.chariot, 161, 175),
  justice(DisplayCard.justice, 181, 195),
  hermit(DisplayCard.hermit, 201, 215),
  wheel(DisplayCard.wheelOfFortune, 221, 235),
  strength(DisplayCard.strength, 241, 255);

  const FragmentSeries(this.card, this.first, this.reveal);

  final DisplayCard card;
  final int first;
  final int reveal;

  int levelFor(FoolFragment piece) => _rewardLevels[piece.index];

  List<int> get _rewardLevels => switch (this) {
    FragmentSeries.fool => const [1, 3, 5, 7, 9, 12, 13, 14, 15, 18],
    FragmentSeries.magician => const [25, 29, 30, 33, 34, 35, 39, 41, 42, 44],
    FragmentSeries.popess => const [51, 53, 54, 55, 56, 63, 64, 66, 68, 69],
    FragmentSeries.empress => const [76, 77, 79, 80, 81, 83, 85, 89, 90, 94],
    FragmentSeries.emperor => const [
      101,
      104,
      106,
      108,
      109,
      110,
      111,
      112,
      113,
      114,
    ],
    FragmentSeries.pope => const [
      121,
      122,
      123,
      124,
      127,
      128,
      129,
      131,
      133,
      134,
    ],
    FragmentSeries.lovers => const [
      141,
      142,
      143,
      144,
      145,
      146,
      148,
      150,
      152,
      154,
    ],
    FragmentSeries.chariot => const [
      161,
      162,
      163,
      165,
      166,
      169,
      170,
      171,
      172,
      174,
    ],
    FragmentSeries.justice => const [
      181,
      182,
      186,
      187,
      189,
      190,
      191,
      192,
      193,
      194,
    ],
    FragmentSeries.hermit => const [
      201,
      202,
      203,
      206,
      208,
      210,
      211,
      212,
      213,
      214,
    ],
    FragmentSeries.wheel => const [
      221,
      224,
      225,
      226,
      227,
      229,
      230,
      231,
      233,
      234,
    ],
    FragmentSeries.strength => const [
      241,
      242,
      243,
      245,
      246,
      247,
      249,
      251,
      253,
      254,
    ],
  };

  static final byCard = {for (final series in values) series.card: series};

  static final byReveal = {for (final series in values) series.reveal: series};

  static final byLevel = {
    for (final series in values)
      for (var level = series.first; level < series.reveal; level++)
        level: series,
  };

  static final pieces = {
    for (final series in values)
      for (final piece in FoolFragment.values) series.levelFor(piece): piece,
  };

  Set<FoolFragment> earned(Iterable<int> completed) => {
    for (final level in completed)
      if (byLevel[level] == this) ?pieces[level],
  };
}

enum FoolFragment {
  trail(2, 0),
  sun(0, 0),
  millstream(3, 1),
  scroll(1, 2),
  fare(2, 1),
  bundle(1, 1),
  channels(3, 0),
  star(0, 1),
  dog(1, 0),
  sail(3, 2);

  const FoolFragment(this.row, this.column);

  final int row;
  final int column;

  Path get path {
    final columns = row.isEven ? 2 : 3;
    final width = foolJourneyArea.width / columns;
    final height = foolJourneyArea.height / 4;
    final left = foolJourneyArea.left + column * width;
    final right = left + width;
    final top = foolJourneyArea.top + row * height;
    final bottom = top + height;
    final path = Path()..moveTo(left, top);

    void horizontal(int seam, double y, double direction) {
      if (seam == 0 || seam == 4) return;
      final centers = [foolJourneyArea.left + 36, foolJourneyArea.right - 36];
      for (final x in direction > 0 ? centers : centers.reversed) {
        if (x < left || x > right) continue;
        final up = (x < foolJourneyArea.center.dx) == seam.isOdd;
        _tab(path, Offset(x, y), Offset(direction, 0), Offset(0, up ? -1 : 1));
      }
    }

    void vertical(int seam, double x, double direction) {
      if (seam == 0 || seam == columns) return;
      final outward = (row + seam).isEven;
      _tab(
        path,
        Offset(x, top + height / 2),
        Offset(0, direction),
        Offset(outward ? 1 : -1, 0),
      );
    }

    horizontal(row, top, 1);
    path.lineTo(right, top);
    vertical(column + 1, right, 1);
    path.lineTo(right, bottom);
    horizontal(row + 1, bottom, -1);
    path.lineTo(left, bottom);
    vertical(column, left, -1);
    return path..close();
  }
}

void _tab(Path path, Offset center, Offset along, Offset normal) {
  Offset point(double x, double y) => center + along * x + normal * y;
  void curve(Offset a, Offset b, Offset end) =>
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);

  final start = point(-14, 0);
  path.lineTo(start.dx, start.dy);
  curve(point(-2, 0), point(-11, 5), point(-11, 11));
  curve(point(-11, 23), point(11, 23), point(11, 11));
  curve(point(11, 5), point(2, 0), point(14, 0));
}

const foolJourneyArea = Rect.fromLTWH(14, 29, 212, 303);
