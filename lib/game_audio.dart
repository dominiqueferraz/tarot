import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

typedef AudioLevels = ({int music, int effects});

const silentLevels = (music: 0, effects: 0);

String? campaignCue(int phase) => switch (phase) {
  >= 1 && <= 5 => 'the-fools-step',
  >= 6 && <= 10 => 'quay-at-dusk',
  >= 11 && <= 15 => 'cast-off',
  >= 16 && <= 20 => 'the-counterweight',
  >= 21 && <= 24 => 'far-bank',
  >= 25 && <= 29 => 'sleight-of-hand',
  >= 30 && <= 34 => 'the-hidden-passage',
  >= 35 && <= 39 => 'pilot-light',
  >= 40 && <= 44 => 'missed-cue',
  >= 45 && <= 50 => 'before-the-sign-is-lit',
  _ => null,
};

class GameAudio extends ValueNotifier<AudioLevels> {
  GameAudio([super.value = silentLevels, this.save]);

  final Future<void> Function(AudioLevels)? save;
  static const _mixHeadroomGain = 0.88;
  final _engine = SoLoud.instance;
  Future<void> _pending = Future.value();
  Future<void> _saving = Future.value();
  AudioSession? _session;
  StreamSubscription<AudioInterruptionEvent>? _interruptions;
  StreamSubscription<void>? _unplugged;
  String? _cue, _loaded;
  AudioSource? _music, _effect;
  SoundHandle? _loop, _hit;
  Timer? _previewTimer;
  bool _musicPreview = false, _effectRequested = false;
  bool _foreground = true, _interrupted = false, _needsGesture = false;
  bool _active = false, _closed = false;

  String? get _track => _cue ?? (_musicPreview ? campaignCue(1) : null);
  bool get _audible =>
      !_closed && _foreground && !_interrupted && !_needsGesture;
  bool get _wantMusic => _track != null && value.music > 0;
  bool get _wantEffects =>
      (_cue != null || _previewTimer != null) && value.effects > 0;

  void setLevels(AudioLevels levels) {
    if (value == levels) return;
    value = levels;
    _saving = _saving.then((_) async {
      try {
        await save?.call(levels);
      } on PlatformException catch (e) {
        debugPrint('Could not save audio volume: ${e.code}');
      }
    });
    _update();
  }

  void enter(int phase) {
    _clearPreview();
    _cue = campaignCue(phase);
    _needsGesture = false;
    _update();
  }

  void leave() {
    _cue = null;
    _clearPreview();
    _update();
  }

  void trace() {
    if (!_audible || !_wantEffects) return;
    _effectRequested = true;
    _update();
  }

  void preview({required bool music}) {
    _clearPreview();
    if (!_foreground || (music ? value.music : value.effects) == 0) {
      _update();
      return;
    }
    _needsGesture = false;
    _musicPreview = music;
    _effectRequested = !music;
    _previewTimer = Timer(Duration(seconds: music ? 6 : 2), stopPreview);
    _update();
  }

  void _clearPreview() {
    _previewTimer?.cancel();
    _previewTimer = null;
    _musicPreview = false;
    _effectRequested = false;
  }

  void stopPreview() {
    _clearPreview();
    _update();
  }

  void foreground(bool active) {
    if (_foreground == active) return;
    _foreground = active;
    if (!active) _clearPreview();
    _update();
  }

  void _onInterruption(AudioInterruptionEvent event) {
    if (event.begin) {
      _clearPreview();
      if (defaultTargetPlatform == TargetPlatform.android &&
          event.type == AudioInterruptionType.unknown) {
        _needsGesture = true;
        _interrupted = false;
        _active = false;
      } else {
        _interrupted = true;
      }
    } else if (_interrupted) {
      _interrupted = false;
      if (event.type == AudioInterruptionType.unknown) _needsGesture = true;
      _active = false;
    } else {
      return;
    }
    _update();
  }

  void _update() {
    _pending = _pending.then((_) => _sync()).catchError((Object error) {
      debugPrint('Campaign audio: $error');
    });
  }

  Future<AudioSource> _load(String name) async {
    final path = 'assets/audio/$name.flac';
    final data = await rootBundle.load(path);
    return _engine.loadMem(path, Uint8List.sublistView(data));
  }

  Future<void> _sync() async {
    final track = _track;
    if (_loaded != track || _closed) {
      if (_music case final source?) await _engine.disposeSource(source);
      _music = null;
      _loop = null;
      _loaded = null;
    }
    if (!_audible || !_wantMusic) {
      if (_loop case final loop?) _engine.setPause(loop, true);
    }
    if (!_audible || !_wantEffects) {
      if (_hit case final hit?) await _engine.stop(hit);
      _hit = null;
      _effectRequested = false;
    }
    if (!_audible || (!_wantMusic && !_wantEffects)) {
      if (_active && (!_interrupted || _closed || _cue == null)) {
        if (_engine.isInitialized) await _engine.stopAudioDevice();
        await _session?.setActive(false);
        _active = false;
        if (defaultTargetPlatform == TargetPlatform.android) {
          _interrupted = false;
        }
      }
      return;
    }
    if (_session == null) {
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.ambient,
          androidAudioAttributes: AndroidAudioAttributes(
            contentType: AndroidAudioContentType.music,
            usage: AndroidAudioUsage.media,
          ),
          androidWillPauseWhenDucked: true,
        ),
      );
      _session = session;
      _interruptions = session.interruptionEventStream.listen(_onInterruption);
      _unplugged = session.becomingNoisyEventStream.listen((_) {
        _needsGesture = true;
        _clearPreview();
        _update();
      });
    }
    if (!_audible) return;
    if (!_active) _active = await _session!.setActive(true);
    if (!_active || !_audible) return;
    if (!_engine.isInitialized) {
      await _engine.init(lowLatency: false);
      _engine.setGlobalVolume(_mixHeadroomGain);
    }
    if (track != _track) return;
    if (_wantMusic && _audible && track != null) {
      _music ??= await _load(track);
      _loaded = track;
      if (_track != track || !_audible || !_wantMusic) return;
      final volume = value.music / 100;
      if (_loop case final loop?) {
        _engine.setVolume(loop, volume);
        if (_engine.getPause(loop)) _engine.setPause(loop, false);
      } else {
        _loop = _engine.play(_music!, volume: volume, looping: true);
      }
    }
    if (_wantEffects && _audible) {
      _effect ??= await _load('trace-complete');
      if (!_wantEffects || !_audible) return;
      if (_effectRequested) {
        _effectRequested = false;
        if (_hit case final hit?) await _engine.stop(hit);
        if (_wantEffects && _audible) {
          _hit = _engine.play(_effect!, volume: value.effects / 100);
        }
      } else if (_hit case final hit? when _engine.getIsValidVoiceHandle(hit)) {
        _engine.setVolume(hit, value.effects / 100);
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    _clearPreview();
    _update();
    unawaited(
      _pending.then((_) async {
        await _interruptions?.cancel();
        await _unplugged?.cancel();
        if (_effect case final source?) await _engine.disposeSource(source);
        if (_session != null && _engine.isInitialized) _engine.deinit();
      }),
    );
    super.dispose();
  }
}
