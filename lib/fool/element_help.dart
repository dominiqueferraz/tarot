part of 'element_page.dart';

class _HelpMove {
  _HelpMove(ElementDeal deal, this.stroke)
    : puzzle = deal.puzzle.oriented(deal.level, deal.masked),
      beforeBells = Map.of(deal.bellMarks),
      beforeFacing = Map.of(deal.facing),
      before = List.of(deal.board),
      ink = _ink(deal),
      beforeVines = Set.of(deal.vines),
      beforePresses = Set.of(deal.presses),
      wildcardShapes = {
        for (final cell in stroke.path)
          if (deal.board[cell] == ElementTile.wild)
            cell: deal.inheritedTile(stroke.path, cell),
      },
      beforeStuds = {
        for (final cell in deal.wallCells) cell: deal.startingStudsAt(cell),
      },
      beforeStrength = {
        for (final cell in deal.wallCells) cell: deal.wallStrengthAt(cell),
      } {
    deal.play(stroke.path);
    afterPuzzle = deal.puzzle.oriented(deal.level, deal.masked);
    afterFacing = Map.of(deal.facing);
    bellMarks = Map.of(deal.bellMarks);
    after = List.of(deal.board);
    afterVines = Set.of(deal.vines);
    afterInk = _ink(deal);
    afterPresses = Set.of(deal.presses);
    afterStuds = {
      for (final cell in deal.wallCells) cell: deal.startingStudsAt(cell),
    };
    afterStrength = {
      for (final cell in deal.wallCells) cell: deal.wallStrengthAt(cell),
    };
    falls = Map.of(deal.fallRows);
  }

  static InkPool _ink(ElementDeal deal) => InkPool(
    deal.size,
    deal.stains,
    tiles: deal.board,
    covers: {...deal.scrolls, ...deal.flowers, ...deal.shutters, ...deal.vines},
  );

  ElementDeal? beforeMarks, afterMarks;
  final Map<int, int> beforeFacing;
  late final Map<int, int> afterFacing;
  final Map<int, int> beforeBells;
  late final Map<int, int> bellMarks;
  final PuzzleDefinition puzzle;
  late final PuzzleDefinition afterPuzzle;
  final ElementStroke stroke;
  final InkPool ink;
  late final InkPool afterInk;
  final List<ElementTile> before;
  final Set<int> beforeVines;
  late final Set<int> afterVines;
  final Set<int> beforePresses;
  late final Set<int> afterPresses;
  final Map<int, ElementTile> wildcardShapes;
  late final List<ElementTile> after;
  late final Map<int, int> falls, afterStrength;
  final Map<int, int> beforeStrength, beforeStuds;
  late final Map<int, int> afterStuds;

