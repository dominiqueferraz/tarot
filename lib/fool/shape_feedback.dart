import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../campaign/cascade_audio.dart';
import 'stroke.dart';

enum BoardImpact { move, soft, shape, medium, heavy }

BoardImpact _impact(BoardSound? sound) => switch (sound) {
  BoardSound.breakStone ||
  BoardSound.breakIron ||
  BoardSound.shield ||
  BoardSound.cogwheel ||
  BoardSound.gold ||
  BoardSound.order ||
  BoardSound.advance ||
  BoardSound.revolution ||
  BoardSound.whirlwind ||
  BoardSound.leadDrop ||
  BoardSound.explosion => BoardImpact.heavy,
  BoardSound.block ||
  BoardSound.stone ||
  BoardSound.bend ||
  BoardSound.shatter ||
  BoardSound.root ||
  BoardSound.press ||
  BoardSound.stamp ||
  BoardSound.crack ||
  BoardSound.zincArc ||
  BoardSound.elastic ||
  BoardSound.antimony ||
  BoardSound.flash ||
  BoardSound.spark ||
  BoardSound.ingot ||
  BoardSound.bell ||
  BoardSound.crackedBell ||
  BoardSound.brokenBell ||
  BoardSound.rite ||
  BoardSound.grow ||
  BoardSound.equalize ||
  BoardSound.transmute ||
  BoardSound.attraction ||
  BoardSound.sweepRow ||
  BoardSound.sweepColumn ||
  BoardSound.award => BoardImpact.medium,
  BoardSound.reflect ||
  BoardSound.phosphorus ||
  BoardSound.chip ||
  BoardSound.wild ||
  BoardSound.absorb ||
  BoardSound.tin ||
  BoardSound.silver ||
  BoardSound.nugget ||
  BoardSound.slide ||
  BoardSound.wash ||
  BoardSound.ink ||
  BoardSound.spread ||
  BoardSound.burn ||
  BoardSound.kindle ||
  BoardSound.melt ||
  BoardSound.crystal ||
  BoardSound.mint ||
  BoardSound.copper ||
  BoardSound.mercury ||
  BoardSound.sulfur ||
  BoardSound.salt => BoardImpact.move,
  _ => BoardImpact.soft,
};

class BoardFeedback {
  BoardFeedback(this.onClose);

  static const _pulseSpacing = Duration(milliseconds: 100);

  final void Function(BoardSound) onClose;
  void Function(String, String)? report;
  bool _enabled = true;
  Timer? _releaseTimer;
  Timer? _cascadeTimer;
  final _pendingWaves = Queue<BoardSound?>();

  set enabled(bool value) {
    _enabled = value;
    if (!value) _cancelPulses();
  }

  void _cancelPulses() {
    _releaseTimer?.cancel();
    _cascadeTimer?.cancel();
    _pendingWaves.clear();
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

  void move({
    Map<String, Object>? timing,
    BoardSound? lead,
    BoardSound? detail,
  }) {
    final impact = switch ((_impact(lead), _impact(detail))) {
      (BoardImpact.heavy, _) || (_, BoardImpact.heavy) => BoardImpact.heavy,
      (BoardImpact.medium, _) || (_, BoardImpact.medium) => BoardImpact.medium,
      _ when lead == BoardSound.solitude || lead == BoardSound.shuffle =>
        BoardImpact.soft,
      _ => BoardImpact.move,
    };
    _send(impact, 'move', timing);
  }

  void event(BoardSound sound) => _send(_impact(sound), sound.name);

  void card() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _send(BoardImpact.soft, 'card');
    }
  }

  void pulse([BoardSound? accent]) => _send(_impact(accent), 'wave');

  void reducedMotionCascade(Iterable<BoardSound?> waves) {
    if (!_enabled) return;
    _pendingWaves.addAll(waves);
    _scheduleWave();
  }

  void _scheduleWave() {
    if (_pendingWaves.isEmpty ||
        (_releaseTimer?.isActive ?? false) ||
        (_cascadeTimer?.isActive ?? false)) {
      return;
    }
    _cascadeTimer = Timer(_pulseSpacing, () {
      pulse(_pendingWaves.removeFirst());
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
