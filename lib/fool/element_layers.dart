part of 'element_deal.dart';

class _Layer {
  _Layer(this.tile, Set<int> opening)
    : cells = Set.of(opening),
      open =
          tile.type.stages == Stages.consecutive ||
              tile.type.stages == Stages.separate
          ? <int>{}
          : null,
      struck = tile.type.mobility == Mobility.withHost ? <int>{} : null,
      revealed = tile.reaction == Reaction.spell ? <int>{} : null;

  final ElementTile tile;
  final Set<int> cells;
  final Set<int>? open, struck, revealed;
  ObjectType get type => tile.type;

  int get fallPhase => switch (type.propagation) {
    Propagation.pool => 0,
    Propagation.branch => 3,
    _ => open == null ? 2 : 1,
  };

  Iterable<Set<int>> get positions sync* {
    yield cells;
    if (open != null) yield open!;
    if (struck != null) yield struck!;
    if (revealed != null) yield revealed!;
  }

  void copyFrom(_Layer other) {
    void copy(Set<int> target, Set<int> source) {
      target
        ..clear()
        ..addAll(source);
    }

    copy(cells, other.cells);
    if (open != null) copy(open!, other.open!);
    if (struck != null) copy(struck!, other.struck!);
    if (revealed != null) copy(revealed!, other.revealed!);
  }

  int? advance(Set<int> touched) {
    final partial = open!;
    cells.removeWhere((i) => touched.contains(i) && partial.contains(i));
    int? reclosed;
    if (type.stages == Stages.consecutive) {
      reclosed = partial.where((i) => !touched.contains(i)).firstOrNull;
      partial.clear();
    } else {
      partial.retainAll(cells);
    }
    partial.addAll(cells.where(touched.contains));
    struck?.clear();
    revealed?.retainAll(cells);
    return reclosed;
  }
}

extension _LayerRules on ElementDeal {
  int get _partialHits =>
      _layers.fold(0, (sum, layer) => sum + (layer.open?.length ?? 0));

  bool _movesWithHost(int cell) =>
      _surfaceLayer(cell)?.type.mobility == Mobility.withHost;

  _Layer? _surfaceLayer(int cell) {
    for (final layer in _layers) {
      if (layer.cells.contains(cell)) return layer;
    }
    return null;
  }

  int _stock(ElementTile tile) => tile.type.occupancy == Occupancy.edge
      ? fences.length
      : _layerByTile[tile]!.cells.length + pendingUnits(tile);

  void _countObstacles() {
    for (final layer in _layers) {
      final tile = layer.tile;
      if (!tile.growingObstacle) continue;
      if (level.goals[tile] case final opening?) {
        progress[tile] = opening - layer.cells.length - pendingUnits(tile);
      }
    }
    if (level.goals[ElementTile.fence] case final opening?) {
      progress[ElementTile.fence] = opening - fences.length;
    }
  }

  void _finishLayers(Set<int> touched) {
    for (final layer in _layers) {
      if (layer.cells.isEmpty || layer.open == null) continue;
      final closed = layer.advance(
        fixedScrolls ? touched : layer.struck ?? touched,
      );
      if (layer.type.reaction == Reaction.spell) {
        reclosedScroll = closed;
        inscriptions = {for (final i in layer.cells) i: ?inscriptions[i]};
      }
    }
  }
}
