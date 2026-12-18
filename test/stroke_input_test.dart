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

  test('a sparse turn includes every cell through the bend', () {
    const start = Offset(.5, 1.5);
    const end = Offset(2.5, 4.5);
    expect(
      trace([start, const Offset(1.7, 1.5), const Offset(2.5, 2.3), end]),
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
