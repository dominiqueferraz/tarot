import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'arcana_reserve.dart';
import 'campaign_progress.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'puzzle_definition.dart';

enum HelpMechanic {
  elementShapes,
  elementWater,
  elementBlank,
  elementBlastBlank,
  elementTwo,
  elementThree,
  elementCascade,
  elementDiamond,
  elementSalt,
  elementSaltShapes,
  elementFool,
  elementFour,
  elementSulfur,
  elementStone,
  elementSlide,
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
  elementLovers,
  elementLead,
  elementNine,
  elementAdvance,
  elementInk,
  elementTen,
  elementEqualize,
  elementGold,
  elementPhosphorus,
  elementSolitude,
  elementAntimony,
  elementShield,
  elementRevolution,
  elementCogwheel;

  static Set<HelpMechanic> completedElements(PuzzleDefinition puzzle) {
    final level = puzzle.elements;
    return {
      if (puzzle.id == ArcanaReserve.debut) arcanaReserve,
      if (level.opening.any((tile) => tile.isCopper) || level.copperEvery > 0)
        elementCopper,
      if (level.roots.isNotEmpty) elementRoot,
      if (level.stains.isNotEmpty) elementInk,
      if (level.hasGold) elementGold,
      if (level.hasLead) elementLead,
      if (level.maxRank >= 10) elementTen,
      if (level.opening.contains(ElementTile.justice)) elementEqualize,
      if (level.hasPhosphorus) elementPhosphorus,
      if (level.opening.contains(ElementTile.hermit)) elementSolitude,
      if (level.opening.contains(ElementTile.antimony)) elementAntimony,
      if (level.opening.contains(ElementTile.shield)) elementShield,
      if (level.opening.contains(ElementTile.wheel)) elementRevolution,
      if (level.opening.contains(ElementTile.cogwheel)) elementCogwheel,
      if (level.maxRank >= 9) elementNine,
      if (level.opening.contains(ElementTile.chariot)) elementAdvance,
      if (level.hasSilver) elementSilver,
      if (level.maxRank >= 8) elementEight,
      if (level.opening.contains(ElementTile.lovers)) elementLovers,
      if (level.hasTin) elementTin,
      if (level.maxRank >= 7) elementSeven,
      if (level.opening.contains(ElementTile.pope)) elementPope,
      if (level.maxRank >= 6) elementSix,
      if (level.opening.contains(ElementTile.emperor)) elementEmperor,
      if (level.opening.contains(ElementTile.empress)) elementEmpress,
      if (level.presses.isNotEmpty) elementPress,
      if (level.opening.contains(ElementTile.mercury)) elementMercury,
      if (level.opening.any((tile) => tile.frozen)) elementIce,
      if (level.maxRank >= 5) elementFive,
      if (level.opening.any((tile) => tile.popess)) elementPopess,
      if (level.opening.any((tile) => tile.stamped)) elementStamped,
      if (level.opening.contains(ElementTile.cracked)) elementCracked,
      elementShapes,
      if (puzzle.masked.any(puzzle.isWaterGap)) elementWater,
      if (level.maxRank > 0) ...{
        elementBlank,
        elementBlastBlank,
        elementTwo,
        elementThree,
        elementCascade,
      },
      if (puzzle.allowsDiamonds) elementDiamond,
      if (level.opening.any((tile) => tile.grain) || level.saltEvery > 0) ...{
        elementSalt,
        elementSaltShapes,
      },
      if (level.opening.contains(ElementTile.fool)) elementFool,
      if (level.maxRank >= 4) elementFour,
      if (level.goals.keys.any((tile) => tile.numbered)) elementRankGoals,
      if (level.opening.any((tile) => tile.isSulfur) || level.sulfurEvery > 0)
        elementSulfur,
      if (level.ironCells.isNotEmpty) elementIron,
      if (level.triangles.isNotEmpty) elementSlide,
      if (level.opening.contains(ElementTile.stone)) elementStone,
      if (level.sulfurLines) elementSpark,
      if (level.opening.contains(ElementTile.magician)) elementMagician,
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
      if (deal.stains.isNotEmpty) elementInk,
      if (deal.board.any(
        (tile) => tile == ElementTile.gold || tile == ElementTile.nugget,
      ))
        elementGold,
      if (deal.level.hasLead) elementLead,
      if (showsRank(10)) elementTen,
      if (deal.board.contains(ElementTile.justice)) elementEqualize,
      if (deal.board.any((tile) => tile.isPhosphorus)) elementPhosphorus,
      if (deal.board.contains(ElementTile.hermit)) elementSolitude,
      if (deal.board.contains(ElementTile.antimony)) elementAntimony,
      if (deal.board.contains(ElementTile.shield)) elementShield,
      if (deal.board.contains(ElementTile.wheel)) elementRevolution,
      if (deal.board.contains(ElementTile.cogwheel)) elementCogwheel,
      if (showsRank(9)) elementNine,
      if (deal.board.contains(ElementTile.chariot)) elementAdvance,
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
      if (deal.level.triangles.isNotEmpty) elementSlide,
      if (deal.board.contains(ElementTile.stone)) elementStone,
      if (stroke?.kind == ElementMove.spark) elementSpark,
      if (deal.board.contains(ElementTile.magician)) elementMagician,
      if (stroke?.kind == ElementMove.rectangle) elementShapes,
      if (stroke?.kind == ElementMove.diamond) elementDiamond,
      if (tile?.grain == true && stroke?.isShape == true) elementSaltShapes,
      if (deal.board.contains(ElementTile.blank) || madeRank > 0) elementBlank,
      if (stroke?.resolutions.any(
            (wave) =>
                wave.origin != null &&
                wave.absorbed.values.any((t) => t != ElementTile.nugget),
          ) ==
          true)
        elementBlastBlank,
      if (showsRank(2)) elementTwo,
      if (showsRank(3)) elementThree,
      if (showsRank(4)) elementFour,
      if (stroke?.cascades == true) elementCascade,
    };
  }
}

