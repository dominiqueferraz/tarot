import 'dart:math';

import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_level.dart';

ArcanaReserve stockedReserve(ElementTile card, int seed) => ArcanaReserve(
  saved: [
    '0',
    for (final tile in ArcanaReserve.cards) tile == card ? '1' : '0',
  ],
  random: Random(seed),
);
