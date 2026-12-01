import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../visuals.dart';
import 'board_footprint.dart';
import 'puzzle_deal.dart';
import 'stroke.dart';
import 'target_counter.dart';

part 'cane_motion.dart';
part 'help_board_art.dart';

const _tile = BoardStyle.tileUnits;
const _water = Color(0xFF528A8D);
const _waterline = Color(0xFFB6D6C9);

class TableauPainter extends CustomPainter {
  TableauPainter({
    required this.board,
    this.values = const {},
    this.powers = const {},
    required this.artwork,
    required this.puzzle,
    required this.path,
    required this.preview,
    required this.demonstration,
    required this.guideTime,
    required this.progress,
    this.targetPlacements = const {},
    this.devicePixelRatio = 1,
    this.turn,
    this.link,
    this.markerPositions = const {},
    this.turnProgress = 1,
    this.fadeProgress = 1,
    this.fadedCells = const [],
    this.keyboardCell,
    this.reducedMotion = false,
    this.rejected = false,
  });

  final List<Suit?> board;
  final Map<int, int> values;
  final Map<int, BoardPower> powers;
  final Artwork artwork;
  final PuzzleDefinition puzzle;
  final List<int> path;
  final Stroke? preview;
  final Stroke? demonstration;
  final double guideTime;
  final Map<int, double> progress;
  final Map<int, BoardTargetPlacement> targetPlacements;
  final double devicePixelRatio;
  final Turn? turn;
  final TargetLink? link;
  final Map<int, Offset> markerPositions;
  final double turnProgress;
  final double fadeProgress;
  final Iterable<int> fadedCells;
  final int? keyboardCell;
  final bool reducedMotion;
  final bool rejected;

  BoardSize get _size => puzzle.size;

  Offset _center(int cell) => Offset(
    (_size.columnOf(cell) + .5) * _tile,
    (_size.rowOf(cell) + .5) * _tile,
  );

  Offset _fixtureCenter(int cell) {
    final position = markerPositions[cell];
    return position == null
        ? _center(cell)
        : (position + const Offset(.5, .5)) * _tile;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    final width = _tile * _size.columns;
    final height = _tile * _size.rows;
    canvas.clipRect(Offset.zero & size);
    final footprint = BoardFootprintPainter(
      puzzle: puzzle,
      devicePixelRatio: devicePixelRatio,
    );
    footprint.paint(canvas, size);
    canvas.scale(size.width / width, size.height / height);

    final pieceBounds = footprint.playableClip(size, Size(width, height));
    for (final cell in puzzle.masked) {
      if (!puzzle.isWaterGap(cell)) {
        artwork.paint(canvas, Art.ruinedWall, origin: _center(cell));
      }
    }
    canvas.save();
    canvas.clipPath(pieceBounds, doAntiAlias: false);
    final activeTurn = turn;
    final release = BoardMotion.releaseFraction(
      activeTurn?.stroke.hasCaneMotion ?? false,
    );
    final caneMotion =
        activeTurn != null &&
            activeTurn.stroke.hasCaneMotion &&
            turnProgress < release
        ? _CaneMotion(activeTurn.stroke, _size, turnProgress / release)
        : null;
    if (activeTurn == null) {
      for (var cell = 0; cell < board.length; cell++) {
        final suit = board[cell];
        if (powers[cell] case final power?) {
          _paintPowerPiece(canvas, power, _center(cell));
        } else if (suit != null) {
          _paintPiece(canvas, suit, _center(cell), value: values[cell] ?? 1);
        }
      }
    } else {
      _paintFall(canvas, activeTurn, release, caneMotion);
    }
    canvas.restore();
    if (caneMotion != null) {
      _paintCaneMotion(canvas, activeTurn!, caneMotion);
    }
    for (final entry in puzzle.targets.entries) {
      final center = _fixtureCenter(entry.key);
      final amount = progress[entry.key]!;
      final marker = puzzle.movingMarkers[entry.key];
      final gate = marker is MarkerCircuit ? marker.gate : null;
      final waiting = gate != null && progress[gate]! < 1;
      final target = entry.value;
      canvas.save();
      if (target.kind != TargetKind.skiff) {
        canvas.clipPath(pieceBounds, doAntiAlias: false);
      }
      _paintBoardFixture(
        canvas,
        artwork,
        target,
        center,
        amount,
        placement: _placementFor(entry),
        marked: puzzle.fillTogether,
        waiting: waiting,
        cordGateProgress:
            waiting && puzzle.targets[gate]!.kind == TargetKind.cord
            ? progress[gate]
            : null,
      );
      canvas.restore();
    }
    final activeLink = link;
    if (activeLink != null) _paintLink(canvas, activeLink);
    if (fadeProgress < 1) {
      final strength = 1 - Curves.easeOut.transform(fadeProgress);
      final halo = _pen(
        gold.withValues(alpha: strength * BoardStyle.fadeHaloOpacity),
        BoardStyle.fadeHaloStroke,
      );
      for (final cell in fadedCells) {
        canvas.drawCircle(
          _center(cell) - const Offset(0, 7),
          BoardStyle.fadeHaloRadius + BoardStyle.fadeHaloTravel * strength,
          halo,
        );
      }
    }
    if (activeTurn == null) {
      if (demonstration != null && path.isEmpty) {
        _paintDemonstration(canvas, demonstration!);
      }
      if (path.isNotEmpty) {
        canvas.save();
        if (puzzle.rankLimit == null || preview == null || preview!.isShape) {
          canvas.clipPath(pieceBounds, doAntiAlias: false);
        }
        final diagonal =
            puzzle.allowsDiamonds &&
            path.length > 1 &&
            _size.strokeAxis(path[0], path[1]) == StrokeAxis.diagonal;
        _paintStroke(
          canvas,
          preview?.path ?? path,
          rejected ? rust : const Color(0xFFA2462C),
          markPieces: !diagonal && demonstration?.isDiamond != true,
          hops: puzzle.rankLimit != null && preview?.isShape == false,
        );
        canvas.restore();
        final stroke = preview;
        if (stroke != null && stroke.isDiamond) {
          for (final cell in stroke.cleared) {
            canvas.drawCircle(_center(cell), 39, _pen(traceCopper, 3));
          }
        }
        if (stroke != null) {
          _paintPowerPreview(canvas, stroke);
        }
        if (stroke != null && !stroke.isShape) {
          for (final MapEntry(key: cell, value: rank) in {
            ...stroke.packed,
            if (stroke.delivery != null) stroke.cards.last: ?stroke.card,
          }.entries) {
            final point = _center(cell);
            canvas.drawCircle(point, 36, Paint()..color = paleGold);
            _paintPips(
              canvas,
              artwork,
              board[cell] ?? stroke.suit,
              rank,
              _pipBounds(point),
            );
          }
          _paintAim(canvas, stroke, traceCopper);
          for (final MapEntry(key: cell, value: piece)
              in stroke.effect.entries) {
            final point = _center(cell);
            canvas.drawCircle(
              point,
              36,
              Paint()..color = paleGold.withValues(alpha: .85),
            );
            _paintPips(
              canvas,
              artwork,
              piece.suit,
              piece.rank,
              _pipBounds(point),
            );
          }
          if (puzzle.markerPowers && stroke.delivery != null) {
            for (final cell in stroke.cleared.difference(stroke.path.toSet())) {
              canvas.drawCircle(_center(cell), 36, _pen(rust, 4));
            }
          }
        }
      }
    }
    if (keyboardCell != null) {
      canvas.drawRect(
        Rect.fromCenter(center: _center(keyboardCell!), width: 92, height: 92),
        _pen(blue, 4),
      );
    }
    canvas.restore();
  }

