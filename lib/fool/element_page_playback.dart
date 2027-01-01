part of 'element_page.dart';

extension _BoardPlayback on _ElementPageState {
  Future<void> _travel({required bool arriving}) async {
    final steps = _running!.length - 1;
    final animal = deal.animal!;
    final escaping = _escaping;
    final duration = _CompanionTrail.duration(
      steps,
      arriving,
      animal,
      leaving: escaping,
    );
    final cues = CompanionSounds(animal, steps);
    evaporation.duration = GameMotion.durationOf(
      context,
      escaping
          ? duration * (1 / (1 - _CompanionTrail.walkOut.begin))
          : duration,
    );
    void play() {
      final t = escaping
          ? _CompanionTrail.walkOut.transform(evaporation.value)
          : evaporation.value;
      final fraction =
          t * duration.inMilliseconds / _CompanionTrail._walk(steps);
      if (cues.advance(fraction, arriving: arriving) case final note?) {
        widget.onSound?.call(note);
        if (note.layer == SoundLayer.animalCall) _feedback.event(note.sound);
      }
    }

    evaporation.addListener(play);
    try {
      await evaporation.forward(from: 0).orCancel;
    } finally {
      evaporation.removeListener(play);
    }
  }

  Future<void> commit({
    Duration? releasedAt,
    Map<String, Object>? touch,
    int? decisionMs,
    Stopwatch? stopwatch,
  }) async {
    if (resolving) return;
    final choices = deal.lionChoices(path);
    if (choices.isNotEmpty && deal.board[path.last] == ElementTile.lovers) {
      final s = AppLocalizations.of(context)!;
      final tradition = DeckTradition.of(context);
      final choice = await showDeckDialog<List<int>>(
        context: context,
        builder: (context) => PaperDialog(
          level: _phaseNumber,
          title: s.loversAttraction,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in choices)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, option),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 40,
                        child: ElementGlyph(
                          deal.board[option.last],
                          widget.artwork,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          s.labelWithDetail(
                            deal.size.cellLabel(option.last),
                            elementName(s, deal.board[option.last], tradition),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (choice == null) {
        _updateBoard(() => path = []);
        return;
      }
      path = choice;
    } else if ((path.length == 1 || choices.isNotEmpty) &&
        deal.board[path.last] == ElementTile.wheel) {
      final cell = path.last;
      final s = AppLocalizations.of(context)!;
      final chapter = ChapterTheme.of(context);
      final clockwise = await showDialog<bool>(
        context: context,
        barrierColor: const Color(0x22000000),
        builder: (context) => Center(
          child: Material(
            color: chapter.mist,
            elevation: 6,
            borderRadius: BorderRadius.circular(32),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final right in [false, true])
                  HintBubble.tooltip(
                    message: right ? s.turnRight : s.turnLeft,
                    child: IconButton(
                      key: Key(right ? 'turn-right' : 'turn-left'),
                      iconSize: 38,
                      padding: const EdgeInsets.all(14),
                      color: chapter.ink,
                      icon: Icon(
                        right ? Icons.rotate_right : Icons.rotate_left,
                      ),
                      onPressed: () => Navigator.pop(context, right),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      if (!mounted) return;
      if (clockwise == null) {
        _updateBoard(() => path = []);
        return;
      }
      path = [...path, cell, if (!clockwise) cell];
    }
    final metrics = _metrics;
    final elapsed = metrics == null
        ? null
        : stopwatch ?? (Stopwatch()..start());
    final timing = metrics == null
        ? null
        : <String, Object>{
            'decisionMs': decisionMs ?? metrics.decision.elapsedMilliseconds,
          };
    _ready = false;
    _syncClock();
    try {
      await _resolveMove(releasedAt, touch, timing, elapsed);
    } finally {
      if (timing != null) timing['resolutionMs'] = elapsed!.elapsedMilliseconds;
      if (mounted && metrics == _metrics) {
        _ready = true;
        metrics?.decision.reset();
        _syncClock();
      }
    }
  }

  bool _matchesSuggestion(List<int> route) {
    final suggested = deal.suggestedStroke?.path;
    return listEquals(route, suggested) ||
        deal.puzzle.id == ArcanaReserve.debut &&
            deal.moves == 0 &&
            listEquals(route.reversed.toList(), suggested);
  }

  Future<void> _resolveMove(
    Duration? releasedAt,
    Map<String, Object>? touch,
    Map<String, Object>? timing,
    Stopwatch? elapsed,
  ) async {
    final route = [...path];
    final animate = !MediaQuery.disableAnimationsOf(context);
    final prepared = deal.prepareMove(route);
    final action = prepared?.stroke;
    final guided = deal.lesson != null && !deal.level.optionalGuide;
    final accepted =
        !deal.finished && action != null && deal.followsLesson(action);
    if (timing != null) timing['inputUs'] = elapsed!.elapsedMicroseconds;
    late final List<WaveAudio> sounds;
    if (accepted) {
      _flashAward = false;
      if (_awards.isEmpty) _clearNotice();
      _placedArcanaCell = null;
      _wheelLesson = null;
      if (_showSuggestions &&
          (deal.moves + 1 >= deal.level.suggestionCount ||
              !guided && !deal.teachesScroll && !_matchesSuggestion(route))) {
        _showSuggestions = false;
      }
      sounds = _cascadeSounds.stroke(
        deal,
        action,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      if (!animate || action.lionLanding == null) {
        _playWave(animate ? sounds.first : reducedWave(sounds));
      }
      if (action.isShape) {
        _feedback.release(releasedAt, timing);
      } else {
        final first = sounds.first;
        _feedback.move(
          timing: timing,
          lead: first.lead.sound,
          detail: first.detail?.sound,
        );
      }
    } else if (!deal.finished && (route.length > 1 || action != null)) {
      _playSound(BoardSound.miss);
    }
    _feedback.update(null);
    final leading = accepted && deal.leadsCompanion(action);
    final travel = action?.lionLanding == null
        ? route
        : route.sublist(0, route.indexOf(action!.lionLanding!) + 1);
    final arriving = leading && deal.isDestination(travel.first, travel.last);
    if (animate && leading) {
      _updateBoard(() => _running = travel);
      try {
        await _travel(arriving: arriving);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      if (action.lionLanding != null) _playWave(sounds.first);
      _arrived = travel;
      _running = null;
    }
    if (accepted && action.resolutions.isNotEmpty) {
      if (!animate) {
        _feedback.reducedMotionCascade(
          sounds.skip(1).map((wave) => wave.detail?.sound),
        );
      }
      final completed = animate
          ? await _animateResolutions(action.effect, sounds)
          : await _showStillWaves(action.effect);
      if (!completed || !mounted) return;
    }
    final learned = HelpMechanic.elementLesson(deal, action);
    final askAboutSpeed =
        action != null &&
        action.cascades &&
        GameMotion.isFast(context) &&
        !widget.helpProgress.revealed.contains(HelpMechanic.elementCascade);
    if (!animate && arriving) {
      widget.onSound?.call(CompanionSounds.arrival(deal.animal!));
    }
    final ink = accepted ? inkBeforeFall(deal, action) : const <int>{};
    final turn = action?.clockwise == null
        ? null
        : BoardTurn(
            deal.size,
            clockwise: action!.clockwise!,
            legacyRotation: deal.legacyRotation,
          );
    Set<int> before(Set<int> cells) => cells.isEmpty
        ? const {}
        : turn == null
        ? {...cells}
        : cells.map(turn.cell).toSet();
    final previousInk = before(deal.stains);
    final panels = before(deal.openShutters);
    final scrolls = before(deal.halfOpenScrolls);
    final facing =
        turn?.directions(deal.facing, deal.board) ?? {...deal.facing};
    final blooms = before(deal.flowers);
    final branches = before(deal.vines);
    final canals = before(deal.filledCanalCells);
    final gold = before(deal.gilded);
    final marks = deal.level.hasMarks ? MarkSounds(deal) : null;
    final leadRows = remainingLeadRows(deal);
    final played =
        prepared != null && deal.playPrepared(prepared, showSpread: true);
    if (played) {
      _opened = deal.openShutters.difference(panels);
      _turned = {
        for (final entry in deal.facing.entries)
          if (facing[entry.key] != entry.value) entry.key,
      };
      _changedCells = {
        ...blooms.difference(deal.flowers),
        ...deal.vines.difference(branches),
        ...branches.difference(deal.vines),
        ...deal.filledCanalCells.difference(canals),
        ...deal.stains.difference(previousInk),
        ...previousInk.difference(deal.stains),
        ...deal.halfOpenScrolls.difference(scrolls),
        ...scrolls.difference(deal.halfOpenScrolls),
        ..._opened,
        ...panels.difference(deal.openShutters),
        ..._turned,
        if (!animate || action!.resolutions.isEmpty)
          ...deal.gilded.difference(gold),
        if (!animate)
          if (deal.lastSpread case final spread?) ...{
            ...spread.converted,
            ?spread.evaporated,
            ...spread.flames,
            ...spread.ironHits,
          },
      };
      _newVines = animate ? deal.vines.difference(branches) : const {};
      _newWater = animate ? deal.filledCanalCells.difference(canals) : const {};
      _newGold = animate && action!.resolutions.isEmpty
          ? deal.gilded.difference(gold).toList()
          : const [];
    }
    if (played &&
        deal.teachesScroll &&
        deal.reclosedScroll != null &&
        !_explainedScrollReturn &&
        !deal.finished) {
      _openingHintDismissed = false;
      _explainedScrollReturn = true;
    }
    if (played && marks != null) {
      for (final cue in marks.changes(deal)) {
        if (!sounds.any((wave) => wave.detail?.sound == cue)) {
          _playSound(cue);
        }
        _feedback.event(cue);
      }
    }
    final landing = played ? leadLanding(deal, leadRows) : null;
    final stain = played ? inkSound(ink, deal.stains) : null;
    BoardSound? settlement;
    BoardSound? reward;
    _arrived = null;
    _wanderPending = animate && played && deal.wander != null;
    if (played) {
      if (deal.finished && !deal.won) {
        _gaugeTimer?.cancel();
        _flashAward = false;
        _rolledChance = null;
        _wheelLesson = null;
        _clearNotice();
      } else {
        reward = _rollReserve(action!);
      }
      if (reward == null &&
          landing == null &&
          stain == null &&
          animate &&
          !deal.finished &&
          sounds.length == 1 &&
          sounds.first.detail == null &&
          deal.lastSpread == null) {
        settlement = settlementSound(deal);
        if (settlement != null) _playSound(settlement);
      }
      if (deal.finished) {
        if (deal.won) {
          widget.helpProgress.reveal(
            HelpMechanic.completedElements(widget.puzzle),
          );
          widget.onClear(deal.stars);
        } else {
          widget.lives.loseLife();
        }
      }
      widget.active?.move(
        route,
        kind: action!.kind.name,
        guided: guided,
        waves: action.resolutions.length,
        touch: touch,
        timing: timing,
      );
      widget.helpProgress.reveal(learned);
      _revealLesson();
    } else if (!deal.finished) {
      widget.active?.reject(
        route,
        guideMismatch: action != null,
        touch: touch,
        timing: timing,
      );
    }
    _updateBoard(() {
      firing = null;
      spreading = played && animate ? deal.lastSpread : null;
      settlingBeforeSpread = spreading != null;
      settling = spreading == null && played && animate;
      shuffled = action?.kind == ElementMove.renew;
      path = [];
      pointer = null;
    });
    final coverCue = _changedCells.isEmpty
        ? null
        : _holdCue(
            animate
                ? GameMotion.durationOf(context, BoardMotion.coverDuration)
                : _stillDuration,
          );
    if (spreading != null) {
      evaporation.duration = GameMotion.durationOf(
        context,
        _fallDuration(spreading!.falls),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _updateBoard(() => settlingBeforeSpread = false);
      if (_cascadeSounds.spread(
            spreading!,
            widget.musicPosition?.call() ?? Duration.zero,
          )
          case final note?) {
        widget.onSound?.call(note);
        _feedback.event(note.sound);
      }
      evaporation.duration = GameMotion.durationOf(
        context,
        const Duration(milliseconds: 440),
      );
      try {
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _updateBoard(() {
        spreading = null;
        settling = deal.fallRows.values.any((rows) => rows > 0);
      });
    }
    if (settling) {
      try {
        final fall = deal.formedAt == null
            ? _fallDuration(deal.fallRows)
            : _ElementPageState.formationFall;
        final inSequence =
            action!.cascades ||
            action.burnouts.isNotEmpty ||
            action.kind == ElementMove.crackFire ||
            deal.lastSpread != null ||
            shuffled;
        evaporation.duration = inSequence
            ? GameMotion.durationOf(context, fall)
            : fall;
        await evaporation.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _updateBoard(() => settling = false);
    }
    if (coverCue != null) {
      if (!await coverCue || !mounted) return;
      _updateBoard(() {
        _changedCells = _opened = _turned = const {};
        _newVines = _newWater = const {};
        _newGold = const [];
      });
    }
    if (stain != null) _playSound(stain);
    if (landing != null) _playSound(landing, layer: SoundLayer.landing);
    final impact =
        landing ??
        stain ??
        switch (settlement) {
          BoardSound.refill || BoardSound.ratchet || BoardSound.turn => null,
          _ => settlement,
        };
    if (animate && impact != null) _feedback.event(impact);
    if (_wanderPending) {
      _updateBoard(() {
        _wanderPending = false;
        _running = deal.wander!;
      });
      try {
        await _travel(arriving: false);
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      _updateBoard(() => _running = null);
    }
    if (!played) return;
    final extraWaves = <BoardSound?>[
      if (!animate) ...[
        if (arriving) CompanionSounds.arrival(deal.animal!).sound,
        ?reward,
        ?impact,
      ],
    ];
    if (deal.finishCascade() case final finale?) {
      shuffled = false;
      final sounds = _cascadeSounds.stroke(
        deal,
        finale,
        widget.musicPosition?.call() ?? Duration.zero,
      );
      if (animate) {
        _feedback.pulse(sounds.first.detail?.sound);
      } else {
        _feedback.reducedMotionCascade([
          ...extraWaves,
          ...sounds.map((wave) => wave.detail?.sound),
        ]);
        extraWaves.clear();
      }
      _playWave(animate ? sounds.first : reducedWave(sounds));
      if (animate) {
        if (!await _animateResolutions(finale, sounds) || !mounted) return;
        _updateBoard(() {
          firing = null;
          settling = true;
        });
        evaporation.duration = GameMotion.durationOf(
          context,
          _fallDuration(deal.fallRows),
        );
        try {
          await evaporation.forward(from: 0).orCancel;
        } on TickerCanceled {
          return;
        }
        if (!mounted) return;
      } else if (!await _showStillWaves(finale) || !mounted) {
        return;
      }
      _updateBoard(() {
        settling = false;
        final reward = _rollReserve(finale, halfRate: true);
        if (!animate && reward != null) extraWaves.add(reward);
      });
    }
    if (!animate) _feedback.reducedMotionCascade(extraWaves);
    if (askAboutSpeed) {
      _updateBoard(() {
        _cascadeChoiceCell = action.resolutions.last.origin ?? route.first;
      });
    } else {
      _finishDeal();
    }
  }

  static const _stillDuration = Duration(milliseconds: 160);

  Future<bool> _holdCue(Duration duration) async {
    _cueClock.duration = duration;
    try {
      await _cueClock.forward(from: 0).orCancel;
      return mounted;
    } on TickerCanceled {
      return false;
    }
  }

  Future<bool> _showStillWaves(ElementStroke action) async {
    for (var index = 0; index < action.resolutions.length; index++) {
      _updateBoard(() {
        path = [];
        pointer = null;
        _stillStroke = action;
        _wave = index;
      });
      if (!await _holdCue(_stillDuration) || !mounted) return false;
    }
    _updateBoard(() => _stillStroke = null);
    return true;
  }

  Future<bool> _animateResolutions(
    ElementStroke action,
    List<WaveAudio> sounds,
  ) async {
    final hitDuration = GameMotion.durationOf(
      context,
      Duration(
        milliseconds: switch (action.kind) {
          ElementMove.trace => 320,
          ElementMove.elastic ||
          ElementMove.whirlwind ||
          ElementMove.renew => 620,
          _ => 460,
        },
      ),
    );
    final ringDuration = GameMotion.durationOf(
      context,
      const Duration(milliseconds: 640),
    );
    final refillDuration = GameMotion.durationOf(
      context,
      const Duration(milliseconds: 400),
    );
    _updateBoard(() {
      firing = action;
      path = [];
      pointer = null;
    });
    try {
      for (final (index, resolution) in action.resolutions.indexed) {
        if (resolution.refillBefore?.falls.isNotEmpty == true) {
          _updateBoard(() {
            _wave = index;
            _falling = true;
          });
          evaporation.duration = refillDuration;
          await evaporation.forward(from: 0).orCancel;
        }
        _updateBoard(() {
          _wave = index;
          _falling = false;
        });
        if (index > 0) {
          _feedback.pulse(sounds[index].detail?.sound);
          _playWave(sounds[index]);
        }
        final tiles = resolution.refillBefore?.board ?? deal.board;
        final casting = resolution.spellPaths.isNotEmpty;
        evaporation.duration =
            casting ||
                resolution.seedFlights.isNotEmpty ||
                resolution.targets.any(
                  (cell) => tiles[cell] == ElementTile.bell,
                )
            ? ringDuration
            : hitDuration;
        if (casting) {
          evaporation.value = 0;
          await evaporation.animateTo(_spellCast.begin).orCancel;
          await evaporation.forward().orCancel;
        } else {
          await evaporation.forward(from: 0).orCancel;
        }
      }
    } on TickerCanceled {
      return false;
    }
    return true;
  }

  BoardSound? _rollReserve(ElementStroke action, {bool halfRate = false}) {
    if (!hasReserve) return null;
    final roll = widget.reserve!.resolve(
      action,
      widget.earnedArcana,
      halfRate: halfRate,
      firstFillLesson:
          !halfRate &&
          widget.puzzle.elements.tuning.hint == LessonHint.four &&
          deal.moves == 2 &&
          action.kind == ElementMove.tap,
    );
    if (roll == null) return null;
    final sound = roll.card == null ? BoardSound.charge : BoardSound.award;
    if (!MediaQuery.disableAnimationsOf(context)) _feedback.event(sound);
    _playSound(
      sound,
      layer: roll.card == null ? SoundLayer.motion : SoundLayer.detail,
    );
    if (halfRate &&
        roll.card == null &&
        (_notice != null || _wheelLesson != null)) {
      return sound;
    }
    _gaugeTimer?.cancel();
    _wheelLesson = roll.teachWheel ? roll.card : null;
    _rolledChance = roll.card == null ? null : roll.chance;
    final s = AppLocalizations.of(context)!;
    if (!_explainedChance &&
        roll.card == null &&
        !deal.finished &&
        widget.puzzle.id == ArcanaReserve.debut) {
      _showNotice(s.reserveMiss);
    }
    _explainedChance = true;
    if (roll.card case final card?) {
      _flashAward = true;
      _awards.add(_displayCard(card));
      _showNotice(s.reserveEarned(_awards.last.localizedTitle(context)!));
      _gaugeTimer = Timer(const Duration(milliseconds: 1200), () {
        if (mounted) _updateBoard(() => _rolledChance = null);
      });
    }
    return sound;
  }
}
