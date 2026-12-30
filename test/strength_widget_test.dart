import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/cascade_audio.dart';
import 'package:tarot_squared/fool/active_deal.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/help_progress.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork art;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    art = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  Future<
    ({ActiveDeal active, Offset Function(int) center, List<BoardSound> sounds})
  >
  open(
    WidgetTester tester,
    int level, {
    bool reduced = false,
    String language = 'en',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    final puzzle = catalog.puzzles[level - 1];
    final active = ActiveDeal(puzzle, null);
    final sounds = <BoardSound>[];
    final lives = LifePool();
    addTearDown(lives.dispose);
    await tester.pumpWidget(
      MaterialApp(
        key: ObjectKey(active),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        home: MediaQuery(
          data: MediaQueryData.fromView(tester.view)
              .copyWith(disableAnimations: reduced),
          child: ElementPage(
            active: active,
            puzzle: puzzle,
            artwork: art,
            lives: lives,
            onClear: (_) {},
            onSound: (note) => sounds.add(note.sound),
            helpProgress: HelpProgress(
              catalog: catalog,
              clearedCount: level - 1,
            ),
            catalog: catalog,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byKey(const Key('element-board')));
    final size = puzzle.size;
    final pitch = board.width / size.columns;
    Offset center(int cell) =>
        board.topLeft +
        Offset(size.columnOf(cell) + .5, size.rowOf(cell) + .5) * pitch;
    return (active: active, center: center, sounds: sounds);
  }

  for (final language in ['en', 'pt', 'es']) {
    final reduced = language == 'es';
    testWidgets('Strength gestures and feedback in $language', (tester) async {
      final s = lookupAppLocalizations(Locale(language));
      for (final (level, hint, key, cue, numbered) in [
        (241, s.lionHint, 'puppy-B4', BoardSound.lionRoar, false),
        (241, s.lionHint, 'puppy-B4', BoardSound.lionRoar, true),
        (242, s.zincHint, 'zinc-arcs', BoardSound.zincArc, false),
        (249, s.elasticHint, 'elastic-route', BoardSound.elastic, false),
        (255, s.whirlwindHint, 'whirlwind', BoardSound.whirlwind, false),
        (255, s.whirlwindHint, 'whirlwind', BoardSound.whirlwind, true),
      ]) {
        final game = await open(
          tester,
          level,
          reduced: reduced,
          language: language,
        );
        final deal = game.active.elements;
        final cell = deal.size.parseCell;
        if (numbered) {
          deal.board[cell(level == 241 ? 'E4' : 'F3')] = ElementTile.coin6;
          await tester.pump();
        }
        final landing = deal.board[cell('E4')];
        final route =
            deal.lesson ?? 'B4 C4 D4 E4 F4'.split(' ').map(cell).toList();
        expect(find.text(hint), findsOneWidget, reason: '$level');
        final cancelled = await tester.startGesture(game.center(route.first));
        await tester.pump();
        expect(find.text(hint), findsNothing);
        if (level == 241) {
          for (final name in ['E4', 'F4']) {
            expect(find.byKey(Key('lion-landing-$name')), findsOneWidget);
          }
          expect(find.byKey(const Key('lion-landing-D4')), findsNothing);
        }
        await cancelled.cancel();
        await tester.pumpAndSettle();
        expect(game.sounds, isEmpty);
        expect(deal.moves, 0);
        final drag = await tester.startGesture(game.center(route.first));
        for (final i in route.skip(1)) {
          await drag.moveTo(game.center(i));
        }
        await tester.pump();
        expect(game.sounds, isEmpty);
        if (level == 249) expect(find.byKey(Key(key)), findsOneWidget);
        if (level == 255) {
          final firstHits = tester.widgetList<Semantics>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics &&
                  (widget.properties.value?.contains(s.previewFirstHit) ??
                      false),
            ),
          );
          expect(firstHits, hasLength(numbered ? 21 : 20));
          expect(
            firstHits.any((hit) => hit.properties.label!.startsWith('F3')),
            numbered,
          );
          for (final corner in ['B2', 'B6', 'F2', 'F6']) {
            expect(
              firstHits.any((hit) => hit.properties.label!.startsWith(corner)),
              isFalse,
            );
          }
        }
        await drag.up();
        await tester.pump();
        if (!reduced) {
          for (
            var i = 0;
            i < 30 && find.byKey(Key(key)).evaluate().isEmpty;
            i++
          ) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          expect(find.byKey(Key(key)), findsOneWidget, reason: '$level');
          if (level == 241) {
            expect(find.byKey(const Key('escort-E4')), findsNothing);
          }
          if (level == 242) expect(game.sounds, contains(cue));
        }
        await tester.pumpAndSettle();
        expect(deal.moves, 1, reason: '$level');
        expect(
          game.sounds.where((sound) => sound == cue),
          hasLength(1),
          reason: '$level',
        );
        if (level == 241) {
          expect(deal.companionHome, isTrue);
          expect(deal.board[cell('E4')], landing);
          if (numbered) expect(deal.board[cell('E4')].rank, 6);
          expect(
            game.sounds.where((sound) => sound == BoardSound.heavyStep),
            hasLength(reduced ? 0 : 1),
          );
        }
        if (level == 242) {
          expect(deal.progress[ElementTile.zinc], greaterThanOrEqualTo(2));
        }
        if (level == 249) {
          expect(
            deal.board.where((t) => t == ElementTile.elastic),
            hasLength(4),
          );
          expect(deal.progress[ElementTile.elastic], 1);
        }
        if (level == 255) {
          expect(deal.board, isNot(contains(ElementTile.strength)));
        }
      }
    });
  }

  testWidgets('a short jump, an overshoot and a turn miss the den', (
    tester,
  ) async {
    final game = await open(tester, 241);
    final deal = game.active.elements;
    final cell = deal.size.parseCell;
    for (final route in ['D4', 'G4', 'F4 F3']) {
      final drag = await tester.startGesture(game.center(cell('B4')));
      for (final point in route.split(' ')) {
        await drag.moveTo(game.center(cell(point)));
      }
      await drag.up();
      await tester.pumpAndSettle();
      expect(deal.moves, 0);
      expect(deal.animalCell, cell('B4'));
      expect(game.sounds, isNot(contains(BoardSound.lionRoar)));
    }
  });

  testWidgets('a shield is neither highlighted nor offered as a lion landing', (
    tester,
  ) async {
    final game = await open(tester, 241);
    final d = game.active.elements;
    final cell = d.size.parseCell;
    d.board[cell('E4')] = ElementTile.shield;
    d.facing[cell('E4')] = 0;
    final drag = await tester.startGesture(game.center(cell('B4')));
    await tester.pump();
    expect(find.byKey(const Key('lion-landing-E4')), findsNothing);
    expect(find.byKey(const Key('lion-landing-F4')), findsNothing);
    for (final name in ['C4', 'D4', 'E4']) {
      await drag.moveTo(game.center(cell(name)));
      await tester.pump();
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(d.moves, 0);
    expect(d.animalCell, cell('B4'));
    expect(d.board[cell('E4')], ElementTile.shield);
  });

  testWidgets('the lion lands on a numbered card via accessibility', (
    tester,
  ) async {
    final game = await open(tester, 241);
    final deal = game.active.elements;
    final s = lookupAppLocalizations(const Locale('en'));
    Semantics at(String name) => tester.widget<Semantics>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.label?.startsWith(name) ?? false),
      ),
    );
    at('B4').properties.onTap!();
    await tester.pump();
    expect(at('D4').properties.onTap, isNull);
    expect(at('E4').properties.hint, s.lionLand);
    at('E4').properties.onTap!();
    await tester.pump();
    expect(find.byKey(const Key('escort-E4')), findsOneWidget);
    expect(find.byKey(const Key('escort-D4')), findsNothing);
    await tester.pumpAndSettle();
    expect(deal.animalCell, deal.size.parseCell('E4'));
    expect(deal.moves, 1);
    expect(game.sounds, isNot(contains(BoardSound.lionRoar)));
  });

  for (final card in [ElementTile.wheel, ElementTile.lovers]) {
    testWidgets('the lion chooses ${card.name} in the same move', (
      tester,
    ) async {
      final game = await open(tester, 241);
      final deal = game.active.elements;
      final cell = deal.size.parseCell;
      deal.board[cell('E4')] = card;
      if (card == ElementTile.lovers) {
        deal.board[cell('F5')] = ElementTile.cup9;
        deal.board[cell('B3')] = ElementTile.wand7;
      }
      final jump = await tester.startGesture(game.center(cell('B4')));
      await jump.moveTo(game.center(cell('E4')));
      await jump.up();
      await tester.pumpAndSettle();
      expect(deal.moves, 0);
      if (card == ElementTile.wheel) {
        await tester.tap(find.byKey(const Key('turn-right')));
      } else {
        await tester.tap(find.byType(SimpleDialogOption).first);
      }
      await tester.pumpAndSettle();
      expect(deal.moves, 1);
      if (card == ElementTile.wheel) {
        expect(deal.quarterTurns, 1);
        expect(game.sounds, contains(BoardSound.revolution));
      } else {
        expect(deal.animalCell, cell('E4'));
        expect(game.sounds, contains(BoardSound.attraction));
      }
    });
  }

  testWidgets(
    'trace circles sit inside the rings and only the chosen pair snaps',
    (tester) async {
      final game = await open(tester, 249);
      final deal = game.active.elements;
      final rings = find.descendant(
        of: find.byKey(const Key('element-board')),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image == AssetImage(AppAssets.board(ElementTile.elastic)),
        ),
      );
      final path = deal.lesson!;
      final drag = await tester.startGesture(game.center(path.first));
      for (final cell in path.skip(1)) {
        await drag.moveTo(game.center(cell));
      }
      await tester.pump();
      expect(rings, findsNWidgets(6));
      List<Offset> openings() => List.generate(rings.evaluate().length, (i) {
        final art = tester.getRect(rings.at(i));
        return art.topLeft +
            Offset(art.width * 110 / 224, art.height * 125 / 224);
      });
      final before = openings();
      final start = game.center(path.first), end = game.center(path.last);
      for (final center in [start, end]) {
        expect(before.any((o) => (o - center).distance < .5), isTrue);
      }
      await drag.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 130));
      expect(find.byKey(const Key('elastic-route')), findsOneWidget);
      expect(rings, findsNWidgets(6));
      final during = openings();
      for (final o in before) {
        if ((o - start).distance < .5 || (o - end).distance < .5) continue;
        expect(during, contains(o));
      }
      final moving = during.where((o) => !before.contains(o));
      expect(moving, hasLength(2));
      for (final (origin, next) in [
        (start, game.center(path[1])),
        (end, game.center(path[path.length - 2])),
      ]) {
        final direction = next - origin;
        expect(
          moving.any((o) {
            final delta = o - origin;
            return delta.distance > 1 &&
                (delta / delta.distance - direction / direction.distance)
                        .distance <
                    .01;
          }),
          isTrue,
        );
      }
      await tester.pump(const Duration(milliseconds: 95));
      final afterTurn = openings().where((o) => !before.contains(o));
      expect(afterTurn, hasLength(2));
      for (final center in afterTurn) {
        expect(center.dx, closeTo(start.dx, .5));
        expect(center.dy, inExclusiveRange(start.dy, end.dy));
      }
      await tester.pumpAndSettle();
      expect(rings, findsNWidgets(4));
    },
  );

  testWidgets('a blocked band cannot cross an element or take a second turn', (
    tester,
  ) async {
    final game = await open(tester, 249);
    final deal = game.active.elements;
    for (final trace in [
      'B2 B3 B4 C4 D4 E4 F4 F3 F2',
      'F2 F3 E3 D3 C3 B3 B2',
      'B2 C2 D2 E2 F2',
    ]) {
      final path = trace.split(' ').map(deal.size.parseCell).toList();
      final drag = await tester.startGesture(game.center(path.first));
      for (final cell in path.skip(1)) {
        await drag.moveTo(game.center(cell));
      }
      await drag.up();
      await tester.pumpAndSettle();
      final straight = path.length == 5;
      expect(deal.moves, straight ? 1 : 0);
      expect(
        game.sounds.where((s) => s == BoardSound.elastic),
        hasLength(straight ? 1 : 0),
      );
    }
  });

  testWidgets('a band only snaps on release at another end', (tester) async {
    final game = await open(tester, 249);
    final deal = game.active.elements;
    final route = deal.lesson!;
    final drag = await tester.startGesture(game.center(route.first));
    for (final cell in route.skip(1)) {
      await drag.moveTo(game.center(cell));
    }
    await drag.moveTo(game.center(route[route.length - 2]));
    await drag.up();
    await tester.pumpAndSettle();
    expect(deal.moves, 0);
    expect(game.sounds, isNot(contains(BoardSound.elastic)));
    final reverse = await tester.startGesture(game.center(route.last));
    for (final cell in route.reversed.skip(1)) {
      await reverse.moveTo(game.center(cell));
    }
    await reverse.up();
    await tester.pumpAndSettle();
    expect(deal.moves, 1);
    expect(deal.progress[ElementTile.elastic], 1);
    for (var pairs = 2; pairs <= 3; pairs++) {
      final path = deal.elasticPaths.first;
      final gesture = await tester.startGesture(game.center(path.first));
      for (final cell in path.skip(1)) {
        await gesture.moveTo(game.center(cell));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(deal.progress[ElementTile.elastic], pairs);
    }
    expect(deal.hasElastic, isFalse);
    expect(
      game.sounds.where((sound) => sound == BoardSound.elastic),
      hasLength(3),
    );
  });
}