  void _paintPiece(
    Canvas canvas,
    Suit suit,
    Offset point, {
    double scale = 1,
    double opacity = 1,
    int value = 1,
  }) {
    if (value > 1) {
      _paintPips(
        canvas,
        artwork,
        suit,
        value,
        _pipBounds(point, scale),
        opacity: opacity,
      );
      return;
    }
    final pieceScale = scale * BoardStyle.pieceScale;
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: point - _suitSilhouette(suit).center * pieceScale,
      scale: pieceScale,
      opacity: opacity,
    );
  }

  BoardTargetPlacement _placementFor(MapEntry<int, PuzzleTarget> entry) =>
      targetPlacements[entry.key] ??
      (entry.value.isExact
          ? BoardTargetPlacement.exact
          : BoardTargetPlacement.footer);

  void _paintLink(Canvas canvas, TargetLink link) {
    final stroke = turn?.stroke;
    final sharing =
        stroke != null && !stroke.isShape && stroke.gains.length > 1;
    final connecting = stroke?.linkedTargets.isNotEmpty ?? false;
    final flash = reducedMotion || !(sharing || connecting)
        ? 0.0
        : math.sin(math.pi * turnProgress);
    final color = Color.lerp(blue, const Color(0xFF2F97BC), flash)!;
    final points = link.cells.map(_fixtureCenter).toList();
    canvas.save();
    for (final entry in puzzle.targets.entries) {
      final center = _fixtureCenter(entry.key);
      final origin = center - const Offset(_tile / 2, _tile / 2);
      canvas.clipRect(
        targetCellRect(
          _placementFor(entry).suitBounds,
          _tile,
          origin: origin,
        ).inflate(1),
        clipOp: ClipOp.difference,
      );
    }
    const ringRadius = 42.0;
    final ring = _pen(color, 3 + flash * 2);
    for (final point in points) {
      canvas.drawCircle(point, ringRadius, ring);
    }
    final connections = points.length == 2 ? 1 : points.length;
    for (var i = 0; i < connections; i++) {
      final from = points[i];
      final to = points[(i + 1) % points.length];
      final direction = (to - from) / (to - from).distance;
      final normal = Offset(-direction.dy, direction.dx);
      final start = from + direction * ringRadius;
      final end = to - direction * ringRadius;
      final bolt = _path([
        start,
        Offset.lerp(start, end, .32)! + normal * 11,
        Offset.lerp(start, end, .43)! - normal * 9,
        Offset.lerp(start, end, .68)! + normal * 12,
        end,
      ]);
      canvas.drawPath(bolt, _pen(paper, 7));
      canvas.drawPath(bolt, _pen(color, 3 + flash * 2));
    }
    canvas.restore();
  }

  void _paintPowerPiece(
    Canvas canvas,
    BoardPower power,
    Offset point, {
    double scale = 1,
    double opacity = 1,
  }) {
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.scale(scale);
    if (power == BoardPower.fool) {
      final plaque = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-30, -35, 60, 70),
        const Radius.circular(11),
      );
      canvas.drawRRect(
        plaque,
        Paint()..color = paleGold.withValues(alpha: opacity),
      );
      canvas.drawRRect(plaque, _pen(blue.withValues(alpha: opacity), 3.2));
      artwork.paint(
        canvas,
        Art.fool,
        origin: const Offset(0, 25),
        scale: .74,
        opacity: opacity,
      );
    } else {
      _paintCane(canvas, opacity);
    }
    canvas.restore();
  }

  void _paintPowerPreview(Canvas canvas, Stroke stroke) {
    for (final cell in stroke.caneLines) {
      canvas.drawCircle(
        _center(cell),
        37,
        _pen(blue.withValues(alpha: .75), 3),
      );
    }
    for (final cell in stroke.powerReplacements) {
      canvas.drawCircle(_center(cell), 32, _pen(gold, 4));
    }
  }

  void _paintFall(
    Canvas canvas,
    Turn turn,
    double release,
    _CaneMotion? caneMotion,
  ) {
    if (turnProgress < release) {
      final fraction = turnProgress / release;
      final dissolve = caneMotion == null
          ? fraction
          : (fraction * 3).clamp(0.0, 1.0);
      final rectangle = turn.stroke.isRectangle;
      for (var cell = 0; cell < turn.before.length; cell++) {
        final suit = turn.before[cell];
        final consumed =
            turn.stroke.cleared.contains(cell) ||
            turn.stroke.powerReplacements.contains(cell);
        final power = turn.powersBefore[cell];
        final impact = caneMotion?.impact(cell, power);
        final disappearance = !consumed
            ? 0.0
            : impact == null
            ? dissolve
            : caneMotion!.since(impact, .22);
        if (disappearance == 1) continue;
        if (power != null) {
          _paintPowerPiece(
            canvas,
            power,
            _center(cell),
            scale: 1 - .57 * disappearance,
            opacity: 1 - disappearance,
          );
        }
        if (suit == null) continue;
        if (consumed) {
          final size = 1 - .57 * disappearance;
          _paintPiece(
            canvas,
            suit,
            _center(cell),
            scale: size,
            opacity: 1 - disappearance,
            value: turn.valuesBefore[cell] ?? 1,
          );
          if (impact == null &&
              !turn.stroke.isDiamond &&
              (!rectangle || turn.stroke.path.contains(cell))) {
            canvas.drawCircle(
              _center(cell),
              22 + dissolve * 15,
              _pen(gold.withValues(alpha: 1 - dissolve), 2.4),
            );
          }
        } else {
          _paintPiece(
            canvas,
            suit,
            _center(cell),
            value: turn.valuesBefore[cell] ?? 1,
          );
        }
      }
      if (turn.stroke.aimedCell case final aim? when dissolve < 1) {
        final point = Offset.lerp(
          _center(turn.stroke.cards.last),
          _center(aim),
          dissolve,
        )!;
        if (turn.stroke.delivery != null || turn.stroke.deliveries.isNotEmpty) {
          final rank =
              turn.stroke.card ?? turn.valuesBefore[turn.stroke.path.last] ?? 1;
          _paintPips(
            canvas,
            artwork,
            turn.stroke.suit,
            rank,
            _pipBounds(point, .8),
          );
        } else if (turn.stroke.suit == Suit.cup) {
          artwork.paint(
            canvas,
            (puzzle.targets[aim] ??
                            puzzle.targets[turn.stroke.gains.keys.first])!
                        .kind ==
                    TargetKind.lantern
                ? Art.oilDrop
                : Art.waterDrop,
            origin: point,
          );
        } else if (turn.stroke.suit == Suit.sword) {
          artwork.paint(canvas, Art.sword, origin: point, scale: .75);
        } else if (turn.stroke.suit == Suit.coin) {
          artwork.paint(canvas, Art.coin, origin: point, scale: .68);
        } else {
          canvas.drawCircle(point, 12, Paint()..color = paleGold);
        }
      }
      return;
    }
    final swaps = turn.markerSwaps;
    final fallEnd = swaps.isEmpty ? 1.0 : BoardMotion.markerSwapStart(release);
    final t = ((turnProgress - release) / (fallEnd - release)).clamp(0.0, 1.0);
    final eased = 1 - math.pow(1 - t, 2).toDouble();
    for (final tile in turn.falls) {
      var point = Offset(
        (tile.column + .5) * _tile,
        (tile.fromRow + (tile.toRow - tile.fromRow) * eased + .5) * _tile,
      );
      var cell = _size.cellAt(tile.column, tile.toRow);
      for (final (index, swap) in swaps.indexed) {
        if (cell != swap.to) continue;
        final fraction = BoardMotion.markerSwapProgress(
          turnProgress,
          index,
          swaps.length,
          release: release,
        );
        point = Offset.lerp(point, _center(swap.from), fraction)!;
        if (fraction < 1) break;
        cell = swap.from;
      }
      if (tile.power case final power?) {
        _paintPowerPiece(canvas, power, point);
      } else {
        _paintPiece(canvas, tile.suit!, point, value: tile.value);
      }
    }
  }

  void _paintDemonstration(Canvas canvas, Stroke clue) {
    _paintPowerPreview(canvas, clue);
    final points = clue.path.map(_center).toList();
    if (clue.merge case final merge? when puzzle.rankLimit != null) {
      final secondTap =
          reducedMotion ||
          guideTime >= BoardMotion.guideLead + BoardMotion.guideStep;
      final point = secondTap ? points.last : points.first;
      for (final center in points) {
        canvas.drawCircle(center, 39, _pen(blue, center == point ? 5 : 2));
      }
      if (secondTap) {
        canvas.drawCircle(point, 35, Paint()..color = paleGold);
        _paintPips(canvas, artwork, clue.suit, merge.value, _pipBounds(point));
      }
      _paintHand(canvas, point);
      return;
    }
    final guide = clue.card == null ? _path(points) : _hopPath(points);
    final metric = guide.computeMetrics().single;
    final guideInk = _pen(blue.withValues(alpha: .68), 4);
    for (var index = 0.0; index < metric.length; index += 20) {
      canvas.drawPath(
        metric.extractPath(index, math.min(index + 10, metric.length)),
        guideInk,
      );
    }
    final corners = clue.isShape
        ? points.take(points.length - 1)
        : [points.first, points.last];
    if (!clue.isDiamond) {
      for (final corner in corners) {
        canvas.drawCircle(corner, 38, _pen(blue.withValues(alpha: .55), 2.6));
      }
    }
    final progress = reducedMotion
        ? 0.0
        : ((guideTime - BoardMotion.guideLead) /
                  ((points.length - 1) * BoardMotion.guideStep))
              .clamp(0.0, 1.0);
    final segment = math.min(
      points.length - 2,
      (progress * (points.length - 1)).floor(),
    );
    final tip = Offset.lerp(
      points[segment],
      points[segment + 1],
      progress * (points.length - 1) - segment,
    )!;
    final active = _path([...points.take(segment + 1), tip]);
    canvas.drawPath(active, _pen(blue, 6));
    if (clue.card case final card?
        when clue.delivery != null && (progress >= 1 || reducedMotion)) {
      final point = _center(clue.cards.last);
      canvas.drawCircle(point, 36, Paint()..color = paleGold);
      _paintPips(canvas, artwork, clue.suit, card, _pipBounds(point));
    }
    if (clue.aimedCell != null) {
      _paintAim(canvas, clue, rust);
    } else if (!clue.isShape || reducedMotion) {
      _arrow(canvas, points[points.length - 2], points.last, blue, .5);
    }
    _paintHand(canvas, tip);
  }

  void _paintHand(Canvas canvas, Offset tip) {
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    if (tip.dx > _tile * _size.columns - 60) canvas.scale(-1, 1);
    if (tip.dy > _tile * _size.rows - 60) canvas.scale(1, -1);
    canvas.scale(.80);
    artwork.paint(canvas, Art.hand, origin: const Offset(2, 3), opacity: .24);
    artwork.paint(canvas, Art.hand);
    canvas.restore();
  }

  void _paintStroke(
    Canvas canvas,
    List<int> cells,
    Color color, {
    required bool markPieces,
    required bool hops,
  }) {
    final points = cells.map(_center).toList();
    final outline = hops ? _hopPath(points) : _path(points);
    const halo = Color(0xFFFFF3D8);
    canvas.drawPath(outline, _pen(halo, 12));
    canvas.drawPath(outline, _pen(color, 6));
    if (!markPieces) return;
    for (final cell in cells) {
      if (puzzle.masked.contains(cell)) continue;
      final point = _center(cell);
      canvas.drawCircle(
        point,
        39,
        Paint()..color = paleGold.withValues(alpha: .24),
      );
      canvas.drawCircle(point, 39, _pen(halo, 5));
      canvas.drawCircle(point, 39, _pen(color, 2.6));
    }
  }

  void _paintAim(Canvas canvas, Stroke stroke, Color color) {
    final aim = stroke.aimedCell;
    if (aim == null) return;
    final from = _center(stroke.cards.last);
    final to = _center(aim);
    final fraction = 1 - 25 / (to - from).distance;
    _arrow(canvas, from, to, color, fraction, scale: 1.2);
  }

  @override
  bool shouldRepaint(TableauPainter oldDelegate) => true;
}

