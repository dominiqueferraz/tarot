import 'package:flutter/widgets.dart';

import '../display_card.dart';

enum FragmentSeries {
  fool(DisplayCard.fool, 1, 21),
  magician(DisplayCard.magician, 25, 46),
  popess(DisplayCard.popess, 51, 66),
  empress(DisplayCard.empress, 76, 91),
  emperor(DisplayCard.emperor, 101, 111),
  pope(DisplayCard.pope, 121, 131),
  lovers(DisplayCard.lovers, 141, 151),
  chariot(DisplayCard.chariot, 161, 171),
  justice(DisplayCard.justice, 181, 191),
  hermit(DisplayCard.hermit, 201, 211),
  wheel(DisplayCard.wheelOfFortune, 221, 231),
  strength(DisplayCard.strength, 241, 251);

  const FragmentSeries(this.card, this.first, this.reveal);

  final DisplayCard card;
  final int first;
  final int reveal;

  int levelFor(FoolFragment piece) =>
      first +
      (piece.index * (reveal - first - 1) / (FoolFragment.values.length - 1))
          .round();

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
  knot(1, 2),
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
