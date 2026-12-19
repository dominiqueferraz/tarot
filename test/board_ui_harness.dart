import 'package:material_ui/material_ui.dart'
    show MaterialLocalizations, Scaffold, VerticalDivider;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:tarot_squared/fool/puzzle_deal.dart';
import 'package:tarot_squared/fool/puzzle_presentation.dart';
import 'package:tarot_squared/fool/puzzle_page.dart';
import 'package:tarot_squared/fool/tableau_art.dart';
import 'package:tarot_squared/fool/target_counter.dart';
import 'package:tarot_squared/l10n/generated/app_localizations.dart';
import 'package:tarot_squared/lives.dart';
import 'package:tarot_squared/lives_indicator.dart';

final class BoardUiHarness {
  BoardUiHarness(this.tester, this.deal, this.label);

  final WidgetTester tester;
  final PuzzleDeal deal;
  final String label;

  static final grid = find.byKey(const Key('fool-grid'));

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

  TableauPainter get painter => tester
      .widgetList<CustomPaint>(
        find.descendant(of: grid, matching: find.byType(CustomPaint)),
      )
      .map((widget) => widget.painter)
      .whereType<TableauPainter>()
      .single;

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
    final numbers = MaterialLocalizations.of(context);
    final lives = tester.widget<PhasePreview>(preview).lives;
    final words = puzzleWords(strings, puzzle.textKey);
    final elements = puzzle.elements;
    final objective = elements == null
        ? words.objective
        : elementObjective(strings, puzzle);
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
    final level = ChapterPainting.levelFor(puzzle);
    final chapter = ChapterPainting.forLevel(level ?? 0);
    if (chapter != null) {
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
    } else {
      final scene = GameplayComposition.forScene(puzzle.scene);
      final bounds = scene.foolVerticalBoundsIn(
        scene.previewPainting(artBounds.size),
      );
      expect(
        bounds.top,
        greaterThan(0),
        reason: '$label character head in preview',
      );
      expect(
        bounds.bottom,
        lessThan(artBounds.height),
        reason: '$label character feet in preview',
      );
    }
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
      AssetImage(
        chapter?.asset(level!) ?? GameplayPainting.assetFor(puzzle.scene),
      ),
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
              widget is CustomPaint &&
              (widget.painter is BoardFootprintPainter ||
                  widget.painter is TableauPainter),
        ),
      ),
      findsNothing,
      reason: label,
    );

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
    final String? countdown;
    if (lives.secondsUntilNext == null) {
      expect(countdownText, findsNothing, reason: label);
      countdown = null;
    } else {
      countdown = tester.widget<Text>(countdownText).data!;
      final pattern = RegExp.escape(strings.refillsIn('00:00'))
          .replaceFirst('00:00', r'[0-9]{2}:[0-9]{2}');
      expect(countdown, matches(RegExp('^$pattern\$')), reason: label);
    }
    expect(
      visibleText,
      unorderedEquals([
        words.title,
        strings.puzzleIndex(phaseNumber),
        objective,
        if (elements != null)
          for (final goal in elements.goals.entries) ...[
            if (goal.key.numbered) goal.key.symbol,
            strings.puzzleIndex(goal.value),
          ]
        else
          for (final target in puzzle.targets.values) ...[
            targetName(strings, target.label),
            numbers.formatDecimal(target.quota),
          ],
        strings.moveLimit(puzzle.limit),
        difficultyName(strings, puzzle.difficulty),
        ?countdown,
        lives.remaining == 0 ? strings.noLivesLeft : strings.play,
      ]),
      reason: label,
    );

    if (elements != null) {
      verifyCountdown(
        tester,
        ElementDeal(puzzle),
        inside(find.byType(ElementGoals)),
      );
    } else {
      for (final target in puzzle.targets.values) {
        final request = target.isExact || target.switchesSuit
            ? markerRequestLabel(strings, target)
            : strings.suitAndQuota(
                suitName(strings, target.suit),
                target.quota,
              );
        expect(
          inside(
            find.bySemanticsLabel(
              strings.labelWithDetail(
                targetName(strings, target.label),
                request,
              ),
            ),
          ),
          findsOneWidget,
          reason: label,
        );
      }
    }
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
      (strings.elementSulfurAgeHint, ElementTile.kindling),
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
      final label = strings.labelWithDetail(deal.size.cellLabel(cell), name);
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
    expect(world.scene, puzzle.scene, reason: label);
    final screen = tester.getRect(frame);
    final viewport = tester.getRect(find.byType(Scaffold).last);
    expect(screen, viewport, reason: '$label full-screen painting');
    final stage = tester
        .getRect(find.byKey(world.artAnchor))
        .shift(-screen.topLeft);
    final header = tester
        .getRect(find.byKey(world.headerAnchor))
        .shift(-screen.topLeft);
    final tray = tester
        .getRect(find.byKey(world.trayAnchor))
        .shift(-screen.topLeft);
    if (puzzle.elements != null) {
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
      expect(center, closeTo(header.center.dx, .01), reason: label);
      final paintedWidth = focus.width * scale;
      final paintedHeight = focus.height * scale;
      expect(
        paintedWidth,
        lessThanOrEqualTo(stage.width - 5.99),
        reason: label,
      );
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
      expect(bounds.center.dx, closeTo(header.center.dx, .01), reason: label);
      if (wide) {
        expect(stage.right, lessThan(tray.left), reason: label);
        expect(center + paintedWidth / 2, lessThan(tray.left), reason: label);
        expect(bounds.bottom, lessThan(screen.height), reason: label);
      } else {
        expect(bounds.bottom, lessThan(tray.top), reason: label);
        expect(bounds.center.dx, closeTo(tray.center.dx, .01), reason: label);
      }
    } else {
      final window = Rect.fromLTWH(0, 0, screen.width, tray.top);
      final composition = GameplayComposition.forScene(puzzle.scene);
      final painting = composition.place(
        Size(composition.imageAspectRatio, 1),
        stage,
        window,
        header: header,
      );
      final figure = composition.foolVerticalBoundsIn(painting);
      expect(
        figure.top,
        greaterThan(header.bottom),
        reason: '$label character below header',
      );
      expect(
        figure.bottom,
        lessThan(tray.top),
        reason: '$label character above tray',
      );
      if (puzzle.scene == PuzzleScene.winter050) {
        final sign = composition.goals[TargetLabel.harbourLamp]!;
        final signTop = painting.top + sign.top * painting.height;
        final signBottom = painting.top + sign.bottom * painting.height;
        expect(
          signTop,
          greaterThan(header.bottom),
          reason: '$label Archive sign below header',
        );
        expect(
          signBottom,
          lessThan(tray.top),
          reason: '$label Archive sign above tray',
        );
      }
      expect(
        painting.size.aspectRatio,
        closeTo(composition.imageAspectRatio, .001),
        reason: label,
      );
      expect(painting.center.dx, closeTo(screen.width / 2, .01), reason: label);
      expect(
        painting.width,
        lessThanOrEqualTo(screen.width + .01),
        reason: label,
      );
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
      findsNWidgets(deal.level.goals.length - 1),
    );
    for (final goal in deal.level.goals.entries) {
      final count = (goal.value - (deal.progress[goal.key] ?? 0)).clamp(
        0,
        goal.value,
      );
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
      expect(counter, findsOneWidget);
      final remaining = find.descendant(
        of: counter,
        matching: find.byKey(ValueKey('goal-remaining-${goal.key.symbol}')),
      );
      expect(tester.widget<Text>(remaining).data, strings.puzzleIndex(count));
      final glyph = tester.getRect(
        find.descendant(
          of: counter,
          matching: find.byKey(ValueKey('goal-icon-${goal.key.symbol}')),
        ),
      );
      final value = tester.getRect(remaining);
      expect(glyph.center.dx, closeTo(value.center.dx, .01));
      expect(value.top, greaterThanOrEqualTo(glyph.bottom - .01));
      expect(value.height, greaterThanOrEqualTo(14));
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
    for (final inset in [
      readout.top - tray.top,
      bounds.top - readout.bottom,
      bounds.left - tray.left,
      tray.right - bounds.right,
      tray.bottom - bounds.bottom,
    ]) {
      expect(inset, closeTo(10, .01), reason: label);
    }
    if (world.chapter != null && GameViewport.isLarge(screen.size)) {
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
          BoardStyle.minSceneHeight + (compactInset ? 37 : 0) + .01,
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
    expect(moves.top, closeTo(readout.top, .01), reason: label);
    expect(moves.bottom, closeTo(readout.bottom, .01), reason: label);
    expect(moves.width, closeTo(44, .01), reason: label);
    expect(moves.height, closeTo(44, .01), reason: label);
    final style = _readoutStyle(tester, counter, label);
    expect(style.fontSize, 23, reason: label);
    expect(style.color, const Color(0xFFFFFFFF), reason: label);
    final slot = find.byKey(const Key('board-control'));
    final control = slot.evaluate().isEmpty ? null : tester.getRect(slot);
    if (control != null) {
      expect(control.width, closeTo(48, .01), reason: label);
      expect(control.height, closeTo(48, .01), reason: label);
      expect(control.left - readout.right, closeTo(2, .01), reason: label);
      expect(moves.left - control.right, closeTo(12, .01), reason: label);
      expect(control.center.dy, closeTo(moves.center.dy, .01), reason: label);
    } else {
      expect(moves.left - readout.right, closeTo(16, .01), reason: label);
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
      expect(
        tester.getRect(gauge).right,
        closeTo(moves.left - 12, .01),
        reason: label,
      );
    } else {
      expect(control, isNull, reason: label);
    }
    final counters = tester.getRect(goals);
    final first = deal.level.goals.keys.first;
    final firstIcon = find.byKey(ValueKey('goal-icon-${first.symbol}'));
    expect(
      tester.getRect(firstIcon).center.dx - bounds.left,
      lessThanOrEqualTo(BoardStyle.readoutHeight / 2 + .01),
      reason: label,
    );
    expect(
      counters.centerLeft,
      offsetMoreOrLessEquals(readout.centerLeft, epsilon: .01),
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

  void verify() {
    final puzzle = deal.puzzle;
    final size = puzzle.size;
    verifyScene(tester, puzzle, grid, label);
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
    final top = _verifyBoardTop(tester, bounds, label);
    final moveBadge = top.moves;
    final moveText = tester.getRect(moves);
    final moveStyle = _readoutStyle(tester, moves, '$label move count');
    expect(
      tester.widget<Text>(moves).data,
      strings.puzzleIndex(deal.movesLeft),
      reason: label,
    );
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
      top.readout.left,
      safeWindow.top,
      top.moves.right,
      bounds.top,
    );
    final suitPanel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    final suitBadge = top.readout;
    _inside(suitPanel, suitBadge, 'suit panel');
    _inside(suitBadge, rail, 'suit rail');
    expect(suitPanel.left, closeTo(bounds.left, .01), reason: label);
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
      expect(
        deckBounds,
        rectMoreOrLessEquals(top.control!, epsilon: .01),
        reason: label,
      );
      final face = find.byKey(const Key('power-deck-face'));
      _verifyWhiteReadout(tester, face, label);
      expect(
        tester.getRect(face).height,
        closeTo(moveBadge.height, .01),
        reason: label,
      );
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
      final counterStyle = _readoutStyle(
        tester,
        value,
        '$label $key target count',
      );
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
