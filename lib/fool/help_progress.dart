import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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
  cane;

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
           if (saved.contains(mechanic.name)) mechanic,
         for (final puzzle in catalog.puzzles.take(clearedCount)) ...{
           HelpMechanic.refill,
           ...HelpMechanic.visibleOn(puzzle),
           for (final lesson in puzzle.guide)
             ...HelpMechanic.forCue(lesson.cue),
         },
       } {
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
