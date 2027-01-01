import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';

class MechanicUsage {
  final used = <String>{};
  int _vineCount = 0;
  int _scrolls = 0, _shutters = 0, _flowers = 0, _gilded = 0, _water = 0;

  void _falls(ElementLevel level, Map<int, int> falls) {
    if (level.triangles.isEmpty || used.contains('slide')) return;
    for (final entry in falls.entries) {
      var cell = entry.key;
      for (var step = 0; step < entry.value && cell >= 0; step++) {
        if (level.outlets.containsKey(cell)) {
          used.add('slide');
          return;
        }
        cell = level.upstream(cell);
      }
    }
  }

  void _rank(int rank) {
    used.add('numbered');
    used.add('rank$rank');
  }

  void _hit(ElementTile tile) {
    if (tile.isIron) {
      used.add('iron');
    } else if (tile.isCopper) {
      used.add('copper');
    } else if (tile == ElementTile.nugget) {
      used.add('gold');
    } else if (tile.traceableElement ||
        tile == ElementTile.bell ||
        tile == ElementTile.stone ||
        tile == ElementTile.antimony ||
        tile == ElementTile.zinc ||
        tile == ElementTile.elastic ||
        tile.directional ||
        tile == ElementTile.lead ||
        tile == ElementTile.tin ||
        tile == ElementTile.silver) {
      used.add(tile.base.name);
    }
  }

  void before(ElementDeal deal, ElementStroke stroke) {
    _vineCount = deal.vines.length;
    if (deal.level.hasMarks) {
      _scrolls = deal.scrolls.length;
      _flowers = deal.flowers.length;
      _shutters = deal.shutters.length;
      _water = deal.filledCanalCells.length;
      _gilded = deal.gilded.length;
    }
    final path = stroke.path;
    final kind = stroke.kind;
    if (kind == ElementMove.revolution) used.add('wheel');
    if (kind == ElementMove.tap && deal.board[path.first].numbered) {
      used.add('tap');
    }
    if (const {
      ElementMove.trace,
      ElementMove.rectangle,
      ElementMove.diamond,
      ElementMove.spark,
      ElementMove.make,
    }.contains(kind)) {
      used.add(kind.name);
    }
    if (kind == ElementMove.crackFire) used.add('make');
    if (deal.leadsCompanion(stroke)) used.add('companion');
    if (path.length == 1 && !deal.board[path.first].numbered) {
      final card = deal.board[path.first];
      used.add(card.popess ? 'popess' : card.name);
    }
    if (deal.fences.isNotEmpty) {
      final cleared = stroke.resolutions.isEmpty
          ? stroke.cells
          : {for (final wave in stroke.resolutions) ...wave.disappearing};
      if (deal.fences.any(
        (e) => cleared.contains(e.$1) || cleared.contains(e.$2),
      )) {
        used.add('fence');
      }
    }
    if (kind == ElementMove.attract) used.add('lovers');
    if (kind == ElementMove.make || kind == ElementMove.crackFire) {
      _rank(path.length - 1);
      final blank = deal.board[path.last];
      if (blank.stamped) used.add('stamp');
      if (blank == ElementTile.cracked) used.add('cracked');
      if (blank == ElementTile.press) used.add('press');
    }
    if (kind == ElementMove.renew ||
        kind == ElementMove.grow ||
        kind == ElementMove.equalize ||
        kind == ElementMove.transmute) {
      return;
    }
    for (final i in stroke.cells) {
      _hit(deal.board[i]);
    }
    for (final (index, wave) in stroke.resolutions.indexed) {
      final frame = wave.refillBefore;
      if (frame != null) _falls(deal.level, frame.falls);
      final board = frame?.board ?? deal.board;
      if (wave.reflectedPaths.isNotEmpty) used.add('mirror');
      if (wave.echoOrigin != null) used.add('pope');
      if (wave.origin case final origin?) {
        if (board[origin].numbered) _rank(board[origin].rank);
      }
      for (final i in stroke.waveImpact(index)) {
        _hit(board[i]);
      }
      for (final entry in wave.absorbed.entries) {
        if (!board[entry.key].blankCard) continue;
        if (board[entry.key].stamped) used.add('stamp');
        if (board[entry.key] == ElementTile.cracked) used.add('cracked');
        if (board[entry.key] == ElementTile.press) used.add('press');
        if (entry.value.numbered) _rank(entry.value.rank);
      }
      if (wave.absorbed.values.contains(ElementTile.nugget)) used.add('gold');
    }
  }

  void after(ElementDeal deal, Set<int> ink, int delivered) {
    for (final goal in deal.level.goals.entries) {
      if (goal.key.growingObstacle && deal.progress[goal.key] == goal.value) {
        used.add(goal.key.name);
      }
    }
    if (deal.level.hasMarks) {
      if (deal.scrolls.length < _scrolls) used.add('scroll');
      if (deal.flowers.length < _flowers) used.add('flower');
      if (deal.shutters.length < _shutters) used.add('shutter');
      if (deal.filledCanalCells.length > _water) used.add('canal');
      if (deal.gilded.length > _gilded) used.add('gilding');
    }
    if (deal.vines.length < _vineCount) used.add('vine');
    if (ink.any((i) => !deal.stains.contains(i))) used.add('ink');
    if ((deal.progress[ElementTile.lead] ?? 0) > delivered) used.add('lead');
    _falls(deal.level, deal.fallRows);
  }
}
