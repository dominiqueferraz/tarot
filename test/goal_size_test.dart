import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/dialogs.dart' show SettingsScope;
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';

const _row = Key('goal-row');
const _density = 4.0;

Rect _silhouette(ByteData pixels, int width, Rect rect) {
  var bounds = Rect.zero;
  for (var y = (rect.top * _density).round(); y < rect.bottom * _density; y++) {
    for (
      var x = (rect.left * _density).round();
      x < rect.right * _density;
      x++
    ) {
      if (pixels.getUint8(4 * (y * width + x) + 3) <= 64) continue;
      final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
      bounds = bounds.isEmpty ? pixel : bounds.expandToInclude(pixel);
    }
  }
  return Rect.fromLTWH(
    bounds.left / _density,
    bounds.top / _density,
    bounds.width / _density,
    bounds.height / _density,
  );
}

Future<Map<String, Rect>> _measure(
  WidgetTester tester,
  Map<String, Key> icons,
  double maxExtent,
) async {
  final row = find.byKey(_row);
  final origin = tester.getTopLeft(row);
  final boundary = tester.renderObject<RenderRepaintBoundary>(row);
  final result = <String, Rect>{};
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _density);
    try {
      final pixels = (await image.toByteData())!;
      final strip = tester
          .getRect(find.descendant(of: row, matching: find.byType(Row)).first)
          .shift(-origin);
      final start = strip.left;
      final edges = [
        start,
        for (final divider in find.byType(VerticalDivider).evaluate())
          tester.getCenter(find.byWidget(divider.widget)).dx - origin.dx,
        strip.right,
      ];
      if (maxExtent == 24) {
        expect(strip.right, lessThanOrEqualTo(boundary.size.width + .01));
        final pitch = (strip.width + 1) / icons.length;
        expect(pitch, lessThanOrEqualTo(50.01));
        expect(
          pitch,
          closeTo(((boundary.size.width + 1) / 7).clamp(0, 50), .01),
        );
        for (final (i, key) in icons.values.indexed) {
          final center = tester.getCenter(find.byKey(key)).dx - origin.dx;
          expect(center, closeTo(start + pitch * (i + .5) - .5, .01));
        }
      }
      for (final entry in icons.entries) {
        final rect = tester.getRect(find.byKey(entry.value)).shift(-origin);
        final companion = entry.value == const Key('companion-goal');
        if (!companion) {
          expect(
            rect.width,
            lessThanOrEqualTo(maxExtent + .001),
            reason: entry.key,
          );
          expect(
            rect.height,
            lessThanOrEqualTo(maxExtent + .001),
            reason: entry.key,
          );
        }
        final left = edges.lastWhere((x) => x < rect.center.dx);
        final right = edges.firstWhere((x) => x > rect.center.dx);
        expect(
          rect.center.dx,
          closeTo((left + right) / 2, .26),
          reason: entry.key,
        );
        result[entry.key] = _silhouette(
          pixels,
          image.width,
          Rect.fromLTRB(
            (left + .75).clamp(0.0, boundary.size.width),
            0,
            right - .75,
            companion ? boundary.size.height : rect.bottom,
          ),
        );

        if (left == start && maxExtent == 24) {
          final leading = _silhouette(
            pixels,
            image.width,
            Rect.fromLTRB(0, 0, right - .75, boundary.size.height),
          );
          expect(leading.left, lessThanOrEqualTo(1.5), reason: entry.key);
        }
        final ink = result[entry.key]!;
        final inset = ((right - left - 1) * .15).clamp(0.0, 6.0);
        expect(
          ink.left - left,
          greaterThanOrEqualTo(inset - .75),
          reason: entry.key,
        );
        expect(
          right - ink.right,
          greaterThanOrEqualTo(inset - .75),
          reason: entry.key,
        );
      }
    } finally {
      image.dispose();
    }
  });
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Artwork artwork;
  late PuzzleCatalog catalog;
  setUpAll(() async {
    artwork = await Artwork.load();
    catalog = PuzzleCatalog.parse(
      await rootBundle.loadString(PuzzleCatalog.assetPath),
    );
  });

  for (final symbols in [true, false]) {
    testWidgets(
      'goal silhouettes keep their proportions with symbols $symbols',
      (tester) async {
        final ratios = <String, double>{};
        for (final (preview, width) in [
          (false, null),
          (true, null),
          (false, 258.0),
          (false, 196.0),
          (true, 196.0),
        ]) {
          final extent = preview ? 34.0 : 24.0;
          final seen = <String>{};
          for (final puzzle in catalog.puzzles) {
            final level = puzzle.elements;
            final icons = {
              if (level.companion case final animal?)
                animal.name: const Key('companion-goal'),
              for (final tile in level.goals.keys)
                tile.name: ValueKey('goal-icon-${tile.symbol}'),
            };
            if (seen.containsAll(icons.keys) &&
                (width == null || icons.length < 6 && puzzle.id != '208')) {
              continue;
            }
            seen.addAll(icons.keys);
            final goals = ElementGoals(puzzle, artwork, preview: preview);
            await tester.pumpWidget(
              MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: SettingsScope(
                  open: (_) {},
                  hapticsEnabled: false,
                  onHapticsChanged: (_) {},
                  showElementSymbols: symbols,
                  onElementSymbolsChanged: (_) {},
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: width ?? double.infinity,
                      ),
                      child: RepaintBoundary(key: _row, child: goals),
                    ),
                  ),
                ),
              ),
            );
            final context = tester.element(find.byType(ElementGoals));
            await tester.runAsync(
              () => Future.wait([
                for (final image in tester.widgetList<Image>(
                  find.byType(Image),
                ))
                  precacheImage(image.image, context),
              ]),
            );
            await tester.pumpAndSettle();
            final sizes = await _measure(tester, icons, extent);
            bool pile(String name) =>
                name == ElementTile.salt.name ||
                name == ElementTile.sulfur.name;
            final commonHeight = sizes.entries
                .where((e) => !pile(e.key) && e.key != level.companion?.name)
                .firstOrNull
                ?.value
                .height;
            for (final MapEntry(key: name, value: size) in sizes.entries) {
              final reason =
                  '${puzzle.id} $name $size at $width preview=$preview';
              expect(size.height, greaterThan(4), reason: reason);
              if (!symbols || name == level.companion?.name) {
                final center =
                    tester.getCenter(find.byKey(icons[name]!)).dx -
                    tester.getTopLeft(find.byKey(_row)).dx;
                expect(size.center.dx, closeTo(center, 1), reason: reason);
              }
              if (name == level.companion?.name) {
                expect(
                  size.center.dy,
                  closeTo(preview ? 30 : 22, 1),
                  reason: reason,
                );
                if (width == null) {
                  expect(
                    size.height,
                    inInclusiveRange(preview ? 43 : 28, preview ? 47 : 37),
                    reason: reason,
                  );
                }
              } else {
                final band = tester.getSize(find.byKey(icons[name]!)).height;
                if (!preview && width == 258 && puzzle.id == '208') {
                  const expected = (36 - 2 * 5.4) / (.82 * (.84 / .336));
                  expect(band, closeTo(expected, .01), reason: reason);
                }
                expect(
                  size.height,
                  closeTo(pile(name) ? band * .61 : commonHeight!, 1.5),
                  reason: reason,
                );
                expect(
                  size.center.dy,
                  closeTo(preview ? 17 : 13.5, 1),
                  reason: reason,
                );
              }
              if (!symbols &&
                  level.goals.keys.any(
                    (tile) => tile.material && tile.name == name,
                  )) {
                final frame = tester
                    .getRect(find.byKey(icons[name]!))
                    .shift(-tester.getTopLeft(find.byKey(_row)));
                expect(frame.contains(size.topLeft), isTrue, reason: reason);
                expect(
                  frame.contains(size.bottomRight),
                  isTrue,
                  reason: reason,
                );
              }
              if (!symbols) {
                final original = ratios.putIfAbsent(
                  name,
                  () => size.size.aspectRatio,
                );
                expect(
                  size.size.aspectRatio / original,
                  closeTo(1, .12),
                  reason: reason,
                );
              }
            }
          }
        }
      },
    );
  }
}
