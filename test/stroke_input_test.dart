import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/stroke.dart';
import 'package:tarot_squared/fool/stroke_input.dart';

void main() {
  const size = BoardSize(5, 5);

  List<int> trace(List<Offset> points) {
    final path = [size.parseCell('A2')];
    for (var i = 1; i < points.length; i++) {
      sweepStroke(
        size,
        path,
        points[i - 1],
        points[i],
        allowsDiamonds: true,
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
