import 'package:flutter/widgets.dart';

import '../artwork.dart';
import 'element_level.dart';

Widget wheelPiece(ElementTile tile, {int facing = 0}) {
  late final icon = boardIcon(tile);
  return switch (tile) {
    ElementTile.shield when facing == 1 => Transform.flip(
      flipX: true,
      child: icon,
    ),
    ElementTile.shield => RotatedBox(quarterTurns: facing + 1, child: icon),
    ElementTile.mirror ||
    ElementTile.cogwheel => RotatedBox(quarterTurns: facing, child: icon),
    _ => throw ArgumentError.value(tile),
  };
}