Path _hopPath(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 1; i < points.length; i++) {
    final from = points[i - 1];
    final to = points[i];
    final step = to - from;
    if (step.distance <= _tile * 1.01) {
      path.lineTo(to.dx, to.dy);
      continue;
    }
    final lift = Offset(-step.dy.abs(), -step.dx.abs()) * .32;
    final control = from + step / 2 + lift;
    path.quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
  }
  return path;
}

Rect _pipBounds(Offset center, [double scale = 1]) =>
    Rect.fromCenter(center: center, width: 77 * scale, height: 77 * scale);

void _paintPips(
  Canvas canvas,
  Artwork artwork,
  Suit suit,
  int rank,
  Rect bounds, {
  double opacity = 1,
}) {
  const spread = .28;
  const fiveSpread = 1 / 3;
  final positions = switch (rank) {
    1 => const [Offset.zero],
    2 => const [Offset(0, -spread), Offset(0, spread)],
    3 => const [
      Offset(0, -spread),
      Offset(-spread, spread),
      Offset(spread, spread),
    ],
    4 => const [
      Offset(-spread, -spread),
      Offset(spread, -spread),
      Offset(-spread, spread),
      Offset(spread, spread),
    ],
    _ => const [
      Offset(-fiveSpread, -fiveSpread),
      Offset(fiveSpread, -fiveSpread),
      Offset.zero,
      Offset(-fiveSpread, fiveSpread),
      Offset(fiveSpread, fiveSpread),
    ],
  };
  final extent = switch (rank) {
    1 => .68,
    2 => .42,
    5 => .25,
    _ => .40,
  };
  final silhouette = _suitSilhouette(suit);
  final scale = bounds.shortestSide * extent / silhouette.longestSide;
  for (final position in positions) {
    final center =
        bounds.center +
        Offset(position.dx * bounds.width, position.dy * bounds.height);
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: center - silhouette.center * scale,
      scale: scale,
      opacity: opacity,
    );
  }
}

