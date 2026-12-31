part of 'element_page.dart';

extension _BoardHints on _ElementPageState {
  ({int cell, String text})? _openingHint(AppLocalizations s) {
    if (_openingHintDismissed ||
        deal.finished ||
        resolving ||
        path.isNotEmpty) {
      return null;
    }
    if (deal.animalCell case final cell?
        when deal.moves == 0 &&
            widget.helpProgress.introducesCompanion(widget.puzzle)) {
      return (
        cell: cell,
        text: deal.animal == Companion.squirrel && deal.legacySquirrel
            ? s.companionRule
            : deal.animal!.words(s).hint,
      );
    }
    if (deal.teachesScroll && deal.reclosedScroll != null) {
      return (cell: deal.reclosedScroll!, text: s.scrollReturnHint);
    }
    if (deal.moves != 0) return null;
    final (cell, text) = switch (deal.level.tuning.hint) {
      LessonHint.gilding
          when deal.gilded.isNotEmpty &&
              _showSuggestions &&
              _suggestion == null =>
        (deal.gilded.first, s.gildingHint),
      LessonHint.stone => (
        deal.board.indexOf(ElementTile.stone),
        s.stoneHitHint,
      ),
      LessonHint.shutter => (deal.shutters.firstOrNull, s.shutterHint),
      LessonHint.seven => (
        deal.board.indexWhere((tile) => tile.rank == 7),
        s.sevenHint,
      ),
      LessonHint.shield => (
        deal.board.indexOf(ElementTile.shield),
        s.shieldHint,
      ),
      LessonHint.mirror => (
        deal.board.indexOf(ElementTile.mirror),
        s.mirrorHint,
      ),
      LessonHint.flower => (deal.flowers.firstOrNull, s.flowerHint),
      _ => (null, ''),
    };
    return cell == null || cell < 0 ? null : (cell: cell, text: text);
  }

