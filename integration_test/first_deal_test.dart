import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show SwitchListTile, TabBarView;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/guide_hint.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/fool/stroke.dart' show BoardSize;
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/main.dart' as app;

import '../test/board_ui_harness.dart';
import '../test/campaign_replays.dart';
import '../test/marks_replays.dart';

final _english = lookupAppLocalizations(const Locale('en'));
final _portuguese = lookupAppLocalizations(const Locale('pt'));
const _boardKey = Key('fool-grid');
const _previewKey = Key('phase-preview');
const _footprintKey = Key('phase-board-footprint');
const _pathKey = Key('campaign-path');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  const capture = bool.fromEnvironment('CAPTURE_TAROT_UI');

  Future<void> screenshot(
    WidgetTester tester,
    String name, {
    Finder? content,
  }) async {
    if (!capture) return;
    await tester.pump();
    final List<int> bytes;
    if (content == null) {
      bytes = await binding.takeScreenshot(name);
    } else {
      var boundary = tester.renderObject(content);
      while (boundary is! RenderRepaintBoundary) {
        boundary = boundary.parent!;
      }
      final image = await boundary.toImage(pixelRatio: 2);
      bytes = (await image.toByteData(format: ImageByteFormat.png))!.buffer
          .asUint8List();
      image.dispose();
    }
    final path = '${Directory.systemTemp.path}/tarot-$name.png';
    await File(path).writeAsBytes(bytes);
    debugPrint('Tarot screenshot $path');
  }

  Future<void> launch(
    WidgetTester tester,
    PuzzleCatalog catalog,
    CardEdition edition, {
    String? unlockedPuzzle,
    Future<void> Function(String, Map<String, int>)? saveProgress,
    Future<void> Function(List<String>)? saveLives,
  }) async {
    _reduceMotion(tester);
    await tester.pumpWidget(
      app.TarotSquaredApp(
        initialCardEdition: edition,
        initialLanguage: 'en',
        catalog: catalog,
        artwork: await Artwork.load(),
        unlockedPuzzle: unlockedPuzzle,
        saveProgress: saveProgress,
        saveLives: saveLives,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_english.play));
    await tester.pumpAndSettle();
    expect(find.byKey(_pathKey), findsOneWidget);
  }

  for (final edition in CardEdition.values) {
    testWidgets('replays the fixed marker rectangle in ${edition.name}', (
      tester,
    ) async {
      final catalog = await _loadCatalog();
      final puzzle = catalog.puzzles.first;
      final deal = PuzzleDeal(puzzle);
      await launch(tester, catalog, edition);
      await _openPreview(tester, puzzle);
      await _play(tester);
      for (final step in puzzle.guide) {
        await _replayMove(
          tester,
          deal,
          step.path.map(puzzle.size.cellLabel).join(' '),
        );
      }
      await _replayMove(tester, deal, 'D1 D2');
      final marker = puzzle.size.parseCell('E4');
      final board = BoardUiHarness(tester, deal, edition.name);
      expect(deal.progressAt(marker), 13);
      board.verify();
      await _replayMove(tester, deal, 'D4 D1 E1 E4 D4');
      expect(deal.moves, 8);
      expect(deal.progressAt(marker), 19);
      board.verify();
    });

    testWidgets('checks every launch dialog in ${edition.name}', (
      tester,
    ) async {
      final catalog = await _loadCatalog();
      await launch(
        tester,
        catalog,
        edition,
        unlockedPuzzle: catalog.puzzles.last.id,
      );
      for (final puzzle in catalog.puzzles) {
        await _openPreview(tester, puzzle);
        final scene = find.byType(PaintedPuzzleScene);
        final painting = AssetImage(GameplayPainting.assetFor(puzzle.scene));
        await precacheImage(
          painting,
          tester.element(scene),
          onError: (error, _) => fail('${puzzle.id} $error'),
        );
        await tester.pump();
        final image = find.descendant(
          of: scene,
          matching: find.byType(RawImage),
        );
        expect(
          tester.widget<RawImage>(image).image,
          isNotNull,
          reason: puzzle.id,
        );
        if (const {'001', '009', '010', '025'}.contains(puzzle.id)) {
          await screenshot(tester, '${puzzle.id}-${edition.name}-shared-fool');
        }
        await tester.tap(find.byTooltip(_english.close));
        await tester.pumpAndSettle();
        expect(find.byKey(_previewKey), findsNothing);
      }
    });

    testWidgets('replays the skiff canals in ${edition.name}', (tester) async {
      Future<void> replaySkiff(
        PuzzleDefinition puzzle,
        List<String> route,
        String catalog,
      ) async {
        final deal = PuzzleDeal(puzzle);
        final target = deal.markerCells.keys.single;
        final start = puzzle.size.cellLabel(target);
        await _openPreview(tester, puzzle);
        await screenshot(
          tester,
          'canal-$catalog-${puzzle.id}-${edition.name}-preview',
        );
        await _play(tester);
        final harness = BoardUiHarness(tester, deal, '${puzzle.id} canal');
        harness.verify();
        await screenshot(
          tester,
          'canal-$catalog-${puzzle.id}-${edition.name}-opening',
        );
        var moved = false;
        for (final step in route) {
          await _replayMove(tester, deal, step);
          final cell = deal.markerCells[target]!;
          expect(puzzle.isWaterGap(cell), isTrue);
          if (!moved && cell != target && !deal.won) {
            moved = true;
            harness.verify();
            expect(
              find.bySemanticsLabel(
                _english.labelWithDetail(start, _english.roadGap),
              ),
              findsOneWidget,
            );
            await screenshot(
              tester,
              'canal-$catalog-${puzzle.id}-${edition.name}-underway',
            );
          }
        }
        expect(moved, isTrue);
        expect(deal.won, isTrue);
        final path = find.widgetWithText(DialogAction, _english.returnToPath);
        await tester.ensureVisible(path);
        await tester.tap(path);
        await tester.pumpAndSettle();
        expect(find.byKey(_pathKey), findsOneWidget);
      }

      final shipped = await _loadCatalog();
      final ranked = PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/marks.json'),
      );
      await launch(tester, shipped, edition, unlockedPuzzle: '025');
      for (final id in ['024', '025']) {
        final puzzle = shipped.puzzles.singleWhere((puzzle) => puzzle.id == id);
        await replaySkiff(puzzle, campaignClears[id]!, 'shipped');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await launch(tester, ranked, edition, unlockedPuzzle: '024');
      await replaySkiff(
        ranked.puzzles.last,
        marksReplays['024']!.clear.split('/'),
        'ranked',
      );
    });

    testWidgets('replays ranked playtest levels in ${edition.name}', (
      tester,
    ) async {
      final catalog = PuzzleCatalog.parse(
        await rootBundle.loadString('assets/puzzles/marks.json'),
      );
      await launch(tester, catalog, edition);
      for (final puzzle in catalog.puzzles) {
        final deal = PuzzleDeal(puzzle);
        final stop = find.byKey(Key('phase-${puzzle.id}'));
        await tester.ensureVisible(stop);
        await tester.tap(stop);
        await tester.pumpAndSettle();
        expect(find.byKey(_previewKey), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(_previewKey),
            matching: find.text(difficultyName(_english, puzzle.difficulty)),
          ),
          findsOneWidget,
        );
        expect(
          find.text(puzzleWords(_english, puzzle.textKey).objective),
          findsOneWidget,
        );
        await _play(tester);
        for (final step in marksReplays[puzzle.id]!.clear.split('/')) {
          await _replayMove(tester, deal, step);
          for (final entry in puzzle.targets.entries) {
            if (!entry.value.switchesSuit) continue;
            final cell = puzzle.size.cellLabel(entry.key);
            final icon = find.byKey(Key('target-suit-$cell'));
            final progress = deal.progressAt(entry.key);
            final suit = entry.value.suitAt(progress);
            if (suit == null) {
              expect(icon, findsNothing, reason: puzzle.id);
            } else {
              final painter =
                  tester.widget<CustomPaint>(icon).painter!
                      as RankedPipsPainter;
              expect(painter.suit, suit, reason: puzzle.id);
              expect(painter.rank, 1, reason: puzzle.id);
            }
            if (!deal.won) {
              expect(
                find.bySemanticsLabel(
                  _english.labelWithDetail(
                    cell,
                    _english.labelWithDetail(
                      targetName(_english, entry.value.label),
                      markerRequestLabel(
                        _english,
                        entry.value,
                        progress: progress,
                      ),
                    ),
                  ),
                ),
                findsOneWidget,
                reason: puzzle.id,
              );
            }
          }
        }
        expect(deal.won, isTrue, reason: puzzle.id);
        expect(
          find.bySemanticsLabel(_english.starRating(deal.stars)),
          findsOneWidget,
        );
        if (puzzle.awardsFool) {
          final award = find.byKey(const Key('fool-power-acquisition'));
          expect(award, findsOneWidget);
          await tester.tap(
            find.descendant(
              of: award,
              matching: find.byTooltip(_english.close),
            ),
          );
          await tester.pumpAndSettle();
        }
        final path = find.widgetWithText(DialogAction, _english.returnToPath);
        await tester.ensureVisible(path);
        await tester.tap(path);
        await tester.pumpAndSettle();
        expect(find.byKey(_pathKey), findsOneWidget);
      }
    });

    testWidgets('replays all 25 campaign levels in ${edition.name}', (
      tester,
    ) async {
      final catalog = await _loadCatalog();
      expect(catalog.puzzles, hasLength(25));
      final saves = <String>[];
      final ratings = <String, int>{};
      await launch(
        tester,
        catalog,
        edition,
        saveProgress: (id, stars) async {
          saves.add(id);
          ratings.addAll(stars);
        },
      );
      for (final puzzle in catalog.puzzles) {
        final id = puzzle.id;
        await _openPreview(tester, puzzle);
        final captureLayout =
            edition == CardEdition.scenic ||
            const {
              '002',
              '003',
              '004',
              '005',
              '006',
              '007',
              '008',
              '010',
              '011',
              '016',
              '018',
              '020',
              '021',
              '023',
              '024',
              '025',
            }.contains(id);
        if (captureLayout && puzzle.masked.any(puzzle.isWaterGap)) {
          await screenshot(tester, '$id-${edition.name}-preview');
        }
        await _play(tester);
        final deal = PuzzleDeal(puzzle);
        BoardUiHarness(tester, deal, '${edition.name} $id opening').verify();
        for (final entry in puzzle.targets.entries) {
          final label = puzzle.size.cellLabel(entry.key);
          final counter = find.byKey(Key('target-value-$label'));
          expect(
            tester.widget<Text>(counter).data?.replaceFirst('\n', '/'),
            _english.targetProgress(0, entry.value.quota),
          );
          _expectCounterInset(tester, puzzle.size, entry.key, counter);
        }
        for (final target in puzzle.targets.values) {
          final key = target.isExact
              ? 'puzzle-card-${target.suit.name}-${target.requirements.values.single}'
              : 'puzzle-suit-${target.suit.name}';
          expect(
            find.byKey(Key(key)).hitTestable(),
            findsOneWidget,
            reason: id,
          );
        }
        final board = tester.getRect(find.byKey(_boardKey));
        expect(
          board.width / board.height,
          closeTo(puzzle.size.aspectRatio, .01),
        );
        final screen =
            Offset.zero &
            (tester.view.physicalSize / tester.view.devicePixelRatio);
        expect(screen.intersect(board), board);
        if (captureLayout) {
          await screenshot(tester, '$id-${edition.name}-opening');
        }
        if (!deal.linkAvailable) {
          expect(find.byKey(const Key('open-power-deck')), findsNothing);
        }
        final blockedRoutes = switch (id) {
          '018' => ['C2 C3 C4'],
          '020' => ['G4 G6'],
          '024' => ['B5 C5 D5'],
          _ => const <String>[],
        };
        if (const {'010', '018', '024'}.contains(id) &&
            screen.width >= 390 &&
            screen.height >= 844) {
          final pitch = board.width / puzzle.size.columns;
          expect(pitch, greaterThanOrEqualTo(40), reason: id);
        }
        for (final route in blockedRoutes) {
          final path = route.split(' ').map(puzzle.size.parseCell).toList();
          expect(deal.inspect(path), isNull, reason: route);
          await _trace(tester, puzzle.size, path);
          expect(
            find.bySemanticsLabel(_english.movesRemaining(puzzle.limit)),
            findsOneWidget,
            reason: route,
          );
        }
        for (final step in campaignClears[id]!) {
          if (deal.guide != null) {
            expect(find.byType(GuideHint), findsOneWidget, reason: id);
          }
          await _replayMove(tester, deal, step);
          if (id == '006' && deal.moves == 1) {
            await screenshot(tester, '$id-${edition.name}-grouped-coins');
          }
          if (id == '006' && deal.moves == puzzle.guide.length) {
            await screenshot(tester, '$id-${edition.name}-partial-delivery');
          }
          if (id == '011' && deal.moves == 1) {
            await screenshot(tester, '$id-${edition.name}-diamond-clear');
          }
          if (step.startsWith('LINK ') && captureLayout) {
            expect(deal.link, isNotNull);
            await screenshot(tester, '$id-${edition.name}-linked');
          }
        }
        expect(deal.won, isTrue, reason: id);
        if (puzzle.linkHand == LinkHand.loaned) {
          final award = find.byKey(const Key('link-acquisition'));
          expect(award, findsOneWidget);
          expect(find.text(_english.linkDescription), findsOneWidget);
          await screenshot(tester, '$id-${edition.name}-award');
          final close = find.descendant(
            of: award,
            matching: find.byTooltip(_english.close),
          );
          await tester.tap(close);
          await tester.pumpAndSettle();
        }
        expect(
          find.bySemanticsLabel(_english.starRating(deal.stars)),
          findsOneWidget,
          reason: id,
        );
        final returnAction = find.widgetWithText(
          DialogAction,
          _english.returnToPath,
        );
        await tester.ensureVisible(returnAction);
        await tester.tap(returnAction);
        await tester.pumpAndSettle();
        expect(find.byKey(_pathKey), findsOneWidget, reason: id);
        expect(saves.last, catalog.progressAfter(puzzle), reason: id);
        expect(ratings[id], deal.stars, reason: id);
        final stop = find.byKey(Key('phase-$id'));
        await tester.ensureVisible(stop);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(stop).getSemanticsData().value,
          _english.starRating(deal.stars),
          reason: id,
        );
      }
      expect(saves, catalog.puzzles.map(catalog.progressAfter));
    });
  }

  testWidgets('a loss retries the same water layout and spends one life', (
    tester,
  ) async {
    final catalog = await _loadCatalog();
    final lamp = catalog.puzzles[1];
    final saves = <List<String>>[];
    await launch(
      tester,
      catalog,
      CardEdition.minimal,
      unlockedPuzzle: lamp.id,
      saveLives: (state) async => saves.add(state),
    );
    await _openPreview(tester, lamp);
    await _play(tester);
    final deal = PuzzleDeal(lamp);
    for (final step in campaignLosses[lamp.id]!) {
      await _replayMove(tester, deal, step);
    }
    expect(deal.finished, isTrue);
    expect(deal.won, isFalse);
    final retry = find.widgetWithText(DialogAction, _english.retry);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(find.byKey(_boardKey), findsOneWidget);
    expect(
      find.bySemanticsLabel(_english.movesRemaining(lamp.limit)),
      findsOneWidget,
    );
    expect(saves, hasLength(1));
    final restarted = PuzzleDeal(lamp);
    await _replayMove(tester, restarted, campaignClears[lamp.id]!.first);
  });

  testWidgets('native path restores stars earned by replaying a legacy clear', (
    tester,
  ) async {
    final preferences = SharedPreferencesAsync();
    const progressKey = 'unlockedPuzzle25';
    const editionKey = 'cardEdition';
    const languageKey = 'language';
    const helpKey = 'revealedHelpMechanics';
    final saved = await preferences.getAll(
      allowList: {progressKey, editionKey, languageKey, helpKey},
    );
    addTearDown(() async {
      for (final key in [progressKey, editionKey, languageKey, helpKey]) {
        switch (saved[key]) {
          case final String value:
            await preferences.setString(key, value);
          case final List<String> value:
            await preferences.setStringList(key, value);
          case null:
            await preferences.remove(key);
        }
      }
    });
    _reduceMotion(tester);
    await preferences.setString(progressKey, '002');
    await preferences.setString(languageKey, 'en');
    final first = find.byKey(const Key('phase-001'));
    final next = find.byKey(const Key('phase-002'));

    Future<void> openPath(CardEdition edition) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await preferences.setString(editionKey, edition.id);
      await app.main();
      await tester.pumpAndSettle();
      await tester.tap(find.text(_english.play));
      await tester.pumpAndSettle();
      await tester.ensureVisible(first);
      await tester.pumpAndSettle();
    }

    await openPath(CardEdition.scenic);
    expect(tester.getSemantics(first).getSemanticsData().value, isEmpty);
    final puzzle = (await _loadCatalog()).puzzles.first;
    final deal = PuzzleDeal(puzzle);
    await _openPreview(tester, puzzle);
    await _play(tester);
    for (final route in campaignClears[puzzle.id]!) {
      await _replayMove(tester, deal, route);
    }
    expect(deal.stars, 3);
    final returnAction = find.widgetWithText(
      DialogAction,
      _english.returnToPath,
    );
    await tester.ensureVisible(returnAction);
    await tester.tap(returnAction);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(first).getSemanticsData().value,
      _english.starRating(3),
    );
    await screenshot(
      tester,
      'path-stars-scenic',
      content: find.byKey(_pathKey),
    );

    await openPath(CardEdition.minimal);
    expect(
      tester.getSemantics(first).getSemanticsData().value,
      _english.starRating(3),
    );
    expect(tester.getSemantics(next).getSemanticsData().value, isEmpty);
    await screenshot(
      tester,
      'path-stars-minimal',
      content: find.byKey(_pathKey),
    );
  });

  testWidgets(
    'native Settings tabs apply build defaults and persist player choices',
    (tester) async {
      final preferences = SharedPreferencesAsync();
      const languageKey = 'language';
      const editionKey = 'cardEdition';
      const fastModeKey = 'fastMode';
      const debugOptions = bool.fromEnvironment('TAROT_DEBUG_OPTIONS');
      final oldFastMode = await preferences.getBool(fastModeKey);
      final oldLanguage = await preferences.getString(languageKey);
      final oldEdition = await preferences.getString(editionKey);
      addTearDown(() async {
        if (oldFastMode == null) {
          await preferences.remove(fastModeKey);
        } else {
          await preferences.setBool(fastModeKey, oldFastMode);
        }
        if (oldLanguage == null) {
          await preferences.remove(languageKey);
        } else {
          await preferences.setString(languageKey, oldLanguage);
        }
        if (oldEdition == null) {
          await preferences.remove(editionKey);
        } else {
          await preferences.setString(editionKey, oldEdition);
        }
      });
      await preferences.setString(languageKey, 'en');
      for (final previous in ['abstract', 'minimalist']) {
        await preferences.setString(editionKey, previous);
        await app.main();
        await tester.pumpAndSettle();
        expect(find.text(_english.play), findsOneWidget);
        expect(await preferences.getString(editionKey), 'scenic');
        await tester.pumpWidget(const SizedBox.shrink());
      }
      await preferences.setString(editionKey, '');
      await preferences.remove(fastModeKey);
      await app.main();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('card-edition-page')), findsOneWidget);
      await tester.tap(find.byKey(const Key('card-edition-minimal')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_english.continueFromTheme));
      await tester.pumpAndSettle();
      expect(await preferences.getString(editionKey), 'minimal');
      await tester.tap(find.byTooltip(_english.settings));
      await tester.pumpAndSettle();
      final fastMode = find.widgetWithText(SwitchListTile, _english.fastMode);
      final locked = find.widgetWithText(
        SwitchListTile,
        _english.playLockedLevels,
      );
      expect(tester.widget<SwitchListTile>(fastMode).value, debugOptions);
      if (debugOptions) {
        expect(tester.widget<SwitchListTile>(locked).value, isTrue);
      } else {
        expect(locked, findsNothing);
      }
      await screenshot(tester, 'settings-game');
      await tester.tap(fastMode);
      await tester.pumpAndSettle();
      if (debugOptions) {
        await tester.tap(locked);
        await tester.pumpAndSettle();
      }
      await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 900);
      await tester.pumpAndSettle();
      await screenshot(tester, 'settings-display');
      await tester.tap(find.text('Português'));
      await tester.pumpAndSettle();
      expect(await preferences.getString(languageKey), 'pt');
      await tester.pumpWidget(const SizedBox.shrink());
      await app.main();
      await tester.pumpAndSettle();
      expect(find.text(_portuguese.play), findsOneWidget);
      await tester.tap(find.byTooltip(_portuguese.settings));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, _portuguese.fastMode),
            )
            .value,
        !debugOptions,
      );
      if (debugOptions) {
        expect(
          tester
              .widget<SwitchListTile>(
                find.widgetWithText(
                  SwitchListTile,
                  _portuguese.playLockedLevels,
                ),
              )
              .value,
          isTrue,
        );
      }
    },
  );
}