Rect _boardFixtureBounds(Offset center) => Rect.fromCenter(
  center: center,
  width: _tile,
  height: _tile,
).deflate(_tile * BoardStyle.fixtureInset);

Rect _fixtureSuitBounds(Offset center) {
  final bounds = _boardFixtureBounds(center);
  return Rect.fromLTWH(bounds.right - 47, bounds.top, 47, 38);
}

void _paintFixtureSuit(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center, {
  bool complete = false,
  bool highlight = false,
}) {
  final bounds = _fixtureSuitBounds(center);
  if (highlight) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, const Radius.circular(7)),
      _pen(gold, 1.5),
    );
  }
  _paintPips(
    canvas,
    artwork,
    target.suit,
    target.requirements.values.singleOrNull ?? 1,
    bounds.deflate(2),
    opacity: complete ? .55 : 1,
  );
}

class RankedPipsPainter extends CustomPainter {
  const RankedPipsPainter(
    this.artwork,
    this.suit,
    this.rank, {
    this.opacity = 1,
  });

  final Artwork artwork;
  final Suit suit;
  final int rank;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    _paintPips(
      canvas,
      artwork,
      suit,
      rank,
      Offset.zero & size,
      opacity: opacity,
    );
  }

  @override
  bool shouldRepaint(RankedPipsPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      suit != oldDelegate.suit ||
      rank != oldDelegate.rank ||
      opacity != oldDelegate.opacity;
}

