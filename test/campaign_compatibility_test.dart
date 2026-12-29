import 'dart:convert';
import 'dart:math' show Random;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

const versionKey = 'elementCampaignBoardVersion';
const activeKey = 'activeDeal.${PuzzleCatalog.assetPath}';
const settings = {
  'language': 'pt',
  'audioVolumes': ['40', '10'],
  'hapticsEnabled': false,
  'showElementSymbols': false,
  'fastMode': true,
};

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, Object>{
    ...settings,
    'elementCampaignProgress': '{"unlockedPuzzle":"021","stars":{"001":3}}',
    'elementCampaignHelp': ['companion.puppy'],
    'elementArcanaReserve': ['fool'],
    'elementCampaignPace': ['1'],
    'lives': ['v2', '2000000000000'],
  };

  @override
  Future<int?> getInt(String key) async => values[key] as int?;

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setInt(String key, int value) async {
    values[key] = value;
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    values.removeWhere(
      (key, _) => allowList == null || allowList.contains(key),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const current = PuzzleCatalog.boardVersion;
  const fresh = {...settings, versionKey: current};

  test('unversioned installs reset once, including between deals', () async {
    final prefs = _Preferences();
    expect(await prepareCampaign(prefs), isNull);
    expect(prefs.values, fresh);
    prefs.values['elementCampaignProgress'] = '002';
    expect(await prepareCampaign(prefs), isNull);
    expect(prefs.values['elementCampaignProgress'], '002');
    prefs.values[versionKey] = current - 1;
    expect(await prepareCampaign(prefs), isNull);
    expect(prefs.values, fresh);
  });

  test(
    'current deals survive launch and stale checkpoints reset the campaign',
    () async {
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString(PuzzleCatalog.assetPath),
      );
      for (final (index, puzzle) in catalog.puzzles.indexed) {
        final prefs = _Preferences();
        prefs.values[versionKey] = current;
        final active = ActiveDeal(puzzle, (value) async {
          prefs.values[activeKey] = value!;
        }, refillRandom: Random(index));
        active.checkpoint();
        await active.pending;
        final data = jsonDecode(prefs.values[activeKey] as String) as List;
        String encode() => jsonEncode(
          index.isEven ? data : {'deal': data, 'playthrough': 'test'},
        );
        prefs.values[activeKey] = encode();
        final before = Map.of(prefs.values);
        final saved = await prepareCampaign(prefs);
        expect(saved, encode());
        expect(prefs.values, before);
        expect(data[4], current, reason: puzzle.id);
        final resumed = ActiveDeal.restore(saved!, catalog, index, null);
        expect(resumed?.puzzle.id, puzzle.id, reason: puzzle.id);
        expect(
          resumed?.elements.board,
          active.elements.board,
          reason: puzzle.id,
        );
        expect(
          resumed?.elements.level.goals,
          active.elements.level.goals,
          reason: puzzle.id,
        );
        expect(resumed?.elements.refillSeed, active.elements.refillSeed);
        expect(resumed?.elements.gilded, active.elements.gilded);
        for (final version in [current - 1, current + 1]) {
          prefs.values.addAll(before);
          prefs.values[versionKey] = version;
          expect(await prepareCampaign(prefs), isNull, reason: puzzle.id);
          expect(prefs.values, fresh, reason: puzzle.id);
        }
        for (final version in [91, 92, 97, 99]) {
          data[4] = version;
          expect(ActiveDeal.restore(encode(), catalog, index, null), isNull);
        }
        data[4] = current;
        for (final field in [4, 0]) {
          final original = data[field] as int;
          data[field] = original - 1;
          prefs.values.addAll(before);
          prefs.values[activeKey] = encode();
          expect(await prepareCampaign(prefs), isNull, reason: puzzle.id);
          expect(prefs.values, fresh, reason: puzzle.id);
          data[field] = original;
        }
      }
    },
  );
}
