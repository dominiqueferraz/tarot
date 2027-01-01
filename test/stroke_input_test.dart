import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/stroke_input.dart';

void main() {
  const size = BoardSize(5, 5);

  List<int> trace(List<Offset> points, {bool allowsDiamonds = true}) {
    final path = [
      size.cellAt(points.first.dx.floor(), points.first.dy.floor())!,
    ];
    for (var i = 1; i < points.length; i++) {
      sweepStroke(
        size,
        path,
        points[i - 1],
        points[i],
        strokeStart: points.first,
        allowsDiamonds: allowsDiamonds,
        visit: (cell) {
          path.add(cell);
          return true;
        },
      );
    }
    return path;
  }

  test('a short swipe can finish off centre in the adjacent cell', () {
    for (final end in [const Offset(1.22, 1.2), const Offset(.8, 2.22)]) {
      expect(trace([const Offset(.5, 1.5), end]), [
        size.parseCell('A2'),
        size.parseCell(end.dx > 1 ? 'B2' : 'A3'),
      ]);
    }
  });

  test('short angled starts register along either edge in every direction', () {
    for (final axis in const [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ]) {
      const origin = Offset(2.5, 2.5);
      final side = Offset(-axis.dy, axis.dx);
      for (final sign in [-1.0, 1.0]) {
        for (final skew in [0.0, .08, .14, .19]) {
          final start = origin + axis * .3 + side * ((.45 - skew) * sign);
          final end = origin + axis * .63 + side * (.45 * sign);
          expect(trace([start, end]), [
            size.parseCell('C3'),
            size.cellAt(2 + axis.dx.toInt(), 2 + axis.dy.toInt()),
          ]);
        }
      }
    }
  });

  test('short swipes reach the next cell near every border', () {
    for (final axis in const [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ]) {
      const origin = Offset(2.5, 2.5);
      for (final sign in [-1.0, 1.0]) {
        final side = Offset(-axis.dy, axis.dx) * sign;
        for (final diamonds in [false, true]) {
          expect(
            trace([
              origin + axis * .3 + side * .46,
              origin + axis * .55 + side * .495,
            ], allowsDiamonds: diamonds),
            [12, size.cellAt(2 + axis.dx.toInt(), 2 + axis.dy.toInt())],
          );
        }
      }
    }
  });

  test('a last small wobble does not lose a short swipe along a seam', () {
    for (final diamonds in [false, true]) {
      expect(
        trace(const [
          Offset(2.5, 2.99),
          Offset(2.98, 3.02),
          Offset(3.03, 3.05),
        ], allowsDiamonds: diamonds),
        [12, 13],
      );
    }
  });

  test('a turn can follow the outer edge and close near a corner', () {
    expect(
      trace(const [
        Offset(.005, .005),
        Offset(1.995, .005),
        Offset(1.995, 1.995),
        Offset(.005, 1.995),
        Offset(.005, .895),
      ]),
      [0, 1, 6, 5, 0],
    );
  });

  test('reversing along the border undoes the last step', () {
    final path = [0, 1, 2];
    sweepStroke(
      size,
      path,
      const Offset(2.5, .005),
      const Offset(1.95, .005),
      allowsDiamonds: true,
      visit: (cell) {
        expect(cell, 1);
        path.removeLast();
        return true;
      },
    );
    expect(path, [0, 1]);
  });

  test('fast three-card swipes tolerate slight drift along either edge', () {
    const origin = Offset(2.5, 2.5);
    for (final axis in const [
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
      Offset(0, -1),
    ]) {
      for (final sign in [-1.0, 1.0]) {
        final side = Offset(-axis.dy, axis.dx) * sign;
        for (final diamonds in [false, true]) {
          for (final sparse in [false, true]) {
            expect(
              trace([
                origin + side * .495,
                if (!sparse) origin + axis + side * .52,
                origin + axis * 1.75 + side * .55,
              ], allowsDiamonds: diamonds),
              [
                for (var i = 0; i <= 2; i++)
                  size.cellAt(2 + axis.dx.toInt() * i, 2 + axis.dy.toInt() * i),
              ],
            );
          }
        }
      }
    }
  });

  test('small changes of pressure along a seam do not start a turn', () {
    expect(
      trace(const [
        Offset(.5, 1.95),
        Offset(1.5, 2.03),
        Offset(1.51, 2.05),
        Offset(2.5, 2.04),
        Offset(2.5, 2.02),
      ]),
      [size.parseCell('A2'), size.parseCell('B2'), size.parseCell('C2')],
    );
  });

  test('a steep start can enter a side card before diamonds unlock', () {
    expect(
      trace(const [Offset(.8, 1.5), Offset(1.2, 1.14)], allowsDiamonds: false),
      [size.parseCell('A2'), size.parseCell('B2')],
    );
  });

  test('an off-centre diagonal passes the adjacent side cell', () {
    expect(trace(const [Offset(.7, 1.5), Offset(1.7, 2.5)]), [
      size.parseCell('A2'),
      size.parseCell('B3'),
    ]);
  });

  test('sampled diagonals keep their axis past a side cell', () {
    for (final dx in [-1.0, 1.0]) {
      for (final dy in [-1.0, 1.0]) {
        for (final offset in [Offset(.46 * dx, 0), Offset(0, .46 * dy)]) {
          final start = const Offset(2.5, 2.5) + offset;
          final step = Offset(dx, dy);
          expect(
            trace([
              start,
              start + step * .25 + offset * .03,
              start + step * .45 - offset * .02,
              start + step,
            ]),
            [12, size.cellAt(2 + dx.toInt(), 2 + dy.toInt())],
          );
        }
      }
    }
  });

  test('a sparse turn includes every cell through the bend', () {
    const start = Offset(.5, 1.5);
    const end = Offset(2.5, 4.5);
    expect(
      trace([start, const Offset(1.7, 1.5), const Offset(2.5, 2.3), end]),
      'A2 B2 C2 C3 C4 C5'.split(' ').map(size.parseCell).toList(),
    );
  });

  test('a fast bend crosses the inside edge of the corner card', () {
    expect(
      trace(const [
        Offset(.5, 1.5),
        Offset(1.6, 1.5),
        Offset(2.5, 2.4),
        Offset(2.5, 4.5),
      ]),
      'A2 B2 C2 C3 C4 C5'.split(' ').map(size.parseCell).toList(),
    );
  });

  test('skimming the shared corner does not invent a turn', () {
    expect(trace(const [Offset(.5, 1.5), Offset(1.5, 1.5), Offset(2.5, 2.5)]), [
      size.parseCell('A2'),
      size.parseCell('B2'),
    ]);
  });
}
