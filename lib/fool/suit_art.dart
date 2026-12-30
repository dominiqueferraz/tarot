import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../artwork.dart';

import 'puzzle_definition.dart';

class SuitPainter extends CustomPainter {
  const SuitPainter(this.artwork, this.suits);

  final Artwork artwork;
  final Set<Suit> suits;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = suits.length == 1 ? 1 : 2;
    final rows = (suits.length + columns - 1) ~/ columns;
    final pitch = size.shortestSide / columns;
    final boost = ((48 - pitch) / 12).clamp(0.0, 1.0);
    final scale = pitch / 60 * (1 + .1 * boost);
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
        scale: scale,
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