Future<PuzzleCatalog> _loadCatalog() async => PuzzleCatalog.parse(
  await rootBundle.loadString('assets/puzzles/fool.json'),
);

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Future<void> _openPreview(WidgetTester tester, PuzzleDefinition puzzle) async {
  final stop = find.byKey(Key('phase-${puzzle.id}'));
  await tester.ensureVisible(stop);
  await tester.tap(stop);
  await tester.pumpAndSettle();
  final preview = find.byKey(_previewKey);
  expect(preview, findsOneWidget);
  final words = puzzleWords(_english, puzzle.textKey);
  final reason = puzzle.id;
  expect(
    find.descendant(of: preview, matching: find.text(words.title)),
    findsOneWidget,
    reason: reason,
  );
  expect(
    find
        .descendant(of: preview, matching: find.text(words.objective))
        .hitTestable(),
    findsOneWidget,
    reason: reason,
  );
  expect(find.byKey(_footprintKey), findsNothing, reason: reason);
  expect(
    find.byKey(const Key('phase-illustration')),
    findsOneWidget,
    reason: reason,
  );
  expect(
    find.text(_english.moveLimit(puzzle.limit)),
    findsOneWidget,
    reason: reason,
  );
  expect(
    find.text(difficultyName(_english, puzzle.difficulty)),
    findsOneWidget,
    reason: reason,
  );
  for (final target in puzzle.targets.values) {
    final request = target.isExact || target.switchesSuit
        ? markerRequestLabel(_english, target)
        : _english.suitAndQuota(suitName(_english, target.suit), target.quota);
    expect(
      find.bySemanticsLabel(
        _english.labelWithDetail(targetName(_english, target.label), request),
      ),
      findsOneWidget,
      reason: reason,
    );
  }
}

