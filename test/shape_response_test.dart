import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_adapter.dart';
import 'blind_player.dart';

ElementDeal _deal({String center = 'C', int? facing}) {
  final catalog = PuzzleCatalog.parse(
    jsonEncode({
      'version': 3,
      'diamondFrom': '240',
      'puzzles': [
        {
          'id': '240',
          'scene': 'wheel240',
          'textKey': 'wheel240',
          'board': ['CCCCC', 'CCCCC', 'CC${center}CC', 'CCCCC', 'CCCCC'],
          'maxRank': 10,
          if (facing != null) 'facing': {'C3': facing},
          'goals': {'W': 40},
          'seed': 41,
          'foolArrival': 0,
          'saltEvery': 0,
          'moves': 24,
          'lesson': [],
        },
      ],
    }),
  );
  return ElementDeal(catalog.puzzles.single);
}

void main() {
  for (final (name, path, edge) in [
    ('square', [0, 4, 24, 20, 0], 1),
    ('rectangle', [5, 9, 19, 15, 5], 6),
    ('diamond', [2, 14, 22, 10, 2], 6),
  ]) {
    test('$name distinguishes passing over a piece from turning on it', () {
      final d = _deal();
      for (final tile in ElementTile.values) {
        d.board[edge] = tile;
        final pass =
            tile.card ||
            tile.coverElement ||
            tile.trump ||
            tile.type.occupancy == Occupancy.floor;
        expect(d.inspect(path) != null, pass, reason: 'edge $tile');
        d.board[edge] = ElementTile.cup;
        d.board[path[1]] = tile;
        expect(
          d.inspect(path) != null,
          tile == ElementTile.cup || tile == ElementTile.wild,
          reason: 'corner $tile',
        );
        d.board[path[1]] = ElementTile.cup;
      }
      for (final cells in [
        d.stains,
        d.vines,
        d.scrolls,
        d.shutters,
        d.flowers,
      ]) {
        cells.add(edge);
        expect(d.inspect(path), isNull);
        cells.remove(edge);
      }
    });

    test(
      '$name hits off-suit pieces and fills eligible blanks on its sides',
      () {
        for (final tile in [
          ElementTile.sword,
          ElementTile.sword2,
          ElementTile.blank,
          ElementTile.stampedCup,
          ElementTile.stampedSword,
          ElementTile.press,
          ElementTile.cracked,
          ElementTile.fool,
          ElementTile.crystal,
        ]) {
          final d = _deal();
          d.board[edge] = tile;
          final move = d.inspect(path)!;
          final fill =
              tile == ElementTile.blank || tile == ElementTile.stampedCup;
          final hit =
              fill || tile == ElementTile.sword || tile.numbered || tile.grain;
          expect(
            move.resolutions.first.absorbed[edge],
            fill ? ElementTile.cup2 : null,
            reason: tile.name,
          );
          expect(move.firstImpact.contains(edge), hit, reason: tile.name);
          expect(move.cascades, tile.numbered, reason: tile.name);
          expect(
            shapeHits(
              visible(d),
              path.take(4).toList(),
              Tile.cup,
              diamond: name == 'diamond',
            ).contains(edge),
            hit,
            reason: tile.name,
          );
        }
      },
    );

    test('$name uses visible pips for blanks on element sides', () {
      final d = _deal();
      for (final cell in path) {
        d.board[cell] = ElementTile.salt;
      }
      d.board[edge] = ElementTile.stampedCup;
      for (final available in [true, false]) {
        if (!available) {
          for (final (i, tile) in d.board.indexed) {
            if (tile.pip) d.board[i] = ElementTile.sword;
          }
        }
        final hit = d.inspect(path)!.resolutions.first.absorbed[edge];
        expect(hit, available ? ElementTile.cup2 : null);
        final seen = shapeHits(
          visible(d),
          path.take(4).toList(),
          Tile.salt,
          diamond: name == 'diamond',
        );
        expect(seen.contains(edge), available);
      }
    });

    test('$name treats the interior independently of the border', () {
      for (final tile in [
        ElementTile.sword,
        ElementTile.sword2,
        ElementTile.blank,
        ElementTile.stampedCup,
        ElementTile.stampedSword,
        ElementTile.press,
        ElementTile.cracked,
        ElementTile.fool,
        ElementTile.elastic,
        ElementTile.water,
      ]) {
        final d = _deal();
        d.board[12] = tile;
        final move = d.inspect(path)!;
        final wave = move.resolutions.first;
        final fill =
            tile == ElementTile.blank || tile == ElementTile.stampedCup;
        expect(
          wave.absorbed[12],
          fill ? ElementTile.cup2 : null,
          reason: tile.name,
        );
        expect(
          move.firstImpact.contains(12),
          fill || tile == ElementTile.sword || tile.numbered,
          reason: tile.name,
        );
        expect(move.cascades, tile.numbered, reason: tile.name);
      }
    });

    test('$name matches the blind player on interior hits and fills', () {
      final d = _deal();
      for (final tile in ElementTile.values) {
        if (tile.type.occupancy == Occupancy.floor ||
            tile.type.occupancy == Occupancy.edge) {
          expect(tile.type.interior, isNot(ShapeInterior.hit));
          continue;
        }
        d.board[12] = tile;
        if (tile.directional) d.facing[12] = 0;
        final seen = shapeHits(
          visible(d),
          path.take(4).toList(),
          Tile.cup,
          diamond: name == 'diamond',
        );
        final filled =
            tile.type.interior == ShapeInterior.fill &&
            d.inspect(path)!.resolutions.first.absorbed.containsKey(12);
        if (tile.blankCard) {
          expect(filled, tile.absorbs(ElementTile.cup), reason: tile.name);
          expect(seen.contains(12), filled, reason: tile.name);
        }
        expect(
          seen.contains(12) && !filled,
          tile.type.interior == ShapeInterior.hit ||
              tile.type.interior == ShapeInterior.arm,
          reason: tile.name,
        );
        d.facing.remove(12);
      }
    });

    test('$name has no entry direction on any face', () {
      for (final tile in [
        ElementTile.shield,
        ElementTile.cogwheel,
        ElementTile.mirror,
      ]) {
        for (var side = 0; side < 4; side++) {
          final d = _deal(center: tile.symbol, facing: side);
          expect(d.inspect(path)!.firstImpact, isNot(contains(12)));
          expect(d.play(path), isTrue);
          final landed = d.board.indexed.singleWhere((e) => e.$2 == tile).$1;
          expect(landed, 12 + (d.fallRows[landed] ?? 0) * d.size.columns);
          expect(
            d.facing[landed],
            tile == ElementTile.shield ? side : (side + 1) % 4,
          );
        }
      }
    });

    test(
      '$name merges matching, enclosure and purification into one stage',
      () {
        final d = _deal(center: '~');
        for (final i in path) {
          d.board[i] = ElementTile.phosphorusBlack;
        }
        expect(d.hitsRemaining(12), 4);
        final wave = d.inspect(path)!.resolutions.first;
        expect(wave.targets, contains(12));
        expect(wave.disappearing, isNot(contains(12)));
        expect(d.play(path), isTrue);
        expect(
          d.board.where((tile) => tile == ElementTile.phosphorusRed),
          hasLength(1),
        );
        expect(d.board, isNot(contains(ElementTile.phosphorusViolet)));
      },
    );
  }

  test('damage advances a stage and only the final hit clears it', () {
    for (final tile in ElementTile.values) {
      for (var hits = 1; hits <= tile.hits; hits++) {
        final next = tile.afterDamage(hits, legacySalt: false);
        expect(next?.hits ?? 0, tile.hits - hits, reason: '$tile after $hits');
        if (next != null) expect(next.goalKey, tile.goalKey);
      }
    }
  });
}
