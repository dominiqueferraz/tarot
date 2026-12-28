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
  elementFence,
  elementVine,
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
  elementCogwheel,
  elementMirror,
  elementBell,
  elementZinc,
  elementElastic,
  elementWhirlwind,
  elementScroll,
  elementGilding,
  elementShutter,
  elementFlower,
  elementCanal;

  static const _pieceLessons = {
    ElementTile.justice: elementEqualize,
    ElementTile.hermit: elementSolitude,
    ElementTile.antimony: elementAntimony,
    ElementTile.bell: elementBell,
    ElementTile.shield: elementShield,
    ElementTile.mirror: elementMirror,
    ElementTile.wheel: elementRevolution,
    ElementTile.zinc: elementZinc,
    ElementTile.elastic: elementElastic,
    ElementTile.strength: elementWhirlwind,
    ElementTile.cogwheel: elementCogwheel,
    ElementTile.chariot: elementAdvance,
    ElementTile.lovers: elementLovers,
    ElementTile.pope: elementPope,
    ElementTile.emperor: elementEmperor,
    ElementTile.empress: elementEmpress,
    ElementTile.mercury: elementMercury,
    ElementTile.cracked: elementCracked,
    ElementTile.fool: elementFool,
    ElementTile.stone: elementStone,
    ElementTile.magician: elementMagician,
    ElementTile.popessRow: elementPopess,
    ElementTile.popessColumn: elementPopess,
  };

  static Set<HelpMechanic> _pieces(List<ElementTile> board) => {
    for (final tile in board) ?_pieceLessons[tile],
  };

  static Set<HelpMechanic> completedElements(PuzzleDefinition puzzle) {
    final level = puzzle.elements;
    return {
      if (puzzle.id == ArcanaReserve.debut) arcanaReserve,
      if (level.opening.any((tile) => tile.isCopper) || level.copperEvery > 0)
        elementCopper,
      if (level.vines.isNotEmpty) elementVine,
      if (level.fences.isNotEmpty) elementFence,
      if (level.stains.isNotEmpty) elementInk,
      if (level.canals.isNotEmpty) elementCanal,
      if (level.goals.containsKey(ElementTile.scroll)) elementScroll,
      if (level.goals.containsKey(ElementTile.gilding)) elementGilding,
      if (level.goals.containsKey(ElementTile.shutter)) elementShutter,
      if (level.goals.containsKey(ElementTile.flower)) elementFlower,
      if (level.hasZinc) elementZinc,
      if (level.hasGold) elementGold,
      if (level.hasLead) elementLead,
      if (level.maxRank >= 10) elementTen,
      if (level.hasPhosphorus) elementPhosphorus,
      if (level.maxRank >= 9) elementNine,
      if (level.hasSilver) elementSilver,
      if (level.maxRank >= 8) elementEight,
      if (level.hasTin) elementTin,
      if (level.maxRank >= 7) elementSeven,
      if (level.maxRank >= 6) elementSix,
      if (level.presses.isNotEmpty) elementPress,
      if (level.opening.any((tile) => tile.frozen)) elementIce,
      if (level.maxRank >= 5) elementFive,
      ..._pieces(level.opening),
      if (level.opening.any((tile) => tile.stamped)) elementStamped,
      elementShapes,
      if (puzzle.masked.any(puzzle.isWaterGap)) elementWater,
      if (level.maxRank > 0 && puzzle.id.compareTo('005') >= 0) ...{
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
      if (level.maxRank >= 4) elementFour,
      if (level.goals.keys.any((tile) => tile.numbered)) elementRankGoals,
      if (level.opening.any((tile) => tile.isSulfur) || level.sulfurEvery > 0)
        elementSulfur,
      if (level.ironCells.isNotEmpty) elementIron,
      if (level.triangles.isNotEmpty) elementSlide,
      if (level.sulfurLines) elementSpark,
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
      if (deal.level.vines.isNotEmpty) elementVine,
      if (deal.fences.isNotEmpty) elementFence,
      if (deal.board.contains(ElementTile.tin)) elementTin,
      if (deal.board.contains(ElementTile.silver)) elementSilver,
      if (deal.stains.isNotEmpty) elementInk,
      if (deal.level.canals.isNotEmpty) elementCanal,
      if (deal.level.goals.containsKey(ElementTile.scroll)) elementScroll,
      if (deal.level.goals.containsKey(ElementTile.gilding)) elementGilding,
      if (deal.level.goals.containsKey(ElementTile.shutter)) elementShutter,
      if (deal.level.goals.containsKey(ElementTile.flower)) elementFlower,
      if (deal.board.any(
        (tile) => tile == ElementTile.gold || tile == ElementTile.nugget,
      ))
        elementGold,
      if (deal.level.hasZinc) elementZinc,
      if (deal.level.hasLead) elementLead,
      if (showsRank(10)) elementTen,
      if (deal.board.any((tile) => tile.isPhosphorus)) elementPhosphorus,
      if (showsRank(9)) elementNine,
      if (showsRank(8)) elementEight,
      if (showsRank(7)) elementSeven,
      if (showsRank(6)) elementSix,
      if (deal.presses.isNotEmpty) elementPress,
      if (deal.board.any((tile) => tile.frozen)) elementIce,
      if (showsRank(5)) elementFive,
      ..._pieces(deal.board),
      if (deal.board.any((tile) => tile.stamped)) elementStamped,
      if (deal.puzzle.masked.any(deal.puzzle.isWaterGap)) elementWater,
      if (deal.board.any((tile) => tile.grain)) elementSalt,
      if (deal.level.goals.keys.any((tile) => tile.numbered)) elementRankGoals,
      if (deal.board.any((tile) => tile.isSulfur)) elementSulfur,
      if (deal.level.ironCells.isNotEmpty) elementIron,
      if (deal.level.triangles.isNotEmpty) elementSlide,
      if (stroke?.kind == ElementMove.spark) elementSpark,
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
           if (mechanic != HelpMechanic.elementIce &&
                   mechanic != HelpMechanic.elementFence &&
                   saved.contains(mechanic.name) ||
               (mechanic == HelpMechanic.elementScroll &&
                   saved.contains('elementKnot')) ||
               (mechanic == HelpMechanic.elementVine &&
                   (saved.contains("elementRoot") ||
                       saved.contains("elementFence"))) ||
               (mechanic == HelpMechanic.elementPopess &&
                   saved.contains("elementPriestess")))
             mechanic,
       } {
    final progress = CampaignProgress(catalog, clearedCount, savedStars);
    final reachable = <HelpMechanic>{};
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      if (puzzle.elements.companion case final animal?) {
        _introductions.putIfAbsent(animal, () => puzzle.id);
      }
      final cleared = progress.cleared(index);
      if (!cleared && (allowLockedLevels || !progress.unlocked(index))) {
        continue;
      }
      final topics = HelpMechanic.completedElements(puzzle);
      if (cleared) _revealed.addAll(topics);
      if (!allowLockedLevels) reachable.addAll(topics);
    }
    if (!allowLockedLevels) _revealed.retainAll(reachable);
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
