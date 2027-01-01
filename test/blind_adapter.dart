import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';

import 'blind_player.dart';

bool followsHint(View view, List<int> path) {
  final hint = view.hint;
  return hint != null &&
      hint.length == path.length &&
      path.indexed.every((e) => hint[e.$1] == e.$2);
}

extension VisiblePiece on ElementTile {
  Tile get visibleTile => _tiles[index];
}

final _tiles = [
  for (final t in ElementTile.values)
    switch (t) {
      ElementTile.wand => Tile.wand,
      ElementTile.cup => Tile.cup,
      ElementTile.sword => Tile.sword,
      ElementTile.coin => Tile.coin,
      ElementTile.water => Tile.water,
      ElementTile.blank => Tile.blank,
      ElementTile.fool => Tile.fool,
      ElementTile.salt => Tile.salt,
      ElementTile.settling => Tile.salt,
      ElementTile.semi => Tile.semi,
      ElementTile.forming => Tile.semi,
      ElementTile.crystal => Tile.crystal,
      ElementTile.legacySemi => Tile.semi,
      ElementTile.legacyFresh => Tile.salt,
      ElementTile.wand2 => Tile.wand2,
      ElementTile.wand3 => Tile.wand3,
      ElementTile.wand4 => Tile.wand4,
      ElementTile.cup2 => Tile.cup2,
      ElementTile.cup3 => Tile.cup3,
      ElementTile.cup4 => Tile.cup4,
      ElementTile.sword2 => Tile.sword2,
      ElementTile.sword3 => Tile.sword3,
      ElementTile.sword4 => Tile.sword4,
      ElementTile.coin2 => Tile.coin2,
      ElementTile.coin3 => Tile.coin3,
      ElementTile.coin4 => Tile.coin4,
      ElementTile.sulfur => Tile.sulfur,
      ElementTile.kindling => Tile.sulfur,
      ElementTile.kindled => Tile.kindled,
      ElementTile.burning => Tile.kindled,
      ElementTile.stone => Tile.stone,
      ElementTile.magician => Tile.magician,
      ElementTile.wild => Tile.wild,
      ElementTile.mercury => Tile.mercury,
      ElementTile.cracked => Tile.cracked,
      ElementTile.popessRow => Tile.popessRow,
      ElementTile.popessColumn => Tile.popessColumn,
      ElementTile.wand5 => Tile.wand5,
      ElementTile.cup5 => Tile.cup5,
      ElementTile.sword5 => Tile.sword5,
      ElementTile.coin5 => Tile.coin5,
      ElementTile.copperOre => Tile.copperOre,
      ElementTile.moltenCopper => Tile.moltenCopper,
      ElementTile.copperIngot => Tile.copperIngot,
      ElementTile.wand6 => Tile.wand6,
      ElementTile.cup6 => Tile.cup6,
      ElementTile.sword6 => Tile.sword6,
      ElementTile.coin6 => Tile.coin6,
      ElementTile.empress => Tile.empress,
      ElementTile.emperor => Tile.emperor,
      ElementTile.press => Tile.press,
      ElementTile.iron => Tile.iron,
      ElementTile.warpedIron => Tile.warpedIron,
      ElementTile.tin => Tile.tin,
      ElementTile.pope => Tile.pope,
      ElementTile.wand7 => Tile.wand7,
      ElementTile.cup7 => Tile.cup7,
      ElementTile.sword7 => Tile.sword7,
      ElementTile.coin7 => Tile.coin7,
      ElementTile.gold => Tile.gold,
      ElementTile.nugget => Tile.nugget,
      ElementTile.silver => Tile.silver,
      ElementTile.lovers => Tile.lovers,
      ElementTile.lead => Tile.lead,
      ElementTile.justice => Tile.justice,
      ElementTile.phosphorus => Tile.phosphorus,
      ElementTile.phosphorusRed => Tile.phosphorusRed,
      ElementTile.phosphorusViolet => Tile.phosphorusViolet,
      ElementTile.phosphorusBlack => Tile.phosphorusBlack,
      ElementTile.hermit => Tile.hermit,
      ElementTile.antimony => Tile.antimony,
      ElementTile.wheel => Tile.wheel,
      ElementTile.zinc => Tile.zinc,
      ElementTile.elastic => Tile.elastic,
      ElementTile.strength => Tile.strength,
      ElementTile.scroll => Tile.scroll,
      ElementTile.shutter => Tile.shutter,
      ElementTile.canal => Tile.canal,
      ElementTile.gilding => Tile.gilding,
      ElementTile.flower => Tile.flower,
      ElementTile.mirror => Tile.mirror,
      ElementTile.bell => Tile.bell,
      ElementTile.vine => Tile.vine,
      ElementTile.fence => Tile.fence,
      ElementTile.ink => Tile.ink,
      ElementTile.shield => Tile.shield,
      ElementTile.cogwheel => Tile.cogwheel,
      ElementTile.chariot => Tile.chariot,
      ElementTile.wand10 => Tile.wand10,
      ElementTile.cup10 => Tile.cup10,
      ElementTile.coin10 => Tile.coin10,
      ElementTile.sword10 => Tile.sword10,

      ElementTile.wand9 => Tile.wand9,
      ElementTile.cup9 => Tile.cup9,
      ElementTile.sword9 => Tile.sword9,
      ElementTile.coin9 => Tile.coin9,
      ElementTile.wand8 => Tile.wand8,
      ElementTile.cup8 => Tile.cup8,
      ElementTile.sword8 => Tile.sword8,
      ElementTile.coin8 => Tile.coin8,
      ElementTile.stampedWand => Tile.stampedWand,
      ElementTile.stampedCup => Tile.stampedCup,
      ElementTile.stampedSword => Tile.stampedSword,
      ElementTile.stampedCoin => Tile.stampedCoin,
    },
];

