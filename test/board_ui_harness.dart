import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/puzzle_page.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/fool/target_counter.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';

final class BoardUiHarness {
  BoardUiHarness(this.tester, this.deal, this.label);

  final WidgetTester tester;
  final PuzzleDeal deal;
  final String label;

  static final grid = find.byKey(const Key('fool-grid'));

  TableauPainter get painter => tester
      .widgetList<CustomPaint>(
        find.descendant(of: grid, matching: find.byType(CustomPaint)),
      )
      .map((widget) => widget.painter)
      .whereType<TableauPainter>()
      .single;

  void verify() {
    final puzzle = deal.puzzle;
    final size = puzzle.size;
    final bounds = tester.getRect(grid);
    final pitch = bounds.width / size.columns;
    final media = MediaQueryData.fromView(tester.view);
    final safeWindow = Rect.fromLTRB(
      media.padding.left,
      media.padding.top,
      media.size.width - media.padding.right,
      media.size.height - media.padding.bottom,
    );
    final strings = AppLocalizations.of(tester.element(grid))!;
    expect(painter.puzzle.id, puzzle.id, reason: label);
    expect(bounds.height, closeTo(pitch * size.rows, .01), reason: label);
    expect(
      pitch,
      greaterThanOrEqualTo(media.size.width >= 580 ? 36 : 22),
      reason: label,
    );
    _inside(bounds, safeWindow, 'grid');
    if (media.size.width < media.size.height) {
      expect(
        bounds.center.dx,
        closeTo(safeWindow.center.dx, .01),
        reason: label,
      );
    }

    final moves = find.byKey(const Key('board-moves'));
    final moveBadge = tester.getRect(
      find.byKey(const Key('board-moves-background')),
    );
    final moveText = tester.getRect(moves);
    final moveStyle = _readoutStyle(moves, 'move count');
    expect(
      tester.widget<Text>(moves).data,
      strings.puzzleIndex(deal.movesLeft),
      reason: label,
    );
    expect(moveStyle.fontSize, 20, reason: label);
    expect(moveStyle.height, closeTo(1.06, .001), reason: label);
    expect(
      moveText.left - moveBadge.left,
      closeTo(moveBadge.right - moveText.right, .01),
      reason: label,
    );
    expect(
      moveText.top - moveBadge.top,
      closeTo(moveBadge.bottom - moveText.bottom, .01),
      reason: label,
    );
    expect(
      find.bySemanticsLabel(strings.movesRemaining(deal.movesLeft)),
      findsOneWidget,
      reason: label,
    );

    final rail = Rect.fromLTRB(
      bounds.left,
      safeWindow.top,
      bounds.right,
      bounds.top,
    );
    final suitPanel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    final suitBadge = tester.getRect(
      find.byKey(const Key('board-suits-background')),
    );
    _inside(suitPanel, suitBadge, 'suit panel');
    _inside(suitBadge, rail, 'suit rail');
    expect(
      suitPanel.left - suitBadge.left,
      closeTo(suitBadge.right - suitPanel.right, .01),
      reason: label,
    );
    expect(suitBadge.height, closeTo(BoardReadout.height, .01), reason: label);
    expect(suitBadge.right, lessThan(moveBadge.left), reason: label);
    _inside(moveBadge, rail, 'move badge');
    _inside(moveText, moveBadge, 'move text');
    expect(suitPanel.right, lessThan(moveBadge.left), reason: label);
    expect(
      suitPanel.center.dy,
      closeTo(moveBadge.center.dy, .01),
      reason: label,
    );

    final railKeys = {
      for (final target in puzzle.targets.values)
        target.isExact
            ? 'puzzle-card-${target.suit.name}-${target.rank}'
            : 'puzzle-suit-${target.suit.name}',
    };
    final railIcons = <Rect>[];
    for (final key in railKeys) {
      final icon = find.byKey(Key(key));
      expect(icon, findsOneWidget, reason: '$label $key');
      final rect = tester.getRect(icon);
      _inside(rect, suitPanel, key);
      expect(rect.center.dy, closeTo(suitPanel.center.dy, .01), reason: label);
      railIcons.add(rect);
    }
    railIcons.sort((left, right) => left.left.compareTo(right.left));
    if (railIcons.length > 1) {
      final gap = railIcons[1].left - railIcons[0].right;
      expect(gap, greaterThan(0), reason: label);
      for (var i = 1; i < railIcons.length; i++) {
        expect(
          railIcons[i].left - railIcons[i - 1].right,
          closeTo(gap, .01),
          reason: label,
        );
      }
    }
    final deck = find.byKey(const Key('open-power-deck'));
    if (deal.linkAvailable) {
      expect(deck, findsOneWidget, reason: label);
      final deckBounds = tester.getRect(deck);
      _inside(deckBounds, rail, 'power deck');
      expect(
        deckBounds.left,
        greaterThanOrEqualTo(suitPanel.right),
        reason: label,
      );
      expect(deckBounds.right, lessThan(moveBadge.left), reason: label);
    } else {
      expect(deck, findsNothing, reason: label);
    }

    final targetIcons = find.descendant(
      of: find.byType(PuzzlePage),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith('target-suit-'),
      ),
    );
    expect(targetIcons, findsNWidgets(puzzle.targets.length), reason: label);
    for (final MapEntry(key: cell, value: target) in puzzle.targets.entries) {
      final key = size.cellLabel(cell);
      final position = deal.markerCells[cell] ?? cell;
      final cellBounds = Rect.fromLTWH(
        bounds.left + size.columnOf(position) * pitch,
        bounds.top + size.rowOf(position) * pitch,
        pitch,
        pitch,
      );
      final icon = find.byKey(Key('target-suit-$key'));
      final value = find.byKey(Key('target-value-$key'));
      final counter = find.byKey(Key('target-counter-$key'));
      final iconBounds = tester.getRect(icon);
      final counterBounds = tester.getRect(counter);
      final counterText = tester.getRect(value);
      final placement = tester.widget<BoardTargetCounter>(counter).placement;
      final fixture = targetCellRect(
        placement.fixtureBounds,
        pitch,
        origin: cellBounds.topLeft,
      );
      final markerPainter =
          tester.widget<CustomPaint>(icon).painter! as RankedPipsPainter;
      final counterStyle = _readoutStyle(value, '$key target count');
      final progress = deal.progressAt(cell);

      expect(markerPainter.suit, target.suit, reason: '$label $key');
      expect(markerPainter.rank, target.rank, reason: '$label $key');
      expect(
        iconBounds.width,
        greaterThanOrEqualTo(pitch * .29),
        reason: '$label $key',
      );
      expect(
        iconBounds.height,
        greaterThanOrEqualTo(pitch * .29),
        reason: '$label $key',
      );
      expect(
        iconBounds.center.dx,
        greaterThan(cellBounds.center.dx),
        reason: '$label $key',
      );
      expect(
        iconBounds.center.dy,
        lessThan(cellBounds.center.dy),
        reason: '$label $key',
      );
      final insetCell = cellBounds.deflate(pitch * .07);
      _inside(iconBounds, insetCell, '$key suit');
      _inside(counterBounds, insetCell, '$key badge');
      _inside(fixture, insetCell, '$key fixture');
      _inside(counterText, counterBounds, '$key text');
      expect(
        iconBounds.deflate(.01).overlaps(counterBounds),
        isFalse,
        reason: '$label $key',
      );
      expect(
        iconBounds.deflate(.01).overlaps(fixture),
        isFalse,
        reason: '$label $key',
      );
      expect(
        counterBounds.deflate(.01).overlaps(fixture),
        isFalse,
        reason: '$label $key',
      );
      expect(
        counterText.center.dx,
        closeTo(counterBounds.center.dx, .01),
        reason: '$label $key',
      );
      expect(
        counterStyle.fontFamily,
        moveStyle.fontFamily,
        reason: '$label $key',
      );
      expect(
        counterStyle.fontSize,
        inInclusiveRange(11, 16),
        reason: '$label $key',
      );
      expect(
        counterStyle.height,
        closeTo(placement.stacked ? 1.18 : 1.06, .001),
        reason: '$label $key',
      );
      expect(
        tester.widget<Text>(value).data?.replaceFirst('\n', '/'),
        strings.targetProgress(progress, target.quota),
        reason: '$label $key',
      );

      final targetLabel = targetName(strings, target.label);
      final goal = puzzle.groupsTraces
          ? strings.labelWithDetail(
              targetLabel,
              markerRequestLabel(strings, target, progress: progress),
            )
          : strings.labelWithDetail(
              strings.namedTargetProgress(
                targetLabel,
                strings.targetProgress(progress, target.quota),
              ),
              suitName(strings, target.suit),
            );
      final semantics = strings.labelWithDetail(
        size.cellLabel(position),
        target.aimDirection == null
            ? goal
            : strings.labelWithDetail(
                goal,
                aimDirectionName(strings, target.aimDirection!),
              ),
      );
      expect(
        find.bySemanticsLabel(semantics),
        findsOneWidget,
        reason: '$label $key',
      );
    }
    expect(tester.takeException(), isNull, reason: label);
  }

  TextStyle _readoutStyle(Finder finder, String name) {
    final text = tester.widget<Text>(finder);
    expect(
      text.style?.fontFamily,
      isNull,
      reason: '$label $name inherits the UI font',
    );
    final style = DefaultTextStyle.of(tester.element(finder)).style
        .merge(text.style);
    expect(style.fontWeight, FontWeight.w700, reason: '$label $name');
    expect(
      style.fontFeatures,
      contains(const FontFeature.tabularFigures()),
      reason: '$label $name',
    );
    expect(style.fontFamily, isNot('Baskerville'), reason: '$label $name');
    return style;
  }

  void _inside(Rect content, Rect area, String name) {
    expect(content.isEmpty, isFalse, reason: '$label $name');
    final tolerance = area.inflate(.01);
    expect(
      tolerance.contains(content.topLeft),
      isTrue,
      reason: '$label $name: $content in $area',
    );
    expect(
      tolerance.contains(content.bottomRight),
      isTrue,
      reason: '$label $name: $content in $area',
    );
  }
}
