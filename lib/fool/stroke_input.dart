import 'dart:math' as math;
import 'dart:ui';

import 'stroke.dart';

bool sweepStroke(
  BoardSize size,
  List<int> path,
  Offset start,
  Offset end, {
  required bool allowsDiamonds,
  Offset? strokeStart,
  bool mixedAxes = false,
  required bool Function(int cell) visit,
}) {
  if (start == end) return false;
  var changed = false;
  final delta = end - start;
  var progress = 0.0;
  while (true) {
    final tip = path.last;
    final previous = path.length > 1 ? path[path.length - 2] : null;
    final closed = previous != null && tip == path.first;
    final x = size.columnOf(tip), y = size.rowOf(tip);
    final hits = <({int cell, double entry})>[];
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final cell = size.cellAt(x + dx, y + dy);
        if (cell == null || cell == tip) continue;
        final backtrack = cell == previous;
        if (!backtrack &&
            (closed ||
                !mixedAxes &&
                    size.nextStrokeAxis(
                          path,
                          cell,
                          allowsDiamonds: allowsDiamonds,
                        ) ==
                        null ||
                cell != path.first && path.contains(cell))) {
          continue;
        }
        final center = Offset(x + dx + .5, y + dy + .5);
        final straight =
            previous != null &&
            !backtrack &&
            cell != path.first &&
            x - size.columnOf(previous) == dx &&
            y - size.rowOf(previous) == dy;
        var corner = straight ? .98 : .72;
        if (previous == null && allowsDiamonds) corner = .52;
        var edge = backtrack ? .5 : .49;
        var crossEdge = edge;
        if (dx == 0 || dy == 0) {
          final direction =
              previous == null && strokeStart != null && progress == 0
              ? end - strokeStart
              : delta;
          final forward = direction.dx * dx + direction.dy * dy;
          final across = dx == 0 ? direction.dx.abs() : direction.dy.abs();
          final turn = previous != null && !straight && !backtrack;
          if (turn || !backtrack && across > 2 * forward.abs()) {
            edge -= .07;
          }
          if (previous == null &&
              allowsDiamonds &&
              across >= .7 * forward.abs()) {
            corner = .5;
          } else if (forward > across) {
            if (!backtrack && !turn) {
              final alignment = math.min(1.0, 2 * (1 - across / forward));
              if (previous == null) corner += (.9 - corner) * alignment;
              crossEdge += .07 * alignment;
            }
            final finishesInside =
                end.dx.floor() == x + dx && end.dy.floor() == y + dy;
            if (forward > 2 * across || finishesInside) {
              crossEdge = math.max(.5, crossEdge);
              corner = edge + crossEdge;
            }
          }
        }
        final entry = _strokeEntry(
          start - center,
          delta,
          progress,
          xEdge: dx == 0 ? crossEdge : edge,
          yEdge: dy == 0 ? crossEdge : edge,
          corner: corner,
        );
        if (entry != null) hits.add((cell: cell, entry: entry));
      }
    }
    hits.sort((a, b) => a.entry.compareTo(b.entry));
    double? nextEntry;
    for (final hit in hits) {
      if (!visit(hit.cell)) continue;
      nextEntry = hit.entry;
      break;
    }
    if (nextEntry == null) return changed;
    changed = true;
    progress = nextEntry;
  }
}

double? _strokeEntry(
  Offset start,
  Offset delta,
  double progress, {
  required double xEdge,
  required double yEdge,
  required double corner,
}) {
  var enter = progress, exit = 1.0;
  for (final (position, motion, limit) in [
    (start.dx, delta.dx, xEdge),
    (start.dy, delta.dy, yEdge),
    (start.dx + start.dy, delta.dx + delta.dy, corner),
    (start.dx - start.dy, delta.dx - delta.dy, corner),
  ]) {
    if (motion == 0) {
      if (position.abs() > limit) return null;
      continue;
    }
    final a = (-limit - position) / motion;
    final b = (limit - position) / motion;
    enter = math.max(enter, math.min(a, b));
    exit = math.min(exit, math.max(a, b));
    if (enter > exit) return null;
  }
  return enter;
}