class SuitPainter extends CustomPainter {
  const SuitPainter(this.artwork, this.suits);

  final Artwork artwork;
  final Set<Suit> suits;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = suits.length == 1 ? 1 : 2;
    final rows = (suits.length + columns - 1) ~/ columns;
    final pitch = size.shortestSide / columns;
    final center = size.center(Offset.zero);
    for (final (index, suit) in suits.indexed) {
      final row = index ~/ columns;
      final inRow = math.min(columns, suits.length - row * columns);
      artwork.paint(
        canvas,
        _suitArt(suit),
        origin:
            center +
            Offset(
              (index % columns + .5 - inRow / 2) * pitch,
              (row + .5 - rows / 2) * pitch,
            ),
        scale: pitch / 60,
      );
    }
  }

  @override
  bool shouldRepaint(SuitPainter oldDelegate) =>
      artwork != oldDelegate.artwork || !setEquals(suits, oldDelegate.suits);
}

Rect _suitSilhouette(Suit suit) => switch (suit) {
  Suit.wand => const Rect.fromLTRB(-18, -25.4, 24.5, 25.4),
  Suit.cup => const Rect.fromLTRB(-21.4, -13.25, 21.4, 25),
  Suit.sword => const Rect.fromLTRB(-17, -26.6, 16.1, 26.1),
  Suit.coin => const Rect.fromLTRB(-20.9, -20.75, 20.9, 22.5),
};

class ScoringSuitPainter extends CustomPainter {
  const ScoringSuitPainter(this.artwork, this.suit);

  final Artwork artwork;
  final Suit suit;

  Rect get _bounds => _suitSilhouette(suit);

  double _scaleFor(double height) => height * .8 / _bounds.longestSide;

  double widthFor(double height) => _bounds.width * _scaleFor(height);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = _scaleFor(size.height);
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: size.center(Offset.zero) - _bounds.center * scale,
      scale: scale,
    );
  }

  @override
  bool shouldRepaint(ScoringSuitPainter oldDelegate) =>
      artwork != oldDelegate.artwork || suit != oldDelegate.suit;
}