  static final _catalogs = Expando<Map<HelpMechanic?, List<_HelpMove>>>();
  static Map<HelpMechanic?, List<_HelpMove>> examples(
    PuzzleCatalog catalog,
    Set<HelpMechanic> revealed,
  ) {
    final cached = _catalogs[catalog] ??= {};
    final missing = <HelpMechanic?>{null, ...revealed}..removeAll(cached.keys);
    if (missing.isEmpty) return cached;
    final examples = <HelpMechanic?, List<_HelpMove>>{};
    final debuts = <HelpMechanic, PuzzleDefinition>{};
    final pending = missing.nonNulls.toSet();
    for (final puzzle in catalog.puzzles) {
      if (pending.isEmpty) break;
      for (final topic in HelpMechanic.completedElements(puzzle)) {
        if (pending.remove(topic)) debuts[topic] = puzzle;
      }
    }
    final lessons = debuts.values.toSet();
    for (final puzzle in catalog.puzzles) {
      if (puzzle.elements.guide.isEmpty) continue;
      final needsTrace = missing.contains(null) && !examples.containsKey(null);
      final needsStone =
          missing.contains(HelpMechanic.elementStone) &&
          !examples.containsKey(HelpMechanic.elementStone) &&
          puzzle.elements.stones.isNotEmpty;
      if (!needsTrace && !needsStone && !lessons.contains(puzzle)) continue;
      final deal = ElementDeal(puzzle);
      for (final route in deal.level.guide) {
        final action = deal.inspect(route);
        if (action == null || deal.finished) break;
        final tile = deal.board[route.first];
        final topics = <HelpMechanic?>{
          if (action.kind == ElementMove.trace && tile.pip) null,
          if (action.kind == ElementMove.rectangle) HelpMechanic.elementShapes,
          if (action.kind == ElementMove.rectangle &&
              puzzle.masked.any(
                (i) => puzzle.isWaterGap(i) && deal.size.coversCell(route, i),
              ))
            HelpMechanic.elementWater,
          if (action.kind == ElementMove.make) HelpMechanic.elementBlank,
          if (action.kind == ElementMove.tap &&
              action.resolutions.first.absorbed.values.any(
                (t) => t != ElementTile.nugget,
              ))
            HelpMechanic.elementBlastBlank,
          if (action.kind == ElementMove.tap && tile.numbered)
            switch (tile.rank) {
              2 => HelpMechanic.elementTwo,
              3 => HelpMechanic.elementThree,
              5 => HelpMechanic.elementFive,
              6 => HelpMechanic.elementSix,
              7 => HelpMechanic.elementSeven,
              8 => HelpMechanic.elementEight,
              10 => HelpMechanic.elementTen,
              9 => HelpMechanic.elementNine,
              _ => HelpMechanic.elementFour,
            },
          if (deal.board[route.last] == ElementTile.bell)
            HelpMechanic.elementBell,
          if (action.cascades) HelpMechanic.elementCascade,
          if (action.kind == ElementMove.diamond) HelpMechanic.elementDiamond,
          if (action.kind == ElementMove.trace &&
              tile.grain &&
              route.any((i) => deal.board[i].hits > 1))
            HelpMechanic.elementSalt,
          if (action.kind == ElementMove.renew) HelpMechanic.elementFool,
          if (action.kind == ElementMove.trace && tile.isSulfur)
            HelpMechanic.elementSulfur,
          if (action.kind == ElementMove.tap &&
              action.cells.any((i) => deal.board[i] == ElementTile.stone))
            HelpMechanic.elementStone,
          if (puzzle.elements.tuning.hint == LessonHint.iron &&
              action.cells.any((i) => deal.board[i].isIron))
            HelpMechanic.elementIron,
          if (action.kind == ElementMove.spark) HelpMechanic.elementSpark,
          if (puzzle.elements.tuning.hint == LessonHint.copper &&
              deal.moves == 0)
            HelpMechanic.elementCopper,
          if (puzzle.elements.tuning.hint == LessonHint.vine && deal.moves == 0)
            HelpMechanic.elementVine,
          if (puzzle.elements.tuning.hint == LessonHint.ink)
            HelpMechanic.elementInk,
          if (deal.canalGates.any(action.firstImpact.contains))
            HelpMechanic.elementCanal,
          if (action.resolutions.any(
            (wave) => wave.absorbed.containsValue(ElementTile.nugget),
          ))
            HelpMechanic.elementGold,
          if (puzzle.elements.tuning.hint == LessonHint.lead)
            HelpMechanic.elementLead,
          if (action.kind == ElementMove.equalize) HelpMechanic.elementEqualize,
          if (action.resolutions.any((wave) => wave.zincArcs.isNotEmpty))
            HelpMechanic.elementZinc,
          if (action.kind == ElementMove.elastic) HelpMechanic.elementElastic,
          if (action.kind == ElementMove.whirlwind)
            HelpMechanic.elementWhirlwind,
          if (tile == ElementTile.antimony) HelpMechanic.elementAntimony,
          if (action.kind == ElementMove.revolution)
            HelpMechanic.elementRevolution,
          if (action.kind == ElementMove.solitude) HelpMechanic.elementSolitude,
          if (puzzle.elements.tuning.hint == LessonHint.phosphorus)
            HelpMechanic.elementPhosphorus,
          if (action.kind == ElementMove.advance) HelpMechanic.elementAdvance,
          if (action.kind == ElementMove.attract) HelpMechanic.elementLovers,
          if (action.cells.any((i) => deal.board[i] == ElementTile.silver))
            HelpMechanic.elementSilver,
          if (action.kind == ElementMove.order) HelpMechanic.elementEmperor,
          if (action.cells.any((i) => deal.board[i] == ElementTile.tin))
            HelpMechanic.elementTin,
          if (action.resolutions.any((wave) => wave.echoOrigin != null))
            HelpMechanic.elementPope,
          if (action.kind == ElementMove.grow) HelpMechanic.elementEmpress,
          if (action.kind == ElementMove.make &&
              deal.presses.contains(route.last))
            HelpMechanic.elementPress,
          if (puzzle.elements.tuning.hint == LessonHint.mercury &&
              deal.moves == 0)
            HelpMechanic.elementMercury,
          if (action.cells.any((i) => deal.board[i] == ElementTile.shield))
            HelpMechanic.elementShield,
          if (action.kind == ElementMove.sweep) HelpMechanic.elementPopess,
          if (action.kind == ElementMove.crackFire) HelpMechanic.elementCracked,
          if (action.kind == ElementMove.transmute)
            HelpMechanic.elementMagician,
        };
        final move = _HelpMove(deal, action);
        for (final topic in topics) {
          if (!missing.contains(topic)) continue;
          if (topic != null &&
              topic != HelpMechanic.elementStone &&
              debuts[topic] != puzzle) {
            continue;
          }
          final lesson = examples.putIfAbsent(topic, () => []);
          if (lesson.isEmpty ||
              topic == HelpMechanic.elementIron &&
                  lesson.first.puzzle == puzzle) {
            lesson.add(move);
          }
        }
        if (action.kind == ElementMove.transmute &&
            debuts[HelpMechanic.elementMagician] == puzzle &&
            examples[HelpMechanic.elementMagician]!.length == 1 &&
            deal.lesson == null &&
            !deal.finished) {
          final wildcard = deal
              .options(traceDepth: 2)
              .where(
                (move) =>
                    move.kind == ElementMove.trace &&
                    deal.board[move.path.last] == ElementTile.wild,
              )
              .firstOrNull;
          if (wildcard != null) {
            examples[HelpMechanic.elementMagician]!.add(
              _HelpMove(deal, wildcard),
            );
          }
        }
      }
    }
    for (final puzzle in catalog.puzzles.where(
      (p) =>
          p.elements.suggestions.isNotEmpty &&
          (lessons.contains(p) ||
              missing.contains(HelpMechanic.arcanaReserve) ||
              missing.contains(HelpMechanic.elementSlide) ||
              missing.contains(HelpMechanic.elementStamped)),
    )) {
      ElementDeal exampleDeal() {
        final example = ElementDeal(puzzle);
        if (debuts[HelpMechanic.elementScroll] == puzzle) {
          example.board[example.size.parseCell('C4')] = ElementTile.blank;
        }
        return example;
      }

      final deal = exampleDeal();
      for (final path in deal.level.suggestions) {
        final stroke = deal.inspect(path);
        if (stroke == null) break;
        final move = _HelpMove(deal, stroke);
        if (debuts[HelpMechanic.elementScroll] == puzzle) {
          final lesson = examples.putIfAbsent(
            HelpMechanic.elementScroll,
            () => [],
          );
          move.beforeMarks = lesson.lastOrNull?.afterMarks ?? exampleDeal();
          final after = exampleDeal();
          for (final step in deal.level.suggestions.take(deal.moves)) {
            after.play(step);
          }
          move.afterMarks = after;
          lesson.add(move);
        }
        for (final topic in const [
          HelpMechanic.elementMirror,
          HelpMechanic.elementCogwheel,
        ]) {
          if (debuts[topic] == puzzle) {
            examples.putIfAbsent(topic, () => []).add(move);
          }
        }
        if (deal.level.triangles.isNotEmpty) {
          examples.putIfAbsent(HelpMechanic.elementSlide, () => [move]);
        } else if (move.before[path.last].stamped) {
          examples.putIfAbsent(HelpMechanic.elementStamped, () => [move]);
        } else if (stroke.cascades) {
          examples.putIfAbsent(HelpMechanic.arcanaReserve, () => [move]);
        }
      }
    }
    for (final (topic, rank) in [
      (HelpMechanic.elementSeven, 7),
      (HelpMechanic.elementEight, 8),
    ]) {
      final puzzle = debuts[topic];
      if (puzzle == null) continue;
      final deal = ElementDeal(puzzle);
      for (final (i, tile) in deal.board.indexed) {
        if (tile.popess) deal.board[i] = ElementTile.stampedSword;
      }
      final cell = deal.board.indexWhere((tile) => tile.rank == rank);
      if (cell >= 0) {
        examples[topic] = [
          _HelpMove(deal, deal.inspect([cell])!),
        ];
      }
    }
    for (final topic in [
      HelpMechanic.elementShutter,
      HelpMechanic.elementFlower,
      HelpMechanic.elementGilding,
      HelpMechanic.elementCanal,
      HelpMechanic.elementShield,
      HelpMechanic.elementMirror,
      HelpMechanic.elementCogwheel,
    ]) {
      if (!debuts.containsKey(topic)) continue;
      for (final puzzle in catalog.puzzles) {
        if (!HelpMechanic.completedElements(puzzle).contains(topic)) continue;
        final deal = ElementDeal(puzzle);
        final candidates = [
          if (topic == HelpMechanic.elementGilding &&
              deal.level.suggestions.isNotEmpty)
            ?deal.suggestedStroke,
          if (deal.lesson case final path?) ?deal.inspect(path),
          ...deal.options(traceDepth: 5),
        ];
        for (final action in candidates) {
          final result = ElementDeal(puzzle);
          if (!result.play(action.path)) continue;
          final applies = switch (topic) {
            HelpMechanic.elementShutter => result.openShutters.isNotEmpty,
            HelpMechanic.elementFlower =>
              result.flowers.length + result.pendingUnits(ElementTile.flower) <
                  deal.flowers.length + deal.pendingUnits(ElementTile.flower),
            HelpMechanic.elementGilding =>
              result.gilded.length > deal.gilded.length,
            HelpMechanic.elementCanal => result.canalGates.any(
              (cell) => !deal.canalGates.contains(cell),
            ),
            HelpMechanic.elementShield =>
              (result.progress[ElementTile.shield] ?? 0) > 0,
            HelpMechanic.elementMirror =>
              (result.progress[ElementTile.mirror] ?? 0) > 0,
            HelpMechanic.elementCogwheel =>
              (result.progress[ElementTile.cogwheel] ?? 0) > 0,
            _ => false,
          };
          if (!applies) continue;
          final example = _HelpMove(ElementDeal(puzzle), action);
          if (deal.level.hasMarks) {
            example.beforeMarks = deal;
            example.afterMarks = result;
          }
          examples[topic] = [example];
          break;
        }
        if (examples.containsKey(topic)) break;
      }
    }
    for (final topic in missing) {
      cached[topic] = examples[topic] ?? const [];
    }
    return cached;
  }

