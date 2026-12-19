import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'arcana_reserve.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';
import 'stroke_checker.dart';

enum HelpMechanic {
  refill,
  blockers,
  square,
  rectangle,
  diamond,
  areaScoring,
  aim,
  wildCorners,
  merge,
  exactAim,
  exactSquare,
  links,
  linkedAim,
  fading,
  together,
  directional,
  fool,
  cane,
  elementShapes,
  elementWater,
  elementBlank,
  elementBlastBlank,
  elementShapeBlank,
  elementTwo,
  elementThree,
  elementCascade,
  elementDiamond,
  elementDiamondBlank,
  elementSalt,
  elementSaltShapes,
  elementFool,
  elementFour,
  elementSulfur,
  elementStone,
  elementIron,
  elementSpark,
  elementMagician,
  elementRankGoals,
  arcanaReserve,
  elementMercury,
  elementIce,
  elementFive,
  elementPopess,
  elementStamped,
  elementCracked,
  elementCopper,
  elementRoot,
  elementSix,
  elementEmperor,
  elementEmpress,
  elementPress,
  elementTin,
  elementSeven,
  elementPope,
  elementSilver,
  elementEight,
  elementLovers;

  static Set<HelpMechanic> completedElements(PuzzleDefinition puzzle) {
    final level = puzzle.elements!;
    return {
      if (puzzle.id == ArcanaReserve.debut) arcanaReserve,
      if (level.opening.any((tile) => tile.isCopper) || level.copperEvery > 0)
        elementCopper,
      if (level.roots.isNotEmpty) elementRoot,
      if (level.hasSilver) elementSilver,
      if (level.maxRank >= 8) elementEight,
      if (level.opening.contains(ElementTile.lovers) || level.loversArrival > 0)
        elementLovers,
      if (level.hasTin) elementTin,
      if (level.maxRank >= 7) elementSeven,
      if (level.opening.contains(ElementTile.pope) || level.popeArrival > 0)
        elementPope,
      if (level.maxRank >= 6) elementSix,
      if (level.opening.contains(ElementTile.emperor) ||
          level.emperorArrival > 0)
        elementEmperor,
      if (level.opening.contains(ElementTile.empress) ||
          level.empressArrival > 0)
        elementEmpress,
      if (level.presses.isNotEmpty) elementPress,
      if (level.opening.contains(ElementTile.mercury)) elementMercury,
      if (level.opening.any((tile) => tile.frozen)) elementIce,
      if (level.maxRank >= 5) elementFive,
      if (level.opening.any((tile) => tile.popess) || level.popessArrival > 0)
        elementPopess,
      if (level.opening.any((tile) => tile.stamped)) elementStamped,
      if (level.opening.contains(ElementTile.cracked)) elementCracked,
      elementShapes,
      if (puzzle.masked.any(puzzle.isWaterGap)) elementWater,
      if (level.maxRank > 0) ...{
        elementBlank,
        elementBlastBlank,
        elementShapeBlank,
        elementTwo,
        elementThree,
        elementCascade,
      },
      if (puzzle.allowsDiamonds) elementDiamond,
      if (puzzle.allowsDiamonds && level.maxRank > 0) elementDiamondBlank,
      if (level.opening.any((tile) => tile.grain) || level.saltEvery > 0) ...{
        elementSalt,
        elementSaltShapes,
      },
      if (level.foolArrival > 0 || level.opening.contains(ElementTile.fool))
        elementFool,
      if (level.maxRank >= 4) elementFour,
      if (level.goals.keys.any((tile) => tile.numbered)) elementRankGoals,
      if (level.opening.any((tile) => tile.isSulfur) || level.sulfurEvery > 0)
        elementSulfur,
      if (level.ironCells.isNotEmpty) elementIron,
      if (level.opening.contains(ElementTile.stone)) elementStone,
      if (level.sulfurLines) elementSpark,
      if (level.opening.contains(ElementTile.magician) ||
          level.magicianArrival > 0)
        elementMagician,
    };
  }

