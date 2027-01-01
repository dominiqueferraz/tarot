import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart';

import 'hint_checks.dart';
import 'app_test.dart' show dragStroke, openPhase;
import 'element_touch_replay.dart' show continueFromFool;

class _DealSeed extends Fake implements Random {
  _DealSeed(this.seed);
  final int seed;
  @override
  int nextInt(int max) => seed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  setUpAll(() async {
    art = await Artwork.load();
  });
  Future<void> open(WidgetTester tester, String id, String language) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TarotSquaredApp(
        key: ValueKey(id),
        catalog: catalog,
        artwork: art,
        initialLanguage: language,
        refillRandom: _DealSeed(53),
        unlockedPuzzle: id,
        reserve: ArcanaReserve(random: Random(8)),
      ),
    );
    await openPhase(
      tester,
      id,
      strings: lookupAppLocalizations(Locale(language)),
    );
    if (id == '019') await continueFromFool(tester);
  }

  Map<String, List<String>> lessons(AppLocalizations s) => {
    '001': [s.elementTraceIntoSquare, s.elementSquare, s.elementLargeRectangle],
    '002': [s.elementWaterRule],
    '003': [s.puppyHint],
    '004': [s.elementSlideHint],
    '005': [
      s.elementFillTwo,
      s.elementAbsorbHint,
      s.elementPlaceTwo,
      s.elementFillThree,
      s.elementCascadeHint,
      s.elementFillForSquare,
      s.elementFireYourTwo,
    ],
    '011': [
      s.elementSaltHint,
      s.elementSaltAgeHint,
      s.elementSaltHalfHint,
      s.elementStopHint,
      s.elementSaltEncloseHint,
    ],
    '013': [s.scrollOpenHint, s.scrollReleaseHint],
    '016': [s.elementSmallDiamondHint],
    '019': [s.elementRenew, s.foolDiamondHint],
    '020': [s.reserveSetup, s.reserveCascade],
    '021': [s.gildingHint],
    '025': [s.kittenHint],
    '026': [
      s.elementSulfurHint,
      s.elementFirstSpark,
      s.elementSulfurKindledHint,
      s.elementSulfurBurnoutHint,
    ],
    '029': [s.stoneHitHint],
    '034': [s.elementMakeFour, s.elementFour],
    '036': [s.elementStoneHint],
    '039': [s.elementStampedHint],
    '043': [s.makeFiveHint, s.fireFiveHint],
    '045': [s.elementMagicianHint],
    '051': [s.owletHint],
    '052': [s.archiveMercuryHint, s.archiveMercuryTrace],
    '057': [s.shutterHint],
    '062': [s.crackedHint],
    '067': [s.makeSixHint, s.fireSixHint],
    '070': [s.openBookHint],
    '072': [s.canalHint],
    '076': [s.eagletHint],
    '077': [s.orchardCopperHint],
    '082': [s.orchardPressHint],
    '086': [s.sevenHint],
    '092': [s.orchardVineHint, s.orchardVineOpen],
    '095': [s.orchardGrowHint],
    '101': [s.ramHint],
    '102': [s.bridgeFirstHit, s.bridgeSecondHit],
    '109': [s.loversEightRule],
    '115': [s.emperorOrderHint],
    '121': [s.elephantHint],
    '122': [s.foundryTinHint],
    '129': [s.foundryBellHint],
    '135': [s.foundryRiteHint],
    '141': [s.serpentsHint],
    '142': [s.loversSilverHint],
    '149': [s.chariotNineRule],
    '152': [s.justiceInkHint],
    '155': [s.loversAttractionHint],
    '161': [s.foalsHint],
    '162': [s.chariotLeadHint],
    '169': [s.shieldHint],
    '175': [s.chariotHint],
    '181': [s.magpieHint],
    '182': [s.justiceGoldHint],
    '189': [s.justiceTenRule],
    '192': [s.mirrorHint],
    '195': [s.justiceHint],
    '201': [s.mothHint],
    '202': [s.phosphorusHint],
    '212': [s.flowerHint],
    '215': [s.hermitHint],
    '221': [s.squirrelHint],
    '222': [s.antimonyHint],
    '229': [s.cogwheelHint, s.cogwheelStrikeHint],
    '235': [s.wheelTurnHint, s.antimonyHint],
    '241': [s.lionHint],
    '242': [s.zincHint],
    '249': [s.elasticHint],
    '255': [s.whirlwindHint],
  };
  test('the teaching matrix includes every scheduled and authored debut', () {
    final ids = lessons(lookupAppLocalizations(const Locale('en'))).keys
        .toSet();
    final animals = <Object>{};
    final requiredIds = {
      for (final table in ['mechanics', 'actions', 'ranks'])
        for (final line in File(
          'docs/levels/$table.csv',
        ).readAsLinesSync().skip(1))
          line.split(',')[1],
      for (final p in catalog.puzzles)
        if (p.elements.guide.isNotEmpty ||
            p.elements.suggestions.isNotEmpty ||
            p.elements.companion != null && animals.add(p.elements.companion!))
          p.id,
    };
    expect(ids, requiredIds);
  });
  for (final p in catalog.puzzles) {
    final level = p.elements;
    final steps = level.optionalGuide
        ? level.guide.length
        : level.suggestionCount;
    for (var step = p.compulsoryMoves; step < steps; step++) {
      testWidgets('can decline ${p.id} suggestion ${step + 1}', (tester) async {
        await open(tester, p.id, 'en');
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        for (var i = 0; i <= step; i++) {
          final suggested = d.tutorialStep ?? d.suggestedStroke?.path;
          expect(suggested, isNotNull);
          expect(find.byKey(const Key('fool-help-bubble')), findsOneWidget);
          final path = i < step
              ? suggested!
              : d
                    .options(
                      traceDepth: 3,
                      includeShapes: false,
                      followOptionalGuide: false,
                    )
                    .firstWhere(
                      (m) =>
                          m.path.length >= 2 && !listEquals(m.path, suggested),
                    )
                    .path;
          await dragStroke(
            tester,
            path.map(d.size.cellLabel).join(' '),
            size: d.size,
          );
          if (find.byKey(const Key('turn-right')).evaluate().isNotEmpty) {
            await tester.tap(find.byKey(const Key('turn-right')));
            await tester.pumpAndSettle();
          }
          expect(d.moves, i + 1);
        }
      });
    }
  }
  for (final language in ['en', 'pt', 'es']) {
    final s = lookupAppLocalizations(Locale(language));
    final elementReminders = {
      'elementSulfurHint': s.elementSulfurHint,
      'archiveMercuryTrace': s.archiveMercuryTrace,
      'phosphorusHint': s.phosphorusHint,
      'antimonyHint': s.antimonyHint,
      'zincHint': s.zincHint,
      'orchardCopperHint': s.orchardCopperHint,
      'bridgeFirstHit': s.bridgeFirstHit,
      'foundryTinHint': s.foundryTinHint,
      'loversSilverHint': s.loversSilverHint,
      'chariotLeadHint': s.chariotLeadHint,
      'justiceGoldHint': s.justiceGoldHint,
    };
    final twoSentenceHints = {
      ...elementReminders,
      'reserveSetup': s.reserveSetup,
      'reserveCascade': s.reserveCascade,
      'gildingHint': s.gildingHint,
      'archiveMercuryHint': s.archiveMercuryHint,
    };
    test('element actions precede suit alternatives in $language', () {
      final suit = switch (language) {
        'pt' => 'de naipe',
        'es' => 'de palo',
        _ => 'suit trace',
      };
      expect(s.archiveMercuryHint.toLowerCase(), isNot(contains(suit)));
      for (final hint in elementReminders.values) {
        final sentences = hint.toLowerCase().split('. ');
        expect(sentences.first, isNot(contains(suit)), reason: hint);
        expect(sentences.last, contains(suit), reason: hint);
      }
    });
    test('hint sentence counts in $language', () {
      final messages = jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final key in twoSentenceHints.keys) {
        expect(
          messages[key],
          matches(RegExp(r'^[^.!?()]+\. [^.!?()]+\.$')),
          reason: key,
        );
      }
      for (final entry in messages.entries) {
        if (!entry.key.startsWith('@') && entry.value is String) {
          expect(entry.value, isNot(contains('\u2014')), reason: entry.key);
        }
        if (entry.key.endsWith('Hint') && entry.value is String) {
          expect(
            RegExp(r'[.!?]').allMatches(entry.value as String),
            hasLength(twoSentenceHints.containsKey(entry.key) ? 2 : 1),
            reason: entry.key,
          );
        }
      }
    });
    test('errands name the scoring targets in $language', () {
      final named = {
        '001': (ElementTile.cup, s.cups),
        '002': (ElementTile.sword, s.swords),
        '003': (ElementTile.cup, s.cups),
        '007': (ElementTile.sword, s.swords),
        '009': (ElementTile.coin, s.coins),
        '012': (ElementTile.cup, s.cups),
        '018': (ElementTile.coin, s.coins),
        '077': (ElementTile.copperOre, s.orchardCopper),
        '093': (ElementTile.salt, s.elementSalt),
        '122': (ElementTile.tin, s.foundryTin),
        '123': (ElementTile.tin, s.foundryTin),
        '129': (ElementTile.bell, s.foundryBell),
        '187': (ElementTile.ink, s.justiceInk),
      };
      for (final entry in named.entries) {
        final p = catalog.puzzles.singleWhere((p) => p.id == entry.key);
        final (goal, name) = entry.value;
        expect(p.elements.goals.keys, contains(goal), reason: p.id);
        expect(elementObjective(s, p), contains(name), reason: p.id);
      }
      for (final p in catalog.puzzles) {
        final objective = elementObjective(s, p);
        if (objective.contains(s.foundryBell)) {
          expect(
            p.elements.goals.keys,
            contains(ElementTile.bell),
            reason: p.id,
          );
        }
      }
    });
    for (final entry in lessons(s).entries) {
      final id = entry.key;
      testWidgets('live lesson $id in $language', (tester) async {
        await open(tester, id, language);
        final d = tester
            .widget<ElementPage>(find.byType(ElementPage))
            .active!
            .elements;
        for (final (step, words) in entry.value.indexed) {
          expect(d.moves, step);
          final bubble = find.byKey(const Key('fool-help-bubble'));
          expect(
            find.descendant(of: bubble, matching: find.text(words)),
            findsOneWidget,
            reason: '$id step $step',
          );
          expect(
            RegExp(r'[.!?]').allMatches(words),
            hasLength(twoSentenceHints.containsValue(words) ? 2 : 1),
            reason: words,
          );
          final route = d.tutorialStep ?? d.suggestedStroke?.path;
          expectSharedHint(tester, words);
          final rect = tester.getRect(bubble);
          final board = tester.getRect(find.byKey(const Key('element-board')));
          expect(rect.overlaps(board), isTrue);
          final size = d.size;
          final pitch = board.width / size.columns;
          Offset center(int i) =>
              board.topLeft +
              Offset(
                (size.columnOf(i) + .5) * pitch,
                (size.rowOf(i) + .5) * pitch,
              );
          final semantics = find.descendant(
            of: find.byKey(const Key('element-board')),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.hint == words,
            ),
          );
          final anchors = semantics.evaluate().map((e) {
            final box = e.findRenderObject() as RenderBox;
            return box.localToGlobal(box.size.center(Offset.zero));
          });
          expect(anchors, isNotEmpty);
          if (route == null) {
            expect(entry.value, hasLength(1));
            expect(anchors, hasLength(1));
            expect(rect.contains(anchors.single), isFalse);
            expect(board.contains(anchors.single), isTrue);
            break;
          }
          for (final i in route) {
            expect(
              rect.contains(center(i)),
              isFalse,
              reason: '$id step $step covers ${size.cellLabel(i)}',
            );
          }
          expect(
            anchors.any((point) => (point - center(route.first)).distance < 1),
            isTrue,
            reason: '$id step $step has no hint on its starting cell',
          );
          await dragStroke(
            tester,
            route.map(size.cellLabel).join(' '),
            size: size,
          );
          if (find.byKey(const Key('turn-right')).evaluate().isNotEmpty) {
            await tester.tap(find.byKey(const Key('turn-right')));
            await tester.pumpAndSettle();
          }
          if (find.text(s.slowModeQuestion).evaluate().isNotEmpty) {
            await tester.tap(find.text(s.fastSpeed));
            await tester.pumpAndSettle();
          }
          expect(d.moves, step + 1, reason: '$id $words');
          expect(find.text(words), findsNothing);
          for (final goal in d.level.goals.entries) {
            expect(
              d.progress[goal.key] ?? 0,
              lessThan(goal.value),
              reason: '$id step $step finished ${goal.key}',
            );
          }
        }
      });
    }
  }
}
