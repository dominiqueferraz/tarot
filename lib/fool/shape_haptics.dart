import 'package:flutter/services.dart';

class ShapeHaptics {
  static const _minimumHold = Duration(milliseconds: 150);

  bool _closed = false;
  Duration? _closedAt;

  void update(bool closed, {Duration? at}) {
    if (_closed == closed) return;
    _closed = closed;
    _closedAt = closed ? at : null;
    if (closed) HapticFeedback.lightImpact();
  }

  void release(Duration? at) {
    final closedAt = _closedAt;
    if (at != null && closedAt != null && at - closedAt >= _minimumHold) {
      HapticFeedback.mediumImpact();
    }
  }
}
