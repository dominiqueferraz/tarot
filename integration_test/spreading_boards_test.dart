import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/display_card.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/main.dart';

import '../test/app_test.dart' show openPhase, english;
import '../test/board_ui_harness.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  testWidgets('spreading boards and canal openings', (tester) async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
    final artwork = await Artwork.load();
    final semantics = tester.ensureSemantics();
    try {
      for (final p in catalog.puzzles) {
        const subset = String.fromEnvironment('CHECK_LEVELS');
        if (subset.isNotEmpty && !subset.split(',').contains(p.id)) continue;
        final level = p.elements;
        if (level.stains.isEmpty &&
            level.flowers.isEmpty &&
            level.vines.isEmpty &&
            !level.opening.contains(ElementTile.mercury) &&
            level.canals.isEmpty) {
          continue;
        }
        debugPrint('Checking ${p.id}');
        await tester.pumpWidget(
          TarotSquaredApp(
            key: ValueKey(p.id),
            catalog: catalog,
            artwork: artwork,
            initialLanguage: 'en',
            initialCardEdition: CardEdition.engraved,
            unlockedPuzzle: p.id,
          ),
        );
        await tester.pumpAndSettle();
        await openPhase(tester, p.id);
        final d = ElementDeal(p);
        BoardUiHarness.verifyElements(tester, d, label: p.id);
        if (level.canals.isNotEmpty) {
          expect(
            find.bySemanticsLabel(RegExp(RegExp.escape(english.canalGate))),
            findsWidgets,
            reason: p.id,
          );
        }
        final stroke =
            d.lesson ??
            d
                .options()
                .firstWhere(
                  (m) => m.path.length >= 2 && m.kind == ElementMove.trace,
                  orElse: () => d.options().first,
                )
                .path;
        final rect = tester.getRect(find.byKey(const Key('element-board')));
        final pitch = rect.width / p.size.columns;
        Offset center(int cell) =>
            rect.topLeft +
            Offset(
              (p.size.columnOf(cell) + .5) * pitch,
              (p.size.rowOf(cell) + .5) * pitch,
            );
        final gesture = await tester.startGesture(center(stroke.first));
        for (final cell in stroke.skip(1)) {
          await gesture.moveTo(center(cell));
          await tester.pump();
        }
        expect(
          find.byKey(const Key('mercury-spread')),
          findsNothing,
          reason: p.id,
        );
        await gesture.up();
        await tester.pumpAndSettle();
        if (d.inspect(stroke)?.kind == ElementMove.revolution) {
          await tester.tap(
            find.byKey(Key(stroke.length == 2 ? 'turn-right' : 'turn-left')),
          );
          await tester.pumpAndSettle();
        }
        expect(d.play(stroke), isTrue, reason: p.id);
        expect(
          find.bySemanticsLabel(english.movesRemaining(d.remaining)),
          findsOneWidget,
          reason: p.id,
        );
      }
    } finally {
      semantics.dispose();
    }
  }, timeout: const Timeout(Duration(minutes: 30)));
}