  late final window = _window();
  math.Rectangle<int> _window() {
    final grid = puzzle.size;
    if (beforeMarks != null ||
        stroke.kind == ElementMove.revolution ||
        puzzle.scene.isWheel ||
        stroke.kind == ElementMove.renew ||
        {
          LessonHint.mercury,
          LessonHint.copper,
          LessonHint.press,
        }.contains(puzzle.elements.tuning.hint)) {
      return math.Rectangle(0, 0, grid.columns, grid.rows);
    }
    final cells = {
      ...beforeFacing.keys,
      ...ink.stains,
      ...stroke.path,
      ...stroke.cells,
      for (final wave in stroke.resolutions) ...{
        ?wave.origin,
        ...wave.footprint,
        ...wave.pulse,
        ...wave.absorbed.keys,
      },
    };
    final xs = cells.map(grid.columnOf), ys = cells.map(grid.rowOf);
    final left = math.max(0, xs.reduce(math.min) - 1),
        top = math.max(0, ys.reduce(math.min) - 1);
    final right = math.min(grid.columns, xs.reduce(math.max) + 2),
        bottom = math.min(grid.rows, ys.reduce(math.max) + 2);
    return math.Rectangle(left, top, right - left, bottom - top);
  }
}

class _ElementDemo extends StatelessWidget {
  const _ElementDemo(this.move, this.artwork, this.visible);
  final Set<HelpMechanic> visible;
  final _HelpMove move;
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final time = LessonMotion.of(context);
    final shownPuzzle = time >= .85 ? move.afterPuzzle : move.puzzle;
    final grid = shownPuzzle.size;
    final window = move.window;
    final action = move.stroke;
    final waves = visible.contains(HelpMechanic.elementCascade)
        ? action.resolutions
        : action.resolutions.take(1).toList();
    final gesture = ((time - .07) / .37).clamp(0.0, 1.0);
    final effects = ((time - .46) / .39).clamp(0.0, 1.0);
    final beat = effects * math.max(1, waves.length);
    final index = waves.isEmpty ? 0 : math.min(beat.floor(), waves.length - 1);
    final wave = waves.isEmpty ? null : waves[index];
    final progress = (beat - index).clamp(0.0, 1.0);
    final refill = wave?.refillBefore;
    final fall = refill == null ? 1.0 : (progress / .45).clamp(0.0, 1.0);
    final phase = refill == null
        ? progress
        : ((progress - .45) / .55).clamp(0.0, 1.0);
    final landed = time >= .85;
    final substitutions = <ElementTile, ElementTile>{};
    if (action.kind == ElementMove.spark) {
      final originals = action.path.map((i) => move.before[i].base).toSet();
      final available = ElementTile.values
          .where(
            (tile) =>
                tile.traceableElement &&
                tile == tile.base &&
                !originals.contains(tile) &&
                visible.contains(HelpMechanic.forPiece(tile)),
          )
          .iterator;
      for (final tile in originals) {
        if (!visible.contains(HelpMechanic.forPiece(tile)) &&
            available.moveNext()) {
          substitutions[tile] = available.current;
        }
      }
    }
    ElementTile shown(ElementTile tile) {
      final topic = HelpMechanic.illustration(tile);
      if (topic == null || visible.contains(topic)) return tile;
      return substitutions[tile.base] ?? tile.cardSuit ?? ElementTile.water;
    }