  String hint(
    AppLocalizations s,
    ElementStroke action,
  ) => switch (action.kind) {
    ElementMove.trace
        when deal.level.tuning.hint == LessonHint.salt &&
            deal.endsOnElement(action.path) =>
      s.elementStopHint,
    _ when deal.level.tuning.hint == LessonHint.gilding && deal.level.gilding =>
      s.gildingHint,
    ElementMove.trace when deal.scrolls.contains(action.path.last) =>
      deal.halfOpenScrolls.contains(action.path.last)
          ? s.scrollReleaseHint
          : s.scrollOpenHint,
    ElementMove.whirlwind => s.whirlwindHint,
    ElementMove.elastic => s.elasticHint,
    _ when deal.level.tuning.hint == LessonHint.zinc => s.zincHint,
    ElementMove.revolution => s.wheelTurnHint,
    _ when deal.board[action.path.last] == ElementTile.bell =>
      s.foundryBellHint,
    _ when deal.level.tuning.hint == LessonHint.canal => s.canalHint,
    _ when deal.level.tuning.hint == LessonHint.mirror =>
      deal.board.contains(ElementTile.mirror) ? s.mirrorHint : s.shieldHint,
    _
        when deal.level.tuning.hint == LessonHint.shield &&
            deal.board.contains(ElementTile.shield) =>
      s.shieldHint,
    _ when deal.level.tuning.hint == LessonHint.cogwheel =>
      deal.moves == 0 ? s.cogwheelHint : s.cogwheelStrikeHint,
    _ when deal.board[action.path.first] == ElementTile.antimony =>
      s.antimonyHint,
    ElementMove.rectangle when deal.level.tuning.hint == LessonHint.salt =>
      s.elementSaltEncloseHint,
    _ when deal.level.tuning.hint == LessonHint.salt => [
      s.elementSaltHint,
      s.elementSaltAgeHint,
      s.elementSaltHalfHint,
    ][deal.moves],
    _ when deal.board[action.path.last].stamped => s.elementStampedHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.mercury =>
      deal.moves == 0 ? s.archiveMercuryHint : s.archiveMercuryTrace,
    ElementMove.make when deal.level.tuning.hint == LessonHint.five =>
      s.makeFiveHint,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.five =>
      s.fireFiveHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.copper =>
      s.orchardCopperHint,
    _ when deal.level.tuning.hint == LessonHint.vine =>
      deal.moves == 0 ? s.orchardVineHint : s.orchardVineOpen,
    ElementMove.make when deal.level.tuning.hint == LessonHint.six =>
      s.makeSixHint,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.six =>
      s.fireSixHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.tin =>
      s.foundryTinHint,
    _ when deal.level.tuning.hint == LessonHint.rite => s.foundryRiteHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.iron =>
      deal.moves == 0 ? s.bridgeFirstHit : s.bridgeSecondHit,
    _ when deal.level.tuning.hint == LessonHint.press => s.orchardPressHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.silver =>
      s.loversSilverHint,
    _ when deal.level.tuning.hint == LessonHint.ink => s.justiceInkHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.lead =>
      s.chariotLeadHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.gold =>
      s.justiceGoldHint,
    ElementMove.equalize => s.justiceHint,
    _ when deal.puzzle.elements.tuning.hint == LessonHint.phosphorus =>
      s.phosphorusHint,
    ElementMove.solitude => s.hermitHint,
    ElementMove.advance => s.chariotHint,
    ElementMove.attract => s.loversAttractionHint,
    ElementMove.order => s.emperorOrderHint,
    ElementMove.grow => s.orchardGrowHint,
    ElementMove.sweep => s.openBookHint,
    ElementMove.crackFire => s.crackedHint,
    ElementMove.transmute => s.elementMagicianHint,
    ElementMove.spark
        when deal.puzzle.elements.tuning.hint == LessonHint.sulfur =>
      s.elementFirstSpark,
    ElementMove.trace when deal.level.tuning.hint == LessonHint.slide =>
      s.elementSlideHint,
    ElementMove.spark => s.elementSparkHint,
    ElementMove.make when deal.level.tuning.hint == LessonHint.four =>
      s.elementMakeFour,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.four =>
      s.elementFour,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.eight =>
      s.loversEightRule,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.nine =>
      s.chariotNineRule,
    ElementMove.tap when deal.level.tuning.hint == LessonHint.ten =>
      s.justiceTenRule,
    ElementMove.tap
        when action.cells.any((i) => deal.board[i] == ElementTile.stone) =>
      s.elementStoneHint,
    ElementMove.trace when deal.board[action.path.first].isSulfur =>
      s.elementSulfurHint,
    ElementMove.trace
        when deal.puzzle.elements.tuning.hint == LessonHint.sulfur =>
      switch (deal.moves) {
        1 => s.elementSulfurAgeHint,
        2 => s.elementSulfurKindledHint,
        _ => s.elementSulfurBurnoutHint,
      },
    ElementMove.rectangle when deal.level.tuning.hint == LessonHint.blank =>
      s.elementFireYourTwo,
    ElementMove.rectangle =>
      deal.level.tuning.hint == LessonHint.square
          ? s.elementWaterRule
          : deal.level.tuning.hint == LessonHint.trace && deal.moves == 2
          ? s.elementLargeRectangle
          : s.elementSquare,
    ElementMove.diamond when deal.level.practiceFool && deal.moves == 1 =>
      s.foolDiamondHint,
    ElementMove.diamond
        when deal.level.tuning.hint == LessonHint.purification =>
      s.elementSmallDiamondHint,
    ElementMove.diamond => s.elementDiamond,
    ElementMove.trace =>
      deal.level.tuning.hint == LessonHint.trace
          ? s.elementTraceIntoSquare
          : '${s.elementTrace} ${s.elementTraceStop}',
    ElementMove.make
        when deal.level.tuning.hint == LessonHint.blank && deal.moves == 5 =>
      s.elementFillForSquare,
    ElementMove.make =>
      deal.level.tuning.hint == LessonHint.blank
          ? (action.path.length == 3
                ? (deal.moves == 2 ? s.elementPlaceTwo : s.elementFillTwo)
                : s.elementFillThree)
          : s.elementMake,
    ElementMove.renew when deal.practiceFoolArrived => s.practiceFoolHint,
    ElementMove.renew => s.elementRenew,
    ElementMove.tap
        when deal.level.tuning.hint == LessonHint.blank && deal.moves == 1 =>
      s.elementAbsorbHint,
    ElementMove.tap when action.cascades =>
      deal.level.tuning.hint == LessonHint.blank
          ? s.elementCascadeHint
          : s.elementCardChainHint,
    ElementMove.tap => switch (deal.board[action.path.first].rank) {
      2 => s.elementTwo,
      3 => s.elementThree,
      5 => s.archiveFiveRule,
      6 => s.orchardSixRule,
      7 => s.foundrySevenRule,
      8 => s.loversEightRule,
      10 => s.justiceTenRule,
      9 => s.chariotNineRule,
      _ => s.elementFour,
    },
  };

  HintPlacement _hintPlacement(
    List<int> cells,
    double pitch, {
    double inset = .15,
    Iterable<int> sideCards = const [],
  }) {
    final xs = cells.map(deal.size.columnOf),
        ys = cells.followedBy(sideCards).map(deal.size.rowOf);
    final columns = xs.followedBy(sideCards.map(deal.size.columnOf));
    final right = columns.reduce(math.max) + 1.0 - inset;
    final left = columns.reduce(math.min) + inset;
    final y = (ys.reduce(math.min) + ys.reduce(math.max) + 1) / 2;
    final bottom = ys.reduce(math.max) + 1.0 - inset,
        top = ys.reduce(math.min) + inset;
    final spaceRight = deal.size.columns - right;
    final side = math.max(left, spaceRight);
    final vertical = math.max(top, deal.size.rows - bottom);
    if (side >= 2.6 && (side * pitch >= 220 || vertical < 2.6)) {
      return spaceRight >= left
          ? (x: right, y: y, tail: HintTail.left)
          : (x: left, y: y, tail: HintTail.right);
    }
    final below = deal.size.rows - bottom >= top;
    return (
      x: (xs.reduce(math.min) + xs.reduce(math.max) + 1) / 2,
      y: below ? bottom : top,
      tail: below ? HintTail.top : HintTail.bottom,
    );
  }
}
