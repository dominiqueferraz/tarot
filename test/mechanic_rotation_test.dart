import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/arcana_reserve.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'element_replays.dart';
import 'mechanic_usage.dart';
import 'companion_replays.dart';

Set<String> mechanics(ElementLevel level) {
  final tiles = level.opening;
  return {
    if (level.maxRank > 0 || tiles.any((t) => t.numbered || t.blankCard))
      'numbered',
    if (level.triangles.isNotEmpty) 'slide',
    if (tiles.contains(ElementTile.bell)) 'bell',
    if (level.stones.isNotEmpty) 'stone',
    if (tiles.contains(ElementTile.mirror)) 'mirror',
    if (level.vines.isNotEmpty) 'vine',
    if (tiles.any((t) => t.isIron)) 'iron',
    if (level.stains.isNotEmpty) 'ink',
    if (tiles.any((t) => t.grain) || level.saltEvery > 0) 'salt',
    if (level.openingHasSulfur || level.sulfurEvery > 0) 'sulfur',
    if (tiles.contains(ElementTile.mercury)) 'mercury',
    if (tiles.any((t) => t.isCopper) || level.copperEvery > 0) 'copper',
    if (level.hasTin) 'tin',
    if (level.hasSilver) 'silver',
    if (level.hasGold) 'gold',
    if (level.hasLead) 'lead',
    if (level.hasPhosphorus) 'phosphorus',
    if (level.hasAntimony) 'antimony',
    if (level.hasZinc) 'zinc',
    if (level.hasElastic) 'elastic',
    if (tiles.contains(ElementTile.strength)) 'strength',
    if (tiles.contains(ElementTile.wheel)) 'wheel',
    if (tiles.contains(ElementTile.shield)) 'shield',
    if (tiles.contains(ElementTile.cogwheel)) 'cogwheel',
    if (tiles.any((t) => t.stamped)) 'stamp',
    if (tiles.contains(ElementTile.cracked)) 'cracked',
    if (level.presses.isNotEmpty) 'press',
    if (tiles.contains(ElementTile.fool) || level.foolArrival > 0) 'fool',
    if (tiles.contains(ElementTile.magician) || level.magicianArrival > 0)
      'magician',
    if (tiles.any((t) => t.popess) || level.popessArrival > 0) 'popess',
    if (tiles.contains(ElementTile.empress) || level.empressArrival > 0)
      'empress',
    if (tiles.contains(ElementTile.emperor) || level.emperorArrival > 0)
      'emperor',
    if (tiles.contains(ElementTile.pope) || level.popeArrival > 0) 'pope',
    if (tiles.contains(ElementTile.lovers) || level.loversArrival > 0) 'lovers',
    if (tiles.contains(ElementTile.chariot)) 'chariot',
    if (tiles.contains(ElementTile.justice)) 'justice',
    if (tiles.contains(ElementTile.hermit)) 'hermit',
    if (level.hasCompanion) 'companion',
  };
}