    final board = (landed ? move.after : refill?.board ?? move.before)
        .map(shown)
        .toList();
    if (!landed &&
        wave != null &&
        wave.spellPaths.isNotEmpty &&
        (phase >= .55 || MediaQuery.disableAnimationsOf(context))) {
      for (final entry in wave.absorbed.entries) {
        board[entry.key] = shown(entry.value);
      }
    }
    final marks = landed ? move.afterMarks : move.beforeMarks;
    final flowers = visible.contains(HelpMechanic.elementFlower)
        ? marks?.flowers ?? const <int>{}
        : const <int>{};
    final scrolls = visible.contains(HelpMechanic.elementScroll)
        ? marks?.scrolls ?? const <int>{}
        : const <int>{};
    final shutters = visible.contains(HelpMechanic.elementShutter)
        ? marks?.shutters ?? const <int>{}
        : const <int>{};
    final vines = !visible.contains(HelpMechanic.elementVine)
        ? const <int>{}
        : landed
        ? move.afterVines
        : refill?.vines ?? move.beforeVines;
    final presses = !visible.contains(HelpMechanic.elementPress)
        ? const <int>{}
        : landed
        ? move.afterPresses
        : refill?.presses ?? move.beforePresses;
    final studs = landed ? move.afterStuds : move.beforeStuds;
    final wallStrength = landed
        ? move.afterStrength
        : refill?.wallStrength ?? move.beforeStrength;
    final clear = wave?.disappearing ?? action.cells;
    final targets = wave == null
        ? action.cells
        : {...wave.footprint, ...wave.absorbed.keys, ...wave.pulse};
    final origin = wave?.echoOrigin ?? wave?.origin;
    final path = action.path;
    final band = !landed && index == 0 && action.kind == ElementMove.elastic;
    ElementTile tileAt(int cell, int drawn) {
      if (landed) return board[cell];
      if (action.kind == ElementMove.attract && index == 0 && phase > 0) {
        if (cell == action.attractionHeart) return board[action.attractedCard];
        if (cell == action.attractedCard) return ElementTile.water;
      }
      if (wave?.absorbed[cell] case final tile? when phase >= .5) return tile;
      if (action.kind == ElementMove.grow &&
          time >= .12 &&
          action.cells.contains(cell)) {
        return board[cell].grown ?? board[cell];
      }
      if (move.wildcardShapes[cell] case final shape?
          when path.take(drawn).contains(cell)) {
        return shape;
      }
      return board[cell];
    }

