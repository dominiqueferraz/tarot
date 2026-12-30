part of 'element_page.dart';

extension _BoardDrawing on _ElementPageState {
  Widget _firingGlyph(
    int cell,
    double pitch,
    ElementStroke action,
    int? queued,
  ) {
    final resolution = action.resolutions[_wave];
    if (_wave == 0 && (_arrived?.contains(cell) ?? false)) {
      return const SizedBox.shrink();
    }
    if (_wave == 0 &&
        action.kind == ElementMove.attract &&
        action.path.contains(cell)) {
      return const SizedBox.shrink();
    }
    final refill = resolution.refillBefore;
    final tile =
        _wave == 0 &&
            action.kind == ElementMove.crackFire &&
            cell == action.path.last
        ? deal.board[action.path.first].filledCard(action.path.length - 1)
        : (refill?.board ?? deal.board)[cell];
    final phase = evaporation;
    final armed = refill?.armed.indexOf(cell) ?? -1;
    final firingNow = !_falling && resolution.origin == cell;
    Widget glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (action.cascades &&
        (armed >= 0 || queued != null || firingNow && tile.numbered)) {
      final initial = armed == 0 || firingNow
          ? 1.0
          : armed > 0
          ? .42
          : 0.0;
      final end = _falling
          ? initial
          : queued == 0
          ? 1.0
          : queued != null
          ? .42
          : 0.0;
      glyph = CustomPaint(
        key: ValueKey('charged-card-${deal.size.cellLabel(cell)}'),
        foregroundPainter: _CardCharge(phase, initial, end, firingNow),
        child: glyph,
      );
    }
    if (_falling) {
      final drop = refill!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(drop, phase.value / .85),
          child,
          key: armed >= 0
              ? ValueKey('armed-fall-${deal.size.cellLabel(cell)}')
              : null,
        ),
      );
    }
    if (_wave == action.resolutions.length - 1 &&
        action.burnouts.contains(cell)) {
      return AnimatedBuilder(
        key: ValueKey('sulfur-flame-${deal.size.cellLabel(cell)}'),
        animation: phase,
        builder: (_, _) => CustomPaint(painter: _SulfurFlame(phase.value)),
      );
    }
    if (_wave == 0 &&
        (action.kind == ElementMove.whirlwind && cell == action.path.first ||
            action.kind == ElementMove.elastic &&
                (cell == action.path.first || cell == action.path.last))) {
      return const SizedBox.shrink();
    }
    if (action.kind == ElementMove.make && _wave == 0 && !tile.isPhosphorus) {
      return glyph;
    }
    final doubleHit = resolution.seedFlights.values.any(
      (v) => v.where((i) => i == cell).length == 2,
    );
    final transformed =
        resolution.absorbed[cell] ??
        (action.kind != ElementMove.renew && resolution.targets.contains(cell)
            ? doubleHit
                  ? tile.nextPhosphorus?.nextPhosphorus
                  : tile.nextPhosphorus
            : null) ??
        (action.kind == ElementMove.grow && action.cells.contains(cell)
            ? tile.grown
            : null);
    if (transformed != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(opacity: ReverseAnimation(phase), child: glyph),
          FadeTransition(
            opacity: phase,
            child: ElementGlyph(transformed, widget.artwork),
          ),
        ],
      );
    }
    if (_wave == 0 &&
        action.kind == ElementMove.transmute &&
        resolution.targets.contains(cell) &&
        cell != action.path.first) {
      return AnimatedBuilder(
        animation: phase,
        child: ElementGlyph(ElementTile.wild, widget.artwork),
        builder: (_, ball) => Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: 1 - phase.value, child: glyph),
            FractionalTranslation(
              translation: Offset(
                0,
                -1.3 * (1 - Curves.easeOut.transform(phase.value)),
              ),
              child: Opacity(opacity: phase.value, child: ball),
            ),
          ],
        ),
      );
    }
    if (action.kind == ElementMove.renew &&
        cell != action.path.first &&
        resolution.targets.contains(cell)) {
      return FadeTransition(opacity: ReverseAnimation(phase), child: glyph);
    }
    if (tile.grain && resolution.targets.contains(cell)) {
      return _saltHit(
        cell,
        tile,
        phase,
        hits: doubleHit ? 2 : 1,
        removed: resolution.disappearing.contains(cell),
      );
    }
    if (!resolution.disappearing.contains(cell)) return glyph;
    final card = tile.numbered || tile.trump || tile == ElementTile.antimony;
    final dissolve = phase.drive(
      CurveTween(curve: Interval(card ? .26 : .36, .96)),
    );
    return FadeTransition(
      key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
      opacity: ReverseAnimation(dissolve),
      child: AnimatedBuilder(
        animation: phase,
        child: glyph,
        builder: (context, child) {
          final t = phase.value, fade = dissolve.value;
          final lift = math.sin(math.pi * const Interval(0, .56).transform(t));
          final scale = 1 + (card ? .20 : .14) * lift - fade * .42;
          return FractionalTranslation(
            translation: Offset(0, -.07 * lift - fade * (card ? .38 : .24)),
            child: Transform.rotate(
              angle: card ? -.22 * fade : 0,
              child: Transform.scale(scale: scale, child: child),
            ),
          );
        },
      ),
    );
  }

  Widget _saltHit(
    int cell,
    ElementTile tile,
    Animation<double> phase, {
    required int hits,
    required bool removed,
  }) {
    final dissolve = phase.drive(CurveTween(curve: const Interval(.18, .92)));
    return CustomPaint(
      key: ValueKey('salt-vapour-${deal.size.cellLabel(cell)}'),
      foregroundPainter: _SaltVapour(dissolve, cell),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!removed)
            FadeTransition(
              opacity: dissolve,
              child: _SaltGlyph(tile.hits - hits),
            ),
          FadeTransition(
            key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
            opacity: ReverseAnimation(dissolve),
            child: ElementGlyph(tile, widget.artwork),
          ),
        ],
      ),
    );
  }

  double get _normalFallEnd => deal.formedAt == null
      ? 1.0
      : _fallDuration(deal.fallRows).inMilliseconds /
            _ElementPageState.formationFall.inMilliseconds;

  Widget _settlingGlyph(int cell, double pitch, ElementTile tile) {
    final glyph = ElementGlyph(
      tile,
      widget.artwork,
      facing: deal.facing[cell] ?? 0,
    );
    if (_turned.contains(cell) && !MediaQuery.disableAnimationsOf(context)) {
      return TweenAnimationBuilder<double>(
        key: ValueKey(('quarter-turn', deal.moves, cell)),
        duration: GameMotion.durationOf(context, BoardMotion.coverDuration),
        tween: Tween(begin: -math.pi / 2, end: 0),
        curve: Curves.easeOutCubic,
        child: glyph,
        builder: (_, angle, child) =>
            Transform.rotate(angle: angle, child: child),
      );
    }
    if (settlingBeforeSpread) {
      final rows = spreading!.falls[cell] ?? 0;
      return AnimatedBuilder(
        animation: evaporation,
        child: glyph,
        builder: (_, child) => fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(rows, evaporation.value),
          child,
        ),
      );
    }
    if (settling && shuffled) {
      return FadeTransition(opacity: evaporation, child: glyph);
    }
    final formed = deal.formedAt == cell;
    final distance = deal.fallRows[cell] ?? 0;
    if (!settling || (!formed && distance == 0)) return glyph;
    return AnimatedBuilder(
      animation: evaporation,
      child: glyph,
      builder: (context, child) {
        final t = 1 - evaporation.value;
        return fallingPiece(
          deal.level,
          cell,
          pitch,
          -BoardMotion.refillOffset(
            distance,
            formed
                ? const Interval(.22, .88).transform(evaporation.value)
                : evaporation.value / _normalFallEnd,
          ),
          formed
              ? Transform.rotate(
                  angle: -.16 * t,
                  child: Transform.scale(
                    scale:
                        1 -
                        .28 * t +
                        .15 * math.sin(math.pi * evaporation.value),
                    child: child,
                  ),
                )
              : child,
        );
      },
    );
  }

  Widget _bellCell(int cell, int marks) {
    final face = BoardStyle.scaleIcon(
      _BellFace(
        marks,
        active: !resolving,
        strike: _rings.containsKey(cell) ? evaporation : null,
      ),
    );
    if (!_rings.containsKey(cell) || marks != 1) return face;
    return FadeTransition(
      key: ValueKey('evaporate-${deal.size.cellLabel(cell)}'),
      opacity: ReverseAnimation(
        evaporation.drive(CurveTween(curve: const Interval(.36, .96))),
      ),
      child: face,
    );
  }

  Widget _ironCell(int cell, List<ElementTile> tiles) {
    final label = deal.size.cellLabel(cell);
    Widget section(double bend, [int lostLinks = 0, double remaining = 0]) =>
        _ironSection(
          context,
          widget.artwork,
          tiles,
          cell,
          deal.size,
          key: ValueKey('iron-barrier-$label'),
          bend: bend,
          lostLinks: lostLinks,
          remaining: remaining,
        );
    final wave = firing?.resolutions[_wave];
    if (_falling || wave == null) return section(0);
    final hit = wave.targets.contains(cell);
    final breaks = wave.disappearing.contains(cell);
    final lostLinks = breaks
        ? 0
        : connectionMask(
            deal.size,
            cell,
            (i) => tiles[i].isIron && wave.disappearing.contains(i),
          );
    if (!hit && lostLinks == 0 && !breaks) return section(0);
    final remaining = ReverseAnimation(
      evaporation.drive(CurveTween(curve: const Interval(.36, .96))),
    );
    final bending = AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) => section(
        hit ? const Interval(.1, .65).transform(evaporation.value) : 0,
        lostLinks,
        remaining.value,
      ),
    );
    if (!breaks) return bending;
    return FadeTransition(
      key: ValueKey('evaporate-$label'),
      opacity: remaining,
      child: bending,
    );
  }

  Widget _wallCell(int cell, List<ElementTile> tiles, int remaining) {
    final action = firing;
    Widget wall(double phase) => _wallFace(
      key: ValueKey('stone-wall-${deal.size.cellLabel(cell)}'),
      painter: _StoneWall.at(
        widget.artwork,
        tiles,
        cell,
        deal.size.columns,
        strength: deal.level.stones[cell]!,
        remaining: remaining,
        action: _falling ? null : action,
        wave: _wave,
        phase: phase,
      ),
    );
    if (action == null ||
        _falling ||
        !action.resolutions[_wave].targets.contains(cell)) {
      return wall(0);
    }
    return AnimatedBuilder(
      animation: evaporation,
      builder: (_, _) => wall(evaporation.value),
    );
  }

  Widget _board(double pitch, AppLocalizations s) {
    final size = deal.size;
    final tiles = spreading?.board ?? currentRefill?.board ?? deal.board;
    final bellMarks = currentRefill?.bellMarks ?? deal.bellMarks;
    final w = pitch * size.columns, h = pitch * size.rows;
    _metrics?.data['cellDp'] = (pitch * 10).round() / 10;
    final tutorial = deal.tutorialStep;
    final guided = !deal.finished && !resolving && path.isEmpty
        ? (tutorial == null ? _suggestion : deal.inspect(tutorial))
        : null;
    final guidedText = guided == null
        ? null
        : _showSuggestions && widget.puzzle.id == ArcanaReserve.debut
        ? (deal.moves == 0 ? s.reserveSetup : s.reserveCascade)
        : hint(s, guided);
    final preview = path.isEmpty ? null : deal.inspect(path);
    final openingHint = guided == null ? _openingHint(s) : null;
    final displayed = guided ?? preview;
    final held = preview != null && deal.followsLesson(preview)
        ? preview
        : null;
    final start = (_running ?? _arrived ?? path).firstOrNull;
    final end = (_running ?? _arrived ?? path).lastOrNull;
    final home = _escaping
        ? deal.homeCell
        : deal.level.harnesses.contains(end)
        ? end
        : deal.destination(start);
    final traceOpacity = <int, Animation<double>>{};
    if (_running case final route? when deal.leadsCompanion(held)) {
      for (final (step, cell) in route.indexed.skip(1)) {
        if (cell == home ||
            deal.isFlight(cell) ||
            deal.animal == Companion.lion && cell != route.last) {
          continue;
        }
        traceOpacity[cell] = _CompanionTrail.traceOpacity(
          evaporation,
          step,
          route.length - 1,
          route.last == home,
          deal.animal!,
        );
      }
    }
    final animalCell = _leavingHome
        ? null
        : _wanderPending
        ? deal.wander!.first
        : _arrived != null
        ? (_arrived!.last == home ? null : _arrived!.last)
        : start != null && deal.isAnimal(start)
        ? start
        : deal.animalCell;
    final falls = _falling
        ? currentRefill?.falls
        : settlingBeforeSpread
        ? spreading?.falls
        : settling && !shuffled
        ? deal.fallRows
        : null;
    bool refillCrosses(int cell) {
      if (falls == null) return false;
      final row = size.rowOf(cell);
      return falls.entries.any((fall) {
        final end = size.rowOf(fall.key);
        return size.columnOf(fall.key) == size.columnOf(cell) &&
            end > row &&
            end - fall.value < row;
      });
    }

    final jumping = !resolving && _tracingLion;
    final landings = jumping ? deal.lionLandings : const <int>{};
    final tracingBand = !resolving && _tracingBand;
    final canEnter = jumping
        ? landings.contains(home)
        : deal.canEnterHome(path);
    bool canVisit(int cell) {
      if (resolving || deal.finished) return false;
      if (jumping) return cell == path.first || landings.contains(cell);
      if (tracingBand) {
        return cell == path.last ||
            path.length > 1 && path[path.length - 2] == cell ||
            deal.canExtendElastic([...path, cell]);
      }
      if (deal.covered(cell) ||
          tiles[cell] == ElementTile.bell ||
          tiles[cell].isIron) {
        return path.isNotEmpty && path.last == cell ||
            path.length >= 2 && deal.inspect([...path, cell]) != null;
      }
      if (path.isNotEmpty && deal.fenced(path.last, cell)) return false;
      return (deal.isFlight(cell) &&
              path.isNotEmpty &&
              deal.isAnimal(path.first)) ||
          (tiles[cell] != ElementTile.water ||
                  deal.isAnimal(cell) ||
                  canEnter && deal.isDestination(path.first, cell) ||
                  deal.level.harnesses.contains(cell) &&
                      path.isNotEmpty &&
                      deal.isAnimal(path.first) &&
                      deal.canExtendEscort([...path, cell])) &&
              tiles[cell] != ElementTile.stone &&
              !tiles[cell].directional;
    }

    final areaPreview =
        path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? {path.first}
        : held?.kind == ElementMove.renew
        ? held!.resolutions.first.disappearing.difference(held.burnouts)
        : held?.firstImpact ??
              (guided != null &&
                      guided.hasAreaEffect &&
                      deal.followsLesson(guided)
                  ? guided.firstImpact
                  : const <int>{});
    final saltSteps = <int, int>{};
    if (!resolving &&
        held?.kind == ElementMove.trace &&
        (tiles[path.first].grain || tiles[path.first].pip)) {
      for (final (step, cell) in path.indexed) {
        if (tiles[cell].grain) saltSteps[cell] = step;
      }
    }
    final orderedCards = displayed?.kind == ElementMove.order
        ? [
            for (final (i, tile) in tiles.indexed)
              if (tile.numbered) i,
          ]
        : const <int>[];
    final laterWaves = <int, List<int>>{};
    final firingWaves = <int, List<int>>{};
    if (held != null) {
      for (final (index, wave) in held.resolutions.indexed.skip(1)) {
        for (final i in {
          ...held.waveImpact(index),
          ?wave.origin,
          ?wave.echoOrigin,
        }) {
          (laterWaves[i] ??= []).add(index + 1);
        }
        if ((wave.echoOrigin ?? wave.origin) case final cell?) {
          (firingWaves[cell] ??= []).add(index + 1);
        }
      }
    }
    final shuffle = held?.kind == ElementMove.renew
        ? {
            for (final i in held!.resolutions.first.targets)
              if (tiles[i] != ElementTile.burning) i,
          }
        : const <int>{};
    final firstHitColor = held == null
        ? const Color(0x45F6CC61)
        : const Color(0x86E8B040);
    final lift =
        held?.hasAreaEffect == true && !MediaQuery.disableAnimationsOf(context);
    final still = _stillStroke;
    final wave = still?.resolutions[_wave];
    final sources = <int>{
      ?wave?.origin,
      ?wave?.echoOrigin,
      ...?wave?.seedFlights.keys,
      if (wave != null)
        for (final arc in wave.zincArcs) arc.first,
      if (still != null && _wave == 0 && wave?.origin == null) still.path.first,
    };
    final highlights = still != null
        ? {
            ...sources,
            ...still.waveImpact(_wave),
            ...wave!.pulse,
            if (_wave == still.resolutions.length - 1) ...still.burnouts,
          }
        : MediaQuery.disableAnimationsOf(context)
        ? _changedCells
        : const <int>{};
    final shot = firing?.resolutions[_wave];
    final origin = shot?.origin;
    final nextRefill = firing != null && _wave + 1 < firing!.resolutions.length
        ? firing!.resolutions[_wave + 1].refillBefore
        : null;
    final queued = <int, int>{
      if (nextRefill != null && !_falling)
        for (final (order, landed) in nextRefill.armed.indexed)
          deal.level.fallSource(landed, nextRefill.falls[landed] ?? 0): order,
    };
    final burst = switch (firing?.kind) {
      _ when shot != null && shot.spellPaths.isNotEmpty => 'scroll-spell-burst',
      _ when shot != null && shot.zincArcs.isNotEmpty => null,
      ElementMove.whirlwind ||
      ElementMove.elastic => _wave == 0 ? null : 'numbered-card-burst',
      ElementMove.trace
          when _wave > 0 &&
              (deal.level.bellCells.isNotEmpty ||
                  deal.level.hasZinc ||
                  deal.level.hasElastic ||
                  deal.animal == Companion.lion) =>
        'numbered-card-burst',
      ElementMove.rectangle ||
      ElementMove.diamond ||
      ElementMove.attract ||
      ElementMove.advance ||
      ElementMove.order ||
      ElementMove.sweep ||
      ElementMove.crackFire ||
      ElementMove.tap => 'numbered-card-burst',
      ElementMove.renew => 'fool-shuffle-burst',
      ElementMove.spark => 'sulfur-sparks',
      ElementMove.transmute => 'magician-drop',
      ElementMove.equalize => 'justice-equalize',
      ElementMove.revolution => null,
      ElementMove.solitude => 'hermit-solitude',
      ElementMove.grow => 'empress-grow',
      ElementMove.trace || ElementMove.make || null => null,
    };
    final watchedSulfur =
        guided != null && deal.puzzle.elements.tuning.hint == LessonHint.sulfur
        ? {
            ...guided.burnouts,
            for (final (cell, tile) in tiles.indexed)
              if (deal.moves == 1 && tile == ElementTile.kindling ||
                  deal.moves == 2 && tile == ElementTile.kindled)
                cell,
          }
        : const <int>{};
    final sideCards = guided?.kind == ElementMove.rectangle
        ? guided!.cells.where((i) => deal.board[i].numbered)
        : const <int>[];
    final effectPlacement = guided == null
        ? null
        : _hintPlacement(
            (guided.kind == ElementMove.tap ||
                    guided.kind == ElementMove.whirlwind ||
                    guided.kind == ElementMove.sweep ||
                    guided.kind == ElementMove.advance ||
                    guided.kind == ElementMove.order ||
                    guided.kind == ElementMove.grow)
                ? [
                    guided.path.first,
                    ...guided.resolutions.first.footprint,
                    ...guided.resolutions.first.targets.where(
                      (i) => deal.board[i].grain,
                    ),
                  ]
                : [
                    ...guided.path,
                    if (guided.kind == ElementMove.trace) ...guided.cells,
                    if (guided.kind == ElementMove.trace) ...deal.facing.keys,
                    if (guided.kind == ElementMove.trace)
                      for (final cell in guided.path.where(
                        (i) => deal.board[i].grain,
                      ))
                        ...size
                            .neighbours(cell)
                            .where((i) => deal.board[i].grain),
                    ...?guided.resolutions.firstOrNull?.absorbed.keys,
                    ...watchedSulfur,
                  ],
            pitch,
            sideCards: sideCards,
          );
    Offset centerOf(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    final guidePlacement = guided == null
        ? null
        : GuideHint.clearPlacement(
            context,
            Size(w, h),
            pitch,
            guidedText!,
            guided.path.map(centerOf),
            effectPlacement!,
            _hintPlacement(guided.path, pitch),
            centerTail: sideCards.isNotEmpty,
          );
    final highlighted =
        !_falling &&
            (shot?.echoOrigin != null ||
                origin != null &&
                    (tiles[origin].numbered ||
                        tiles[origin] == ElementTile.tin ||
                        tiles[origin] == ElementTile.silver ||
                        tiles[origin] == ElementTile.antimony ||
                        tiles[origin].popess ||
                        firing?.kind == ElementMove.attract ||
                        firing?.kind == ElementMove.crackFire))
        ? shot!.footprint
        : !_falling && _wave == 0 && firing?.kind == ElementMove.whirlwind
        ? shot!.targets
        : deal.leadsCompanion(preview) && !jumping
        ? areaPreview.difference(path.toSet())
        : held != null ||
              displayed?.hasAreaEffect == true ||
              path.length == 1 && tiles[path.first] == ElementTile.wheel
        ? areaPreview
        : preview?.cells ?? watchedSulfur;
    final filling =
        displayed?.kind == ElementMove.make ||
        displayed?.kind == ElementMove.crackFire;
    final aimed = filling || displayed?.kind == ElementMove.attract;
    final arrowEnds = aimed
        ? [displayed!.path.last]
        : preview?.kind == ElementMove.trace
        ? deal.cardDestinations(path).toList()
        : const <int>[];
    final fourGuide =
        guided?.kind == ElementMove.make &&
        widget.puzzle.elements.tuning.hint == LessonHint.four;
    final arrowStart = aimed
        ? displayed!.path[displayed.path.length - 2]
        : path.lastOrNull;
    Offset center(int i) =>
        Offset((size.columnOf(i) + .5) * pitch, (size.rowOf(i) + .5) * pitch);
    int wallStrengthAt(int i) =>
        currentRefill?.wallStrength[i] ?? deal.wallStrengthAt(i);
    ElementTile shapeAt(int i) =>
        tiles[i] == ElementTile.wild ? deal.inheritedTile(path, i) : tiles[i];
    final stains = currentRefill?.stains ?? deal.stains;
    final vines = currentRefill?.vines ?? deal.vines;
    final scrolls =
        spreading?.scrolls ?? currentRefill?.scrolls ?? deal.scrolls;
    final inscriptions =
        spreading?.inscriptions ??
        currentRefill?.inscriptions ??
        deal.inscriptions;
    final halfOpenScrolls =
        spreading?.halfOpenScrolls ??
        currentRefill?.halfOpenScrolls ??
        deal.halfOpenScrolls;
    final flowers =
        _resolvingStroke != null && _wave > 0 && deal.flowers.isNotEmpty
        ? deal.flowers.difference({
            for (final wave in _resolvingStroke!.resolutions.take(_wave))
              ...wave.vineHits,
          })
        : deal.flowers;
    Widget behindCover(int i, Widget card) {
      return (flowers.contains(i) ||
              scrolls.contains(i) && !halfOpenScrolls.contains(i) ||
              (deal.shutters.contains(i) && !deal.openShutters.contains(i)))
          ? const SizedBox.shrink()
          : scrolls.contains(i) ||
                vines.contains(i) ||
                deal.openShutters.contains(i)
          ? Opacity(opacity: _coveredOpacity, child: card)
          : card;
    }

    final presses = currentRefill?.presses ?? deal.presses;
    ElementTile? growthAt(int i) =>
        held?.resolutions.firstOrNull?.absorbed[i] == ElementTile.nugget
        ? ElementTile.nugget
        : preview?.kind == ElementMove.equalize
        ? preview!.resolutions.first.absorbed[i]
        : preview?.kind == ElementMove.grow && preview!.cells.contains(i)
        ? tiles[i].grown
        : null;
    final tradition = DeckTradition.of(context);
    String pieceName(int i) {
      if (deal.facing[i] case final side?) {
        return s.labelWithDetail(
          elementName(s, tiles[i], tradition),
          tiles[i] == ElementTile.mirror
              ? [
                  s.mirrorUpperLeft,
                  s.mirrorUpperRight,
                  s.mirrorLowerRight,
                  s.mirrorLowerLeft,
                ][side]
              : [
                  s.openingUp,
                  s.openingRight,
                  s.openingDown,
                  s.openingLeft,
                ][side],
        );
      }
      if (stains.contains(i)) return s.justiceInk;
      if (deal.level.triangles[i] case final direction?) {
        return direction < 0 ? s.elementSlideLeft : s.elementSlideRight;
      }
      if (deal.animal == Companion.foals) {
        if (deal.isAnimal(i)) {
          return i == deal.secondFoal || deal.partnerMoved
              ? s.blackFoal
              : s.whiteFoal;
        }
        if (i == deal.homeCell) return s.chariotCard;
        if (deal.level.harnesses.contains(i)) {
          return deal.harnessed.containsKey(i)
              ? s.labelWithDetail(
                  s.foalsHome,
                  deal.harnessed[i]! ? s.blackFoal : s.whiteFoal,
                )
              : s.foalsHome;
        }
      }
      if (i == deal.homeCell) {
        final words = deal.animal!.words(s);
        return deal.companionHome
            ? s.labelWithDetail(words.home, words.name)
            : deal.isAnimal(i)
            ? words.name
            : words.home;
      }
      if (i == deal.animalCell) return deal.animal!.words(s).name;
      if (growthAt(i) case final promoted?) {
        if (promoted == ElementTile.nugget) {
          return s.labelWithDetail(
            elementName(s, tiles[i], tradition),
            s.justiceNugget,
          );
        }
        final growth = s.labelWithDetail(
          s.orchardGrow,
          elementName(s, promoted),
        );
        return presses.contains(i)
            ? s.labelWithDetail(s.orchardClamped, growth)
            : growth;
      }
      if (presses.contains(i)) {
        if (tiles[i].numbered) {
          return s.labelWithDetail(
            s.orchardClamped,
            elementName(s, tiles[i], tradition),
          );
        }
        return arrowEnds.contains(i)
            ? s.labelWithDetail(s.orchardPress, s.elementDestination)
            : s.orchardPress;
      }
      if (firing case final action?
          when !_falling &&
              _wave == action.resolutions.length - 1 &&
              action.burnouts.contains(i)) {
        return s.elementSulfurFlame;
      }
      if (aimed && arrowEnds.contains(i)) {
        return tiles[i].stamped
            ? s.labelWithDetail(
                elementName(s, tiles[i], tradition),
                s.elementDestination,
              )
            : s.elementDestination;
      }
      if (tiles[i] == ElementTile.bell) {
        return s.bellRemaining(bellMarks[i]! - (_rings.containsKey(i) ? 1 : 0));
      }
      if (tiles[i] == ElementTile.stone) {
        return s.elementStoneRemaining(wallStrengthAt(i));
      }
      final shape = shapeAt(i);
      if (tiles[i] == ElementTile.wild && shape != ElementTile.wild) {
        return s.elementWildShape(elementName(s, shape, tradition));
      }
      return elementName(s, shape, tradition);
    }

    String coveredPieceName(int i) {
      if (stains.contains(i)) return s.justiceInk;
      if (flowers.contains(i)) return s.boardFlower;
      var label = pieceName(i);
      if (deal.shutters.contains(i)) {
        return deal.openShutters.contains(i)
            ? s.labelWithDetail(label, s.openShutter)
            : s.boardShutter;
      }
      if (deal.gilded.contains(i)) {
        label = s.labelWithDetail(label, s.gildedCell);
      }
      if (scrolls.contains(i)) {
        return halfOpenScrolls.contains(i)
            ? s.labelWithDetail(
                label,
                inscriptions[i]?.label(s) ?? s.halfOpenScroll,
              )
            : s.boardScroll;
      }
      if (vines.contains(i)) return s.labelWithDetail(label, s.orchardVineHeld);
      return label;
    }

    String cellName(int i) {
      final label = coveredPieceName(i);
      if (deal.canalGates.contains(i)) {
        return s.labelWithDetail(label, s.canalGate);
      }
      if (deal.hasWater(i)) return s.labelWithDetail(label, s.canalWater);
      return label;
    }

    return _boardInput(
      pitch,
      stains,
      SizedBox(
        width: w,
        height: h,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: BoardFootprintPainter(
                    puzzle: deal.puzzle.oriented(deal.level, deal.masked),
                    devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
                  ),
                ),
              ),
              if (deal.level.gilding)
                Positioned.fill(
                  key: const ValueKey('board-gold'),
                  child: IgnorePointer(
                    child: _Gilding(
                      deal,
                      pitch,
                      newGold: _newGold,
                      firing: deal.finished || deal.legacyGilding
                          ? null
                          : _resolvingStroke,
                      wave: _wave,
                      falling: _falling,
                      motion: evaporation,
                    ),
                  ),
                ),
              if (deal.level.canals.isNotEmpty)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _newWater.isEmpty
                        ? CustomPaint(painter: _CanalBed(deal, pitch))
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(('canal-flow', deal.moves)),
                            tween: Tween(begin: 0, end: 1),
                            duration: GameMotion.durationOf(
                              context,
                              BoardMotion.coverDuration,
                            ),
                            builder: (_, t, _) => CustomPaint(
                              painter: _CanalBed(deal, pitch, _newWater, t),
                            ),
                          ),
                  ),
                ),
              for (var i = 0; i < deal.board.length; i++)
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: Semantics(
                    container:
                        scrolls.contains(i) ||
                        tiles[i] == ElementTile.bell ||
                        tiles[i] == ElementTile.stone ||
                        tiles[i].isIron ||
                        tiles[i].directional,
                    selected:
                        orderedCards.contains(i) ||
                            areaPreview.contains(i) ||
                            laterWaves.containsKey(i) ||
                            shuffle.contains(i)
                        ? true
                        : null,
                    value: held == null
                        ? null
                        : [
                            if (areaPreview.contains(i)) s.previewFirstHit,
                            if (laterWaves[i] case final waves?)
                              s.previewLaterHit(waves.join(', ')),
                            if (orderedCards.contains(i))
                              s.previewFires('${orderedCards.indexOf(i) + 1}')
                            else if (firingWaves[i] case final waves?)
                              s.previewFires(waves.join(', ')),
                            if (shuffle.contains(i)) s.previewShuffle,
                          ].join('. '),
                    button: canVisit(i),
                    label: s.labelWithDetail(size.cellLabel(i), cellName(i)),
                    hint: openingHint?.cell == i
                        ? openingHint!.text
                        : guided?.path.first == i
                        ? guidedText
                        : scrolls.contains(i)
                        ? null
                        : landings.contains(i)
                        ? s.lionLand
                        : deal.animal == Companion.lion && deal.isAnimal(i)
                        ? s.lionHint
                        : tiles[i] == ElementTile.elastic
                        ? s.elasticHint
                        : tiles[i] == ElementTile.strength
                        ? s.whirlwindHint
                        : null,
                    onTap: canVisit(i) ? () => accessibleVisit(i) : null,
                    child: DecoratedBox(
                      position: tiles[i] == ElementTile.stone || tiles[i].isIron
                          ? DecorationPosition.foreground
                          : DecorationPosition.background,
                      decoration: BoxDecoration(
                        color:
                            path.isEmpty && !resolving && _placedArcanaCell == i
                            ? paleGold
                            : highlighted.contains(i) ||
                                  watchedSulfur.contains(i)
                            ? areaPreview.contains(i) &&
                                      !watchedSulfur.contains(i)
                                  ? firstHitColor
                                  : const Color(0x70F6CC61)
                            : null,
                        border:
                            focus.hasFocus &&
                                FocusManager.instance.highlightMode ==
                                    FocusHighlightMode.traditional &&
                                keyboardCell == i
                            ? Border.all(color: rust, width: 2)
                            : null,
                      ),
                      child: deal.occupied(i)
                          ? const SizedBox.shrink()
                          : tiles[i] == ElementTile.bell
                          ? behindCover(i, _bellCell(i, bellMarks[i]!))
                          : tiles[i] == ElementTile.stone
                          ? behindCover(
                              i,
                              _wallCell(i, tiles, wallStrengthAt(i)),
                            )
                          : tiles[i].isIron
                          ? behindCover(i, _ironCell(i, tiles))
                          : CustomPaint(
                              foregroundPainter: presses.contains(i)
                                  ? const _PressJaws()
                                  : null,
                              child: _PieceInset(
                                pitch: pitch,
                                underScroll: scrolls.contains(i),
                                canal: deal.level.canalCells.contains(i),
                                child: behindCover(
                                  i,
                                  firing != null
                                      ? _firingGlyph(
                                          i,
                                          pitch,
                                          firing!,
                                          queued[i],
                                        )
                                      : traceOpacity[i] != null
                                      ? FadeTransition(
                                          key: ValueKey(
                                            'escort-${size.cellLabel(i)}',
                                          ),
                                          opacity: traceOpacity[i]!,
                                          child: ElementGlyph(
                                            shapeAt(i),
                                            widget.artwork,
                                            facing: deal.facing[i] ?? 0,
                                          ),
                                        )
                                      : orderedCards.contains(i)
                                      ? CustomPaint(
                                          key: ValueKey(
                                            'order-preview-${size.cellLabel(i)}',
                                          ),
                                          foregroundPainter: _CardCharge(
                                            const AlwaysStoppedAnimation(0),
                                            .85,
                                            .85,
                                            false,
                                          ),
                                          child: ElementGlyph(
                                            tiles[i],
                                            widget.artwork,
                                          ),
                                        )
                                      : growthAt(i) != null
                                      ? ElementGlyph(
                                          growthAt(i)!,
                                          widget.artwork,
                                          key: ValueKey(
                                            growthAt(i) == ElementTile.nugget
                                                ? 'nugget-preview-${size.cellLabel(i)}'
                                                : 'grow-preview-${size.cellLabel(i)}',
                                          ),
                                        )
                                      : lift && areaPreview.contains(i)
                                      ? TweenAnimationBuilder<double>(
                                          tween: Tween(begin: 1, end: 1.12),
                                          duration: GameMotion.durationOf(
                                            context,
                                            const Duration(milliseconds: 220),
                                          ),
                                          curve: Curves.easeOutCubic,
                                          builder: (_, scale, child) =>
                                              Transform.scale(
                                                scale: scale,
                                                child: child,
                                              ),
                                          child: ElementGlyph(
                                            shapeAt(i),
                                            widget.artwork,
                                            facing: deal.facing[i] ?? 0,
                                          ),
                                        )
                                      : _settlingGlyph(i, pitch, shapeAt(i)),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              for (final MapEntry(key: i, value: step) in saltSteps.entries)
                if (tiles[i].grain)
                  Positioned(
                    key: ValueKey('salt-ripple-${size.cellLabel(i)}'),
                    left: pitch * size.columnOf(i),
                    top: pitch * size.rowOf(i),
                    width: pitch,
                    height: pitch,
                    child: IgnorePointer(child: _SaltRipple(step)),
                  ),
              if (_running == null && !tracingBand && !jumping)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _InkPath(
                        [
                          for (final i
                              in guided?.kind == ElementMove.revolution
                                  ? guided!.path.take(1)
                                  : guided?.path ?? path)
                            centerOf(i),
                        ],
                        guidePlacement?.tail,
                        guidePlacement == null
                            ? const []
                            : {
                                ...?guided?.path,
                                ...?guided?.cells,
                                ...?guided?.resolutions.firstOrNull?.footprint,
                                ...?guided
                                    ?.resolutions
                                    .firstOrNull
                                    ?.absorbed
                                    .keys,
                                ...highlighted,
                                ...watchedSulfur,
                              }.map(centerOf).toList(),
                        aimed && !fourGuide,
                        pitch,
                        widget.artwork,
                      ),
                    ),
                  ),
                ),
              for (final i in {...laterWaves.keys, ...shuffle})
                Positioned(
                  left: pitch * size.columnOf(i),
                  top: pitch * size.rowOf(i),
                  width: pitch,
                  height: pitch,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: _CascadeMark(
                        pitch: pitch,
                        laterHit:
                            laterWaves.containsKey(i) || shuffle.contains(i),
                        firingWaves: firingWaves[i] ?? const [],
                      ),
                    ),
                  ),
                ),
              if (spreading case final spread? when !settlingBeforeSpread)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('mercury-spread'),
                      painter: _MercuryReaction(
                        widget.artwork,
                        spread,
                        evaporation,
                        pitch,
                        size.columns,
                        _ElementSign.forTile(context, ElementTile.mercury),
                      ),
                    ),
                  ),
                ),
              if (firing case final action?
                  when _wave == 0 && action.kind == ElementMove.attract)
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: evaporation,
                      child: ElementGlyph(
                        deal.board[action.attractedCard],
                        widget.artwork,
                      ),
                      builder: (_, child) {
                        final t = evaporation.value;
                        final at = Offset.lerp(
                          center(action.attractedCard),
                          center(action.attractionHeart),
                          const Interval(
                            0,
                            .25,
                            curve: Curves.easeOut,
                          ).transform(t),
                        )!;
                        return Stack(
                          children: [
                            Positioned.fromRect(
                              rect: Rect.fromCenter(
                                center: at,
                                width: pitch * .8,
                                height: pitch * .8,
                              ),
                              child: Opacity(
                                key: const Key('attracted-card'),
                                opacity:
                                    1 - const Interval(.46, .84).transform(t),
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              if (!jumping && !tracingBand && _running == null)
                Positioned.fill(child: TraceHalo(path, size, pitch)),
              if (firing case final action? when !_falling && burst != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: Key(burst),
                      painter: _CardBurst(
                        action,
                        _wave,
                        evaporation,
                        pitch,
                        size.columns,
                        tiles,
                      ),
                    ),
                  ),
                ),
              if (tracingBand && path.length > 1 ||
                  !_falling &&
                      _wave == 0 &&
                      firing?.kind == ElementMove.elastic)
                Positioned.fill(
                  child: IgnorePointer(
                    child: KeyedSubtree(
                      key: const Key('elastic-route'),
                      child: tracingBand
                          ? CustomPaint(
                              painter: _ElasticRoute(
                                path.map(centerOf).toList(),
                                pitch,
                              ),
                            )
                          : _ElasticSnap(
                              firing!.path.map(centerOf).toList(),
                              pitch,
                              evaporation,
                              widget.artwork,
                            ),
                    ),
                  ),
                ),
              if (!_falling && shot != null && shot.zincArcs.isNotEmpty)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('zinc-arcs'),
                      painter: _ZincArcs(
                        [
                          for (final arc in shot.zincArcs)
                            (centerOf(arc.first), centerOf(arc.last)),
                        ],
                        pitch,
                        evaporation,
                      ),
                    ),
                  ),
                ),
              if (!_falling &&
                  _wave == 0 &&
                  firing?.kind == ElementMove.whirlwind)
                Positioned.fill(
                  child: IgnorePointer(
                    child: _Whirlwind(
                      centerOf(firing!.path.first),
                      pitch,
                      evaporation,
                    ),
                  ),
                ),
              for (final ring in _rings.entries)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const Key('bell-echo'),
                      painter: _EchoPulse(
                        evaporation,
                        pitch,
                        centerOf(ring.key),
                        ring.value.map(centerOf).toList(),
                      ),
                    ),
                  ),
                ),
              if (!_falling)
                for (final reflection
                    in (shot ?? displayed?.resolutions.firstOrNull)
                            ?.reflections
                            .entries ??
                        const <MapEntry<int, int>>[])
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey(
                          'reflection-${size.cellLabel(reflection.key)}',
                        ),
                        painter: _Reflection(
                          center(reflection.key),
                          center(reflection.value),
                          pitch,
                          shot == null ? null : evaporation,
                        ),
                      ),
                    ),
                  ),
              if (deal.level.hasMarks)
                Positioned.fill(
                  key: const ValueKey('board-marks'),
                  child: IgnorePointer(
                    child: _BoardMarks(
                      deal,
                      pitch,
                      _falling ? const {} : shot?.seedFlights ?? const {},
                      flowers,
                      opened: _opened,
                      scrolls: scrolls,
                      halfOpenScrolls: halfOpenScrolls,
                      inscriptions: inscriptions,
                      release: _falling ? null : evaporation,
                      hits: shot?.vineHits ?? const {},
                      fall:
                          falls == null ||
                              !scrolls.any((i) => (falls[i] ?? 0) != 0)
                          ? null
                          : (i, child) => AnimatedBuilder(
                              animation: evaporation,
                              child: child,
                              builder: (_, sprite) => fallingPiece(
                                deal.level,
                                i,
                                pitch,
                                -BoardMotion.refillOffset(
                                  falls[i] ?? 0,
                                  evaporation.value /
                                      (_falling
                                          ? .85
                                          : settlingBeforeSpread
                                          ? 1
                                          : _normalFallEnd),
                                ),
                                sprite,
                                key: ValueKey(
                                  'scroll-fall-${size.cellLabel(i)}',
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              if (stains.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-ink'),
                  child: IgnorePointer(
                    child: FlowingInk(
                      InkPool(
                        size,
                        stains,
                        tiles: tiles,
                        covers: {
                          ...scrolls,
                          ...flowers,
                          ...deal.shutters,
                          ...vines,
                        },
                      ),
                      pitch,
                      texture: widget.artwork.image(Art.ink),
                    ),
                  ),
                ),
              if (deal.level.vines.isNotEmpty || vines.isNotEmpty)
                Positioned.fill(
                  key: const ValueKey('board-vines'),
                  child: IgnorePointer(
                    child: ConnectedLayer(
                      widget.artwork,
                      size,
                      vines,
                      pitch,
                      growing: _newVines,
                    ),
                  ),
                ),
              if (!fourGuide && arrowStart != null)
                for (final end in arrowEnds)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: ValueKey('card-arrow-${size.cellLabel(end)}'),
                        painter: _CardArrow(
                          center(arrowStart),
                          center(end),
                          pitch,
                        ),
                      ),
                    ),
                  ),
              if (deal.escapeTile case final tile?
                  when _wanderPending || _escaping)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.animalCell!),
                    width: pitch * .8,
                    height: pitch * .8,
                  ),
                  child: IgnorePointer(
                    child: _wanderPending
                        ? _settlingGlyph(deal.animalCell!, pitch, tile)
                        : FadeTransition(
                            opacity: ReverseAnimation(
                              evaporation.drive(
                                CurveTween(curve: const Interval(.6, .9)),
                              ),
                            ),
                            child: ElementGlyph(tile, widget.artwork),
                          ),
                  ),
                ),
              if (deal.animal == Companion.foals) ...[
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(deal.homeCell!),
                    width: pitch * .95 * BoardStyle.iconScale,
                    height: pitch * .95 * BoardStyle.iconScale,
                  ),
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CompanionGoal(
                        _CompanionSprite.carriage,
                        widget.artwork.image(Art.foalTeam),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TeamPainter(
                        widget.artwork.image(Art.foals),
                        pitch,
                        centerOf,
                        deal,
                        _running ?? path,
                        _running == null ? null : evaporation,
                      ),
                    ),
                  ),
                ),
              ] else if (home != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: animalCell == null
                          ? const Key('puppy-home')
                          : ValueKey('puppy-${size.cellLabel(animalCell)}'),
                      painter: _CompanionTrail(
                        widget.artwork.image(switch (deal.animal) {
                          Companion.lion => Art.lion,
                          Companion.moth => Art.moth,
                          Companion.squirrel => Art.squirrel,
                          Companion.magpie => Art.magpie,
                          _ => Art.companions,
                        }),
                        widget.artwork.image(switch (deal.animal) {
                          Companion.lion => Art.lion,
                          Companion.moth => Art.moth,
                          Companion.squirrel => Art.squirrel,
                          Companion.magpie => Art.magpie,
                          _ => Art.companionMotion,
                        }),
                        ChapterTheme.of(context),
                        pitch,
                        centerOf(home),
                        [
                          for (final i
                              in _running ??
                                  (animalCell == null
                                      ? <int>[]
                                      : path.firstOrNull == animalCell
                                      ? path
                                      : [animalCell]))
                            centerOf(i),
                        ],
                        _running == null ? null : evaporation,
                        animal: deal.animal!,
                        reverse: (home == deal.animalCell) != deal.partnerMoved,
                        canEnter: canEnter,
                        persistent: deal.persistentHome,
                        paintBase: !deal.level.gilding,
                        selected:
                            animalCell != null &&
                            _running == null &&
                            path.firstOrNull == animalCell,
                      ),
                    ),
                  ),
                ),
              for (final cell in landings)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: centerOf(cell),
                    width: pitch * .92,
                    height: pitch * .92,
                  ),
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: ValueKey('lion-landing-${size.cellLabel(cell)}'),
                      decoration: BoxDecoration(
                        color: const Color(0x29FFBE43),
                        borderRadius: BorderRadius.circular(pitch * .18),
                        border: Border.all(
                          color: const Color(0xFFD88020),
                          width: pitch * .055,
                        ),
                      ),
                    ),
                  ),
                ),
              if (home != null && _running == null && path.isEmpty)
                for (final (cell, key) in [
                  if (animalCell != null) (animalCell, 'puppy-halo'),
                  (home, 'kennel-halo'),
                ])
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: centerOf(cell),
                      width: pitch,
                      height: pitch,
                    ),
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        key: Key(key),
                        opacity: refillCrosses(cell) ? 1 : 0,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : Duration(milliseconds: resolving ? 60 : 380),
                        curve: Curves.easeOut,
                        child: const CustomPaint(painter: _ProtectionHalo()),
                      ),
                    ),
                  ),
              if (still != null || highlights.isNotEmpty)
                Positioned.fill(
                  key: still == null
                      ? const Key('still-changes')
                      : ValueKey(('still-wave', _wave)),
                  child: IgnorePointer(
                    child: Stack(
                      children: [
                        for (final i in highlights)
                          Positioned.fromRect(
                            key: ValueKey('still-hit-${size.cellLabel(i)}'),
                            rect: Rect.fromCenter(
                              center: centerOf(i),
                              width: pitch * .94,
                              height: pitch * .94,
                            ),
                            child: _StillImpact(
                              pitch,
                              sources.contains(i),
                              size.cellLabel(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (openingHint != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: _hintPlacement(
                      [openingHint.cell],
                      pitch,
                      inset: 0,
                    ),
                    explanation: openingHint.text,
                  ),
                ),
              if (guided != null)
                Positioned.fill(
                  child: GuideHint(
                    pitch: pitch,
                    placement: guidePlacement!,
                    centerTail:
                        sideCards.isNotEmpty &&
                        guidePlacement == effectPlacement,
                    explanation: guidedText!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
