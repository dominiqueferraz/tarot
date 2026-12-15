import 'package:material_ui/material_ui.dart'
    show MaterialLocalizations, Scaffold;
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
      expect(paragraph.maxLines, 1, reason: '$label $text');
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$label $text');
      final bounds = tester.getRect(plaque);
      final actual = tester.getRect(line);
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
    final heading = inside(find.byType(StoryPlaque));
    _verifyHeadline(tester, heading, label);
    final frame = tester.getRect(heading);
    final pin = tester.getRect(inside(find.byType(StagePin)));
    final title = tester.getRect(
      find.descendant(of: heading, matching: find.text(words.title)),
    );
    expect(pin.left - frame.left, closeTo(20, .01), reason: label);
    expect(title.center.dx, closeTo(frame.center.dx, .01), reason: label);
    expect(pin.center.dy, closeTo(frame.top, .01), reason: label);
    expect(pin.bottom, lessThan(title.top), reason: label);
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
      final plaque = tester.widget<StoryPlaque>(
        inside(find.byType(StoryPlaque)),
      );
      expect(plaque.borderColor, chapter.accent, reason: label);
      expect(plaque.titleColor, chapter.ink, reason: label);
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
    expect(objectiveBounds.top, greaterThan(artBounds.bottom), reason: label);
    expect(objectiveBounds.width, artBounds.width, reason: label);
    final moveLimit = inside(
      find.widgetWithText(StoryReadout, strings.moveLimit(puzzle.limit)),
    );
    final difficulty = inside(
      find.widgetWithText(
        StoryReadout,
        difficultyName(strings, puzzle.difficulty),
      ),
    );
    for (final field in [objectives, moveLimit, difficulty]) {
      _verifyWhiteReadout(tester, field, label);
    }
    final statsBounds = tester
        .getRect(moveLimit)
        .expandToInclude(tester.getRect(difficulty));
    final livesArea = tester.getRect(inside(find.byType(LivesIndicator)));
    final scrollArea = tester.getRect(
      inside(find.byType(SingleChildScrollView)),
    );
    final action = tester.getRect(inside(find.byType(DialogAction)));
    for (final gap in [
      phraseBounds.top - objectiveBounds.bottom,
      statsBounds.top - phraseBounds.bottom,
      livesArea.top - statsBounds.bottom,
      action.top - scrollArea.bottom,
    ]) {
      expect(gap, closeTo(DialogPanel.sectionSpacing, .01), reason: label);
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
          (w) => w is CustomPaint && w.painter is BoardFootprintPainter,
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
      expect(world.asset, ChapterPanorama.forLevel(level).asset, reason: label);
      final bounds = ChapterPainting.frame(
        header,
        Rect.fromLTWH(0, 0, screen.width, tray.top),
      );
      expect(bounds.top, greaterThan(header.bottom), reason: label);
      expect(bounds.bottom, lessThan(tray.top), reason: label);
      expect(
        bounds.width,
        lessThanOrEqualTo(screen.width + .01),
        reason: label,
      );
      expect(bounds.size.aspectRatio, closeTo(2, .001), reason: label);
      expect(bounds.center.dx, closeTo(screen.width / 2, .01), reason: label);
    } else {
      final window = Rect.fromLTWH(0, 0, screen.width, tray.top);
      final composition = GameplayComposition.forScene(puzzle.scene);
      final painting = composition.place(
        Size(composition.imageAspectRatio, 1),
        stage,
        window,
        header: header,
        fitSubject: world.fitSubject,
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
      if (puzzle.scene.hasLandscapePainting) {
        expect(
          painting.width / painting.height,
          closeTo(1.5, .001),
          reason: label,
        );
        expect(
          painting.center.dx,
          closeTo(screen.width / 2, .01),
          reason: label,
        );
        expect(
          painting.width,
          lessThanOrEqualTo(screen.width + .01),
          reason: label,
        );
      } else {
        expect(painting.width, closeTo(screen.width, .01), reason: label);
      }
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
      if (goal.key.numbered) {
        final icon = tester.widget<ElementGlyph>(
          find.descendant(of: counter, matching: find.byType(ElementGlyph)),
        );
        expect(icon.tile.rank, goal.key.rank);
        expect(icon.tile.cardSuit, isNull);
      }
    }
  }

  static ({Rect moves, Rect readout, Rect link}) _verifyBoardTop(
    WidgetTester tester,
    Rect bounds,
    String label,
  ) {
    final moves = tester.getRect(
      find.byKey(const Key('board-moves-background')),
    );
    final readout = tester.getRect(
      find.byKey(const Key('board-suits-background')),
    );
    final tray = tester.getRect(find.byKey(const Key('puzzle-board-tray')));
    for (final inset in [
      bounds.left - tray.left,
      tray.right - bounds.right,
      tray.bottom - bounds.bottom,
    ]) {
      expect(inset, closeTo(BoardStyle.trayInset, .01), reason: label);
    }
    for (final key in ['board-suits-background', 'board-moves-background']) {
      final readout = tester.widget<BoardReadout>(find.byKey(Key(key)));
      expect(readout.borderColor, isNotNull, reason: label);
      _verifyWhiteReadout(tester, find.byKey(Key(key)), label);
    }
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
    expect(
      readout.top - tray.top,
      closeTo(bounds.top - readout.bottom, .01),
      reason: label,
    );
    expect(moves.top, closeTo(readout.top, .01), reason: label);
    expect(moves.bottom, closeTo(readout.bottom, .01), reason: label);
    expect(moves.width, closeTo(56, .01), reason: label);
    expect(moves.height, closeTo(44, .01), reason: label);
    expect(
      _readoutStyle(
        tester,
        find.byKey(const Key('board-moves')),
        label,
      ).fontSize,
      22,
      reason: label,
    );
    final link = tester.getRect(find.byKey(const Key('board-readout-link')));
    expect(link.width, closeTo(BoardStyle.statusHeight, .01), reason: label);
    expect(link.height, closeTo(BoardStyle.statusHeight, .01), reason: label);
    expect(link.left, closeTo(readout.right, .01), reason: label);
    expect(link.right, closeTo(moves.left, .01), reason: label);
    expect(link.center.dy, closeTo(moves.center.dy, .01), reason: label);
    final rail = tester.getRect(find.byKey(const Key('board-rail')));
    expect(rail.height, closeTo(BoardStyle.statusHeight, .01), reason: label);
    expect(rail.left, closeTo(bounds.left, .01), reason: label);
    expect(rail.right, closeTo(bounds.right, .01), reason: label);
    return (moves: moves, readout: readout, link: link);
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
    final (:moves, :readout, :link) = _verifyBoardTop(tester, bounds, label);
    final gauge = find.byKey(const Key('reserve-gauge'));
    if (gauge.evaluate().isNotEmpty) {
      final gaugeFace = find.byKey(const Key('reserve-gauge-face'));
      _verifyWhiteReadout(tester, gaugeFace, label);
      final face = tester.getRect(gaugeFace);
      expect(tester.getRect(gauge), rectMoreOrLessEquals(link), reason: label);
      expect(face.center, offsetMoreOrLessEquals(link.center), reason: label);
      expect(face.top, closeTo(moves.top, .01), reason: label);
      expect(face.bottom, closeTo(moves.bottom, .01), reason: label);
      expect(readout.right, lessThan(face.left), reason: label);
      expect(
        tester.getRect(gauge).right,
        closeTo(moves.left, .01),
        reason: label,
      );
    }
    final counters = tester.getRect(goals);
    expect(
      counters.center,
      offsetMoreOrLessEquals(readout.center, epsilon: .01),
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
      expect(face.top - readout.top, greaterThanOrEqualTo(3.9), reason: label);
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
      expect(amount.left - face.right, greaterThanOrEqualTo(3), reason: label);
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
      bounds.left,
      safeWindow.top,
      bounds.right,
      bounds.top,
    );
    final suitPanel = tester.getRect(find.byKey(const Key('fool-suit-panel')));
    final suitBadge = top.readout;
    _inside(suitPanel, suitBadge, 'suit panel');
    _inside(suitBadge, rail, 'suit rail');
    expect(
      suitPanel.left - suitBadge.left,
      closeTo(suitBadge.right - suitPanel.right, .01),
      reason: label,
    );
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
        rectMoreOrLessEquals(top.link, epsilon: .01),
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
    expect(
      text.style?.fontFamily,
      isNull,
      reason: '$name inherits the UI font',
    );
    final style = DefaultTextStyle.of(tester.element(finder)).style
        .merge(text.style);
    expect(style.fontWeight, FontWeight.w700, reason: name);
    expect(
      style.fontFeatures,
      contains(const FontFeature.tabularFigures()),
      reason: name,
    );
    expect(style.fontFamily, isNot('Baskerville'), reason: name);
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
