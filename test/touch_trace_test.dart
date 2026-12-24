import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/diagnostics/touch_trace.dart';

void main() {
  test('retains down, release and chronological samples across wraparound', () {
    for (final count in [2, 48, 49, 88, 201]) {
      const start = Duration(seconds: 2);
      final trace = TouchTrace(start, 64);
      for (var i = 0; i < count; i++) {
        trace.add(start + Duration(milliseconds: i), Offset(i / 4, -8));
      }
      final touch = trace.encode();
      final bytes = ByteData.sublistView(
        base64Decode(touch['samples'] as String),
      );
      expect(bytes.lengthInBytes, lessThanOrEqualTo(288));
      expect(touch['dropped'], count > 48 ? count - 48 : null);
      final kept = [
        for (var i = 0; i < count; i++)
          if (i < 8 || i >= count - 40) i,
      ];
      for (final (index, sample) in kept.indexed) {
        expect(bytes.getUint16(index * 6), sample);
        expect(bytes.getInt16(index * 6 + 2), sample);
        expect(bytes.getInt16(index * 6 + 4), -32);
      }
    }
  });

  test(
    'long holds and positions beyond the board saturate without wrapping',
    () {
      final trace = TouchTrace(Duration.zero, 50)
        ..add(const Duration(minutes: 2), const Offset(-9000, 9000));
      expect(base64Decode(trace.encode()['samples'] as String), [
        255,
        255,
        128,
        0,
        127,
        255,
      ]);
    },
  );
}
