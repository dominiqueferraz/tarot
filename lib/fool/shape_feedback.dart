import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../campaign/cascade_audio.dart';
import 'stroke.dart';

enum BoardImpact { move, soft, shape, medium, heavy }

class BoardFeedback {
  BoardFeedback(this.onClose);

  static const _pulseSpacing = Duration(milliseconds: 100);

  final void Function(BoardSound) onClose;
  bool _enabled = true;
  Timer? _releaseTimer;
  Timer? _cascadeTimer;
  int _pendingWaves = 0;

  set enabled(bool value) {
    _enabled = value;
    if (!value) _cancelPulses();
  }

  void _cancelPulses() {
    _releaseTimer?.cancel();
    _cascadeTimer?.cancel();
    _pendingWaves = 0;
  }

  void dispose() => _cancelPulses();

  static const _haptics = OptionalMethodChannel('tarot/haptics');

  static Future<void> impact(BoardImpact cue) async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        if (await _haptics.invokeMethod<bool>('impact', cue.name) == true) {
          return;
        }
      } on PlatformException {
        return _systemImpact(cue);
      }
    }
    return _systemImpact(cue);
  }

  static Future<void> _systemImpact(BoardImpact cue) => switch (cue) {
    BoardImpact.move => HapticFeedback.lightImpact(),
    BoardImpact.soft => HapticFeedback.selectionClick(),
    BoardImpact.shape || BoardImpact.medium => HapticFeedback.mediumImpact(),
    BoardImpact.heavy => HapticFeedback.heavyImpact(),
  };

  void move() {
    if (_enabled) impact(BoardImpact.move);
  }

  void pulse() {
    if (_enabled) impact(BoardImpact.soft);
  }

  void reducedMotionCascade(int waves) {
    if (!_enabled || waves <= 0) return;
    _pendingWaves += waves;
    _scheduleWave();
  }

  void _scheduleWave() {
    if (_pendingWaves == 0 ||
        (_releaseTimer?.isActive ?? false) ||
        (_cascadeTimer?.isActive ?? false)) {
      return;
    }
    _cascadeTimer = Timer(_pulseSpacing, () {
      _pendingWaves--;
      pulse();
      _scheduleWave();
    });
  }

  void finish({required bool won}) {
    if (!_enabled) return;
    if (won) {
      HapticFeedback.successNotification();
    } else {
      HapticFeedback.warningNotification();
    }
  }

  StrokeShape? _shape;
  Duration? _closedAt;

  void update(StrokeShape? shape, {Duration? at}) {
    if (_shape == shape) return;
    _shape = shape;
    _closedAt = shape == null ? null : at;
    if (shape == null) return;
    if (_enabled) impact(BoardImpact.shape);
    onClose(
      shape == StrokeShape.diamond
          ? BoardSound.diamondClose
          : BoardSound.squareClose,
    );
  }

  void release(Duration? at) {
    final closedAt = _closedAt;
    if (!_enabled || _shape == null) return;
    _releaseTimer?.cancel();
    final elapsed = at == null || closedAt == null
        ? Duration.zero
        : at - closedAt;
    if (elapsed >= _pulseSpacing) {
      impact(BoardImpact.shape);
    } else {
      _releaseTimer = Timer(_pulseSpacing - elapsed, () {
        impact(BoardImpact.shape);
        _scheduleWave();
      });
    }
  }
}