void _paintSkiffFixture(
  Canvas canvas,
  Artwork artwork,
  Offset center,
  double fare, {
  required bool waiting,
  bool onBoard = false,
  bool inner = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (onBoard) {
    canvas.drawPath(
      Path()
        ..moveTo(-33, 7)
        ..quadraticBezierTo(-17, 17, 3, 14)
        ..moveTo(8, 14)
        ..quadraticBezierTo(23, 12, 32, 5),
      _pen(_waterline.withValues(alpha: .72), 2.3),
    );
    canvas.rotate(-math.pi / 9);
  }

  final opacity = waiting ? (onBoard ? .86 : .65) : 1.0;
  Color finish(Color color) => color.withValues(alpha: opacity);
  final hull = Path()
    ..moveTo(-29, -8)
    ..cubicTo(-12, -17, 17, -16, 35, -5)
    ..cubicTo(24, 8, 3, 16, -22, 13)
    ..quadraticBezierTo(-33, 9, -29, -8)
    ..close();
  canvas.drawPath(hull, Paint()..color = finish(const Color(0xFFD6A060)));
  canvas.drawPath(hull, _pen(finish(const Color(0xFF3B2B21)), 3.5));

  final gunwale = Path()
    ..moveTo(-26, -6)
    ..cubicTo(-12, -13, 14, -13, 29, -5)
    ..cubicTo(18, 3, 1, 9, -23, 7)
    ..quadraticBezierTo(-28, 5, -26, -6)
    ..close();
  canvas.drawPath(gunwale, Paint()..color = finish(const Color(0xFF634334)));
  canvas.drawPath(gunwale, _pen(finish(const Color(0xFFF1C481)), 2));

  final sheer = Path()
    ..moveTo(-24, 10)
    ..quadraticBezierTo(4, 15, 26, 3);
  canvas.drawPath(sheer, _pen(finish(const Color(0xFF855632)), 2.4));

  canvas.save();
  canvas.clipPath(gunwale);
  final planks = _pen(finish(const Color(0xFFAD7246)), 1.7);
  canvas.drawLine(const Offset(-24, 4), const Offset(26, -4), planks);
  final thwarts = _pen(
    finish(inner ? const Color(0xFF8DC3BD) : const Color(0xFFEBC18A)),
    4,
  );
  canvas.drawLine(const Offset(-13, -11), const Offset(-12, 7), thwarts);
  canvas.drawLine(const Offset(8, -11), const Offset(11, 5), thwarts);
  canvas.restore();
  canvas.restore();

  if (!onBoard && fare > 0) {
    artwork.paint(
      canvas,
      Art.coin,
      origin: center.translate(1, -4),
      scale: .32,
    );
  }
}

void _paintFixture(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center,
  double amount, {
  bool marked = false,
  bool waiting = false,
  bool showAim = true,
}) {
  switch (target.kind) {
    case TargetKind.marker:
      {
        _marker(canvas, artwork, center, 24, amount);
      }
    case TargetKind.lantern:
      _lantern(
        canvas,
        artwork,
        center,
        target.aimDirection == null ? 1 : .85,
        amount,
      );
    case TargetKind.inlet when target.label == TargetLabel.landingBasin:
      _landingBasin(canvas, center, 1, amount);
    case TargetKind.inlet:
      _inlet(canvas, center, 1, amount, marked: marked);
    case TargetKind.cord:
      _cord(
        canvas,
        center,
        amount,
        target.label == TargetLabel.sternCord ? _water : gold,
      );
    case TargetKind.pan:
      _scalePan(canvas, center, amount);
    case TargetKind.bell:
      _bell(canvas, center, rung: amount >= 1);
    case TargetKind.barrel:
      _barrel(canvas, center, 1, amount);
    case TargetKind.skiff:
      _paintSkiffFixture(
        canvas,
        artwork,
        center,
        amount,
        waiting: waiting,
        onBoard: true,
        inner: target.label == TargetLabel.innerTender,
      );
  }
  if (showAim) _paintFixtureAim(canvas, target, center);
}

void _paintBoardFixture(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center,
  double amount, {
  BoardTargetPlacement? placement,
  bool marked = false,
  bool waiting = false,
  double? cordGateProgress,
}) {
  final scale = switch (target.kind) {
    TargetKind.marker => 1.44,
    TargetKind.lantern => 1.52,
    TargetKind.inlet when target.label == TargetLabel.landingBasin => 1.32,
    TargetKind.inlet || TargetKind.cord || TargetKind.barrel => 1.72,
    TargetKind.pan => 1.68,
    TargetKind.bell => 1.42,
    TargetKind.skiff => 1.5,
  };
  final tile = _boardFixtureBounds(center);
  if (target.kind != TargetKind.skiff) {
    final marker = RRect.fromRectAndRadius(tile, Radius.circular(10));
    canvas.drawRRect(
      marker,
      Paint()..color = Color.lerp(paper, paleGold, .35)!,
    );
    canvas.drawRRect(marker, _pen(mutedInk, 2.4));
  }
  final area = placement?.fixtureBounds;
  final bounds = area == null
      ? tile
      : targetCellRect(
          area,
          _tile,
          origin: center - const Offset(_tile / 2, _tile / 2),
        );
  final fit = bounds.shortestSide / tile.shortestSide;
  canvas.save();
  canvas.clipRect(bounds);
  canvas.translate(bounds.center.dx, bounds.center.dy);
  canvas.scale(fit);
  canvas.save();
  canvas.translate(0, -3);
  canvas.scale(scale * (1 - BoardStyle.fixtureInset));
  _paintFixture(
    canvas,
    artwork,
    target,
    Offset.zero,
    amount,
    marked: marked,
    waiting: waiting,
    showAim: false,
  );
  canvas.restore();
  if (target.kind == TargetKind.barrel && cordGateProgress != null) {
    final rail = _pen(ink.withValues(alpha: 1 - cordGateProgress), 3.5);
    const foot = Offset(0, 14);
    for (final x in [-21.0, 0.0, 21.0]) {
      canvas.drawLine(foot.translate(x, 0), foot.translate(x, -23), rail);
    }
    canvas.drawLine(foot.translate(-21, -4), foot.translate(21, -4), rail);
  }
  canvas.restore();
  _paintFixtureAim(canvas, target, center);
}

void _paintFixtureAim(Canvas canvas, PuzzleTarget target, Offset center) {
  final aim = target.aimDirection;
  if (aim != null) {
    final direction = Offset(aim.dx.toDouble(), aim.dy.toDouble());
    _arrow(
      canvas,
      center - direction * 40,
      center - direction * 24,
      blue,
      1,
      scale: .65,
    );
  }
}

Art _suitArt(Suit suit) => switch (suit) {
  Suit.wand => Art.wand,
  Suit.cup => Art.cup,
  Suit.sword => Art.sword,
  Suit.coin => Art.coin,
};

void _bell(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  required bool rung,
  double swing = 0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  if (rung) {
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(24 * side, -7),
        Offset(31 * side, -11),
        _pen(gold, 3),
      );
      canvas.drawLine(
        Offset(25 * side, 4),
        Offset(33 * side, 5),
        _pen(gold, 3),
      );
    }
  }
  canvas.translate(0, -22);
  canvas.rotate(swing);
  canvas.translate(0, 22);
  canvas.drawCircle(const Offset(0, -23), 4, _pen(ink, 2.5));
  canvas.drawCircle(const Offset(0, 15), 5, Paint()..color = ink);
  final shell = Path()
    ..moveTo(-20, 12)
    ..quadraticBezierTo(-13, 5, -12, -7)
    ..quadraticBezierTo(-11, -19, 0, -19)
    ..quadraticBezierTo(11, -19, 12, -7)
    ..quadraticBezierTo(13, 5, 20, 12)
    ..close();
  canvas.drawPath(shell, Paint()..color = rung ? paleGold : gold);
  canvas.drawPath(shell, _pen(ink, 2.5));
  canvas.drawPath(
    _path(const [Offset(-7, -11), Offset(-9, -2), Offset(-11, 5)]),
    _pen(paleGold, 2.5),
  );
  canvas.restore();
}