    final scale = MediaQuery.textScalerOf(context).scale(1);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pitch = math.min(
            50.0,
            math.min(
              constraints.maxWidth / window.width,
              (scale > 1.5 ? 150.0 : 190.0) / window.height,
            ),
          );
          Offset at(int i) => Offset(
            (grid.columnOf(i) - window.left + .5) * pitch,
            (grid.rowOf(i) - window.top + .5) * pitch,
          );
          final route = path.map(at).toList();
          final travelled = gesture * (route.length - 1);
          final last = travelled.floor();
          final tip = Offset.lerp(
            route[last],
            route[math.min(last + 1, route.length - 1)],
            travelled - last,
          )!;
          final lines = [...route.take(last + 1), tip];
          final settle = ((time - .85) / .14).clamp(0.0, 1.0);
          final boardView = Center(
            child: ClipRect(
              child: Container(
                width: window.width * pitch,
                height: window.height * pitch,
                color: const Color(0xFFFFFFFF),
                foregroundDecoration: BoxDecoration(
                  border: Border.all(color: mutedInk, width: 1.3),
                ),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    if (visible.contains(HelpMechanic.elementWater) &&
                        (shownPuzzle.elements.triangles.isEmpty ||
                            visible.contains(HelpMechanic.elementSlide)))
                      Positioned(
                        left: -window.left * pitch,
                        top: -window.top * pitch,
                        width: grid.columns * pitch,
                        height: grid.rows * pitch,
                        child: CustomPaint(
                          painter: BoardFootprintPainter(
                            puzzle: shownPuzzle,
                            devicePixelRatio: MediaQuery.devicePixelRatioOf(
                              context,
                            ),
                          ),
                        ),
                      ),
                    if (marks != null &&
                        visible.contains(HelpMechanic.elementGilding) &&
                        marks.level.gilding)
                      Positioned.fill(
                        child: _Gilding(
                          marks,
                          pitch,
                          firing: !landed && effects > 0 ? action : null,
                          wave: index,
                          falling: fall < 1,
                          motion: AlwaysStoppedAnimation(phase),
                        ),
                      ),
                    if (marks != null &&
                        visible.contains(HelpMechanic.elementCanal) &&
                        marks.level.canals.isNotEmpty)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CanalBed(
                            marks,
                            pitch,
                            landed
                                ? marks.filledCanalCells.difference(
                                    move.beforeMarks!.filledCanalCells,
                                  )
                                : const {},
                            settle,
                          ),
                        ),
                      ),
                    for (var y = window.top; y < window.bottom; y++)
                      for (var x = window.left; x < window.right; x++)
                        if (grid.cellAt(x, y) case final i?
                            when !(band &&
                                phase > 0 &&
                                (i == path.first || i == path.last)))
                          Positioned(
                            left: (x - window.left) * pitch,
                            top: (y - window.top) * pitch,
                            width: pitch,
                            height: pitch,
                            child: DecoratedBox(
                              position: board[i] == ElementTile.stone
                                  ? DecorationPosition.foreground
                                  : DecorationPosition.background,
                              decoration: BoxDecoration(
                                color:
                                    !landed && phase > 0 && targets.contains(i)
                                    ? traceCopper.withValues(
                                        alpha: .24 * (1 - phase),
                                      )
                                    : Colors.transparent,
                              ),
                              child: fallingPiece(
                                shownPuzzle.elements,
                                i,
                                pitch,
                                -BoardMotion.refillOffset(
                                  (landed ? move.falls[i] : refill?.falls[i]) ??
                                      0,
                                  landed ? settle : fall,
                                ),
                                Opacity(
                                  opacity:
                                      marks != null &&
                                          (flowers.contains(i) ||
                                              scrolls.contains(i) &&
                                                  !marks.halfOpenScrolls
                                                      .contains(i) ||
                                              shutters.contains(i) &&
                                                  !marks.openShutters.contains(
                                                    i,
                                                  ))
                                      ? 0
                                      : scrolls.contains(i) ||
                                            shutters.contains(i) &&
                                                marks!.openShutters.contains(
                                                  i,
                                                ) ||
                                            vines.contains(i)
                                      ? _coveredOpacity
                                      : board[i] != ElementTile.stone &&
                                            !landed &&
                                            clear.contains(i)
                                      ? 1 - phase
                                      : 1,
                                  child: board[i] == ElementTile.bell
                                      ? BoardStyle.scaleIcon(
                                          _BellFace(
                                            (landed
                                                    ? move.bellMarks[i]
                                                    : (refill?.bellMarks ??
                                                          move.beforeBells)[i]) ??
                                                0,
                                            hits: wave?.bellHits(i) ?? 0,
                                            strike:
                                                !landed &&
                                                    wave != null &&
                                                    wave.echoes.containsKey(i)
                                                ? AlwaysStoppedAnimation(phase)
                                                : null,
                                          ),
                                        )
                                      : board[i] == ElementTile.stone
                                      ? _wallFace(
                                          painter: _StoneWall.at(
                                            artwork,
                                            board,
                                            i,
                                            grid.columns,
                                            strength: studs[i]!,
                                            remaining: wallStrength[i]!,
                                            action: landed ? null : action,
                                            wave: index,
                                            phase: phase,
                                          ),
                                        )
                                      : board[i].isIron
                                      ? _ironSection(
                                          context,
                                          artwork,
                                          board,
                                          i,
                                          grid,
                                        )
                                      : CustomPaint(
                                          foregroundPainter: presses.contains(i)
                                              ? const _PressJaws()
                                              : null,
                                          child: _PieceInset(
                                            pitch: pitch,
                                            canal: false,
                                            underScroll: scrolls.contains(i),
                                            child: ElementGlyph(
                                              shown(tileAt(i, last + 1)),
                                              artwork,
                                              facing:
                                                  (landed
                                                      ? move.afterFacing
                                                      : move.beforeFacing)[i] ??
                                                  0,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                    if (marks != null)
                      Positioned.fill(
                        child: _BoardMarks(
                          marks,
                          pitch,
                          landed ||
                                  !visible.contains(HelpMechanic.elementFlower)
                              ? const {}
                              : wave?.seedFlights ?? const {},
                          flowers,
                          shutters: shutters,
                          scrolls: scrolls,
                          inscriptions: marks.inscriptions,
                          halfOpenScrolls: marks.halfOpenScrolls,
                          release: landed
                              ? null
                              : AlwaysStoppedAnimation(phase),
                          hits: wave?.vineHits ?? const {},
                        ),
                      ),
                    if (vines.isNotEmpty)
                      Positioned.fill(
                        child: ConnectedLayer(
                          artwork,
                          grid,
                          vines,
                          pitch,
                          growing: landed
                              ? vines.difference(move.beforeVines)
                              : const {},
                        ),
                      ),
                    if (visible.contains(HelpMechanic.elementInk) &&
                        move.ink.stains.isNotEmpty)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: InkPoolPainter(
                            landed ? move.afterInk : move.ink,
                            pitch,
                            texture: artwork.image(Art.ink),
                            previous: landed ? move.ink : null,
                            motion: AlwaysStoppedAnimation(landed ? settle : 1),
                            origin: Offset(
                              -window.left * pitch,
                              -window.top * pitch,
                            ),
                          ),
                        ),
                      ),
                    if (!landed &&
                        phase > 0 &&
                        index == 0 &&
                        action.kind == ElementMove.whirlwind)
                      Positioned.fill(
                        child: _Whirlwind(
                          at(path.first),
                          pitch,
                          AlwaysStoppedAnimation(phase),
                        ),
                      ),
                    if (band && travelled > 0)
                      Positioned.fill(
                        child: phase > 0
                            ? _ElasticSnap(
                                route,
                                pitch,
                                AlwaysStoppedAnimation(phase),
                                artwork,
                              )
                            : CustomPaint(
                                painter: _ElasticRoute(
                                  route,
                                  pitch,
                                  length: travelled,
                                ),
                              ),
                      ),
                    if (!landed &&
                        phase > 0 &&
                        wave != null &&
                        visible.contains(HelpMechanic.elementZinc) &&
                        wave.zincArcs.isNotEmpty)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ZincArcs(
                            [
                              for (final arc in wave.zincArcs)
                                (at(arc.first), at(arc.last)),
                            ],
                            pitch,
                            AlwaysStoppedAnimation(phase),
                          ),
                        ),
                      ),
                    if (!landed)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _HelpGesture(
                            band ? const [] : lines,
                            {
                              ...path,
                              ...action.cells,
                              ...targets,
                            }.map(at).toList(),
                            tip,
                            time < (band ? .46 : .54),
                            [
                              if (phase > 0 &&
                                  wave != null &&
                                  visible.contains(HelpMechanic.elementScroll))
                                for (final (_, ray) in wave.spellPaths)
                                  for (var n = 1; n < ray.length; n++)
                                    (at(ray[n - 1]), at(ray[n])),
                              if (phase > 0 &&
                                  origin != null &&
                                  action.kind != ElementMove.whirlwind)
                                for (final i in targets) (at(origin), at(i)),
                            ],
                            action.kind == ElementMove.spark && index == 0
                                ? targets.map(at)
                                : const <Offset>[],
                            wave != null && wave.spellPaths.isNotEmpty
                                ? _spellCast.transform(phase)
                                : phase,
                            pitch,
                            artwork,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
          return action.kind == ElementMove.revolution && !landed
              ? _turnBoard(boardView, grid, path, effects)
              : boardView;
        },
      ),
    );
  }
}

class _HelpGesture extends CustomPainter {
  _HelpGesture(
    this.line,
    this.occupied,
    this.tip,
    this.tracing,
    this.rays,
    this.flames,
    this.phase,
    this.pitch,
    this.artwork,
  );
  final List<Offset> line, occupied;
  final List<(Offset, Offset)> rays;
  final Iterable<Offset> flames;
  final Offset tip;
  final bool tracing;
  final double phase, pitch;
  final Artwork artwork;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pitch * .065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = traceCopper;
    if (tracing) {
      if (line.isNotEmpty) {
        canvas.drawPath(Path()..addPolygon(line, false), brush);
        canvas.drawCircle(tip, pitch * .25, brush);
      }
      _paintGuideHand(canvas, size, artwork, tip, pitch, occupied);
    }
    if (!tracing) {
      if (flames.isNotEmpty) {
        _paintMixedFire(canvas, flames, pitch, phase);
        return;
      }
      brush.color = traceCopper.withValues(alpha: .8 * (1 - phase));
      for (final (from, to) in rays) {
        canvas.drawLine(
          from,
          Offset.lerp(from, to, (phase * 2).clamp(0.0, 1.0))!,
          brush,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HelpGesture old) => true;
}

class _ReserveCascadeDemo extends StatelessWidget {
  const _ReserveCascadeDemo(this.move, this.artwork, this.visible);
  final Set<HelpMechanic> visible;
  final _HelpMove move;
  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final time = LessonMotion.of(context);
    const charge = ArcanaReserve.threeWaveGain / 100;
    final gain = MediaQuery.disableAnimationsOf(context)
        ? 1.0
        : ((time - .60) / .23).clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 18,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 116),
              child: _ElementDemo(move, artwork, visible),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              SizedBox(
                height: 32,
                child: FittedBox(child: _ReserveGauge(1 - charge * (1 - gain))),
              ),
              const PaintedIcon(TrailArt.down, size: 18),
              Opacity(
                opacity: gain,
                child: SizedBox.square(
                  dimension: 34,
                  child: ElementGlyph(ElementTile.fool, artwork),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReservePlacementDemo extends StatelessWidget {
  const _ReservePlacementDemo(this.artwork, {this.card = ElementTile.fool});
  final Artwork artwork;
  final ElementTile card;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final time = LessonMotion.of(context);
    final open = still || (time >= .22 && time < .82);
    final placed = !still && time >= .82;
    const bounds = Rect.fromLTWH(0, 0, 308, 308);
    const gauge = Rect.fromLTWH(130, 4, 48, 48);
    final pip = Rect.fromCenter(center: bounds.center, width: 48, height: 48);
    final layout = ArcanaWheelLayout(bounds, gauge);
    final awarded = _displayCard(card);
    final target = layout.centers[awarded]!;
    final tip = open ? target : gauge.center;
    return ExcludeSemantics(
      child: SizedBox(
        height: 196,
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox.fromSize(
            size: bounds.size,
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: pip,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: paleGold,
                      border: Border.all(color: BoardStyle.gridInk),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ElementGlyph(
                        placed ? card : ElementTile.cup,
                        artwork,
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: gauge,
                  child: const Center(child: _ReserveGauge(0)),
                ),
                if (open) ...[
                  Positioned.fill(
                    child: CustomPaint(painter: _WheelBackdrop(layout, 1)),
                  ),
                  for (final entry in layout.centers.entries)
                    Positioned.fromRect(
                      rect: Rect.fromCenter(
                        center: entry.value,
                        width: layout.target,
                        height: layout.target,
                      ),
                      child: entry.key != awarded
                          ? const Center(
                              child: Icon(
                                Icons.lock_outline,
                                color: mutedInk,
                                size: 16,
                              ),
                            )
                          : _WheelSymbol(
                              card: entry.key,
                              count: entry.key == awarded ? 1 : null,
                              selected: entry.key == awarded,
                            ),
                    ),
                ],
                if (!placed)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _HelpGesture(
                        [tip],
                        [tip],
                        tip,
                        true,
                        const [],
                        const [],
                        0,
                        pip.width,
                        artwork,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ElementStages extends StatelessWidget {
  const _ElementStages(this.artwork, this.stages);
  final Artwork artwork;
  final List<ElementTile> stages;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return _StageList([
      for (final tile in stages)
        (
          ElementGlyph(tile, artwork),
          elementName(s, tile, DeckTradition.of(context)),
        ),
    ]);
  }
}

class _StageList extends StatelessWidget {
  const _StageList(this.entries);
  final List<(Widget, String)> entries;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 4,
    children: [
      for (final (icon, label) in entries)
        Row(
          spacing: 12,
          children: [
            SizedBox.square(
              dimension: 40,
              child: ExcludeSemantics(child: icon),
            ),
            Expanded(child: Text(label, textAlign: TextAlign.start)),
          ],
        ),
    ],
  );
}
