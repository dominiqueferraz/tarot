import 'dart:io';
import 'dart:math';

import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_adapter.dart';
import 'blind_calibration.dart' show calibrationCatalog, calibrationPlayer;
import 'replay_deal.dart';
import 'blind_player.dart';

class Trial extends ReplayDeal {
  Trial(super.puzzle, int seed)
    : super(refillSeed: seed, puppyOnlyEscape: true);
  final ink = <int>{};
  @override
  Companion? get animal => level.hasCompanion ? Companion.owlet : null;
  @override
  bool isFlight(int cell) => false;
  int hops(int a, int b) => max(
    (size.columnOf(a) - size.columnOf(b)).abs(),
    (size.rowOf(a) - size.rowOf(b)).abs(),
  );
  @override
  bool canExtendEscort(List<int> path) {
    for (var i = 1; i < path.length; i++) {
      final c = path[i];
      if (hops(path[i - 1], c) != 1 ||
          ink.contains(c) ||
          path.indexOf(c) != i) {
        return false;
      }
      if (c == homeCell) return i == path.length - 1;
      if (board[c] != ElementTile.coin) return false;
    }
    return true;
  }

  List<int>? flight() {
    final start = animalCell!;
    final seen = {start};
    final queue = [
      [start],
    ];
    List<int>? best;
    for (var i = 0; i < queue.length; i++) {
      final p = queue[i];
      for (var c = 0; c < board.length; c++) {
        if (seen.contains(c) || hops(p.last, c) != 1) continue;
        final next = [...p, c];
        if (!canExtendEscort(next)) continue;
        if (c == homeCell) return next;
        seen.add(c);
        queue.add(next);
        if (best == null || hops(c, homeCell!) < hops(best.last, homeCell!)) {
          best = next;
        }
      }
    }
    return best;
  }

  bool eligible(int c) => board[c].pip && !ink.contains(c);
  bool openRoute() {
    final start = animalCell!;
    final home = homeCell!;
    final targets = [
      for (var i = 0; i < board.length; i++)
        if (eligible(i) &&
            hops(start, i) == 1 &&
            hops(i, home) < hops(start, home))
          i,
    ];
    if (targets.any((i) => board[i] == ElementTile.coin) ||
        hops(start, home) == 1) {
      return true;
    }
    if (targets.isEmpty) return false;
    final donor = board.indexed
        .where((e) => eligible(e.$1) && e.$2 == ElementTile.coin)
        .firstOrNull;
    if (donor == null) return false;
    board[donor.$1] = board[targets.first];
    board[targets.first] = ElementTile.coin;
    return true;
  }

  void seedInk(int count, Random rng) {
    final candidates = [
      for (var c = 0; c < board.length; c++)
        if (eligible(c)) c,
    ]..shuffle(rng);
    for (final c in candidates) {
      if (ink.length == count) break;
      if (!size.neighbours(c).any(ink.contains)) ink.add(c);
    }
    if (ink.length != count) throw StateError('Insufficient openings');
  }

  void spread(Set<int> hits, Random rng, {bool capped = false}) {
    var grew = false;
    final unseen = {...ink};
    final next = <int>{};
    while (unseen.isNotEmpty) {
      final pool = [unseen.first];
      unseen.remove(pool.first);
      for (var i = 0; i < pool.length; i++) {
        pool.addAll(size.neighbours(pool[i]).where(unseen.remove));
      }
      final cleaned = pool
          .where(
            (c) => hits.contains(c) || size.neighbours(c).any(hits.contains),
          )
          .toSet();
      next.addAll(pool.where((c) => !cleaned.contains(c) && board[c].pip));
      if (cleaned.isNotEmpty) continue;
      final fringe = {
        for (final c in pool)
          if (board[c].pip) ...size.neighbours(c).where(eligible),
      }..removeAll(next);
      if (fringe.isNotEmpty && (!capped || !grew)) {
        next.add(fringe.elementAt(rng.nextInt(fringe.length)));
        grew = true;
      }
    }
    ink
      ..clear()
      ..addAll(next);
  }
}

void main(List<String> args) {
  final n = int.parse(args.first);
  stdout.writeln(
    'bird level pools wins away onlyBird blocked flightTurns stalls peakSum opened',
  );
  final source = File(PuzzleCatalog.assetPath).readAsStringSync();
  final opening = args.contains("--opening");
  for (final bird in [if (!opening) false, true]) {
    final puzzles = calibrationCatalog(source).puzzles;
    for (final level in [121, 128, 134, 139]) {
      final p = puzzles[level - 1];
      for (final count in [
        if (!opening) ...[0, 1, -3],
        3,
      ]) {
        var opened = 0,
            wins = 0,
            away = 0,
            blocked = 0,
            turns = 0,
            stalls = 0,
            peak = 0,
            alone = 0;
        for (var i = 0; i < n; i++) {
          final seed = level * 10000 + i;
          final rng = Random(seed);
          final d = Trial(p, p.elements.chooseRefillSeed(Random(seed)))
            ..seedInk(count.abs(), rng);
          if (opening && d.openRoute()) opened++;
          final player = calibrationPlayer(Persona.average, seed);
          var high = count.abs();
          while (!d.finished) {
            final view = visible(d, null, d.ink);
            List<int>? route;
            if (d.animalCell != null) {
              turns++;
              route = d.flight();
              if (route == null) {
                blocked++;
              } else if (d.hops(route.last, d.homeCell!) >=
                  d.hops(d.animalCell!, d.homeCell!)) {
                route = null;
              }
            }
            final rejected = <List<int>>[];
            var moved = false;
            while (rejected.length < 32) {
              final path = route ?? player.choose(view, rejected: rejected);
              route = null;
              if (path == null) break;
              final stroke = d.inspect(path);
              if (stroke != null && !path.any(d.ink.contains) && d.play(path)) {
                final hits = {
                  if (stroke.kind != ElementMove.grow &&
                      stroke.kind != ElementMove.transmute)
                    ...stroke.cells,
                  for (final wave in stroke.resolutions) ...wave.disappearing,
                };
                d.spread(hits, rng, capped: count < 0);
                high = max(high, d.ink.length);
                final left = remaining(d);
                player.accepted(
                  view,
                  path,
                  left,
                  followed: followsHint(view, path),
                );
                player.observe(left);
                moved = true;
                break;
              }
              rejected.add(path);
            }
            if (!moved) {
              stalls++;
              break;
            }
          }
          peak += high;
          if (d.won) wins++;
          if (d.animalCell != null) {
            away++;
            if (remaining(d).isEmpty) alone++;
          }
        }
        stdout.writeln(
          '$bird $level $count $wins $away $alone $blocked $turns $stalls $peak $opened',
        );
      }
    }
  }
}
