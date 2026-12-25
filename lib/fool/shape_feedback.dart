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
  void Function(String, String)? report;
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

  static Future<void> impact(
    BoardImpact cue, {
    ValueChanged<String>? result,
  }) async {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (ios) {
      try {
        if (await _haptics.invokeMethod<bool>('impact', cue.name) == true) {
          result?.call('core');
          return;
        }
      } on PlatformException {
        return _systemImpact(cue, result, 'fallback');
      }
    }
    return _systemImpact(cue, result, ios ? 'fallback' : 'system');
  }

  static Future<void> _systemImpact(
    BoardImpact cue,
    ValueChanged<String>? result,
    String route,
  ) async {
    try {
      await _sendSystem(cue);
      result?.call(route);
    } on PlatformException {
      result?.call('error');
    } on MissingPluginException {
      result?.call('unavailable');
    }
  }

  void _send(BoardImpact cue, String name, [Map<String, Object>? timing]) {
    final record = report;
    void result(String route) {
      if (timing == null) record?.call('haptics', '$name.$route');
      timing?['haptic'] = route;
    }

    if (!_enabled) {
      result('disabled');
      return;
    }
    timing?['haptic'] = 'pending';
    impact(cue, result: result);
  }

  static Future<void> _sendSystem(BoardImpact cue) => switch (cue) {
    BoardImpact.move => HapticFeedback.lightImpact(),
    BoardImpact.soft => HapticFeedback.selectionClick(),
    BoardImpact.shape || BoardImpact.medium => HapticFeedback.mediumImpact(),
    BoardImpact.heavy => HapticFeedback.heavyImpact(),
  };

  void move([Map<String, Object>? timing]) =>
      _send(BoardImpact.move, 'move', timing);

  void card() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _send(BoardImpact.soft, 'card');
    }
  }

  void pulse() => _send(BoardImpact.soft, 'wave');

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
    final name = won ? 'success' : 'warning';
    report?.call('haptics', _enabled ? '$name.requested' : '$name.disabled');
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
    _send(BoardImpact.shape, 'close');
    onClose(
      shape == StrokeShape.diamond
          ? BoardSound.diamondClose
          : BoardSound.squareClose,
    );
  }

  void release(Duration? at, [Map<String, Object>? timing]) {
    final closedAt = _closedAt;
    if (_shape == null) return;
    if (!_enabled) {
      _send(BoardImpact.shape, 'release', timing);
      return;
    }
    _releaseTimer?.cancel();
    final elapsed = at == null || closedAt == null
        ? Duration.zero
        : at - closedAt;
    if (elapsed >= _pulseSpacing) {
      _send(BoardImpact.shape, 'release', timing);
    } else {
      timing?['haptic'] = 'scheduled';
      _releaseTimer = Timer(_pulseSpacing - elapsed, () {
        _send(BoardImpact.shape, 'release', timing);
        _scheduleWave();
      });
    }
  }
}
