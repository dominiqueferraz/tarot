import 'dart:convert';
import 'dart:io';

import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

Map<String, dynamic> _object(Object? value, String label) {
  if (value is! Map<String, dynamic>) {
    throw FormatException('Expected a $label object.');
  }
  return value;
}

final savedDealOverrides = _object(
  jsonDecode(File('test/fixtures/saved_deals.json').readAsStringSync()),
  'history',
);

PuzzleCatalog replayCatalog(String source, {Map<String, dynamic>? overrides}) {
  final data = _object(jsonDecode(source), 'catalog');
  final boards = {
    for (final board in (data['puzzles'] as List).cast<Map<String, dynamic>>())
      board['id'] as String: board,
  };
  final history = _SavedPuzzles(
    boards,
    overrides ?? data['savedDealOverrides'] ?? savedDealOverrides,
  );
  final catalog = PuzzleCatalog.parse(source);
  _archives[catalog] = history;
  return catalog;
}

final _archives = Expando<_SavedPuzzles>();

extension ReplayBoards on PuzzleCatalog {
  PuzzleDefinition savedDealPuzzle(PuzzleDefinition current, int version) {
    if (version == PuzzleCatalog.boardVersion) return current;
    final history = _archives[this];
    if (history == null) {
      throw const FormatException('Historical catalog required.');
    }
    return history.lookup(current, version);
  }
}

class _SavedPuzzles {
  _SavedPuzzles(this.boards, this.overrides);
  final Map<String, Map<String, dynamic>> boards;
  final Map<String, Object?> overrides;

  final _cache = <String, Map<int, _SavedBoard>>{};

  PuzzleDefinition lookup(PuzzleDefinition current, int version) {
    if (version >= PuzzleCatalog.boardVersion) return current;
    final history = _cache.putIfAbsent(current.id, () => _load(current));
    return history[version]?.puzzle ?? current;
  }

