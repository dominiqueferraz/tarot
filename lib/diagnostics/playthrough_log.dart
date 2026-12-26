import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'board_metrics.dart';

typedef PlaythroughState = Map<String, Object?>;

class PlaythroughLog {
  PlaythroughLog({required this.build, this.directory = _logDirectory});

  final Map<String, Object?> build;
  final Future<Directory> Function() directory;
  final _random = Random.secure();
  String _session = DateTime.now().toUtc().toIso8601String();
  Playthrough? _current;

  void background() {
    if (_session.isEmpty) return;
    final sessions = _current?._data['sessions'] as List?;
    if (sessions != null && sessions.isNotEmpty) {
      sessions.last['pausedAt'] = DateTime.now().toUtc().toIso8601String();
    }
    _current?.flush();
    _session = '';
  }

  void foreground() {
    if (_session.isNotEmpty) return;
    _session = DateTime.now().toUtc().toIso8601String();
    _current?._joinSession();
  }

  final _unsaved = <String, String>{};
  Future<void> pending = Future.value();

  static const platform = MethodChannel('tarot/playthrough_export');

  static Future<Directory> _logDirectory() async {
    final support = await getApplicationSupportDirectory();
    return Directory('${support.path}/playthroughs-v1');
  }

  Future<Playthrough?> resume(
    String id,
    String checkpoint,
    PlaythroughState state,
  ) async {
    final previous = await _read(id);
    if (previous == null ||
        previous['outcome'] != 'unfinished' ||
        previous['checkpoint'] != _fingerprint(checkpoint) ||
        jsonEncode(previous['build']) != jsonEncode(build)) {
      return null;
    }
    return Playthrough._(this, previous)..event('resume', state: state);
  }

  Playthrough begin({
    required Map<String, Object?> level,
    required String entry,
    required PlaythroughState state,
    required String checkpoint,
  }) {
    final now = DateTime.now().toUtc();
    final id =
        '${now.microsecondsSinceEpoch}-'
        '${_random.nextInt(0x100000000).toRadixString(16).padLeft(8, '0')}';
    final attempt = Playthrough._(this, {
      'id': id,
      'startedAt': now.toIso8601String(),
      'build': build,
      'level': level,
      'entry': entry,
      'outcome': 'unfinished',
      'initial': state,
      'checkpoint': _fingerprint(checkpoint),
      'events': <Object?>[],
    });
    _save(attempt);
    return attempt;
  }

  Future<Map<String, Object?>?> _read(String id) async {
    if (!RegExp(r'^\d+-[0-9a-f]{8}$').hasMatch(id)) return null;
    try {
      await pending;
      if (_unsaved[id] case final value?) {
        return jsonDecode(value) as Map<String, Object?>;
      }
      final file = File('${(await directory()).path}/$id.json');
      if (!await file.exists()) return null;
      return jsonDecode(await file.readAsString()) as Map<String, Object?>;
    } on FileSystemException {
      return null;
    } on PlatformException {
      return null;
    } on FormatException {
      return null;
    }
  }

  int _generation = 0;

  Future<void> clear() async {
    await pending;
    final folder = await directory();
    if (await folder.exists()) {
      await for (final file in folder.list(followLinks: false)) {
        if (file is File &&
            (file.path.endsWith('.json') || file.path.endsWith('.json.tmp'))) {
          await file.delete();
        }
      }
    }
    _current = null;
    _generation++;
    _unsaved.clear();
  }

  void _save(Playthrough attempt) {
    if (attempt._generation != _generation) return;
    final id = attempt.id;
    _unsaved[id] = jsonEncode(attempt._data);
    pending = pending.then((_) => _flush());
  }

  Future<void> _flush() async {
    if (_unsaved.isEmpty) return;
    try {
      final folder = await (await directory()).create(recursive: true);
      for (final MapEntry(:key, :value) in _unsaved.entries.toList()) {
        final file = File('${folder.path}/$key.json');
        final replacement = File('${file.path}.tmp');
        await replacement.writeAsString(value, flush: true);
        await replacement.rename(file.path);
        if (_unsaved[key] == value) _unsaved.remove(key);
      }
    } on FileSystemException catch (error) {
      debugPrint('Could not save playthrough: ${error.osError?.errorCode}');
    } on PlatformException catch (error) {
      debugPrint('Could not save playthrough: ${error.code}');
    }
  }

  Future<int> writeExport(File output) async {
    _current?.flush();
    pending = pending.then((_) => _flush());
    await pending;
    if (_unsaved.isNotEmpty) {
      throw const FileSystemException('Some playthroughs could not be saved.');
    }
    final folder = await directory();
    if (!await folder.exists()) return 0;
    final files = await folder
        .list()
        .where((entry) => entry is File && entry.path.endsWith('.json'))
        .cast<File>()
        .toList();
    if (files.isEmpty) return 0;
    files.sort((a, b) => a.path.compareTo(b.path));
    final sink = output.openWrite();
    try {
      sink.write('{"schemaVersion":1,"exportedAt":');
      sink.write(jsonEncode(DateTime.now().toUtc().toIso8601String()));
      sink.write(',"attempts":[\n');
      for (final (index, file) in files.indexed) {
        final attempt =
            jsonDecode(await file.readAsString()) as Map<String, Object?>;
        attempt.remove('checkpoint');
        if (index != 0) sink.write(',\n');
        sink.write(jsonEncode(attempt));
        await sink.flush();
      }
      sink.write('\n]}\n');
    } finally {
      await sink.close();
    }
    return files.length;
  }

  Future<bool?> export() async {
    final folder = await (await getTemporaryDirectory()).createTemp(
      'tarot-playthroughs-',
    );
    try {
      final date = DateTime.now().toUtc().toIso8601String().replaceAll(
        ':',
        '-',
      );
      final file = File('${folder.path}/tarot-playthroughs-$date.json');
      if (await writeExport(file) == 0) return null;
      return await platform.invokeMethod<bool>('save', file.path);
    } finally {
      await folder.delete(recursive: true);
    }
  }
}

class Playthrough {
  Playthrough._(this._log, this._data) : _generation = _log._generation {
    _log._current = this;
    _joinSession();
  }

  late final metrics = BoardMetrics(
    _data.putIfAbsent('observations', () => <String, dynamic>{})
        as Map<String, dynamic>,
  );

  void _joinSession() {
    if (_data['outcome'] != 'unfinished' || _log._session.isEmpty) return;
    final sessions = _data.putIfAbsent('sessions', () => <Object?>[]) as List;
    sessions.add({
      'start': _log._session,
      'event': (_data['events'] as List).length,
    });
  }

  void flush() => _log._save(this);

  void detach() {
    if (identical(_log._current, this)) {
      flush();
      _log._current = null;
    }
  }

  final int _generation;

  final PlaythroughLog _log;
  final Map<String, Object?> _data;

  String get id => _data['id']! as String;

  void event(
    String kind, {
    Map<String, Object?> details = const {},
    PlaythroughState? state,
    String? checkpoint,
    String? outcome,
  }) {
    if (_data['outcome'] != 'unfinished') return;
    (_data['events']! as List).add({
      'type': kind,
      'at': DateTime.now().toUtc().toIso8601String(),
      ...details,
      'state': ?state,
    });
    if (checkpoint != null) _data['checkpoint'] = _fingerprint(checkpoint);
    if (outcome != null) _data['outcome'] = outcome;
    _log._save(this);
  }
}

String _fingerprint(String source) =>
    sha256.convert(utf8.encode(source)).toString();
