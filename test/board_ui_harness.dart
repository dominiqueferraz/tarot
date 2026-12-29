import 'package:material_ui/material_ui.dart' show Scaffold, VerticalDivider;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/artwork.dart';
import 'package:tarot_squared/campaign/phase_preview.dart';
import 'package:tarot_squared/design_tokens.dart';
import 'package:tarot_squared/dialogs.dart';
import 'package:tarot_squared/fool/board_footprint.dart';
import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/fool/guide_hint.dart';
import 'package:tarot_squared/illustrated_chrome.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/element_page.dart';
import 'package:tarot_squared/fool/painted_puzzle_scene.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/lives_indicator.dart';

final class BoardUiHarness {
  static void _verifyWhiteReadout(
    WidgetTester tester,
    Finder item,
    String label,
  ) {
    final surface = find
        .descendant(of: item, matching: find.byType(DecoratedBox))
        .first;
    final decoration =
        tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFFFFFFF), reason: label);
    expect(decoration.border, isNotNull, reason: label);
  }

  static void _verifyHeadline(
    WidgetTester tester,
    Finder plaque,
    String label,
  ) {
    final widget = tester.widget<StoryPlaque>(plaque);
    for (final text in [widget.title, ?widget.subtitle]) {
      final line = find.descendant(of: plaque, matching: find.text(text));
      final paragraph = tester.renderObject<RenderParagraph>(line);
      final wrapped = widget.wrapSubtitle && text == widget.subtitle;
      expect(paragraph.maxLines, wrapped ? null : 1, reason: '$label $text');
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$label $text');
      final bounds = tester.getRect(plaque);
      final actual = tester.getRect(line);
      expect(actual.top, greaterThanOrEqualTo(bounds.top), reason: label);
      expect(actual.bottom, lessThanOrEqualTo(bounds.bottom), reason: label);
      expect(actual.left, greaterThanOrEqualTo(bounds.left), reason: label);
      expect(actual.right, lessThanOrEqualTo(bounds.right), reason: label);
    }
  }

  static void verifyLaunch(
    WidgetTester tester,
    PuzzleDefinition puzzle,
    int phaseNumber, {
    required String label,
  }) {
    final preview = find.byType(PhasePreview);
    expect(preview, findsOneWidget, reason: label);
    final context = tester.element(preview);
    final strings = AppLocalizations.of(context)!;
    final lives = tester.widget<PhasePreview>(preview).lives;
    final words = puzzleWords(strings, puzzle.textKey);
    final elements = puzzle.elements;
    final objective = elementObjective(strings, puzzle);
    Finder inside(Finder finder) =>
        find.descendant(of: preview, matching: finder);
    final body = inside(find.text(objective));
    final heading = inside(find.byKey(const Key('phase-heading')));
    final frame = tester.getRect(heading);
    final pin = tester.getRect(inside(find.byType(StagePin)));
    final titleText = find.descendant(
      of: heading,
      matching: find.text(words.title),
    );
    final title = tester.getRect(titleText);
    expect(tester.widget<Text>(titleText).maxLines, 1, reason: label);
    expect(pin.left, closeTo(frame.left, .01), reason: label);
    expect(pin.right, lessThan(title.left), reason: label);
    expect(title.right, lessThanOrEqualTo(frame.right + .01), reason: label);
    expect(pin.center.dy, closeTo(title.center.dy, .01), reason: label);
    expect(pin.width, greaterThan(pin.height), reason: label);
    for (final art in [TrailArt.close, TrailArt.moves, TrailArt.difficulty]) {
      expect(
        inside(find.byWidgetPredicate((w) => w is PaintedIcon && w.art == art)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(objective.trim(), isNotEmpty, reason: label);
    expect(body.hitTestable(), findsOneWidget, reason: label);
    final paragraph = tester.renderObject<RenderParagraph>(body);
    expect(paragraph.maxLines, 1, reason: label);
    expect(paragraph.didExceedMaxLines, isFalse, reason: label);

    final painting = inside(find.byType(PaintedPuzzleScene));
    expect(painting, findsOneWidget, reason: label);
    final artBounds = tester.getRect(painting);
    final level = int.parse(puzzle.id);
    final chapter = ChapterPainting.forLevel(level)!;
    expect(
      tester.widget<Text>(titleText).style!.color,
      chapter.ink,
      reason: label,
    );
    expect(
      artBounds.size.aspectRatio,
      closeTo(ChapterPainting.aspectRatio, .001),
      reason: label,
    );
    final phrase = inside(find.byKey(const Key('phase-story-goal')));
    final phraseBounds = tester.getRect(phrase);
    expect(phraseBounds.width, artBounds.width, reason: label);
    expect(
      tester.getRect(body).width,
      lessThanOrEqualTo(phraseBounds.width + .01),
      reason: label,
    );
    final objectives = inside(find.byKey(const Key('phase-objectives')));
    final objectiveBounds = tester.getRect(objectives);
    expect(objectiveBounds.width, artBounds.width, reason: label);
    expect(phraseBounds.top, greaterThan(artBounds.bottom), reason: label);
    expect(
      objectiveBounds.top,
      greaterThan(phraseBounds.bottom),
      reason: label,
    );
    final moves = tester.getRect(
      inside(find.text(strings.moveLimit(puzzle.limit))),
    );
    final difficulty = tester.getRect(
      inside(find.text(difficultyName(strings, puzzle.difficulty))),
    );
    expect(moves.top, greaterThan(objectiveBounds.bottom), reason: label);
    expect(moves.right, lessThan(difficulty.left), reason: label);
    expect(moves.center.dy, closeTo(difficulty.center.dy, .01), reason: label);
    final livesControl = inside(find.byType(LivesIndicator));
    final livesArea = tester.getRect(livesControl);
    final scrollArea = tester.getRect(
      inside(find.byType(SingleChildScrollView)),
    );
    final action = tester.getRect(inside(find.byType(DialogAction)));
    expect(action.top, greaterThan(scrollArea.bottom), reason: label);
    expect(livesArea.top, greaterThan(scrollArea.bottom), reason: label);
    expect(action.top, greaterThan(livesArea.bottom), reason: label);
    expect(action.center.dx, closeTo(artBounds.center.dx, .01), reason: label);
    expect(livesArea.center.dx, closeTo(action.center.dx, .01), reason: label);
    expect(
      tester.getSize(livesControl).height,
      greaterThanOrEqualTo(48),
      reason: label,
    );
    expect(action.height, greaterThanOrEqualTo(48), reason: label);
    expect(
      inside(find.byType(DialogAction)).hitTestable(),
      findsOneWidget,
      reason: label,
    );
    final rating = tester.widget<PhasePreview>(preview).bestStars;
    if (rating == null) {
      expect(inside(find.byType(CampaignStars)), findsNothing, reason: label);
    } else {
      expect(
        tester.widget<CampaignStars>(inside(find.byType(CampaignStars))).stars,
        rating,
        reason: label,
      );
    }
    final image = find.descendant(of: painting, matching: find.byType(Image));
    expect(
      tester.widget<Image>(image).image,
      AssetImage(ChapterPanorama.forLevel(level).assetFor(false)),
      reason: label,
    );
    expect(
      inside(find.byTooltip(strings.close)),
      findsOneWidget,
      reason: label,
    );
    expect(inside(find.byType(GuideHint)), findsNothing, reason: label);
    expect(
      inside(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is BoardFootprintPainter,
        ),
      ),
      findsNothing,
      reason: label,
    );

    final opening = ElementDeal(puzzle);
    final visibleText = [
      for (final text in tester.widgetList<Text>(inside(find.byType(Text))))
        text.data ?? text.textSpan!.toPlainText(),
    ];
    final lifeStatus = inside(find.byType(LifeStatus));
    expect(lifeStatus, findsOneWidget, reason: label);
    final lifeStatusBounds = tester.getRect(lifeStatus);
    expect(
      lifeStatusBounds.top - livesArea.top,
      closeTo(livesArea.bottom - lifeStatusBounds.bottom, .01),
      reason: label,
    );
    final hearts = find.descendant(
      of: lifeStatus,
      matching: find.byType(PaintedIcon),
    );
    expect(
      tester.widgetList<PaintedIcon>(hearts).map((heart) => heart.art),
      orderedEquals([
        ...List.filled(lives.remaining, TrailArt.life),
        ...List.filled(LifePool.capacity - lives.remaining, TrailArt.spentLife),
      ]),
      reason: label,
    );
    final countdownText = find.descendant(
      of: lifeStatus,
      matching: find.byType(Text),
    );
    expect(countdownText, findsNothing, reason: label);
    expect(
      visibleText,
      unorderedEquals([
        words.title,
        strings.puzzleIndex(phaseNumber),
        objective,
        for (final goal in elements.goals.entries) ...[
          if (goal.key.numbered) goal.key.symbol,
          strings.puzzleIndex(goal.value - (opening.progress[goal.key] ?? 0)),
        ],
        strings.moveLimit(puzzle.limit),
        difficultyName(strings, puzzle.difficulty),
        lives.remaining == 0 ? strings.noLivesLeft : strings.play,
      ]),
      reason: label,
    );

    final goals = inside(find.byType(ElementGoals));
    final group = tester.getRect(goals);
    final columns =
        opening.level.goals.length + (opening.level.hasCompanion ? 1 : 0);
    expect(group.center.dx, closeTo(artBounds.center.dx, .01), reason: label);
    expect(
      group.width,
      closeTo((77.0 * columns - 1).clamp(0.0, objectiveBounds.width), .01),
      reason: label,
    );
    expect(group.top - objectiveBounds.top, closeTo(4, .01), reason: label);
    expect(
      objectiveBounds.bottom - group.bottom,
      closeTo(4, .01),
      reason: label,
    );
    verifyCountdown(tester, opening, goals);
  }

  static void verifySulfurGuide(WidgetTester tester, ElementDeal deal) {
    final board = find.byKey(const Key('element-board'));
    final strings = AppLocalizations.of(tester.element(board))!;
    final guide = find.descendant(of: board, matching: find.byType(GuideHint));
    if (deal.lesson == null) {
      expect(guide, findsNothing);
      return;
    }

    final (hint, stage) = [
      (strings.elementSulfurHint, ElementTile.sulfur),
      (strings.elementFirstSpark, ElementTile.kindling),
      (strings.elementSulfurKindledHint, ElementTile.kindled),
      (strings.elementSulfurBurnoutHint, ElementTile.burning),
    ][deal.moves];
    expect(
      find.descendant(of: guide, matching: find.text(hint)),
      findsOneWidget,
    );
    final watched = [
      for (final (cell, tile) in deal.board.indexed)
        if (tile == stage && (deal.moves > 0 || deal.lesson!.contains(cell)))
          cell,
    ];
    expect(watched, isNotEmpty, reason: 'City Gate move ${deal.moves + 1}');
    final name = deal.moves < 2
        ? strings.elementSulfurFresh
        : strings.elementSulfurKindled;
    for (final cell in watched) {
      final label = strings.labelWithDetail(
        deal.size.cellLabel(cell),
        deal.gilded.contains(cell)
            ? strings.labelWithDetail(name, strings.gildedCell)
            : name,
      );
      final piece = find.descendant(
        of: board,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == label,
        ),
      );
      expect(piece, findsOneWidget);
      if (deal.moves > 0) {
        expect(
          find.descendant(
            of: piece,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).color ==
                      const Color(0x70F6CC61),
            ),
          ),
          findsOneWidget,
          reason: label,
        );
      }
    }
  }

  static void verifyScene(
    WidgetTester tester,
    PuzzleDefinition puzzle,
    Finder grid,
    String label,
  ) {
    final frame = find.byType(GameplayPainting);
    final world = tester.widget<GameplayPainting>(frame);
    _verifyHeadline(tester, find.byKey(world.headerAnchor), label);
    final chapter =
        ChapterPainting.forLevel(ChapterPainting.levelFor(puzzle) ?? 0) ??
        ChapterPainting.fool;
    final heading = tester.widget<StoryPlaque>(find.byKey(world.headerAnchor));
    expect(heading.borderColor, chapter.accent, reason: label);
    expect(heading.titleColor, chapter.ink, reason: label);
    expect(
      tester.widget<ChapterMedallion>(find.byType(ChapterMedallion)).chapter,
      chapter,
      reason: label,
    );
    expect(world.level, int.parse(puzzle.id), reason: label);
    final screen = tester.getRect(frame);
    final viewport = tester.getRect(find.byType(Scaffold).last);
    expect(screen, viewport, reason: '$label full-screen painting');
    final stage = tester
        .getRect(find.byKey(world.artAnchor))
        .shift(-screen.topLeft);
    final toolbarCenter =
        tester.getCenter(find.byKey(const Key('puzzle-header-rail'))).dx -
        screen.left;
    final header = tester
        .getRect(find.byKey(world.headerAnchor))
        .shift(-screen.topLeft);
    final tray = tester
        .getRect(find.byKey(world.trayAnchor))
        .shift(-screen.topLeft);
    final level = int.parse(puzzle.id);
    final scene = ChapterPanorama.forLevel(level);
    final landscape = screen.width > screen.height;
    expect(world.asset, scene.assetFor(landscape), reason: label);
    final wide = stage.right < tray.left;
    final bounds = GameViewport.isLarge(screen.size)
        ? scene.stageFrame(stage, screen.size)
        : scene.frame(
            header,
            Rect.fromLTWH(0, 0, screen.width, tray.top),
            centerX: stage.center.dx,
          );
    final view = scene.framing(
      bounds,
      viewport: screen.size,
      subjectWidth: stage.width,
    );
    final focus = landscape ? scene.wide : scene.near;
    final scale = view.destination.width / view.source.width;
    final center =
        view.destination.left + (focus.center.dx - view.source.left) * scale;
    expect(center, closeTo(toolbarCenter, .01), reason: label);
    final paintedWidth = focus.width * scale;
    final paintedHeight = focus.height * scale;
    expect(paintedWidth, lessThanOrEqualTo(stage.width - 5.99), reason: label);
    expect(
      paintedHeight,
      lessThanOrEqualTo(bounds.height * .8 + .01),
      reason: label,
    );
    expect(
      paintedWidth >= stage.width - 6.01 ||
          paintedHeight >= bounds.height * .8 - .01,
      isTrue,
      reason: label,
    );
    expect(bounds.top, greaterThan(header.bottom), reason: label);
    expect(bounds.center.dx, closeTo(toolbarCenter, .01), reason: label);
    if (wide) {
      expect(stage.right, lessThan(tray.left), reason: label);
      expect(center + paintedWidth / 2, lessThan(tray.left), reason: label);
      expect(bounds.bottom, lessThan(screen.height), reason: label);
    } else {
      expect(bounds.bottom, lessThan(tray.top), reason: label);
      expect(bounds.center.dx, closeTo(tray.center.dx, .01), reason: label);
    }
    expect(
      tester.getRect(grid).top,
      greaterThan(tray.top + screen.top),
      reason: label,
    );
  }

  static void verifyCountdown(
    WidgetTester tester,
    ElementDeal deal,
    Finder goals,
  ) {
    final strings = AppLocalizations.of(tester.element(goals))!;
    expect(
      find.descendant(of: goals, matching: find.byType(VerticalDivider)),
      findsNWidgets(
        deal.level.goals.length - (deal.level.hasCompanion ? 0 : 1),
      ),
    );
    final row = tester.getRect(goals);
    final icons = [
      if (deal.level.hasCompanion) const Key('companion-goal'),
      for (final tile in deal.level.goals.keys)
        ValueKey('goal-icon-${tile.symbol}'),
    ];
    final strip = tester.getRect(
      find.descendant(of: goals, matching: find.byType(Row)).first,
    );
    final dividers = find.descendant(
      of: goals,
      matching: find.byType(VerticalDivider),
    );
    final edges = [
      strip.left,
      for (var i = 0; i < icons.length - 1; i++)
        tester.getCenter(dividers.at(i)).dx,
      strip.right,
    ];
    expect(strip.right, lessThanOrEqualTo(row.right + .01));
    for (final (index, key) in icons.indexed) {
      final icon = find.descendant(of: goals, matching: find.byKey(key));
      expect(
        tester.getCenter(icon).dx,
        closeTo((edges[index] + edges[index + 1]) / 2, .26),
        reason: '${deal.puzzle.id} $key',
      );
    }
    for (final goal in deal.level.goals.entries) {
      final count = switch (goal.key) {
        ElementTile.ink => deal.stains.length,
        ElementTile.flower => deal.flowers.length,
        ElementTile.vine => deal.vines.length,
        ElementTile.fence => deal.fences.length,
        _ => (goal.value - (deal.progress[goal.key] ?? 0)).clamp(0, goal.value),
      };
      final name = elementGoalName(strings, goal.key);
      final label = goal.key.numbered
          ? strings.elementRankGoalRemaining(name, count)
          : strings.elementGoalRemaining(name, count);
      final counter = find.descendant(
        of: goals,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == label,
        ),
      );
      expect(counter, findsOneWidget, reason: "${deal.puzzle.id} $label");
      final remaining = find.descendant(
        of: counter,
        matching: find.byKey(ValueKey('goal-remaining-${goal.key.symbol}')),
      );
      expect(tester.widget<Text>(remaining).data, strings.puzzleIndex(count));
      final iconBox = find.descendant(
        of: counter,
        matching: find.byKey(ValueKey('goal-icon-${goal.key.symbol}')),
      );
      final glyph = tester.getRect(iconBox);
      if (goal.key == ElementTile.shield) {
        final image = tester.widget<Image>(
          find.descendant(of: iconBox, matching: find.byType(Image)),
        );
        expect(image.image, AssetImage(AppAssets.board(ElementTile.shield)));
      }
      final value = tester.getRect(remaining);
      expect(glyph.center.dx, closeTo(value.center.dx, .01));
      expect(value.top, greaterThanOrEqualTo(glyph.bottom - .01));
      expect(
        value.height,
        greaterThanOrEqualTo(14),
        reason: '${deal.puzzle.id} $name at ${tester.view.physicalSize}',
      );
      if (goal.key.numbered) {
        final icon = tester.widget<ElementGlyph>(
          find.descendant(of: counter, matching: find.byType(ElementGlyph)),
        );
        expect(icon.tile.rank, goal.key.rank);
        expect(icon.tile.cardSuit, isNull);
      }
    }
  }

  static ({Rect moves, Rect readout, Rect? control}) _verifyBoardTop(
    WidgetTester tester,
    Rect bounds,
    String label,
  ) {
    final moves = tester.getRect(
      find.byKey(const Key('board-moves-background')),
    );
    final readout = tester.getRect(find.byKey(const Key('board-goals')));
    final tray = tester.getRect(find.byKey(const Key('puzzle-board-tray')));
    final screen = tester.getRect(find.byType(GameplayPainting));
    final world = tester.widget<GameplayPainting>(
      find.byType(GameplayPainting),
    );
    final padding = MediaQuery.paddingOf(
      tester.element(find.byType(GameplayPainting)),
    );
    final safeCenter = screen.center.dx + (padding.left - padding.right) / 2;
    final art = tester.getRect(find.byKey(world.artAnchor));
    final wide = art.right < tray.left;
    if (wide) {
      expect(tray.center.dx, greaterThan(safeCenter), reason: label);
      expect(tray.right, lessThan(screen.right - padding.right), reason: label);
    } else {
      expect(tray.center.dx, closeTo(safeCenter, .01), reason: label);
    }
    expect(
      tray.width,
      lessThanOrEqualTo(screen.width - 12 + .01),
      reason: label,
    );
    for (final inset in [readout.top - tray.top, bounds.top - readout.bottom]) {
      expect(inset, closeTo(4, .01), reason: label);
    }
    for (final inset in [
      bounds.left - tray.left,
      tray.right - bounds.right,
      tray.bottom - bounds.bottom,
    ]) {
      expect(inset, closeTo(10, .01), reason: label);
    }
    if (GameViewport.isLarge(screen.size)) {
      expect(bounds.size.longestSide, lessThanOrEqualTo(480.01), reason: label);
      expect(art.height, greaterThanOrEqualTo(53.99), reason: label);
      if (wide) {
        expect(
          (art.left + tray.right) / 2,
          closeTo(safeCenter, .01),
          reason: label,
        );
      }
    } else if (tray.width < screen.width - padding.horizontal - 12 - .01) {
      final compactInset = screen.height < 720 && padding.horizontal > 0;
      expect(
        art.height,
        lessThanOrEqualTo(
          BoardStyle.minSceneHeight +
              BoardStyle.sceneAllowance +
              (compactInset ? 37 : 0) +
              .01,
        ),
        reason: label,
      );
    }
    final counter = find.byKey(const Key('board-moves'));
    final number = int.parse(tester.widget<Text>(counter).data!);
    final chapter = ChapterTheme.of(tester.element(counter));
    final face =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byKey(const Key('board-moves-background')),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(face.shape, BoxShape.circle, reason: label);
    expect(face.color, number < 5 ? rust : chapter.ink, reason: label);
    expect(
      find.descendant(
        of: find.byKey(const Key('board-goals')),
        matching: find.byType(BoardReadout),
      ),
      findsNothing,
    );
    expect(
      readout.left,
      closeTo(tray.left + BoardStyle.trayInset, .01),
      reason: label,
    );
    expect(
      moves.right,
      closeTo(tray.right - BoardStyle.trayInset, .01),
      reason: label,
    );
    expect(moves.center.dy, closeTo(readout.center.dy, .01), reason: label);
    expect(moves.width, closeTo(moves.height, .01), reason: label);
    expect(moves.height, inInclusiveRange(33.99, 44.01), reason: label);
    final style = _readoutStyle(tester, counter, label);
    expect(style.fontSize, closeTo(23 * moves.height / 44, .01), reason: label);
    expect(style.color, const Color(0xFFFFFFFF), reason: label);
    final slot = find.byKey(const Key('board-control'));
    final control = slot.evaluate().isEmpty ? null : tester.getRect(slot);
    if (control != null) {
      expect(control.width, closeTo(48, .01), reason: label);
      expect(control.height, closeTo(48, .01), reason: label);
      expect(control.left, closeTo(readout.right, .01), reason: label);
      expect(control.right, closeTo(moves.left, .01), reason: label);
      expect(control.center.dy, closeTo(moves.center.dy, .01), reason: label);
    } else {
      expect(moves.left - readout.right, closeTo(9, .01), reason: label);
    }
    final rail = tester.getRect(find.byKey(const Key('board-rail')));
    expect(rail.height, closeTo(BoardStyle.statusHeight, .01), reason: label);
    expect(rail.left, closeTo(readout.left, .01), reason: label);
    expect(rail.right, closeTo(moves.right, .01), reason: label);
    return (moves: moves, readout: readout, control: control);
  }

  static void verifyElements(
    WidgetTester tester,
    ElementDeal deal, {
    required String label,
  }) {
    final grid = find.byKey(const Key('element-board'));
    final bounds = tester.getRect(grid);
    final pitch = bounds.width / deal.size.columns;
    expect(bounds.height, closeTo(pitch * deal.size.rows, .01), reason: label);
    final view = MediaQueryData.fromView(tester.view);
    expect(
      pitch,
      greaterThanOrEqualTo(view.size.width >= 580 ? 36 : 22),
      reason: label,
    );
    expect(
      bounds.bottom,
      lessThanOrEqualTo(view.size.height - view.padding.bottom + .01),
      reason: label,
    );
    final goals = find.descendant(
      of: find.byType(ElementPage),
      matching: find.byType(ElementGoals),
    );
    expect(goals, findsOneWidget, reason: label);
    verifyCountdown(tester, deal, goals);
    verifyScene(tester, deal.puzzle, grid, label);
    final moveStyle = _readoutStyle(
      tester,
      find.byKey(const Key('board-moves')),
      label,
    );
    for (final tile in deal.level.goals.keys) {
      final amount = find.byKey(ValueKey('goal-remaining-${tile.symbol}'));
      final style = _readoutStyle(tester, amount, label);
      expect(style.fontFamily, moveStyle.fontFamily, reason: label);
    }
    final (:moves, :readout, :control) = _verifyBoardTop(tester, bounds, label);
    final gauge = find.byKey(const Key('reserve-gauge'));
    if (gauge.evaluate().isNotEmpty) {
      final gaugeFace = find.byKey(const Key('reserve-gauge-face'));
      _verifyWhiteReadout(tester, gaugeFace, label);
      final face = tester.getRect(gaugeFace);
      expect(
        tester.getRect(gauge),
        rectMoreOrLessEquals(control!),
        reason: label,
      );
      expect(
        face.center,
        offsetMoreOrLessEquals(control.center),
        reason: label,
      );
      expect(face.top, closeTo(moves.top, .01), reason: label);
      expect(face.bottom, closeTo(moves.bottom, .01), reason: label);
      expect(readout.right, lessThan(face.left), reason: label);
      expect(face.width, closeTo(30 * moves.height / 44, .01), reason: label);
      expect(
        moves.left - face.right,
        greaterThanOrEqualTo(8.99),
        reason: label,
      );
    } else {
      expect(control, isNull, reason: label);
    }
    final first = deal.level.goals.keys.first;
    final icon = tester.getRect(
      find.byKey(ValueKey('goal-icon-${first.symbol}')),
    );
    final stackHeight = (icon.height + 20).clamp(34.0, 44.0);
    final upper = deal.level.hasCompanion && stackHeight < 36
        ? 36.0
        : stackHeight;
    expect(
      moves.height,
      inInclusiveRange(stackHeight - .25, upper + .25),
      reason: label,
    );
    final counters = tester.getRect(goals);
    final columns = deal.level.goals.length + (deal.level.hasCompanion ? 1 : 0);
    final groupWidth = (53.0 * columns - 1).clamp(0.0, readout.width);
    expect(
      counters,
      rectMoreOrLessEquals(
        Rect.fromLTWH(readout.left, readout.top, groupWidth, readout.height),
        epsilon: .01,
      ),
      reason: label,
    );
    for (final rank in deal.level.goals.keys.where((tile) => tile.numbered)) {
      final icon = find.descendant(
        of: goals,
        matching: find.byWidgetPredicate(
          (w) => w is ElementGlyph && w.tile == rank,
        ),
      );
      final face = tester.getRect(
        find.descendant(of: icon, matching: find.byType(AspectRatio)),
      );
      final numeral = tester.getRect(
        find.descendant(of: icon, matching: find.text(rank.symbol)),
      );
      final amount = tester.getRect(
        find.byKey(ValueKey('goal-remaining-${rank.symbol}')),
      );
      expect(face.top, closeTo(readout.top, .01), reason: label);
      expect(
        readout.bottom - face.bottom,
        greaterThanOrEqualTo(3.9),
        reason: label,
      );
      expect(numeral.top - face.top, greaterThanOrEqualTo(1.4), reason: label);
      expect(
        face.bottom - numeral.bottom,
        greaterThanOrEqualTo(1.4),
        reason: label,
      );
      expect(
        amount.top,
        greaterThanOrEqualTo(face.bottom - .01),
        reason: label,
      );
      expect(amount.center.dx, closeTo(face.center.dx, .01), reason: label);
      expect(amount.height, greaterThanOrEqualTo(14), reason: label);
    }
    expect(counters.right, lessThan(moves.left), reason: label);
    expect(counters.bottom, lessThanOrEqualTo(bounds.top), reason: label);
    expect(moves.bottom, lessThanOrEqualTo(bounds.top), reason: label);
    expect(tester.takeException(), isNull, reason: label);
  }

  static TextStyle _readoutStyle(
    WidgetTester tester,
    Finder finder,
    String name,
  ) {
    final text = tester.widget<Text>(finder);
    final style = DefaultTextStyle.of(tester.element(finder)).style
        .merge(text.style);
    expect(style.fontWeight, FontWeight.w700, reason: name);
    expect(
      style.fontFeatures,
      contains(const FontFeature.tabularFigures()),
      reason: name,
    );
    expect(style.fontFamily, 'Baskerville', reason: name);
    return style;
  }
}
