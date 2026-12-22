import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../campaign/cascade_audio.dart';
import 'stroke.dart';

class BoardFeedback {
  BoardFeedback(this.onClose);

  static const _pulseSpacing = Duration(milliseconds: 100);

  final void Function(BoardSound) onClose;
  bool _enabled = true;
  Timer? _releaseTimer;

  set enabled(bool value) {
    _enabled = value;
    if (!value) _releaseTimer?.cancel();
  }

  void dispose() => _releaseTimer?.cancel();

  void move({required bool power}) {
    if (!_enabled) return;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      if (power) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    } else if (power) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void place() {
    if (_enabled) HapticFeedback.mediumImpact();
  }

  void finish({required bool won}) {
    if (!_enabled) return;
    if (won) {
      HapticFeedback.successNotification();
    } else {
      HapticFeedback.warningNotification();
    }
  }

  static Future<void> _shapePulse() =>
      defaultTargetPlatform == TargetPlatform.iOS
      ? HapticFeedback.heavyImpact()
      : HapticFeedback.vibrate();

  StrokeShape? _shape;
  Duration? _closedAt;

  void update(StrokeShape? shape, {Duration? at}) {
    if (_shape == shape) return;
    _shape = shape;
    _closedAt = shape == null ? null : at;
    if (shape == null) return;
    if (_enabled) _shapePulse();
    onClose(
      shape == StrokeShape.diamond
          ? BoardSound.diamondClose
          : BoardSound.squareClose,
    );
  }

  void release(Duration? at) {
    final closedAt = _closedAt;
    if (!_enabled || at == null || closedAt == null) return;
    _releaseTimer?.cancel();
    final elapsed = at - closedAt;
    if (elapsed >= _pulseSpacing) {
      _shapePulse();
    } else {
      _releaseTimer = Timer(_pulseSpacing - elapsed, _shapePulse);
    }
  }
}