  static Set<HelpMechanic> elementLesson(
    ElementDeal deal,
    ElementStroke? stroke,
  ) {
    final tile = stroke == null ? null : deal.board[stroke.path.first];
    final madeRank =
        stroke?.kind == ElementMove.make ||
            stroke?.kind == ElementMove.crackFire
        ? stroke!.path.length - 1
        : 0;
    bool showsRank(int rank) =>
        madeRank == rank || deal.board.any((tile) => tile.rank == rank);
    return {
      if (deal.board.any((tile) => tile.isCopper)) elementCopper,
      if (deal.rooted.isNotEmpty) elementRoot,
      if (deal.board.contains(ElementTile.tin)) elementTin,
      if (deal.board.contains(ElementTile.silver)) elementSilver,
      if (showsRank(8)) elementEight,
      if (deal.board.contains(ElementTile.lovers)) elementLovers,
      if (showsRank(7)) elementSeven,
      if (deal.board.contains(ElementTile.pope)) elementPope,
      if (showsRank(6)) elementSix,
      if (deal.board.contains(ElementTile.emperor)) elementEmperor,
      if (deal.board.contains(ElementTile.empress)) elementEmpress,
      if (deal.presses.isNotEmpty) elementPress,
      if (deal.board.contains(ElementTile.mercury)) elementMercury,
      if (deal.board.any((tile) => tile.frozen)) elementIce,
      if (showsRank(5)) elementFive,
      if (deal.board.any((tile) => tile.popess)) elementPopess,
      if (deal.board.any((tile) => tile.stamped)) elementStamped,
      if (deal.board.contains(ElementTile.cracked)) elementCracked,
      if (deal.puzzle.masked.any(deal.puzzle.isWaterGap)) elementWater,
      if (deal.board.any((tile) => tile.grain)) elementSalt,
      if (deal.board.contains(ElementTile.fool)) elementFool,
      if (deal.level.goals.keys.any((tile) => tile.numbered)) elementRankGoals,
      if (deal.board.any((tile) => tile.isSulfur)) elementSulfur,
      if (deal.level.ironCells.isNotEmpty) elementIron,
      if (deal.board.contains(ElementTile.stone)) elementStone,
      if (stroke?.kind == ElementMove.spark) elementSpark,
      if (deal.board.contains(ElementTile.magician)) elementMagician,
      if (stroke?.kind == ElementMove.rectangle) elementShapes,
      if (stroke?.kind == ElementMove.diamond) elementDiamond,
      if (tile?.grain == true && stroke?.isShape == true) elementSaltShapes,
      if (deal.board.contains(ElementTile.blank) || madeRank > 0) elementBlank,
      if (stroke?.resolutions.any(
            (wave) => wave.origin != null && wave.absorbed.isNotEmpty,
          ) ==
          true)
        elementBlastBlank,
      if (stroke?.isShape == true &&
          stroke!.resolutions.first.absorbed.isNotEmpty)
        stroke.kind == ElementMove.diamond
            ? elementDiamondBlank
            : elementShapeBlank,
      if (showsRank(2)) elementTwo,
      if (showsRank(3)) elementThree,
      if (showsRank(4)) elementFour,
      if (stroke?.cascades == true) elementCascade,
    };
  }

  static Set<HelpMechanic> forCue(GuideCue cue) => switch (cue) {
    GuideCue.match => const {},
    GuideCue.square => const {square},
    GuideCue.rectangle => const {rectangle},
    GuideCue.diamond => const {diamond},
    GuideCue.enclose => const {areaScoring},
    GuideCue.aim => const {aim},
    GuideCue.merge => const {merge},
    GuideCue.exactAim => const {exactAim},
    GuideCue.suitAim => const {aim, exactAim},
    GuideCue.exactSquare => const {exactSquare},
    GuideCue.wildcard => const {wildCorners},
    GuideCue.rankCorners => const {square, rectangle},
    GuideCue.jump || GuideCue.power => const {aim},
    GuideCue.pivot => const {merge},
    GuideCue.fool => const {fool},
    GuideCue.cane => const {cane},
    GuideCue.moving => const {aim},
    GuideCue.waterRoute => const {blockers, aim},
    GuideCue.waterEnclose => const {blockers, rectangle, areaScoring},
    GuideCue.linkSquare => const {links},
    GuideCue.linkedAim => const {linkedAim},
  };

  static Set<HelpMechanic> visibleOn(PuzzleDefinition puzzle) => {
    if (puzzle.masked.isNotEmpty) blockers,
    if (puzzle.linkHand != null) links,
    if (puzzle.fillTogether) together,
    if (puzzle.targets.values.any((target) => target.aimDirection != null))
      directional,
  };
}

