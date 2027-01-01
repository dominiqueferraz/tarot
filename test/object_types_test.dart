import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_adapter.dart';

void main() {
  test('generated types match every field of the object registry', () {
    final rows = File('docs/levels/objects.csv').readAsLinesSync().skip(1);
    expect(
      ObjectType.values.map(
        (t) => [
          t.name,
          t.family.name,
          t.removal.name,
          t.role.name,
          t.fullSize ? 'full' : 'any',
          t.allowsCompanion ? 'yes' : 'no',
          t.border.name,
          t.interior.name,
          t.defense.name,
          t.stages.name,
          t.occupancy.name,
          t.mobility.name,
          t.propagation.name,
          t.reaction.name,
          t.scoring.name,
          t.target.name,
          t.supply.name,
        ].join(','),
      ),
      orderedEquals(rows),
      reason: 'Run python3 bin/object_types.py',
    );
  });

  test('all changing states follow the shared transition table', () {
    final states = <ElementTile>{};
    for (final line in File(
      'docs/levels/object-stages.csv',
    ).readAsLinesSync().skip(1)) {
      final row = line.split(',');
      final tile = ElementTile.values.byName(row.first);
      expect(states.add(tile), isTrue);
      expect(tile.base.name, row[1]);
      expect(tile.goalKey.name, row[2]);
      expect(tile.hits, int.parse(row[3]));
      expect(tile.aged.name, row[4].isEmpty ? tile.name : row[4]);
      expect(tile.afterDamage(1, legacySalt: false)?.name ?? '', row[5]);
      expect(
        tile.afterDamage(1, legacySalt: true)?.name ?? '',
        row[6].isEmpty ? row[5] : row[6],
      );
      expect(tile.afterDamage(tile.hits, legacySalt: false), isNull);
    }
    expect(
      states,
      ElementTile.values.where((t) => t.damageable || t.agesAfterMove).toSet(),
    );
  });

  test('Canals spread along a route and Gilding spreads by contact', () {
    expect(
      ObjectType.values.where((t) => t.role == ObjectRole.spreader).toSet(),
      {ObjectType.canal, ObjectType.gilding},
    );
    expect(ObjectType.canal.propagation, Propagation.route);
    expect(ObjectType.canal.scoring, Scoring.route);
    expect(ObjectType.gilding.propagation, Propagation.contact);
    expect(ObjectType.gilding.scoring, Scoring.area);
  });

  test('each surface has storage and an independent movement rule', () {
    final level = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    ).puzzles.first.elements;
    final surfaces = ElementTile.values
        .where((t) => t.type.interceptsHits)
        .toSet();
    expect(level.layers.keys.toSet(), surfaces);
    expect(surfaces.where((t) => t.type.occupiesPiece), [ElementTile.flower]);
    expect(surfaces.where((t) => t.type.mobility == Mobility.withHost), [
      ElementTile.scroll,
    ]);
    for (final tile in surfaces) {
      expect(
        tile.type.occupancy,
        tile == ElementTile.flower ? Occupancy.piece : Occupancy.cover,
      );
      expect(tile.fixedObstacle, isFalse);
    }
  });

  test('every scheduled mechanic has the right physical family', () {
    final kinds = {
      'layout': {ObjectFamily.escort},
      'fixed_variant': {ObjectFamily.terrain},
      'card': {ObjectFamily.card},
      'card_variant': {ObjectFamily.card},
      'element': {ObjectFamily.element},
      'arcana': {ObjectFamily.trump},
      'obstacle': {ObjectFamily.obstacle},
      'floor': {ObjectFamily.floor},
    };
    for (final line in File(
      'docs/levels/mechanics.csv',
    ).readAsLinesSync().skip(1)) {
      final row = line.split(',');
      final type = ObjectType.values.byName(row.first);
      expect(kinds[row[2]], contains(type.family), reason: type.name);
    }
    expect({
      for (final tile in ElementTile.values) tile.type,
      ObjectType.slide,
      ObjectType.companion,
    }, ObjectType.values.toSet());
  });

  test('classified objects reproduce every scheduled deal', () {
    final scheduled = File('docs/levels/mechanics.csv')
        .readAsLinesSync()
        .skip(1)
        .map((row) => row.split(',').first)
        .toSet();
    final plan = File('docs/levels/mechanic-plan.csv')
        .readAsLinesSync()
        .skip(1);
    final catalog = PuzzleCatalog.parse(
      File(PuzzleCatalog.assetPath).readAsStringSync(),
    );
    expect(plan, hasLength(catalog.puzzles.length));
    for (final (index, puzzle) in catalog.puzzles.indexed) {
      final row = plan.elementAt(index).split(',');
      expect(row.first, puzzle.id);
      final present = puzzle.elements.objects.map((type) => type.name).toSet();
      expect(
        present.intersection(scheduled),
        row.last.split(' ').where((name) => name.isNotEmpty).toSet(),
        reason: puzzle.id,
      );
    }
  });

  test('all stages agree with the independent visible player', () {
    for (final tile in ElementTile.values) {
      final visible = tile.visibleTile;
      expect(tile.pip, visible.pip, reason: tile.name);
      expect(tile.numbered, visible.numbered, reason: tile.name);
      expect(tile.blankCard, visible.blankCard, reason: tile.name);
      expect(tile.trump, visible.trump, reason: tile.name);
      expect(
        tile.traceableElement,
        visible.traceableElement,
        reason: tile.name,
      );
      expect(
        tile.material || tile.removal == Removal.wear,
        visible.pipTarget,
        reason: tile.name,
      );
      expect(tile.goalKey.type, tile.type, reason: tile.name);
      expect(tile.numbered, tile.rank > 0, reason: tile.name);
    }
  });

  test('effect and seed targets respect the removal strategy', () {
    for (final tile in ElementTile.values) {
      expect(
        tile.acceptsSeed,
        tile.material ||
            tile.pip ||
            tile.numbered ||
            const {
              ElementTile.wild,
              ElementTile.stone,
              ElementTile.bell,
              ElementTile.shield,
              ElementTile.cogwheel,
              ElementTile.vine,
              ElementTile.ink,
              ElementTile.scroll,
              ElementTile.shutter,
            }.contains(tile),
        reason: tile.name,
      );
      expect(
        tile.reactsOnHit,
        const {
          ElementTile.tin,
          ElementTile.silver,
          ElementTile.antimony,
        }.contains(tile),
        reason: tile.name,
      );
    }
    expect(ElementTile.flower.removal.acceptsEffect, isTrue);
    expect(ElementTile.flower.type.occupancy, Occupancy.piece);
    expect(ElementTile.flower.type.role, ObjectRole.aid);
  });

  test(
    'every live opening and refill respects independent object constraints',
    () {
      final catalog = PuzzleCatalog.parse(
        File(PuzzleCatalog.assetPath).readAsStringSync(),
      );
      for (final puzzle in catalog.puzzles) {
        final level = puzzle.elements;
        final types = level.objects;
        for (final role in [ObjectRole.contaminant, ObjectRole.spreader]) {
          expect(
            types.where((t) => t.role == role).length,
            lessThanOrEqualTo(1),
            reason: puzzle.id,
          );
        }
        for (final type in types) {
          if (level.hasCompanion) {
            expect(type.allowsCompanion, isTrue, reason: puzzle.id);
          }
          if (type.fullSize) {
            expect(
              (level.size.columns, level.size.rows),
              (8, 8),
              reason: puzzle.id,
            );
          }
        }
      }
    },
  );
}
