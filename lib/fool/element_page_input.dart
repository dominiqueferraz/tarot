part of 'element_page.dart';

extension _BoardInput on _ElementPageState {
  bool get _tracingLion =>
      path.isNotEmpty &&
      deal.animal == Companion.lion &&
      deal.isAnimal(path.first);

  bool get _tracingBand =>
      path.isNotEmpty && deal.board[path.first] == ElementTile.elastic;

  bool _visit(int cell, {Duration? sampledAt}) {
    if (deal.covered(cell) &&
        !_tracingBand &&
        !_tracingLion &&
        (path.length < 2 || deal.inspect([...path, cell]) == null)) {
      return false;
    }
    if (path.isEmpty) {
      _openingHintDismissed = true;
      if (deal.level.tuning.hint == LessonHint.gilding ||
          deal.level.practiceFool && deal.moves == 1) {
        _showSuggestions = false;
      }
      if (deal.practiceFoolArrived) _practiceFoolHintDismissed = true;
      _feedback.update(null);
      path.add(cell);
      return true;
    }
    final first = deal.board[path.first];
    if (first == ElementTile.lovers || first.numbered) {
      final target = deal.board[cell];
      final matches =
          (first.numbered ? target == ElementTile.lovers : target.numbered) &&
          !deal.enclosedByFence(path.first) &&
          !deal.enclosedByFence(cell);
      if (path.last == (matches ? cell : path.first)) return false;
      if (matches) _feedback.card();
      path = [path.first, if (matches) cell];
      return true;
    }
    if (path.length > 1 && path[path.length - 2] == cell) {
      _feedback.update(null);
      _playSound(BoardSound.undo);
      path.removeLast();
      return true;
    }
    if (first == ElementTile.elastic) {
      if (!deal.canExtendElastic([...path, cell])) return false;
      path.add(cell);
      _feedback.card();
      return true;
    }
    if (_tracingLion) {
      if (!deal.canExtendLion([...path, cell])) return false;
      path.add(cell);
      if (deal.lionLandings.contains(cell)) _feedback.card();
      return true;
    }
    if (deal.board[path.last] == ElementTile.bell ||
        deal.covered(path.last) ||
        deal.isDestination(path.first, path.last)) {
      return false;
    }
    if (deal.animal == Companion.magpie && deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort([...path, cell])) return false;
      path.add(cell);
      return true;
    }
    final size = deal.size;
    if (path.length > 1 && path.last == path.first ||
        size.nextStrokeAxis(
              path,
              cell,
              allowsDiamonds: deal.puzzle.allowsDiamonds,
            ) ==
            null) {
      return false;
    }
    final segment = size.alignedSteps(path.last, cell).toList();
    final extended = [...path, ...segment];
    if (deal.isAnimal(path.first)) {
      if (!deal.canExtendEscort(extended)) return false;
    } else if (segment.any(deal.occupied)) {
      return false;
    }
    ElementStroke? closed;
    for (final next in segment) {
      if (!path.contains(next)) continue;
      if (next != cell || next != path.first) return false;
      closed = deal.inspect(extended);
      if (closed == null) return false;
    }
    if (closed == null && !deal.canContinueElementStroke(extended)) {
      return false;
    }
    for (final next in segment) {
      if (next != path.first && !deal.occupied(next)) _feedback.card();
    }
    path.addAll(segment);
    if (closed != null && closed.isShape && deal.followsLesson(closed)) {
      _feedback.update(
        closed.kind == ElementMove.diamond
            ? StrokeShape.diamond
            : StrokeShape.rectangle,
        at: sampledAt,
      );
    }
    return true;
  }

  void accessibleVisit(int i) {
    if (deal.finished || resolving || pointer != null) return;
    if (_tracingLion) {
      if (deal.lionLandings.contains(i)) {
        _updateBoard(
          () => path = [path.first, ...deal.size.alignedSteps(path.first, i)],
        );
        commit();
      } else if (i == path.first) {
        _updateBoard(() => path = []);
      }
      return;
    }
    if (path.isNotEmpty && deal.isDestination(path.first, i)) {
      if (deal.canEnterHome(path)) {
        _updateBoard(() => _visit(i));
        commit();
      }
      return;
    }
    if (path.isEmpty &&
        (deal.board[i].tapAction || deal.board[i] == ElementTile.wheel)) {
      _updateBoard(() => _visit(i));
      commit();
    } else if (path.isNotEmpty && i == path.last) {
      commit();
    } else {
      _updateBoard(() => _visit(i));
      if (path.isEmpty) return;
      if (deal.board[path.first] == ElementTile.elastic) {
        if (path.length > 1 && deal.board[path.last] == ElementTile.elastic) {
          commit();
        }
        return;
      }
      if (deal.board[path.last] == ElementTile.bell ||
          path.length >= 5 && path.last == path.first ||
          path.length == 2 && deal.board[path.first] == ElementTile.lovers) {
        commit();
      }
    }
  }

  KeyEventResult key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        deal.finished ||
        resolving ||
        pointer != null) {
      return KeyEventResult.ignored;
    }
    final pressed = event.logicalKey;
    final direction = {
      LogicalKeyboardKey.arrowUp: (0, -1),
      LogicalKeyboardKey.arrowDown: (0, 1),
      LogicalKeyboardKey.arrowLeft: (-1, 0),
      LogicalKeyboardKey.arrowRight: (1, 0),
    }[pressed];
    if (direction != null) {
      _updateBoard(
        () => keyboardCell =
            deal.size.cellAt(
              deal.size.columnOf(keyboardCell) + direction.$1,
              deal.size.rowOf(keyboardCell) + direction.$2,
            ) ??
            keyboardCell,
      );
    } else if (pressed == LogicalKeyboardKey.space) {
      accessibleVisit(keyboardCell);
    } else if (pressed == LogicalKeyboardKey.enter) {
      commit();
    } else if (pressed == LogicalKeyboardKey.escape) {
      _updateBoard(() {
        path = [];
      });
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _boardInput(double pitch, Set<int> stains, Widget child) {
    final size = deal.size;
    double tapSlop(int cell) {
      final tile = deal.board[cell];
      return math.min(kTouchSlop, pitch * (tile.traceable ? .2 : .5));
    }

    void startTrace(int id, int cell, Offset start) {
      _updateBoard(() {
        pointer = id;
        path = [];
        previousSample = start;
        _strokeStart = start / pitch;
        _pendingNeighbor = null;
        withinTapSlop = true;
        _visit(cell);
      });
    }

    int? settledSuit(int cell, Offset at, Offset end) {
      if (!deal.board[cell].pip ||
          deal.isAnimal(cell) ||
          cell == deal.homeCell) {
        return null;
      }
      final x = at.dx.floor(), y = at.dy.floor();
      final target = size.cellAt(x, y);
      if (target == null ||
          !size.neighbours(cell).contains(target) ||
          !deal.board[target].pip ||
          deal.board[cell] == deal.board[target] ||
          deal.isAnimal(target) ||
          target == deal.homeCell) {
        return null;
      }
      final dx = x - size.columnOf(cell), dy = y - size.rowOf(cell);
      final boundary = Offset(x + .5 - dx * .5, y + .5 - dy * .5);
      double depth(Offset point) =>
          (point.dx - boundary.dx) * dx + (point.dy - boundary.dy) * dy;
      return depth(at) >= .08 && depth(end) >= 0 ? target : null;
    }

    void recordDown(PointerEvent event) {
      if (event.kind != ui.PointerDeviceKind.touch ||
          widget.active?.recording != true) {
        return;
      }
      _touches[event.pointer] =
          TouchTrace(
              event.timeStamp,
              pitch,
              decisionMs: _metrics?.decision.elapsedMilliseconds,
            )
            ..multiple = pointer != null
            ..add(event.timeStamp, event.localPosition);
    }

    int? pendingNeighbor(Offset tip) {
      if (path.length != 1 || withinTapSlop) return null;
      final x = tip.dx.floor(), y = tip.dy.floor();
      final cell = size.cellAt(x, y);
      final first = path.first;
      if (cell == null ||
          !(deal.isAnimal(first) ? deal.flightSteps(first) : size.neighbours(first))
              .contains(cell)) {
        return null;
      }
      final inset = tip - Offset(x + .5, y + .5);
      if (inset.dx.abs() > .4 || inset.dy.abs() > .4) {
        if (!deal.board[first].traceable || deal.isAnimal(first)) return null;
        final direction = tip - _strokeStart!;
        final dx = x - size.columnOf(first);
        final dy = y - size.rowOf(first);
        final forward = direction.dx * dx + direction.dy * dy;
        final across = (direction.dx * dy - direction.dy * dx).abs();
        if (forward <= across || inset.dx * dx + inset.dy * dy < -.42) {
          return null;
        }
      }
      final stroke = deal.inspect([first, cell]);
      return stroke != null && deal.followsLesson(stroke) ? cell : null;
    }

    void sampleTo(PointerEvent event) {
      final end = event.localPosition;
      final other = event.pointer != pointer ? _otherTouch : null;
      if (event.pointer != pointer && event.pointer != other?.pointer) return;
      _touches[event.pointer]?.add(event.timeStamp, end);
      var start = other?.start ?? previousSample!;
      if (withinTapSlop) {
        final first = other?.cell ?? path.first;
        if ((end - start).distance <= tapSlop(first)) {
          if (event.kind == ui.PointerDeviceKind.touch) {
            _restingTouches[event.pointer] = end;
          }
          return;
        }
        final resting = _restingTouches[event.pointer];
        final adjusted = resting == null
            ? null
            : settledSuit(first, resting / pitch, end / pitch);
        if (adjusted != null) start = resting!;
        if (other != null || adjusted != null) {
          startTrace(event.pointer, adjusted ?? first, start);
        }
        withinTapSlop = false;
        _otherTouch = null;
        _restingTouches.clear();
      }
      previousSample = end;
      if (path.isNotEmpty &&
          (deal.board[path.first] == ElementTile.lovers ||
              deal.board[path.first].numbered)) {
        final cell = size.cellAt(
          (end.dx / pitch).floor(),
          (end.dy / pitch).floor(),
        );
        if (_visit(cell ?? path.first)) _updateBoard(() {});
        return;
      }
      final tip = end / pitch;
      bool nearEndpoint() =>
          (tip.dx - size.columnOf(path.last) - .5).abs() <= .68 &&
          (tip.dy - size.rowOf(path.last) - .5).abs() <= .68;

      bool grazesInvalidCard(int cell) {
        if (event.kind != ui.PointerDeviceKind.touch ||
            path.length < 2 ||
            !deal.board[path.first].pip ||
            path.contains(cell)) {
          return false;
        }
        if (!nearEndpoint()) return false;
        final current = deal.inspect(path);
        if (current == null || !deal.followsLesson(current)) return false;
        final extended = deal.inspect([...path, cell]);
        return extended == null || !deal.followsLesson(extended);
      }

      final changed = sweepStroke(
        size,
        path,
        start / pitch,
        tip,
        strokeStart: _strokeStart,
        mixedAxes:
            deal.animal == Companion.magpie &&
            path.isNotEmpty &&
            deal.isAnimal(path.first),
        allowsDiamonds: deal.puzzle.allowsDiamonds,
        visit: (cell) =>
            !grazesInvalidCard(cell) &&
            _visit(cell, sampledAt: event.timeStamp),
      );
      if (changed && path.length == 1) _strokeStart = tip;
      final cancel = path.length > 1 && !nearEndpoint();
      final neighbor = pendingNeighbor(tip);
      if (changed || cancel || _cancelOnRelease || neighbor != _pendingNeighbor) {
        _updateBoard(() {
          _cancelOnRelease = cancel;
          _pendingNeighbor = neighbor;
        });
      }
    }

    return Listener(
      key: const Key('element-board'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        void ignored(String reason) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _metrics?.count('ignored', reason);
          }
        }

        if ((e.buttons & kPrimaryButton) == 0 || deal.finished || leaving) {
          return;
        }
        if (_wheelAnchor != null) return ignored('wheel');
        if (_inputBlock case final reason?) return ignored(reason);
        final at = e.localPosition;
        final cell = size.cellAt(
          (at.dx / pitch).floor(),
          (at.dy / pitch).floor(),
        );
        if (cell == null ||
            deal.covered(cell) ||
            stains.contains(cell) ||
            deal.board[cell] == ElementTile.water && !deal.isAnimal(cell)) {
          return ignored('blocked');
        }
        if (pointer != null) {
          if (e.kind == ui.PointerDeviceKind.touch) {
            _touches[pointer]?.multiple = true;
          }
          if (withinTapSlop &&
              e.kind == ui.PointerDeviceKind.touch &&
              _otherTouch == null) {
            recordDown(e);
            _otherTouch = (pointer: e.pointer, cell: cell, start: at);
          } else {
            ignored('otherFinger');
          }
          return;
        }
        focus.requestFocus();
        recordDown(e);
        startTrace(e.pointer, cell, at);
        final tile = deal.board[cell];
        if (!deal.occupied(cell) && tile.pulseOnTouch) {
          _feedback.card();
        }
      },
      onPointerMove: sampleTo,
      onPointerCancel: (e) {
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer == pointer) _cancelPointer('pointer');
        _touches.remove(e.pointer);
      },
      onPointerUp: (e) {
        final elapsed = _metrics == null ? null : (Stopwatch()..start());
        final before = _touches.containsKey(e.pointer) && pointer == e.pointer
            ? [..._previewPath]
            : null;
        sampleTo(e);
        final trace = _touches.remove(e.pointer);
        _restingTouches.remove(e.pointer);
        if (e.pointer == _otherTouch?.pointer) _otherTouch = null;
        if (e.pointer != pointer) return;
        final touch = trace?.encode();
        if (_pendingNeighbor case final cell?) {
          _visit(cell, sampledAt: e.timeStamp);
        }
        if (touch != null && before != null && !listEquals(before, path)) {
          touch['beforeUp'] = before.map(size.cellLabel).toList();
        }
        final cancel = _cancelOnRelease;
        _endPointer();
        final release = e.localPosition / pitch;
        final missed =
            (_tracingBand || _tracingLion) &&
            size.cellAt(release.dx.floor(), release.dy.floor()) != path.last;
        if (cancel ||
            missed ||
            path.length == 1 &&
                (!withinTapSlop ||
                    deal.board[path.first] == ElementTile.lovers)) {
          if (touch != null) {
            widget.active?.cancelTouch(path, 'unsubmitted', touch);
          }
          _updateBoard(() => path = []);
          return;
        }
        commit(
          releasedAt: e.timeStamp,
          touch: touch,
          decisionMs: trace?.decisionMs,
          stopwatch: elapsed,
        );
      },
      child: child,
    );
  }
}