class HelpProgress {
  HelpProgress({
    required PuzzleCatalog catalog,
    required int clearedCount,
    List<String> saved = const [],
    this.save,
  }) : _revealed = {
         for (final mechanic in HelpMechanic.values)
           if (saved.contains(mechanic.name) ||
               (mechanic == HelpMechanic.elementPopess &&
                   saved.contains("elementPriestess")))
             mechanic,
         for (final puzzle in catalog.puzzles.take(clearedCount))
           if (puzzle.elements != null)
             ...HelpMechanic.completedElements(puzzle)
           else ...{
             HelpMechanic.refill,
             ...HelpMechanic.visibleOn(puzzle),
             for (final lesson in puzzle.guide)
               ...HelpMechanic.forCue(lesson.cue),
           },
       } {
    if (catalog.puzzles.first.elements != null) {
      final reachable = {
        for (final puzzle in catalog.puzzles.take(clearedCount + 1))
          ...HelpMechanic.completedElements(puzzle),
      };
      _revealed.retainAll(reachable);
      return;
    }
    final firstLink = catalog.puzzles.indexWhere(
      (puzzle) => puzzle.linkHand != null,
    );
    if (firstLink < 0 || clearedCount < firstLink) {
      _revealed.removeAll({HelpMechanic.links, HelpMechanic.linkedAim});
    }
    final firstDiamond = catalog.puzzles.indexWhere(
      (puzzle) => puzzle.allowsDiamonds,
    );
    if (firstDiamond < 0 || clearedCount < firstDiamond) {
      _revealed.remove(HelpMechanic.diamond);
    }
    final firstFool = catalog.puzzles.indexWhere((puzzle) => puzzle.awardsFool);
    if (firstFool < 0 || clearedCount < firstFool) {
      _revealed.removeAll({HelpMechanic.fool, HelpMechanic.cane});
    }
  }

  final Future<void> Function(List<String>)? save;
  final Set<HelpMechanic> _revealed;
  Future<void> _pendingSave = Future.value();

  Set<HelpMechanic> get revealed => Set.unmodifiable(_revealed);
  Future<void> get pendingSave => _pendingSave;

  void reveal(Set<HelpMechanic> mechanics) {
    final previousCount = _revealed.length;
    _revealed.addAll(mechanics);
    final persist = save;
    if (persist == null || _revealed.length == previousCount) return;
    final snapshot = [
      for (final mechanic in HelpMechanic.values)
        if (_revealed.contains(mechanic)) mechanic.name,
    ];
    _pendingSave = _pendingSave.then((_) async {
      try {
        await persist(snapshot);
      } on PlatformException catch (error) {
        debugPrint('Could not save help progress: ${error.code}');
      }
    });
  }

  void played(PuzzleDefinition puzzle, Stroke stroke, {required bool faded}) {
    final path = stroke.path;
    final board = puzzle.size;
    reveal({
      HelpMechanic.refill,
      if (stroke.powerReplacements.isNotEmpty) HelpMechanic.fool,
      if (stroke.caneLines.isNotEmpty) HelpMechanic.cane,
      if (faded) HelpMechanic.fading,
      if (stroke.isDiamond) ...{
        HelpMechanic.diamond,
      } else if (stroke.isRectangle) ...{
        HelpMechanic.square,
        if (stroke.deliveries.isNotEmpty) HelpMechanic.exactSquare,
        if ((board.columnOf(path[0]) - board.columnOf(path[2])).abs() !=
            (board.rowOf(path[0]) - board.rowOf(path[2])).abs())
          HelpMechanic.rectangle,
        if (stroke.gains.isNotEmpty) HelpMechanic.areaScoring,
        if (path.any(puzzle.hasFixedTarget)) HelpMechanic.wildCorners,
        if (stroke.linkedTargets.isNotEmpty) HelpMechanic.links,
      } else ...{
        if (stroke.merge != null) HelpMechanic.merge,
        if (stroke.deliveries.isNotEmpty) HelpMechanic.exactAim,
        if (stroke.gains.isNotEmpty) HelpMechanic.aim,
        if (stroke.gains.length > 1 && stroke.caneGains.isEmpty)
          HelpMechanic.linkedAim,
      },
    });
  }

  void reset() => _revealed.clear();
}