Future<void> _play(WidgetTester tester) async {
  final play = find.widgetWithText(DialogAction, _english.play);
  await tester.ensureVisible(play);
  await tester.tap(play);
  await tester.pumpAndSettle();
  expect(find.byKey(_boardKey), findsOneWidget);
}

void _expectCounterInset(
  WidgetTester tester,
  BoardSize size,
  int position,
  Finder counter,
) {
  final grid = tester.getRect(find.byKey(_boardKey));
  final pitch = grid.width / size.columns;
  final cell = Rect.fromLTWH(
    grid.left + size.columnOf(position) * pitch,
    grid.top + size.rowOf(position) * pitch,
    pitch,
    pitch,
  );
  final bounds = tester.getRect(counter);
  final insetCell = cell.deflate(pitch * .07);
  expect(insetCell.contains(bounds.topLeft), isTrue);
  expect(insetCell.contains(bounds.bottomRight), isTrue);
}

Future<void> _replayMove(
  WidgetTester tester,
  PuzzleDeal deal,
  String step,
) async {
  final armLink = step.startsWith('LINK ');
  if (armLink) {
    final deck = find.byKey(const Key('open-power-deck'));
    expect(deck, findsOneWidget);
    await tester.tap(deck);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('arm-link')));
    await tester.pumpAndSettle();
  }
  final puzzle = deal.puzzle;
  final size = puzzle.size;
  final rankUp = step.startsWith('RANK ');
  final route = armLink || rankUp ? step.substring(5) : step;
  final path = route.split(' ').map(size.parseCell).toList();
  final turn = deal.play(path, armLink: armLink, rankUp: rankUp);
  expect(turn, isNotNull, reason: '${puzzle.id} $step');
  await _trace(
    tester,
    size,
    path,
    rankUp: rankUp,
    beforeRelease: () {
      if (puzzle.rankLimit != null) {
        final preview = _tableau(tester).preview;
        expect(preview?.gains, turn!.stroke.gains, reason: step);
        expect(preview?.card, turn.stroke.card, reason: step);
        expect(preview?.delivery, turn.stroke.delivery, reason: step);
        expect(preview?.aimedCell, turn.stroke.delivery?.cell, reason: step);
        expect(_tableau(tester).board, turn.before, reason: step);
      }
      if (!puzzle.groupsTraces) return;
      final tableau = _tableau(tester);
      expect(tableau.preview?.merge, turn!.stroke.merge, reason: step);
      for (final delivery in turn.stroke.deliveries.entries) {
        final label = size.cellLabel(delivery.key);
        expect(
          tableau.progress[delivery.key],
          (turn.progressBefore[delivery.key] ?? 0) /
              puzzle.targets[delivery.key]!.quota,
        );
        expect(
          tableau.preview?.deliveries[delivery.key],
          delivery.value,
          reason: '$step at $label',
        );
      }
    },
  );
  final tableau = _tableau(tester);
  expect(tableau.values, deal.values, reason: '${puzzle.id} $step');
  expect(tableau.powers, deal.powers, reason: '${puzzle.id} $step');
  for (final entry in puzzle.targets.entries) {
    final label = size.cellLabel(entry.key);
    final counter = find.byKey(Key('target-value-$label'));
    final reason = '${puzzle.id} $step at $label';
    expect(
      tableau.progress[entry.key],
      closeTo(deal.progressAt(entry.key) / entry.value.quota, .0001),
      reason: reason,
    );
    expect(
      tester.widget<Text>(counter).data?.replaceFirst('\n', '/'),
      _english.targetProgress(deal.progressAt(entry.key), entry.value.quota),
      reason: reason,
    );
    final position = deal.markerCells[entry.key] ?? entry.key;
    _expectCounterInset(tester, size, position, counter);
  }
  final link = deal.link;
  if (link != null && !deal.finished) {
    expect(
      find.text(_english.linkMovesRemaining(link.movesLeft)),
      findsOneWidget,
    );
  }
}

TableauPainter _tableau(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byKey(_boardKey),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((widget) => widget.painter)
    .whereType<TableauPainter>()
    .single;

Future<void> _trace(
  WidgetTester tester,
  BoardSize size,
  List<int> path, {
  void Function()? beforeRelease,
  bool rankUp = false,
}) async {
  final bounds = tester.getRect(find.byKey(_boardKey));
  final pitch = bounds.width / size.columns;
  Offset center(int cell) =>
      bounds.topLeft +
      Offset(
        (size.columnOf(cell) + .5) * pitch,
        (size.rowOf(cell) + .5) * pitch,
      );
  if (rankUp) {
    for (final cell in path) {
      await tester.tapAt(center(cell));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    return;
  }
  final gesture = await tester.startGesture(center(path.first));
  for (final cell in path.skip(1)) {
    await gesture.moveTo(center(cell));
    await tester.pump();
  }
  beforeRelease?.call();
  await gesture.up();
  await tester.pumpAndSettle();
}
