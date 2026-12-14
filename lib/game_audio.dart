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
  >= 51 && <= 55 => 'silver-in-the-margins',
  >= 56 && <= 60 => 'frost-on-the-pane',
  >= 61 && <= 65 => 'brass-dividers',
  >= 66 && <= 70 => 'the-facing-page',
  >= 71 && <= 75 => 'ink-becomes-a-road',
  >= 76 && <= 80 => 'through-the-pear-gate',
  >= 81 && <= 85 => 'water-at-the-roots',
  >= 86 && <= 90 => 'wind-in-the-grafts',
  >= 91 && <= 95 => 'a-basket-for-the-crown',
  >= 96 && <= 100 => 'lamp-under-the-mother-tree',
  >= 101 && <= 105 => 'iron-at-the-gate',
  >= 106 && <= 110 => 'weight-on-the-arch',
  >= 111 && <= 115 => 'at-his-word',
  >= 116 && <= 120 => 'the-span-holds',
  >= 121 && <= 125 => 'tin-and-copper',
  >= 126 && <= 130 => 'seven-measures',
  >= 131 && <= 135 => 'the-rite',
  >= 136 && <= 140 => 'the-first-peal',
  _ => null,
};

class GameAudio extends ValueNotifier<AudioLevels> {
  GameAudio([super.value = silentLevels, this.save]);

  final Future<void> Function(AudioLevels)? save;
  static const _mixHeadroomGain = 0.88;
  static const _attackTime = Duration(milliseconds: 120);
  static const _releaseTime = Duration(milliseconds: 180);
  final _engine = SoLoud.instance;
  Future<void> _pending = Future.value();
  Future<void> _saving = Future.value();
  AudioSession? _session;
  StreamSubscription<AudioInterruptionEvent>? _interruptions;
  StreamSubscription<void>? _unplugged;
  String? _cue, _loaded;
  AudioSource? _music, _effect;
  SoundHandle? _loop;
  double? _musicGain;
  bool _pauseRequested = false;
  Completer<void>? _release;
  Timer? _previewTimer;
  bool? _previewMusic;
  bool _effectRequested = false;
  bool _foreground = true, _interrupted = false, _needsGesture = false;
  bool _active = false, _closed = false;

  String? get _track => _cue ?? (_previewMusic == true ? campaignCue(1) : null);
  bool get _audible =>
      !_closed && _foreground && !_interrupted && !_needsGesture;
  bool get _wantMusic => _track != null && value.music > 0;
  bool get _wantEffects =>
      (_cue != null || _previewMusic == false) && value.effects > 0;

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
    _previewMusic = music;
    _effectRequested = !music;
    _update();
  }

  void _clearPreview() {
    _previewTimer?.cancel();
    _previewTimer = null;
    _previewMusic = null;
    _effectRequested = false;
  }

  void stopPreview() {
    _clearPreview();
    _update();
  }

  void foreground(bool active) {
    if (_foreground == active) return;
    _foreground = active;
    if (active) {
      _update();
    } else {
      _suspend();
    }
  }

  void _onInterruption(AudioInterruptionEvent event) {
    if (event.begin) {
      if (defaultTargetPlatform == TargetPlatform.android &&
          event.type == AudioInterruptionType.unknown) {
        _needsGesture = true;
        _interrupted = false;
        _active = false;
      } else {
        _interrupted = true;
      }
      _suspend();
      return;
    }
    if (!_interrupted) return;
    _interrupted = false;
    if (event.type == AudioInterruptionType.unknown) _needsGesture = true;
    _active = false;
    _update();
  }

  void _suspend() {
    _pauseRequested = true;
    _clearPreview();
    _update();
  }

  void _update() {
    if (_release case final release? when _closed || _needsGesture) {
      if (!release.isCompleted) release.complete();
    }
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
    while (true) {
      final suspend = _pauseRequested || !_audible;
      _pauseRequested = false;
      final loop = _loop;
      final pauseLoop =
          loop != null &&
          (suspend || _loaded != _track || !_wantMusic) &&
          !_engine.getPause(loop);
      final hits = [
        if (suspend || !_wantEffects)
          ...?_effect?.handles.where(_engine.getIsValidVoiceHandle),
      ];
      if (!pauseLoop && hits.isEmpty) break;

      if (!_closed &&
          !_needsGesture &&
          _engine.getAudioDeviceState() == AudioDeviceState.started) {
        if (pauseLoop) {
          _engine.fadeVolume(loop, 0, _releaseTime);
          _engine.schedulePause(loop, _releaseTime);
        }
        for (final hit in hits) {
          _engine.fadeVolume(hit, 0, _releaseTime);
          _engine.scheduleStop(hit, _releaseTime);
        }
        final release = _release = Completer<void>();
        await release.future.timeout(_releaseTime, onTimeout: () {});
        if (!release.isCompleted &&
            ((pauseLoop && !_engine.getPause(loop)) ||
                hits.any(_engine.getIsValidVoiceHandle)) &&
            _engine.getAudioDeviceState() == AudioDeviceState.started) {
          await release.future.timeout(
            const Duration(milliseconds: 60),
            onTimeout: () {},
          );
        }
        _release = null;
      }
      if (pauseLoop) {
        _engine.setPause(loop, true);
        _engine.setVolume(loop, 0);
        _musicGain = null;
      }
      await Future.wait(
        hits.where(_engine.getIsValidVoiceHandle).map(_engine.stop),
      );
    }
    final track = _track;
    if (_loaded != track || _closed) {
      if (_music case final source?) await _engine.disposeSource(source);
      _music = null;
      _loop = null;
      _musicGain = null;
      _loaded = null;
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
        _suspend();
      });
    }
    if (!_audible) return;
    if (!_active) _active = await _session!.setActive(true);
    if (!_active || !_audible) return;
    if (!_engine.isInitialized) {
      await _engine.init(lowLatency: false);
      _engine.setGlobalVolume(_mixHeadroomGain);
      final limiter = _engine.filters.limiterFilter;
      limiter.activate();
      limiter.threshold.value = 0;
    }
    if (track != _track) return;
    if (_wantMusic && _audible && track != null) {
      _music ??= await _load(track);
      _loaded = track;
      if (_track != track || !_audible || !_wantMusic) return;
      final volume = value.music / 100;
      final loop = _loop ??= _engine.play(_music!, volume: 0, looping: true);
      if (_engine.getPause(loop)) {
        _engine.setVolume(loop, 0);
        _engine.setPause(loop, false);
      }
      if (_musicGain != volume) {
        _engine.fadeVolume(loop, volume, _attackTime);
        _musicGain = volume;
      }
      if (_previewMusic == true) {
        _previewTimer ??= Timer(const Duration(seconds: 6), stopPreview);
      }
    }
    if (_wantEffects && _audible) {
      _effect ??= await _load('trace-complete');
      if (!_wantEffects || !_audible) return;
      final volume = value.effects / 100;
      for (final hit in _effect!.handles) {
        _engine.setVolume(hit, volume);
      }
      if (_effectRequested) {
        _effectRequested = false;
        _engine.play(_effect!, volume: volume);
        if (_previewMusic == false) {
          _previewTimer ??= Timer(const Duration(seconds: 2), stopPreview);
        }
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
