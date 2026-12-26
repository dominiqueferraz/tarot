import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'campaign/cascade_audio.dart';
import 'campaign/effect_synth.dart';

export 'campaign/cascade_audio.dart';

typedef AudioLevels = ({int music, int effects});

const silentLevels = (music: 0, effects: 0);

double sliderGain(int percent) => math.pow(percent / 100, 1.66).toDouble();

class GameAudio extends ValueNotifier<AudioLevels> {
  GameAudio([super.value = silentLevels, this.save]);

  final Future<void> Function(AudioLevels)? save;
  static const _mixHeadroomGain = 0.88;
  static const _traceMixGain = .24;
  static const _musicMixGain = 0.60;
  static const _attackTime = Duration(milliseconds: 120);
  static const _releaseTime = Duration(milliseconds: 180);
  final _engine = SoLoud.instance;
  Future<void> _pending = Future.value();
  Future<void> _saving = Future.value();
  AudioSession? _session;
  StreamSubscription<AudioInterruptionEvent>? _interruptions;
  StreamSubscription<void>? _unplugged;
  String? _cue, _loaded;
  AudioSource? _music;
  final _effects = <BoardSound, AudioSource>{};
  final _clock = Stopwatch()..start();
  final _lastStart = <SoundLayer, int>{};
  final _voices = <SoundHandle, BoardNote>{};
  final _fading = <SoundHandle>{};
  Iterable<SoundHandle> get _hits =>
      _voices.keys.where(_engine.getIsValidVoiceHandle);
  SoundHandle? _loop;
  double? _musicGain;
  bool _pauseRequested = false;
  Completer<void>? _release;
  Timer? _previewTimer;
  bool? _previewMusic;
  final _requested = <SoundLayer, BoardNote>{};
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
    if (levels.effects == 0) _requested.clear();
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

  Duration musicPosition() {
    final loop = _loop;
    if (!_audible ||
        !_wantMusic ||
        loop == null ||
        _loaded != _cue ||
        !_engine.getIsValidVoiceHandle(loop)) {
      return Duration.zero;
    }
    return _engine.getPosition(loop);
  }

  void trace() => playEffect(const BoardNote(BoardSound.trace));

  void playEffect(BoardNote sound) {
    if (!_audible || !_wantEffects) return;
    _requested[sound.layer] = sound;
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
    if (!music) _requested[SoundLayer.lead] = const BoardNote(BoardSound.trace);
    _update();
  }

  void _clearPreview() {
    _previewTimer?.cancel();
    _previewTimer = null;
    _previewMusic = null;
    _requested.clear();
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
      final hits = [if (suspend || !_wantEffects) ..._hits];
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
      final volume = sliderGain(value.music) * _musicMixGain;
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
      if (_effects.length < BoardSound.values.length) {
        for (final sound in BoardSound.values.where((s) => s.recorded)) {
          if (_closed) return;
          _effects[sound] ??= await _load(sound.asset);
        }
        final waves = await Isolate.run(synthesizeEffects);
        for (final entry in waves.entries) {
          if (_closed) return;
          _effects[entry.key] ??= await _engine.loadMem(
            'synth/${entry.key.asset}.wav',
            entry.value,
          );
        }
        if (!_wantEffects || !_audible) return;
      }
      if (_previewMusic == false) {
        _previewTimer ??= Timer(const Duration(seconds: 2), stopPreview);
      }
      _mixEffects();
    }
  }

  void _mixEffects() {
    _voices.removeWhere((handle, _) => !_engine.getIsValidVoiceHandle(handle));
    _fading.removeWhere((handle) => !_voices.containsKey(handle));
    double volume(BoardNote note) =>
        sliderGain(value.effects) *
        note.gain *
        note.layer.gain *
        (note.sound == BoardSound.trace ? _traceMixGain : 1);
    for (final entry in _voices.entries) {
      if (!_fading.contains(entry.key)) {
        _engine.setVolume(entry.key, volume(entry.value));
      }
    }
    for (final layer in SoundLayer.values) {
      final note = _requested.remove(layer);
      if (note == null) continue;
      final now = _clock.elapsedMilliseconds;
      if (now - (_lastStart[layer] ?? -layer.spacing) < layer.spacing) continue;
      final active = _voices.entries
          .where((e) => e.value.layer == layer)
          .toList();
      if (active.length >= layer.limit) continue;
      for (final entry in active) {
        const tail = Duration(milliseconds: 65);
        _engine.fadeVolume(entry.key, 0, tail);
        _engine.scheduleStop(entry.key, tail);
        _fading.add(entry.key);
      }
      final handle = _engine.play(
        _effects[note.sound]!,
        volume: volume(note),
        paused: true,
      );
      _voices[handle] = note;
      _lastStart[layer] = now;
      _engine.setRelativePlaySpeed(handle, note.speed);
      _engine.setPause(handle, false);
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
        for (final source in _effects.values) {
          await _engine.disposeSource(source);
        }
        if (_session != null && _engine.isInitialized) _engine.deinit();
      }),
    );
    super.dispose();
  }
}
