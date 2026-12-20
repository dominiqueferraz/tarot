import 'package:flutter/services.dart';

import '../campaign/cascade_audio.dart';
import 'stroke_checker.dart';

class ShapeFeedback {
  ShapeFeedback(this.onClose);

  static const _minimumHold = Duration(milliseconds: 150);

  final void Function(BoardSound) onClose;
  StrokeShape? _shape;
  Duration? _closedAt;

  void update(StrokeShape? shape, {Duration? at}) {
    if (_shape == shape) return;
    _shape = shape;
    _closedAt = shape == null ? null : at;
    switch (shape) {
      case StrokeShape.rectangle:
        HapticFeedback.mediumImpact();
        onClose(BoardSound.squareClose);
      case StrokeShape.diamond:
        HapticFeedback.heavyImpact();
        onClose(BoardSound.diamondClose);
      case null:
        break;
    }
  }

  void release(Duration? at) {
    final closedAt = _closedAt;
    if (at == null || closedAt == null || at - closedAt < _minimumHold) return;
    switch (_shape) {
      case StrokeShape.rectangle:
        HapticFeedback.lightImpact();
      case StrokeShape.diamond:
        HapticFeedback.mediumImpact();
      case null:
        break;
    }
  }
}