  Map<int, _SavedBoard> _load(PuzzleDefinition livePuzzle) {
    final savedDealOverrides = overrides;
    final allowsDiamonds = livePuzzle.allowsDiamonds;
    var priorSupply = boards[livePuzzle.id]!;
    var priorPuzzle = _SavedBoard(
      livePuzzle.id,
      livePuzzle.elements.hasCompanion,
      () => livePuzzle,
    );
    final savedDeals = <int, _SavedBoard>{};
    for (
      var version = PuzzleCatalog.boardVersion - 1;
      version >= 88;
      version--
    ) {
      final patches = _object(
        overrides['$version'] ?? const <String, dynamic>{},
        'saved deal changes',
      );
      if (patches[livePuzzle.id] case final patch?) {
        priorSupply = {
          ...priorSupply,
          ..._object(patch, 'saved deal settings'),
        };
        priorPuzzle = _SavedBoard.fromSavedBoard(
          priorSupply,
          allowsDiamonds: allowsDiamonds,
        );
      }
      savedDeals[version] = priorPuzzle;
    }
    final beforeSchedule = _object(
      overrides['82'] ?? const <String, dynamic>{},
      'previous schedule',
    )[livePuzzle.id];
    final priorSchedule = beforeSchedule == null
        ? priorSupply
        : _object(beforeSchedule, 'previous schedule');
    final beforeMarks = _object(
      overrides['80'] ?? const <String, dynamic>{},
      'previous goals',
    )[livePuzzle.id];
    final oldGoals = beforeMarks == null
        ? priorSchedule
        : _object(beforeMarks, 'previous goals');
    final beforeExpansion = _object(
      overrides['78'] ?? const <String, dynamic>{},
      'previous spreading boards',
    )[livePuzzle.id];
    final originalSize = beforeExpansion == null
        ? oldGoals
        : _object(beforeExpansion, 'pre-expansion board');
    final previousLanding = _object(
      overrides['76'] ?? const <String, dynamic>{},
      'previous Landing Table',
    )[livePuzzle.id];
    final landingBoard = previousLanding == null
        ? originalSize
        : _object(previousLanding, 'previous Landing Table board');
    final previousSalt = _object(
      overrides['74'] ?? const <String, dynamic>{},
      'previous Salt supply',
    )[livePuzzle.id];
    final supplyBoard = previousSalt == null
        ? landingBoard
        : _object(previousSalt, 'pre-Salt board');
    final previousSupply = _object(
      overrides['72'] ?? const <String, dynamic>{},
      'previous opening supply',
    )[livePuzzle.id];
    final vineBoard = previousSupply == null
        ? supplyBoard
        : _object(previousSupply, 'previous supply board');
    final preVines = _object(
      overrides['70'] ?? const <String, dynamic>{},
      'previous fence goals',
    )[livePuzzle.id];
    final goalBoard = preVines == null
        ? vineBoard
        : _object(preVines, 'pre-vine board');
    final preGoals = _object(
      overrides['68'] ?? const <String, dynamic>{},
      'previous obstacle goals',
    )[livePuzzle.id];
    final fenceBoard = preGoals == null
        ? goalBoard
        : _object(preGoals, 'pre-goal board');
    final preFence = _object(
      overrides['66'] ?? const <String, dynamic>{},
      'previous orchard obstacles',
    )[livePuzzle.id];
    final rootBoard = preFence == null
        ? fenceBoard
        : _object(preFence, 'pre-fence board');
    final beforeBell = _object(
      overrides['64'] ?? const <String, dynamic>{},
      'previous Bell layouts',
    )[livePuzzle.id];
    final priorBoardData = beforeBell == null
        ? rootBoard
        : _object(beforeBell, 'previous board');
    final oldLayout = _object(
      overrides['62'] ?? const <String, dynamic>{},
      'previous obstacle layouts',
    )[livePuzzle.id];
    final beforeMirrors = oldLayout == null
        ? priorBoardData
        : _object(oldLayout, 'previous board');
    final previous = _object(
      overrides['60'] ?? const <String, dynamic>{},
      'previous feeders',
    )[livePuzzle.id];
    final currentBoard = previous == null
        ? beforeMirrors
        : _object(previous, 'previous board');
    late _SavedBoard latest;
    final beforePowerFreeLessons = _object(
      savedDealOverrides['58'] ?? const <String, dynamic>{},
      'previous lesson layouts',
    );
    final beforeDirectionalObstacles = _object(
      savedDealOverrides['56'] ?? const <String, dynamic>{},
      'previous directional obstacle layouts',
    );
    final beforeCompanionOpenings = _object(
      savedDealOverrides['54'] ?? const <String, dynamic>{},
      'previous chapter openings',
    );
    final beforeElementReturn = _object(
      savedDealOverrides['52'] ?? const <String, dynamic>{},
      'previous element rotation',
    );
    final beforeInteractions = _object(
      savedDealOverrides['50'] ?? const <String, dynamic>{},
      'previous interactions',
    );
    final beforeSaltTraces = _object(
      savedDealOverrides['48'] ?? const <String, dynamic>{},
      'previous Salt trace boards',
    );
    final beforeGold = _object(
      savedDealOverrides['46'] ?? const <String, dynamic>{},
      'before Gold',
    );
    final beforeOpening = _object(
      savedDealOverrides['44'] ?? const <String, dynamic>{},
      'previous opening budgets',
    );
    final beforePlan = _object(
      savedDealOverrides['42'] ?? const <String, dynamic>{},
      'previous mechanic plans',
    );
    final beforeEqualRotation = _object(
      savedDealOverrides['40'] ?? const <String, dynamic>{},
      'previous element boards',
    );
    final beforeRebalance = _object(
      savedDealOverrides['38'] ?? const <String, dynamic>{},
      'previous chapter boards',
    );
    final beforeRotation = _object(
      savedDealOverrides['36'] ?? const <String, dynamic>{},
      'pre-rotation boards',
    );
    final beforeInk = _object(
      savedDealOverrides['34'] ?? const <String, dynamic>{},
      'pre-Ink boards',
    );
    final slideOverrides = _object(
      savedDealOverrides['31'] ?? const <String, dynamic>{},
      'previous hatch layouts',
    );
    final beforeCooldown = _object(
      savedDealOverrides['32'] ?? const <String, dynamic>{},
      'previous refill boards',
    );
    final suitOverrides = _object(
      savedDealOverrides['27'] ?? const <String, dynamic>{},
      'previous suit goals',
    );
    final openingOverrides = _object(
      savedDealOverrides['26'] ?? const <String, dynamic>{},
      'previous opening boards',
    );
    final previousDeals = _object(
      savedDealOverrides['24'] ?? const <String, dynamic>{},
      'previous Salt boards',
    );
    final versions =
        savedDealOverrides.keys.map(int.parse).where((v) => v < 24).toList()
          ..sort((a, b) => b.compareTo(a));
    final previousLesson = beforePowerFreeLessons[currentBoard['id']];
    final directional = previousLesson == null
        ? currentBoard
        : _object(previousLesson, 'previous lesson');
    final previousBoard = beforeDirectionalObstacles[currentBoard['id']];
    final opening = previousBoard == null
        ? directional
        : _object(previousBoard, 'previous board');
    if (directional['id'] != currentBoard['id'] ||
        opening['id'] != currentBoard['id']) {
      throw const FormatException('Saved board ID differs from its puzzle.');
    }
    final previousOpening = beforeCompanionOpenings[opening['id']];
    final livePlan = previousOpening == null
        ? opening
        : _object(previousOpening, 'previous chapter opening');
    final returnOverride = beforeElementReturn[livePlan['id']];
    final reactionPlan = returnOverride == null
        ? livePlan
        : {...livePlan, ..._object(returnOverride, 'previous rotation board')};
    final interactionOverride = beforeInteractions[livePlan['id']];
    final currentPlan = interactionOverride == null
        ? reactionPlan
        : {
            ...reactionPlan,
            ..._object(interactionOverride, 'previous reaction board'),
          };
    final saltOverride = beforeSaltTraces[currentPlan['id']];
    final beforeSalt = saltOverride == null
        ? currentPlan
        : {
            ...currentPlan,
            ..._object(saltOverride, 'previous Salt trace board'),
          };
    final goldOverride = beforeGold[currentPlan['id']];
    final planned = goldOverride == null
        ? beforeSalt
        : {...beforeSalt, ..._object(goldOverride, 'previous mint board')};
    final budgetOverride = beforeOpening[planned['id']];
    final previousBudget = budgetOverride == null
        ? planned
        : {...planned, ..._object(budgetOverride, 'previous opening budget')};
    final planOverride = beforePlan[planned['id']];
    final authored = planOverride == null
        ? previousBudget
        : {...previousBudget, ..._object(planOverride, 'previous plan')};
    final previousElements = beforeEqualRotation[authored['id']];
    final live = previousElements == null
        ? authored
        : {...authored, ..._object(previousElements, 'previous elements')};
    final balanceOverride = beforeRebalance[live['id']];
    final current = balanceOverride == null
        ? live
        : {...live, ..._object(balanceOverride, 'previous chapter board')};
    final rotationOverride = beforeRotation[current['id']];
    final priorToRotation = rotationOverride == null
        ? current
        : {...current, ..._object(rotationOverride, 'pre-rotation board')};
    final inkOverride = beforeInk[current['id']];
    final priorToInk = inkOverride == null
        ? priorToRotation
        : {...priorToRotation, ..._object(inkOverride, 'pre-Ink board')};
    final priorBoard = beforeCooldown[current['id']];
    final definition = priorBoard == null
        ? priorToInk
        : {...priorToInk, ..._object(priorBoard, 'previous refill board')};
    try {
      if (!definition.containsKey('goals')) {
        throw const FormatException(
          'Level goals do not match the catalog version.',
        );
      }

      final puzzle = _SavedBoard.read(
        definition,
        allowsDiamonds: allowsDiamonds,
      );
      if (puzzle.id != currentBoard['id']) {
        throw const FormatException('Saved puzzle ID mismatch.');
      }
      final priorSlide = slideOverrides[puzzle.id];
      final beforeSlides = priorSlide == null
          ? definition
          : {...definition, ..._object(priorSlide, 'previous hatch layout')};
      final original = priorSlide == null
          ? puzzle
          : _SavedBoard.read(beforeSlides, allowsDiamonds: allowsDiamonds);
      if (priorSlide != null) {
        for (var version = 1; version <= 31; version++) {
          savedDeals[version] = original;
        }
      }
      final priorSuit = suitOverrides[puzzle.id];
      final priorOpening = priorSuit ?? openingOverrides[puzzle.id];
      final oldDefinition = priorOpening == null
          ? beforeSlides
          : {...beforeSlides, ..._object(priorOpening, 'previous opening')};
      final oldPuzzle = priorOpening == null
          ? original
          : _SavedBoard.read(oldDefinition, allowsDiamonds: allowsDiamonds);
      final override = previousDeals[puzzle.id];
      final changed = override != null || priorOpening != null;
      final previousDefinition = override == null
          ? oldDefinition
          : {...oldDefinition, ..._object(override, 'previous Salt board')};
      final previousPuzzle = override == null
          ? oldPuzzle
          : _SavedBoard.read(
              previousDefinition,
              allowsDiamonds: allowsDiamonds,
            );
      _SavedBoard withCompanion(Map<String, dynamic> board) => _SavedBoard(
        puzzle.id,
        true,
        () => readCompanionBoard(board, livePuzzle),
      );

      if (currentPlan['companion'] case final Map settings) {
        final animal = Companion.values.byName(settings['animal'] as String);
        final previousCompanion = _object(
          previousDefinition['companion'],
          'companion',
        )['beforeEscapes'];
        final beforeEscapes = {
          ...previousDefinition,
          if (previousCompanion != null)
            'companion': _object(previousCompanion, 'previous companion'),
        };
        final previousFire = _object(
          savedDealOverrides['20'] ?? const <String, dynamic>{},
          'previous fire boards',
        )[puzzle.id];
        final beforeFire = {
          ...beforeEscapes,
          if (previousFire != null)
            ..._object(previousFire, 'previous fire board'),
        };
        final prior = _object(
          savedDealOverrides['15'] ?? const <String, dynamic>{},
          'previous wall boards',
        )[puzzle.id];
        final past = {
          ...beforeFire,
          if (prior != null) ..._object(prior, 'previous wall board'),
        };
        final previous = _object(
          savedDealOverrides['14'] ?? const <String, dynamic>{},
          'previous boards',
        )[puzzle.id];
        final pastSettings = _object(past['companion'], 'previous companion');
        if (pastSettings['previousMoves'] case final int moves) {
          savedDeals[18] = _SavedBoard.read({
            ...past,
            'activeCompanion': animal,
            'moves': moves,
          }, allowsDiamonds: allowsDiamonds);
        }
        savedDeals[17] = _SavedBoard.read({
          ...past,
          if (previous != null) ..._object(previous, 'previous board'),
          if (pastSettings['previousHome'] case final String cell)
            'companion': {...pastSettings, 'home': cell},
          'activeCompanion': animal,
        }, allowsDiamonds: allowsDiamonds);
        latest = withCompanion(livePlan);
        if (settings['beforeStraightMoves'] case final int moves) {
          savedDeals[55] = withCompanion({
            ...livePlan,
            'companion': {...settings.cast<String, dynamic>(), 'moves': moves},
          });
        }
        if (goldOverride != null) {
          final prior = withCompanion(planned);
          for (final v in [43, 45]) {
            savedDeals[v] = prior;
          }
        }
        savedDeals[54] = _SavedBoard.read(
          livePlan,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[52] = returnOverride == null
            ? savedDeals[54]!
            : _SavedBoard.read(reactionPlan, allowsDiamonds: allowsDiamonds);
        savedDeals[50] = _SavedBoard.read(
          currentPlan,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[48] = _SavedBoard.read(
          beforeSalt,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[46] = _SavedBoard.read(
          planned,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[44] = _SavedBoard.read(
          previousBudget,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[42] = _SavedBoard.read(
          authored,
          allowsDiamonds: allowsDiamonds,
        );
        if (previousElements != null) {
          final prior = withCompanion(live);
          for (final version in [
            18,
            19,
            21,
            23,
            24,
            26,
            28,
            30,
            33,
            35,
            37,
            39,
          ]) {
            savedDeals.putIfAbsent(version, () => prior);
          }
        }
        savedDeals[40] = _SavedBoard.read(live, allowsDiamonds: allowsDiamonds);
        if (balanceOverride != null) {
          final previous = withCompanion(current);
          for (final version in [33, 35, 37]) {
            savedDeals[version] = previous;
          }
        }
        if (rotationOverride != null) {
          final previous = withCompanion(priorToRotation);
          savedDeals[35] = previous;
          savedDeals[33] = previous;
        }
        if (inkOverride != null) {
          savedDeals[33] = withCompanion(priorToInk);
        }
        savedDeals[36] = _SavedBoard.read(
          priorToRotation,
          allowsDiamonds: allowsDiamonds,
        );
        savedDeals[38] = _SavedBoard.read(
          current,
          allowsDiamonds: allowsDiamonds,
        );
        if (priorBoard != null ||
            rotationOverride != null ||
            balanceOverride != null) {
          final priorDeal = withCompanion(definition);
          for (final version in [18, 19, 21, 23, 24, 26, 28, 30]) {
            savedDeals[version] = priorDeal;
          }
        }
        if (priorOpening != null) {
          savedDeals[26] = withCompanion(oldDefinition);
        }
        if (changed) {
          savedDeals[24] = withCompanion(previousDefinition);
        }
        if (previousCompanion != null || changed) {
          savedDeals[23] = withCompanion(beforeEscapes);
        }
        if (previousFire != null || previousCompanion != null || changed) {
          savedDeals[21] = withCompanion(beforeFire);
        }
        if (changed ||
            prior != null ||
            previousFire != null ||
            previousCompanion != null) {
          final old = withCompanion(past);
          savedDeals[18] ??= old;
          savedDeals[19] = old;
        }
        savedDeals[34] = inkOverride != null
            ? _SavedBoard.read(priorToInk, allowsDiamonds: allowsDiamonds)
            : priorBoard == null
            ? puzzle
            : _SavedBoard.read(priorToRotation, allowsDiamonds: allowsDiamonds);
        savedDeals[32] = puzzle;
        savedDeals[31] = original;
        savedDeals[29] = puzzle;
        savedDeals[27] = puzzle;
        savedDeals[25] = oldPuzzle;
        savedDeals[22] = previousPuzzle;
        savedDeals[20] = previousPuzzle;
        for (var version = 1; version <= 15; version++) {
          savedDeals[version] = previousPuzzle;
        }
        if (planOverride != null) {
          final previous = withCompanion(authored);
          for (final version in [
            18,
            19,
            21,
            23,
            24,
            26,
            28,
            30,
            33,
            35,
            37,
            39,
            41,
          ]) {
            savedDeals.putIfAbsent(version, () => previous);
          }
        }
        if (saltOverride != null) {
          final prior = withCompanion(beforeSalt);
          for (final version in [
            18,
            19,
            21,
            23,
            24,
            26,
            28,
            30,
            33,
            35,
            37,
            39,
            41,
            43,
            45,
            47,
          ]) {
            savedDeals.putIfAbsent(version, () => prior);
          }
        }
        if (interactionOverride != null) {
          final prior = withCompanion(currentPlan);
          for (var v = 1; v <= 49; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
        }
        if (returnOverride != null) {
          final prior = withCompanion(reactionPlan);
          for (var v = 1; v <= 51; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
        }
      } else {
        if (inkOverride != null) {
          savedDeals[34] = _SavedBoard.read(
            priorToInk,
            allowsDiamonds: allowsDiamonds,
          );
        }
        if (rotationOverride != null) {
          final previous = _SavedBoard.read(
            priorToRotation,
            allowsDiamonds: allowsDiamonds,
          );
          savedDeals[36] = previous;
          savedDeals[34] ??= previous;
        }
        if (balanceOverride != null) {
          final previous = _SavedBoard.read(
            current,
            allowsDiamonds: allowsDiamonds,
          );
          for (final version in [34, 36, 38]) {
            savedDeals.putIfAbsent(version, () => previous);
          }
        }
        final changedEarlier =
            priorBoard != null ||
            balanceOverride != null ||
            inkOverride != null ||
            rotationOverride != null;
        if (changedEarlier || previousElements != null) {
          for (var version = 1; version <= 32; version++) {
            savedDeals.putIfAbsent(version, () => puzzle);
          }
        }
        if (previousElements != null) {
          final prior = changedEarlier
              ? _SavedBoard.read(live, allowsDiamonds: allowsDiamonds)
              : puzzle;
          for (final version in [34, 36, 38, 40]) {
            savedDeals.putIfAbsent(version, () => prior);
          }
        }
        final previousPlan = changedEarlier || previousElements != null
            ? _SavedBoard.read(authored, allowsDiamonds: allowsDiamonds)
            : puzzle;
        if (planOverride != null) {
          for (var version = 1; version <= 42; version++) {
            savedDeals.putIfAbsent(version, () => previousPlan);
          }
        }
        if (goldOverride != null) {
          final prior = _SavedBoard.read(
            planned,
            allowsDiamonds: allowsDiamonds,
          );
          for (var v = 1; v <= 46; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
        }
        if (budgetOverride != null) {
          final prior = _SavedBoard.read(
            previousBudget,
            allowsDiamonds: allowsDiamonds,
          );
          for (var version = 1; version <= 44; version++) {
            savedDeals.putIfAbsent(version, () => prior);
          }
        }
        if (saltOverride != null) {
          final prior = _SavedBoard.read(
            beforeSalt,
            allowsDiamonds: allowsDiamonds,
          );
          for (var version = 1; version <= 48; version++) {
            savedDeals.putIfAbsent(version, () => prior);
          }
        }
        if (interactionOverride != null) {
          final prior = _SavedBoard.read(
            currentPlan,
            allowsDiamonds: allowsDiamonds,
          );
          for (var v = 1; v <= 50; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
        }
        if (returnOverride != null) {
          final prior = _SavedBoard.read(
            reactionPlan,
            allowsDiamonds: allowsDiamonds,
          );
          for (var v = 1; v <= 52; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
        }
        latest =
            (returnOverride == null &&
                interactionOverride == null &&
                saltOverride == null &&
                goldOverride == null &&
                planOverride == null &&
                budgetOverride == null
            ? previousPlan
            : _SavedBoard.read(livePlan, allowsDiamonds: allowsDiamonds));
        if (priorSuit != null) savedDeals[27] = oldPuzzle;
        if (priorOpening != null) savedDeals[25] = oldPuzzle;
        if (changed) {
          for (var version = 1; version <= 22; version++) {
            savedDeals[version] = previousPuzzle;
          }
        }
      }
      var saved = previousPuzzle;
      var earlier = previousDefinition;
      for (final version in versions) {
        final overrides = _object(
          savedDealOverrides['$version'],
          'saved deal version',
        );
        if (overrides[puzzle.id] case final override?) {
          earlier = {...earlier, ..._object(override, 'saved deal puzzle')};
          saved = _SavedBoard.read(earlier, allowsDiamonds: allowsDiamonds);
        }
        if (saved != previousPuzzle) savedDeals[version] = saved;
      }
      if (previousOpening != null) {
        final prior = latest;
        for (var version = 1; version <= 54; version++) {
          savedDeals.putIfAbsent(version, () => prior);
        }
        latest = (opening['companion'] != null
            ? withCompanion(opening)
            : _SavedBoard.read(opening, allowsDiamonds: allowsDiamonds));
      }
      if (latest.hasCompanion) {
        savedDeals[56] = previousOpening == null
            ? savedDeals[54]!
            : _SavedBoard.read(opening, allowsDiamonds: allowsDiamonds);
      }
      for (final (version, changed, board) in [
        (58, previousBoard != null, directional),
        (60, previousLesson != null, currentBoard),
        (62, previous != null, beforeMirrors),
        (64, oldLayout != null, priorBoardData),
        (66, beforeBell != null, rootBoard),
        (68, preFence != null, fenceBoard),
        (70, preGoals != null, goalBoard),
        (72, preVines != null, vineBoard),
        (74, previousSupply != null, supplyBoard),
        (76, previousSalt != null, landingBoard),
        (78, previousLanding != null, originalSize),
        (80, beforeExpansion != null, oldGoals),
      ]) {
        if (changed) {
          final prior = latest;
          for (var v = 1; v < version; v++) {
            savedDeals.putIfAbsent(v, () => prior);
          }
          final ordinary = _SavedBoard.read(
            board,
            allowsDiamonds: allowsDiamonds,
          );
          if (board['companion'] != null) {
            savedDeals[version] = ordinary;
            latest = withCompanion(board);
          } else {
            latest = ordinary;
          }
        } else if (latest.hasCompanion) {
          savedDeals[version] = savedDeals[version - 2]!;
        }
      }
    } on FormatException catch (error) {
      throw FormatException('Puzzle ${definition['id']}: ${error.message}');
    }

    if (beforeExpansion != null ||
        beforeMarks != null ||
        beforeSchedule != null) {
      for (var v = 1; v < PuzzleCatalog.boardVersion; v++) {
        savedDeals.putIfAbsent(v, () => latest);
      }
    }
    if (beforeMarks != null) {
      savedDeals[80] = _SavedBoard.fromSavedBoard(
        oldGoals,
        allowsDiamonds: allowsDiamonds,
        companions: false,
      );
      savedDeals[81] = _SavedBoard.fromSavedBoard(
        oldGoals,
        allowsDiamonds: allowsDiamonds,
      );
    }
    if (beforeSchedule != null) {
      savedDeals[82] = _SavedBoard.fromSavedBoard(
        priorSchedule,
        allowsDiamonds: allowsDiamonds,
      );
    }
    savedDeals[87] = priorPuzzle;
    final beforeTuning = _object(
      overrides['86'] ?? const <String, dynamic>{},
      'previous calibration',
    )[livePuzzle.id];
    savedDeals[86] = beforeTuning == null
        ? savedDeals[87]!
        : _SavedBoard.fromSavedBoard(
            _object(beforeTuning, 'previous calibration board'),
            allowsDiamonds: allowsDiamonds,
          );
    final beforeSupply = _object(
      overrides['85'] ?? const <String, dynamic>{},
      'previous supply',
    )[livePuzzle.id];
    savedDeals[85] = beforeSupply == null
        ? savedDeals[86]!
        : _SavedBoard.fromSavedBoard(
            _object(beforeSupply, 'previous supply board'),
            allowsDiamonds: allowsDiamonds,
          );
    final beforeLongCanals = _object(
      overrides['84'] ?? const <String, dynamic>{},
      'previous canal schedule',
    )[livePuzzle.id];
    savedDeals[84] = beforeLongCanals == null
        ? savedDeals[85]!
        : _SavedBoard.fromSavedBoard(
            _object(beforeLongCanals, 'previous canal board'),
            allowsDiamonds: allowsDiamonds,
          );
    final beforeRanks = _object(
      overrides['83'] ?? const <String, dynamic>{},
      'previous rank schedule',
    )[livePuzzle.id];
    savedDeals[83] = beforeRanks == null
        ? savedDeals[84]!
        : _SavedBoard.fromSavedBoard(
            _object(beforeRanks, 'previous rank board'),
            allowsDiamonds: allowsDiamonds,
          );
    return savedDeals;
  }
}

class _SavedBoard {
  _SavedBoard(this.id, this.hasCompanion, this._load);

  final String id;
  final bool hasCompanion;
  final PuzzleDefinition Function() _load;
  late final PuzzleDefinition puzzle = _load();

  _SavedBoard.read(Map<String, dynamic> data, {required bool allowsDiamonds})
    : this(
        data['id'] as String,
        data['activeCompanion'] != null,
        () => PuzzleDefinition.readBoard(data, allowsDiamonds: allowsDiamonds),
      );

  _SavedBoard.fromSavedBoard(
    Map<String, dynamic> data, {
    required bool allowsDiamonds,
    bool companions = true,
  }) : this(
         data['id'] as String,
         companions && data['companion'] != null,
         () => PuzzleDefinition.fromSavedBoard(
           data,
           allowsDiamonds: allowsDiamonds,
           companions: companions,
         ),
       );
}
