import 'dart:async';

import 'package:flutter/services.dart';

import '../campaign/cascade_audio.dart';
import 'stroke_checker.dart';

class ShapeFeedback {
  ShapeFeedback(this.onClose);

  static const _pulseSpacing = Duration(milliseconds: 100);

  final void Function(BoardSound) onClose;
  StrokeShape? _shape;
  Duration? _closedAt;

  void update(StrokeShape? shape, {Duration? at}) {
    if (_shape == shape) return;
    _shape = shape;
    _closedAt = shape == null ? null : at;
    if (shape == null) return;
    HapticFeedback.vibrate();
    onClose(
      shape == StrokeShape.diamond
          ? BoardSound.diamondClose
          : BoardSound.squareClose,
    );
  }

  void release(Duration? at) {
    final closedAt = _closedAt;
    if (at == null || closedAt == null) return;
    final elapsed = at - closedAt;
    if (elapsed >= _pulseSpacing) {
      HapticFeedback.vibrate();
    } else {
      Timer(_pulseSpacing - elapsed, HapticFeedback.vibrate);
    }
  }
}
