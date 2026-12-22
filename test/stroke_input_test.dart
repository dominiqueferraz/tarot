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
