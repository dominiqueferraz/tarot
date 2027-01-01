import 'package:tarot_squared/fool/element_level.dart';

final numberedRanks = {
  for (final tile in ElementTile.values)
    if (tile.numbered) tile.rank,
}.toList()..sort();
