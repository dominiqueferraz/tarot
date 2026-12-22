import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/fool_fragments.dart';

void main() {
  test('the ten rewards tile the entire Fool engraving exactly once', () {
    final pieces = [
      for (var level = 1; level <= 10; level++)
        FoolFragment.byPhase[level.toString().padLeft(3, '0')]!.path,
    ];
    const area = foolJourneyArea;
    final counts = List.filled(pieces.length, 0);
    for (var y = area.top + .375; y < area.bottom; y++) {
      for (var x = area.left + .5; x < area.right; x++) {
        final point = Offset(x, y);
        var matches = 0;
        for (var i = 0; i < pieces.length; i++) {
          if (pieces[i].contains(point)) {
            counts[i]++;
            matches++;
          }
        }
        if (matches != 1) fail('$point belongs to $matches pieces');
      }
    }
    expect(counts, everyElement(isPositive));
  });
}
