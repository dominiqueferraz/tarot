import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'puzzle_definition.dart';
import 'stroke_checker.dart';

enum HelpMechanic {
  refill,
  blockers,
  square,
  rectangle,
  areaScoring,
  aim,
  wildCorners,
  links,
  linkedAim,
  leap,
  fading,
  together,
  directional;

  static Set<HelpMechanic> forCue(GuideCue cue) => switch (cue) {
    GuideCue.match => const {},
    GuideCue.square => const {square},
    GuideCue.rectangle => const {rectangle},
    GuideCue.enclose => const {areaScoring},
    GuideCue.aim => const {aim},
    GuideCue.wildcard => const {wildCorners},
    GuideCue.linkSquare => const {links},
    GuideCue.linkedAim => const {linkedAim},
  };

  static Set<HelpMechanic> visibleOn(PuzzleDefinition puzzle) => {
    if (puzzle.masked.isNotEmpty) blockers,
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
  }) : leapLesson = catalog.puzzles
           .where((puzzle) => puzzle.leapFinish != null)
           .firstOrNull,
       _revealed = {
         for (final mechanic in HelpMechanic.values)
           if (saved.contains(mechanic.name)) mechanic,
         for (final puzzle in catalog.puzzles.take(clearedCount)) ...{
           HelpMechanic.refill,
           ...HelpMechanic.visibleOn(puzzle),
           for (final lesson in puzzle.guide)
             ...HelpMechanic.forCue(lesson.cue),
           if (puzzle.leapFinish != null) HelpMechanic.leap,
         },
       };

  final PuzzleDefinition? leapLesson;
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
      if (faded) HelpMechanic.fading,
      if (stroke.isRectangle) ...{
        HelpMechanic.square,
        if ((board.columnOf(path[0]) - board.columnOf(path[2])).abs() !=
            (board.rowOf(path[0]) - board.rowOf(path[2])).abs())
          HelpMechanic.rectangle,
        if (stroke.gains.isNotEmpty) HelpMechanic.areaScoring,
        if (path.any(puzzle.targets.containsKey)) HelpMechanic.wildCorners,
        if (stroke.linkedTargets.isNotEmpty) HelpMechanic.links,
      } else ...{
        if (stroke.gains.isNotEmpty) HelpMechanic.aim,
        if (stroke.gains.length > 1) HelpMechanic.linkedAim,
      },
    });
  }

  void reset() => _revealed.clear();
}