void main() {
  final puzzles = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  ).puzzles;
  final mixes = [for (final p in puzzles) mechanics(p.elements)];
  List<List<String>> readTable(String name) =>
      File('docs/levels/$name.csv')
          .readAsLinesSync()
          .skip(1)
          .map((line) => line.split(','))
          .toList();
  final registry = readTable('mechanics');
  final ranks = readTable('ranks');
  final variants = {
    for (final r in registry)
      if (const {'card_variant', 'fixed_variant'}.contains(r[2])) r.first,
  };
  final arcana = {
    for (final r in registry)
      if (r[2] == 'arcana') r.first,
  };
  final rotation = [for (final mix in mixes) mix.difference(arcana)];
  final core = [for (final mix in mixes) mix.difference(variants)];
  test('tutorials use trumps only on their own debut', () {
    for (final puzzle in puzzles) {
      final level = puzzle.elements;
      final steps = level.guide.isEmpty ? level.suggestions : level.guide;
      if (steps.isEmpty) continue;
      final allowed = {
        for (final row in registry)
          if (row[2] == 'arcana' && row[1] == puzzle.id) row.first,
      };
      void check(ElementTile tile) {
        final name = tile.popess ? 'popess' : tile.name;
        if (arcana.contains(name)) {
          expect(allowed, contains(name), reason: puzzle.id);
        }
      }

      level.opening.forEach(check);
      final deal = ElementDeal(puzzle);
      for (final step in steps) {
        for (final cell in step) {
          check(deal.board[cell]);
        }
        expect(deal.play(step), isTrue, reason: puzzle.id);
      }
    }
  });
  test('all board families and ranks have a schedule before authoring', () {
    final plan = readTable('mechanic-plan');
    expect(plan, hasLength(puzzles.length));
    final known = registry.map((row) => row.first).toSet();
    expect(known, hasLength(registry.length));
    expect(
      registry
          .where((r) => r[2] == 'arcana' && int.parse(r[1]) <= puzzles.length)
          .map((r) => r.first),
      unorderedEquals(
        ArcanaReserve.cards.map((t) => t.popess ? 'popess' : t.name),
      ),
    );
    for (final tile in ElementTile.values) {
      if (tile.pip ||
          tile.numbered ||
          tile.frozen ||
          tile.rooted ||
          tile.isIron ||
          tile == ElementTile.nugget ||
          tile.isCopper ||
          tile.isPhosphorus ||
          tile.isSulfur ||
          tile.grain ||
          tile.popess ||
          tile.stamped ||
          const {
            ElementTile.fence,
            ElementTile.water,
            ElementTile.blank,
            ElementTile.wild,
          }.contains(tile)) {
        continue;
      }
      expect(
        known,
        contains(tile.name),
        reason: 'Register ${tile.name} and its board detector before authoring',
      );
    }
    expect(known, containsAll(mixes.expand((m) => m).toSet()));
    expect(
      ranks
          .where((r) => int.parse(r[1]) <= puzzles.length)
          .map((row) => int.parse(row.first)),
      unorderedEquals(
        ElementTile.values
            .where((t) => t.numbered && t.cardSuit == null)
            .map((t) => t.rank),
      ),
    );
    for (final row in registry) {
      final start = int.parse(row[1]) - 1;
      final first = mixes.indexWhere((m) => m.contains(row.first));
      expect(first, start < mixes.length ? start : -1, reason: row.first);
      if (!{'layout', 'arcana'}.contains(row[2]) &&
          start + 25 <= mixes.length) {
        final practice = mixes.skip(start).take(25);
        expect(
          practice.take(16).where((m) => m.contains(row.first)).length,
          greaterThanOrEqualTo(3),
          reason: row.first,
        );
        expect(
          practice.where((m) => m.contains(row.first)).length,
          greaterThanOrEqualTo(4),
          reason: row.first,
        );
      }
      if (row.last.isNotEmpty) {
        expect(known, contains(row.last));
        for (final (i, mix) in mixes.indexed) {
          if (mix.contains(row.first)) {
            expect(mix, contains(row.last), reason: puzzles[i].id);
          }
        }
      }
    }
    for (final (i, p) in puzzles.indexed) {
      final level = p.elements;
      if (mixes[i].contains('chariot')) {
        expect(
          ArcanaReserve.supports(ElementDeal(p), ElementTile.chariot),
          isTrue,
          reason: p.id,
        );
      }
      expect(plan[i].first, p.id);
      expect(
        plan[i].last.split(' ').where((m) => m.isNotEmpty),
        unorderedEquals(mixes[i]),
        reason: p.id,
      );
      final available = ranks.where((row) => int.parse(row[1]) <= i + 1);
      final cap = available.isEmpty ? 0 : int.parse(available.last.first);
      expect(
        level.maxRank,
        mixes[i].contains('numbered') ? cap : 0,
        reason: p.id,
      );
      for (final row in available) {
        if (i + 1 - int.parse(row[1]) <= 1) {
          expect(
            level.maxRank,
            greaterThanOrEqualTo(int.parse(row.first)),
            reason: p.id,
          );
        }
      }
      for (final t in level.opening) {
        if (t.numbered) {
          expect(t.rank, lessThanOrEqualTo(level.maxRank), reason: p.id);
        }
      }
    }
  });
  bool sameMix(int i) =>
      rotation[i].length == rotation[i - 1].length &&
      rotation[i].containsAll(rotation[i - 1]);
  final chapters = <ElementTile, List<int>>{};
  for (final (i, p) in puzzles.indexed) {
    chapters.putIfAbsent(p.chapterArcana!, () => []).add(i);
  }
  for (final entry in chapters.entries) {
    test('${entry.key.name} varies the board within its teaching range', () {
      final ids = entry.value;
      final counts = ids.map((i) => core[i].length).toList()..sort();
      final median =
          (counts[(counts.length - 1) ~/ 2] + counts[counts.length ~/ 2]) / 2;
      final target = switch (entry.key) {
        ElementTile.fool => 2,
        ElementTile.magician => 4,
        _ => 5,
      };
      expect(median, inInclusiveRange(target - 1, target + 1));
      if (const {
        ElementTile.emperor,
        ElementTile.pope,
        ElementTile.lovers,
        ElementTile.chariot,
      }.contains(entry.key)) {
        expect(median, 5);
        expect(
          counts.where((count) => count == 5).length,
          greaterThanOrEqualTo(16),
        );
        expect(counts.where((count) => count > 5), hasLength(2));
        expect(counts, everyElement(inInclusiveRange(4, 7)));
      }
      var changes = 0;
      for (final i in ids.skip(1)) {
        if (!sameMix(i)) changes++;
        if (mixes[i].length == mixes[i - 1].length &&
            mixes[i].containsAll(mixes[i - 1])) {
          expect(
            puzzles[i].elements.goals.keys,
            isNot(unorderedEquals(puzzles[i - 1].elements.goals.keys)),
            reason: puzzles[i].id,
          );
        }
      }
      expect(changes / (ids.length - 1), greaterThanOrEqualTo(2 / 3));
    });
  }

  test('every element returns within twenty levels across chapters', () {
    for (final row in registry.where(
      (r) => r[2] == 'element' || r.first == 'iron',
    )) {
      final name = row.first;
      final debut = int.parse(row[1]) - 1;
      for (var i = debut; i + 20 <= mixes.length; i++) {
        expect(
          mixes.skip(i).take(20).any((mix) => mix.contains(name)),
          isTrue,
          reason: '$name missing from ${puzzles[i].id}–${puzzles[i + 19].id}',
        );
      }
    }
  });

  test('Mirrors and cogwheels follow Ink at thirty-level intervals', () {
    var previous = mixes.indexWhere((m) => m.contains('ink'));
    for (final piece in [ElementTile.mirror, ElementTile.cogwheel]) {
      final debut = mixes.indexWhere((m) => m.contains(piece.name));
      expect(debut - previous, 30, reason: piece.name);
      previous = debut;
      final level = puzzles[debut].elements;
      expect(level.suggestions, hasLength(piece == ElementTile.mirror ? 1 : 2));
      expect(puzzles[debut + 1].elements.suggestions, isEmpty);
      expect(puzzles[debut + 1].elements.guide, isEmpty);
    }
  });

  test('obstacle goals count once in the plan and on a winning route', () {
    final obstacles = registry
        .where((row) => row[2] == 'obstacle')
        .map((row) => row.first)
        .toSet();
    final seen = <String>{};
    for (final (i, puzzle) in puzzles.indexed) {
      final targets = puzzle.elements.goals.keys
          .map((tile) => tile.name)
          .toSet()
          .intersection(obstacles);
      if (targets.isEmpty) continue;
      expect(core[i], containsAll(targets), reason: puzzle.id);
      final deal = ElementDeal(puzzle);
      final usage = MechanicUsage();
      final clear =
          companionReplays[puzzle.id]?.first ??
          elementReplays[puzzle.id]!['clear']!;
      for (final step in clear.split(';')) {
        final path = step.split(' ').map(deal.size.parseCell).toList();
        final ink = {...deal.stains};
        final delivered = deal.progress[ElementTile.lead] ?? 0;
        usage.before(deal, deal.inspect(path)!);
        expect(deal.play(path), isTrue);
        usage.after(deal, ink, delivered);
      }
      expect(deal.won, isTrue, reason: puzzle.id);
      expect(
        usage.used.intersection(obstacles),
        containsAll(targets),
        reason: puzzle.id,
      );
      seen.addAll(targets);
    }
    expect(seen, containsAll(['vine', 'ink']));
  });

  test('a winning route breaks each directional obstacle', () {
    for (final puzzle in puzzles.where((p) => p.elements.facing.isNotEmpty)) {
      final d = ElementDeal(puzzle);
      final runs = elementReplays[puzzle.id]!;
      final route =
          companionReplays[puzzle.id]?.first ??
          runs['directional'] ??
          runs['clockwise'] ??
          runs['clear']!;
      final steps = route.split(';');
      final suggestions = puzzle.elements.suggestions;
      for (final (i, step) in steps.indexed) {
        final path = step.split(' ').map(d.size.parseCell).toList();
        if (i < suggestions.length) {
          expect(path, suggestions[i], reason: puzzle.id);
        }
        expect(d.play(path), isTrue, reason: '${puzzle.id} $step');
        if (i + 1 == suggestions.length &&
            !d.board.contains(ElementTile.mirror)) {
          expect(d.facing, isEmpty, reason: puzzle.id);
        }
      }
      expect(d.facing, isEmpty, reason: puzzle.id);
      expect(d.won, isTrue, reason: puzzle.id);
    }
  });

  test('returning metals react on the reference clears', () {
    for (final (id, metals) in [
      ('170', {ElementTile.tin}),
      ('199', {ElementTile.tin, ElementTile.silver}),
      ('212', {ElementTile.gold}),
    ]) {
      final d = ElementDeal(puzzles.singleWhere((p) => p.id == id));
      expect(d.board, containsAll(metals));
      var split = false;
      for (final step in elementReplays[id]!['clear']!.split(';')) {
        final path = step.split(' ').map(d.size.parseCell).toList();
        expect(d.play(path), isTrue, reason: '$id $step');
        split |= d.board.contains(ElementTile.nugget);
      }
      expect(d.won, isTrue);
      expect(d.board.where(metals.contains), isEmpty, reason: id);
      if (metals.contains(ElementTile.gold)) expect(split, isTrue);
    }
  });

  test('special blanks support both rank and non-rank objectives', () {
    for (final row in registry.where((r) => r[2] == 'card_variant')) {
      final debut = int.parse(row[1]);
      if (debut + 24 > puzzles.length) continue;
      final rankGoals = {
        for (final (i, mix) in mixes.indexed)
          if (mix.contains(row.first))
            puzzles[i].elements.goals.keys.any((g) => g.numbered),
      };
      expect(rankGoals, containsAll([true, false]), reason: row.first);
    }
  });

  test('each special blank can be used in a win without a rank goal', () {
    final used = <String>{};
    for (final p in puzzles) {
      final level = p.elements;
      if (level.goals.keys.any((g) => g.numbered) || level.hasCompanion) {
        continue;
      }
      if (!level.opening.any((t) => t.blankCard && t != ElementTile.blank)) {
        continue;
      }
      for (final route in elementReplays[p.id]!.entries) {
        if (route.key == 'loss') continue;
        final deal = ElementDeal(p);
        for (final step in route.value.split(';')) {
          final path = step.split(' ').map(p.size.parseCell).toList();
          final blank = deal.board[path.last];
          final kind = deal.inspect(path)?.kind;
          if (kind == ElementMove.crackFire) used.add('cracked');
          if (kind == ElementMove.make && blank.stamped) used.add('stamp');
          if (kind == ElementMove.make && blank == ElementTile.press) {
            used.add('press');
          }
          expect(deal.play(path), isTrue, reason: p.id);
        }
        expect(deal.won, isTrue, reason: p.id);
      }
    }
    expect(used, containsAll(['stamp', 'press', 'cracked']));
  });

  test('established chapters rotate every optional mechanic', () {
    for (final entry in chapters.entries) {
      if (entry.key == ElementTile.fool) continue;
      final ids = entry.value;
      final shared = rotation[ids.first].toSet();
      for (final i in ids.skip(1)) {
        shared.retainAll(rotation[i]);
      }
      expect(shared, isEmpty, reason: entry.key.name);
    }
  });

  test(
    'each chapter after the Fool teaches its first mechanic on deal two',
    () {
      for (final (first, name) in [
        (25, 'sulfur'),
        (51, 'mercury'),
        (76, 'copper'),
        (101, 'iron'),
        (121, 'tin'),
        (141, 'silver'),
        (161, 'lead'),
        (181, 'gold'),
        (201, 'phosphorus'),
        (221, 'antimony'),
        (241, 'zinc'),
      ]) {
        expect(mixes[first - 1], contains('companion'));
        expect(mixes[first - 1], isNot(contains(name)));
        expect(mixes[first], contains(name));
        expect(puzzles[first].elements.guide, isNotEmpty);
        expect(mixes[first + 1], contains(name));
        expect(puzzles[first + 1].elements.guide, isEmpty);
      }
    },
  );

  test('second exposure follows each new board mechanic', () {
    for (final name in rotation.expand((m) => m).toSet().difference({
      'companion',
    })) {
      final first = mixes.indexWhere((m) => m.contains(name));
      if (first + 1 == mixes.length) continue;
      expect(
        mixes[first + 1],
        contains(name),
        reason: 'After ${puzzles[first].id}',
      );
    }
  });

  test('obstacles recur during practice and return to rotation', () {
    for (final row in registry.where(
      (r) => r[2] == 'obstacle' && int.parse(r[1]) <= puzzles.length,
    )) {
      final name = row.first;
      final deals = mixes.map((m) => m.contains(name)).toList();
      final start = deals.indexOf(true);
      expect(start, isNonNegative, reason: name);
      final window = deals.skip(start).take(25);
      if (window.length < 25) continue;
      final practice = window.where((v) => v).length;
      expect(window.skip(8).take(8), contains(true), reason: name);
      expect(window.skip(16), contains(true), reason: name);
      if (name != 'stone' && name != 'iron') {
        expect(practice, lessThanOrEqualTo(8), reason: name);
      }
      final later = deals.skip(start + 25).toList();
      final returns = later.where((v) => v).length;
      expect(practice, greaterThanOrEqualTo(6), reason: name);
      if (later.length < 25) continue;
      expect(returns, isPositive, reason: name);
      expect(returns / later.length, lessThan(practice / 25), reason: name);
    }
  });

  test('review the mix of mechanics and changes between deals', () {
    final report = StringBuffer(
      'level,arcana,count,added,removed,mechanics,goals,variants,authored_trumps',
    );
    var previous = <String>{};
    for (final (i, m) in rotation.indexed) {
      final added = m.difference(previous), removed = previous.difference(m);
      report.writeln();
      report.write(
        '${puzzles[i].id},${puzzles[i].chapterArcana!.name},${core[i].length},${added.join(" ")},${removed.join(" ")},${m.join(" ")},${puzzles[i].elements.goals.keys.map((g) => g.name).join(" ")},${m.intersection(variants).join(" ")},${mixes[i].intersection(arcana).join(" ")}',
      );
      previous = m;
    }
    File('build/mechanic-rotation.csv').writeAsStringSync('$report\n');
    final mature = core.skip(30);
    final typical = mature.where((m) => m.length >= 4 && m.length <= 6);
    expect(typical.length / mature.length, greaterThanOrEqualTo(.75));
    final varied = [
      for (var i = 31; i < mixes.length; i++)
        if (!sameMix(i)) i,
    ];
    expect(varied.length / (mature.length - 1), greaterThanOrEqualTo(.90));
  });

  test('the second Ink board allows independent containment', () {
    final p = puzzles.firstWhere((p) => p.id == '147');
    final d = ElementDeal(p);
    expect(d.lesson, isNull);
    expect(d.stains, {p.size.parseCell('A4')});
    final first = elementReplays[p.id]!['clear']!.split(';').first;
    expect(d.play(first.split(' ').map(p.size.parseCell).toList()), isTrue);
    expect(d.stains, isEmpty);
  });

  test('the next orchard deal has a winning press fill', () {
    final p = puzzles.firstWhere((p) => p.id == '097');
    final d = ElementDeal(p);
    var filled = false;
    for (final step in elementReplays[p.id]!['alternate']!.split(';')) {
      final path = step.split(' ').map(p.size.parseCell).toList();
      filled |=
          d.presses.contains(path.last) &&
          d.inspect(path)!.kind == ElementMove.make;
      expect(d.play(path), isTrue);
    }
    expect(filled, isTrue);
    expect(d.won, isTrue);
  });
}
