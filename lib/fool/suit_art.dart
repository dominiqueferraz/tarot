import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../artwork.dart';

import 'puzzle_definition.dart';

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
    10 => [
      for (final y in [-.36, -.18, 0.0, .18, .36])
        for (final x in [-spread, spread]) Offset(x, y),
    ],
    9 => [
      for (final y in [-.31, 0.0, .31])
        for (final x in [-.31, 0.0, .31]) Offset(x, y),
    ],
    8 => [
      for (final y in [-.33, -.11, .11, .33])
        for (final x in [-spread, spread]) Offset(x, y),
    ],
    6 || 7 => [
      if (rank == 7) Offset.zero,
      Offset(-spread, -fiveSpread),
      Offset(spread, -fiveSpread),
      Offset(-spread, 0),
      Offset(spread, 0),
      Offset(-spread, fiveSpread),
      Offset(spread, fiveSpread),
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
    5 || 6 => .25,
    7 => .235,
    8 || 9 => .20,
    10 => .17,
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

Rect _suitSilhouette(Suit suit) {
  final art = _suitArt(suit);
  return (-art.pivot & art.rasterSize).deflate(.55);
}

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

Art _suitArt(Suit suit) => switch (suit) {
  Suit.wand => Art.wand,
  Suit.cup => Art.cup,
  Suit.sword => Art.sword,
  Suit.coin => Art.coin,
};
