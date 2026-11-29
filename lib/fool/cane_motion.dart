part of 'tableau_art.dart';

class _CaneMotion {
  _CaneMotion(Stroke stroke, BoardSize size, double fraction)
    : span = math.max(size.rows, size.columns).toDouble() {
    final launches = stroke.caneLaunches;
    final stagger = <int, double>{
      for (final (index, cell) in launches.keys.indexed)
        cell: (index % 4) * .055,
    };
    double triggerTime(int cell, int? source) {
      if (source == null) return 0;
      final (start, horizontal) = sweeps[source]!;
      final distance = horizontal
          ? (size.columnOf(source) - size.columnOf(cell)).abs()
          : (size.rowOf(source) - size.rowOf(cell)).abs();
      return start + rayTravel * distance / span;
    }

    void scheduleLaunch(int cell) {
      final launch = launches[cell]!;
      final fired = triggerTime(launch.fool, launch.sweptBy);
      foolHits[launch.fool] = fired;
      flights[cell] = fired + .10 + stagger[cell]!;
    }

    var end = 1.0;
    for (final sweep in stroke.caneSweeps) {
      var start = triggerTime(sweep.origin, sweep.sweptBy) + .09;
      if (launches.containsKey(sweep.origin)) {
        scheduleLaunch(sweep.origin);
        start = math.max(start, flights[sweep.origin]! + flightDuration + .08);
      }
      sweeps[sweep.origin] = (start, sweep.horizontal);
      end = math.max(end, start + 1);
    }
    for (final cell in launches.keys) {
      if (!flights.containsKey(cell)) scheduleLaunch(cell);
      end = math.max(end, flights[cell]! + flightDuration);
    }
    for (final cell in stroke.caneLines) {
      var first = double.infinity;
      for (final MapEntry(key: origin, value: (_, horizontal))
          in sweeps.entries) {
        final aligned = horizontal
            ? size.rowOf(cell) == size.rowOf(origin)
            : size.columnOf(cell) == size.columnOf(origin);
        if (aligned) first = math.min(first, triggerTime(cell, origin));
      }
      hits[cell] = first;
    }
    time = fraction * end;
  }

  static const flightDuration = 1.0;
  static const rayTravel = .58;

  final double span;
  final sweeps = <int, (double, bool)>{};
  final flights = <int, double>{};
  final hits = <int, double>{};
  final foolHits = <int, double>{};
  late final double time;

  double since(double start, double duration) =>
      ((time - start) / duration).clamp(0.0, 1.0);

  double? impact(int cell, BoardPower? power) {
    if (power == BoardPower.cane) return sweeps[cell]?.$1;
    if (power == BoardPower.fool) return foolHits[cell];
    final replace = flights[cell];
    final hit = hits[cell];
    if (replace == null) return hit;
    final landing = replace + flightDuration * .78;
    return hit == null ? landing : math.min(hit, landing);
  }
}

extension on TableauPainter {
  void _paintCane(Canvas canvas, double opacity) {
    final wood = Path()
      ..moveTo(-19, 25)
      ..lineTo(11, -19)
      ..cubicTo(19, -31, 31, -20, 23, -13);
    canvas.drawPath(
      wood,
      _pen(const Color(0xFF753F2A).withValues(alpha: opacity), 7),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-20, 23)
        ..lineTo(10, -21)
        ..quadraticBezierTo(16, -29, 22, -24),
      _pen(const Color(0xFFCF8B44).withValues(alpha: opacity), 2.3),
    );
  }

  void _paintCaneMotion(Canvas canvas, Turn turn, _CaneMotion motion) {
    final stroke = turn.stroke;
    for (final MapEntry(key: origin, value: (start, horizontal))
        in motion.sweeps.entries) {
      final phase = motion.since(start, 1);
      if (phase > 0 && phase < 1) {
        _paintCaneRay(canvas, _center(origin), horizontal, phase, motion.span);
      }
    }
    for (final entry in motion.flights.entries) {
      final cell = entry.key;
      if (motion.time <= entry.value) continue;
      final fade = motion.since(
        motion.sweeps[cell]?.$1 ?? double.infinity,
        .18,
      );
      if (fade == 1) continue;
      final phase = motion.since(entry.value, _CaneMotion.flightDuration);
      final from = _center(stroke.caneLaunches[cell]!.fool);
      final to = _center(cell);
      final spin = to.dx < from.dx ? -1 : 1;
      final lift = math.min(_tile * .62, (to - from).distance * .25);
      Offset position(double t) =>
          Offset.lerp(from, to, Curves.easeOut.transform(t))! -
          Offset(0, math.sin(math.pi * t) * lift);
      final point = position(phase);
      if (phase > .08 && phase < 1) {
        canvas.drawLine(
          position(phase - .08),
          point,
          _pen(gold.withValues(alpha: .55 * (1 - phase)), 7 * (1 - phase) + 1),
        );
      }
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(spin * 2 * math.pi * phase);
      canvas.scale(
        (.4 + .6 * Curves.easeOut.transform(phase)) * (1 - .5 * fade),
      );
      _paintCane(canvas, math.min(phase * 7, 1) * (1 - fade));
      canvas.restore();
    }
    for (final entry in stroke.caneSources.entries) {
      final target = _center(turn.markersBefore[entry.key] ?? entry.key);
      for (final cell in entry.value) {
        final phase = motion.since(motion.hits[cell]! + .10, .34);
        if (phase == 0 || phase == 1) continue;
        final point = Offset.lerp(
          _center(cell),
          target,
          Curves.easeInOut.transform(phase),
        )!;
        final piece = stroke.caneCards[cell]!;
        _paintPips(
          canvas,
          artwork,
          piece.suit,
          piece.rank,
          _pipBounds(point, .48),
          opacity: Curves.easeOut.transform(math.sin(math.pi * phase)),
        );
      }
    }
  }

  void _paintCaneRay(
    Canvas canvas,
    Offset center,
    bool horizontal,
    double phase,
    double span,
  ) {
    final distance =
        span * _tile * (phase / _CaneMotion.rayTravel).clamp(0.0, 1.0);
    final axis = horizontal ? const Offset(1, 0) : const Offset(0, 1);
    final cross = Offset(-axis.dy, axis.dx);
    final near = center - axis * distance;
    final far = center + axis * distance;
    final energy =
        (1 - const Interval(.35, 1, curve: Curves.easeIn).transform(phase)) *
        (phase * 14).clamp(0.0, 1.0);
    const flare = Color(0xFFFFF6D6);
    canvas.drawLine(near, far, _pen(gold.withValues(alpha: .34 * energy), 32));
    canvas.drawLine(
      near,
      far,
      _pen(traceCopper.withValues(alpha: .88 * energy), 17),
    );
    canvas.drawLine(near, far, _pen(flare.withValues(alpha: energy), 7));

    final spark = _pen(flare.withValues(alpha: energy), 3);
    final reach = 15 * energy;
    for (final (tip, direction) in [(near, -axis), (far, axis)]) {
      final edge = tip + direction * reach;
      for (final side in [-1, 1]) {
        canvas.drawLine(
          tip - direction * reach + cross * (side * reach),
          edge,
          spark,
        );
      }
    }
  }
}