class HelpProgress {
  HelpProgress({
    required PuzzleCatalog catalog,
    required int clearedCount,
    Map<String, int> savedStars = const {},
    bool allowLockedLevels = false,
    List<String> saved = const [],
    this.save,
  }) : _revealed = {
         for (final mechanic in HelpMechanic.values)
           if (saved.contains(mechanic.name) ||
               (mechanic == HelpMechanic.elementPopess &&
                   saved.contains("elementPriestess")))
             mechanic,
       } {
    final progress = CampaignProgress(catalog, clearedCount, savedStars);
    for (final puzzle in progress.completed) {
      _revealed.addAll(HelpMechanic.completedElements(puzzle));
    }
    for (final puzzle in catalog.puzzles) {
      if (puzzle.elements.companion case final animal?) {
        _introductions.putIfAbsent(animal, () => puzzle.id);
      }
    }
    if (allowLockedLevels) return;
    final reachable = {
      for (final (index, puzzle) in catalog.puzzles.indexed)
        if (progress.unlocked(index)) ...HelpMechanic.completedElements(puzzle),
    };
    _revealed.retainAll(reachable);
  }

  final Future<void> Function(List<String>)? save;
  final Set<HelpMechanic> _revealed;
  final _introductions = <Companion, String>{};

  bool introducesCompanion(PuzzleDefinition puzzle) =>
      _introductions[puzzle.elements.companion] == puzzle.id;

  Future<void> _pendingSave = Future.value();

  Set<HelpMechanic> get revealed => Set.unmodifiable(_revealed);
  Future<void> get pendingSave => _pendingSave;

  void reveal(Set<HelpMechanic> mechanics) {
    final previousCount = _revealed.length;
    _revealed.addAll(mechanics);
    if (_revealed.length != previousCount) _save();
  }

  void _save() {
    final persist = save;
    if (persist == null) return;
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

  void reset() {
    _revealed.clear();
  }
}