void _marker(
  Canvas canvas,
  Artwork artwork,
  Offset point,
  double radius,
  double fraction,
) {
  canvas.save();
  canvas.translate(point.dx, point.dy);
  canvas.scale(radius / 24);
  artwork.paint(canvas, Art.marker);
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 20)),
  );
  _rect(canvas, -20, 20 - fraction * 40, 40, fraction * 40, paleGold);
  canvas.restore();
  final diamond = Path()
    ..addPolygon(const [
      Offset(0, -10),
      Offset(8, 0),
      Offset(0, 10),
      Offset(-8, 0),
    ], true);
  canvas.drawPath(diamond, Paint()..color = const Color(0xFFF9E6AD));
  canvas.drawPath(diamond, _pen(const Color(0xFF4F3427), 1.65));
  canvas.restore();
}

void _lantern(
  Canvas canvas,
  Artwork artwork,
  Offset center,
  double scale,
  double light,
) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  if (light > 0) {
    canvas.drawCircle(
      Offset.zero,
      24,
      Paint()..color = gold.withValues(alpha: .2 * light),
    );
  }
  artwork.paint(canvas, Art.lantern);
  _polygon(canvas, [
    -12,
    13 - 22 * light,
    12,
    13 - 22 * light,
    10,
    13,
    -10,
    13,
  ], paleGold);
  canvas.drawLine(const Offset(0, -8), const Offset(0, 14), _pen(ink, 2));
  canvas.restore();
}

void _barrel(Canvas canvas, Offset center, double scale, double water) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  final shell = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-23, -19, 46, 38),
    const Radius.circular(10),
  );
  canvas.drawRRect(shell, Paint()..color = gold);
  canvas.save();
  canvas.clipRRect(shell);
  _rect(canvas, -23, 18 - water * 36, 46, water * 36, _water);
  for (final x in [-8.0, 8.0]) {
    canvas.drawLine(
      Offset(x, -20),
      Offset(x, 20),
      _pen(ink.withValues(alpha: .38), 2),
    );
  }
  canvas.restore();
  canvas.drawRRect(shell, _pen(ink, 3));
  for (final y in [-11.0, 11.0]) {
    canvas.drawLine(Offset(-21, y), Offset(21, y), _pen(ink, 3));
  }
  canvas.restore();
}

void _landingBasin(Canvas canvas, Offset center, double scale, double water) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);

  final bowl = Path()
    ..moveTo(-33, -11)
    ..cubicTo(-30, 5, -23, 15, -13, 18)
    ..quadraticBezierTo(0, 21, 13, 18)
    ..cubicTo(23, 15, 30, 5, 33, -11)
    ..close();
  canvas.drawPath(bowl, Paint()..color = const Color(0xFFA97850));
  canvas.drawPath(bowl, _pen(ink, 2.5));

  const rim = Rect.fromLTRB(-33, -23, 33, 1);
  const opening = Rect.fromLTRB(-27, -18, 27, -4);
  canvas.drawOval(rim, Paint()..color = const Color(0xFFE1BD83));
  canvas.drawOval(opening, Paint()..color = const Color(0xFF4F4338));
  if (water > 0) {
    final spread = math.sqrt(water);
    final surface = Rect.fromCenter(
      center: Offset(0, -8 - 3 * water),
      width: 53 * spread,
      height: 13 * spread,
    );
    canvas.drawOval(surface, Paint()..color = _water);
    canvas.drawArc(
      surface,
      math.pi * 1.13,
      math.pi * .49,
      false,
      _pen(_waterline, 1.4),
    );
  }
  canvas.drawOval(rim, _pen(ink, 2.5));
  canvas.restore();
}