Map<Tile, int> visibleGoals(Map<ElementTile, int> goals) => {
  for (final e in goals.entries) e.key.visibleTile: e.value,
};

double quotaShortfall(Map<ElementTile, int> goals, Map<Tile, int> left) =>
    goals.entries.fold<double>(
      0,
      (sum, e) =>
          sum + ((left[e.key.visibleTile] ?? 0) / e.value).clamp(0.0, 1.0),
    ) /
    goals.length;

Map<Tile, int> remaining(ElementDeal d) => Map<Tile, int>.unmodifiable({
  for (final g in d.level.goals.entries)
    if (g.value > (d.progress[g.key] ?? 0))
      g.key.visibleTile: g.value - (d.progress[g.key] ?? 0),
});

List<Escort> visibleEscorts(ElementDeal d) {
  if (d.animalCell == null) return const [];
  return [
    for (final start in [d.animalCell!, ?d.secondFoal])
      for (final home
          in d.animal == Companion.foals
              ? d.level.harnesses.where((i) => !d.harnessed.containsKey(i))
              : [d.destination(start)!])
        (
          start: start,
          home: home,
          flight: d.animal == Companion.owlet,
          elements: d.animal == Companion.eaglet,
          pair: d.animal == Companion.serpents,
        ),
  ];
}

View visible(
  ElementDeal d, [
  Map<Tile, int>? counters,
  Set<int> covered = const {},
  bool showSuggestions = true,
]) {
  final suggestion =
      showSuggestions &&
          (d.level.practiceFool ||
              d.facing.isNotEmpty ||
              d.puzzle.id == '011' ||
              d.puzzle.id == '021' ||
              d.teachesScroll) &&
          d.moves < d.level.suggestionCount
      ? d.suggestedStroke?.path
      : d.moves == 0 &&
            d.level.suggestions.isNotEmpty &&
            d.board[d.level.suggestions.first.last].stamped
      ? d.level.suggestions.first
      : null;
  final hint = d.tutorialStep ?? suggestion;
  return (
    size: VisibleSize(
      d.size.columns,
      d.size.rows,
      d.fences.isEmpty ? const {} : Set.unmodifiable(d.fences),
      d.stains.isEmpty ? const {} : Set.unmodifiable(d.stains),
      d.vines.isEmpty ? const {} : Set.unmodifiable(d.vines),
      d.facing.isEmpty
          ? const {}
          : Map.unmodifiable({
              for (final e in d.facing.entries)
                if (!covered.contains(e.key) && !d.covered(e.key))
                  e.key: e.value,
            }),
      d.level.scrolls.isEmpty ? const {} : Set.unmodifiable(d.scrolls),
      d.level.shutters.isEmpty ? const {} : Set.unmodifiable(d.shutters),
      d.openShutters.isEmpty ? const {} : Set.unmodifiable(d.openShutters),
      d.level.flowers.isEmpty ? const {} : Set.unmodifiable(d.flowers),
      d.gilded.isEmpty ? const {} : Set.unmodifiable(d.gilded),
      d.level.gilding,
      d.halfOpenScrolls.isEmpty
          ? const {}
          : Set.unmodifiable(d.halfOpenScrolls),
      d.level.canals.isEmpty ? const {} : Set.unmodifiable(d.canalGates),
      d.halfOpenScrolls.isEmpty
          ? const {}
          : Map.unmodifiable({
              for (final cell in d.halfOpenScrolls)
                if (!covered.contains(cell) &&
                    !d.stains.contains(cell) &&
                    !d.vines.contains(cell) &&
                    !d.shutters.contains(cell) &&
                    !d.flowers.contains(cell))
                  cell: d.board[cell].visibleTile,
            }),
      Map.unmodifiable({
        for (final cell in d.halfOpenScrolls)
          if (!covered.contains(cell) &&
              !d.stains.contains(cell) &&
              d.inscriptions[cell] != null)
            cell: (d.inscriptions[cell]!.dx, d.inscriptions[cell]!.dy),
      }),
      d.hasBell
          ? Map.unmodifiable({
              for (final e in d.bellMarks.entries)
                if (!covered.contains(e.key) && !d.covered(e.key))
                  e.key: e.value,
            })
          : const {},
      d.wallCells.isEmpty
          ? const {}
          : Map.unmodifiable({
              for (final i in d.wallCells)
                if (!covered.contains(i) && !d.covered(i))
                  i: d.wallStrengthAt(i),
            }),
      d.level.refillLanes,
      d.animal == null
          ? const {}
          : Set.unmodifiable({
              for (var i = 0; i < d.board.length; i++)
                if (d.occupied(i)) i,
            }),
    ),
    board: List<Tile>.unmodifiable([
      for (final (i, t) in d.board.indexed)
        (covered.contains(i) || d.covered(i)) ? Tile.water : t.visibleTile,
    ]),
    goals: counters ?? remaining(d),
    moves: d.remaining,
    hint: hint == null ? null : List.unmodifiable(hint),
    optional: d.tutorialStep != null ? d.level.optionalGuide : hint != null,
    rank: d.level.maxRank,
    diamonds: d.puzzle.allowsDiamonds,
    sparks: d.level.sulfurLines,
    anchored: Set.unmodifiable(d.presses),
  );
}

bool triggersOptionalRite(ElementDeal deal, List<int> path) {
  if (!deal.board.contains(ElementTile.pope)) return false;
  final stroke = deal.inspect(path);
  return stroke != null && deal.usesOptionalPower(stroke);
}
