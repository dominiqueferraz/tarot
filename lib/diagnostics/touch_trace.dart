import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

class TouchTrace {
  TouchTrace(this.start, this.pitch, {this.decisionMs});

  final int? decisionMs;

  static const _head = 8;
  static const _tail = 40;
  static const _capacity = _head + _tail;
  static const _stride = 6;
  final Duration start;
  final double pitch;
  final _data = ByteData(_capacity * _stride);
  int _count = 0;
  bool multiple = false;

  int _slot(int index) =>
      index < _head ? index : _head + (index - _head) % _tail;

  int _coordinate(double value) =>
      (value * 256 / pitch).round().clamp(-32768, 32767);

  void add(Duration time, Offset position) {
    final offset = _slot(_count++) * _stride;
    final ms = (time.inMicroseconds - start.inMicroseconds) ~/ 1000;
    _data
      ..setUint16(offset, ms.clamp(0, 65535))
      ..setInt16(offset + 2, _coordinate(position.dx))
      ..setInt16(offset + 4, _coordinate(position.dy));
  }

  Map<String, Object> encode() {
    final bytes = _data.buffer.asUint8List();
    final dropped = _count - _capacity;
    final Uint8List samples;
    if (dropped <= 0) {
      samples = Uint8List.sublistView(bytes, 0, _count * _stride);
    } else {
      final split = _slot(_count) * _stride;
      final head = _head * _stride;
      samples = Uint8List(bytes.length)
        ..setRange(0, head, bytes)
        ..setRange(head, head + bytes.length - split, bytes, split)
        ..setRange(head + bytes.length - split, bytes.length, bytes, head);
    }
    return {
      'samples': base64Encode(samples),
      if (dropped > 0) 'dropped': dropped,
      if (multiple) 'multi': true,
    };
  }
}