void _inlet(
  Canvas canvas,
  Offset center,
  double scale,
  double water, {
  bool marked = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  RRect basin(Rect rect) =>
      RRect.fromRectAndRadius(rect, const Radius.circular(3));
  final frame = basin(const Rect.fromLTRB(-24, -19, 24, 19));
  final channel = basin(const Rect.fromLTRB(-15, -11, 15, 14));
  canvas.drawRRect(frame, Paint()..color = const Color(0xFFBAA17A));
  canvas.drawRRect(frame, _pen(ink, 2));
  canvas.drawLine(
    const Offset(-18, -14),
    const Offset(18, -14),
    _pen(paper, 1.5),
  );
  canvas.drawRRect(channel, Paint()..color = const Color(0xFF33423E));
  const mark = -2.5;
  const bottom = 14.0;
  final surface = bottom - (marked ? bottom - mark : 25) * water;
  if (water > 0) {
    canvas.save();
    canvas.clipRRect(channel);
    _rect(canvas, -16, surface, 32, bottom - surface, _water);
    canvas.drawLine(
      Offset(-14, surface + 1),
      Offset(14, surface + 1),
      _pen(_waterline, 2),
    );
    canvas.restore();
  }
  if (marked) {
    for (final x in [-15.0, 9.0]) {
      canvas.drawLine(Offset(x, mark), Offset(x + 6, mark), _pen(paleGold, 2));
    }
    final floatHeight = (surface - 2).clamp(-8.0, 10.0);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, floatHeight), width: 13, height: 5),
      Paint()..color = paleGold,
    );
  }
  canvas.drawRRect(channel, _pen(ink, 1.5));
  canvas.restore();
}

void _cord(Canvas canvas, Offset center, double cut, Color color) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTRB(-25, -19, 25, 19),
      const Radius.circular(3),
    ),
    Paint()..color = ink,
  );
  for (final x in [-17.0, 17.0]) {
    canvas.drawCircle(Offset(x, 0), 5, Paint()..color = paleGold);
  }
  for (var strand = 0; strand < 5; strand++) {
    if (strand < (1 - cut) * 5) {
      final y = (strand - 2) * 3.0;
      canvas.drawLine(Offset(-17, y), Offset(17, y), _pen(color, 2));
    }
  }
  if (cut == 1) {
    canvas.drawLine(const Offset(-17, 0), const Offset(-8, 9), _pen(color, 2));
    canvas.drawLine(const Offset(17, 0), const Offset(8, -9), _pen(color, 2));
  }
  canvas.restore();
}

void _scalePan(Canvas canvas, Offset center, double fill) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  final hanger = _path([
    const Offset(-24, 10),
    const Offset(0, -17),
    const Offset(24, 10),
  ]);
  canvas.drawPath(hanger, _pen(ink, 3.5));
  canvas.drawPath(hanger, _pen(gold, 1.6));
  final bowl = Path()
    ..moveTo(-25, 10)
    ..lineTo(25, 10)
    ..quadraticBezierTo(20, 24, 0, 25)
    ..quadraticBezierTo(-20, 24, -25, 10)
    ..close();
  canvas.drawPath(bowl, Paint()..color = gold);
  canvas.drawPath(bowl, _pen(ink, 2.5));
  if (fill > 0) {
    final stack = RRect.fromRectAndRadius(
      Rect.fromLTRB(-11, 9 - 17 * fill, 11, 10),
      const Radius.circular(2),
    );
    canvas.drawRRect(stack, Paint()..color = paleGold);
    canvas.drawRRect(stack, _pen(ink, 2));
    for (var y = 5.0; y > stack.top + 2; y -= 4) {
      canvas.drawLine(Offset(-9, y), Offset(9, y), _pen(gold, 1.3));
    }
  }
  canvas.restore();
}

void _arrow(
  Canvas canvas,
  Offset a,
  Offset b,
  Color color,
  double fraction, {
  double scale = 1,
}) {
  final direction = (b - a) / (b - a).distance;
  final normal = Offset(-direction.dy, direction.dx);
  final tip = Offset.lerp(a, b, fraction)!;
  final back = tip - direction * (10 * scale);
  final wing = normal * (8 * scale);
  final stem = _path([tip - direction * (21 * scale), tip]);
  final head = _path([back + wing, tip, back - wing]);
  final outline = _pen(paper, 12 * scale);
  final fill = _pen(color, 5 * scale);
  canvas.drawPath(stem, outline);
  canvas.drawPath(head, outline);
  canvas.drawPath(stem, fill);
  canvas.drawPath(head, fill);
}

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Path _path(List<Offset> points) => Path()..addPolygon(points, false);

void _rect(Canvas canvas, double x, double y, double w, double h, Color color) {
  canvas.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
}

void _polygon(Canvas canvas, List<double> coordinates, Color color) {
  final path = Path()
    ..addPolygon([
      for (var i = 0; i < coordinates.length; i += 2)
        Offset(coordinates[i], coordinates[i + 1]),
    ], true);
  canvas.drawPath(path, Paint()..color = color);
}
