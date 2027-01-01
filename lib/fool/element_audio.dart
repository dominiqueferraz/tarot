import '../campaign/cascade_audio.dart';
import 'companion_motion.dart';
import 'element_deal.dart';
import 'element_level.dart';
import 'hatch_slide.dart';

typedef WaveAudio = ({BoardNote lead, BoardNote? detail});

WaveAudio reducedWave(List<WaveAudio> waves) {
  final opening = waves.first.lead;
  final lead = switch (opening.sound) {
    BoardSound.ceramic || BoardSound.bubble => waves.last.lead,
    _ => opening,
  };
  return (
    lead: lead,
    detail: waves.map((wave) => wave.detail).nonNulls.firstOrNull,
  );
}

extension ElementAudio on CascadeSounds {
  List<WaveAudio> stroke(
    ElementDeal deal,
    ElementStroke move,
    Duration position,
  ) {
    move = move.effect;
    final start =
        (move.resolutions.firstOrNull?.refillBefore?.board ??
        deal.board)[move.path.first];
    final opening = switch (move.kind) {
      ElementMove.rectangle => BoardSound.shape,
      ElementMove.diamond => BoardSound.diamond,
      ElementMove.tap when start == ElementTile.antimony => BoardSound.antimony,
      ElementMove.tap => BoardSound.card,
      ElementMove.crackFire => BoardSound.crack,
      ElementMove.make when deal.board[move.path.last].stamped =>
        BoardSound.stamp,
      ElementMove.make =>
        deal.presses.contains(move.path.last)
            ? BoardSound.press
            : BoardSound.fill,
      ElementMove.trace => switch (start.base) {
        ElementTile.salt => BoardSound.salt,
        ElementTile.sulfur => BoardSound.sulfur,
        ElementTile.mercury => BoardSound.mercury,
        ElementTile.copperOre => BoardSound.copper,
        ElementTile.nugget => BoardSound.nugget,
        ElementTile.phosphorus =>
          move.path.any((i) => deal.board[i] == ElementTile.phosphorusBlack)
              ? BoardSound.flash
              : BoardSound.phosphorus,
        _ => BoardSound.trace,
      },
      ElementMove.spark => BoardSound.spark,
      ElementMove.renew => BoardSound.shuffle,
      ElementMove.transmute => BoardSound.transmute,
      ElementMove.sweep =>
        start == ElementTile.popessRow
            ? BoardSound.sweepRow
            : BoardSound.sweepColumn,
      ElementMove.equalize => BoardSound.equalize,
      ElementMove.grow => BoardSound.grow,
      ElementMove.order => BoardSound.order,
      ElementMove.revolution => BoardSound.revolution,
      ElementMove.elastic => BoardSound.elastic,
      ElementMove.whirlwind => BoardSound.whirlwind,
      ElementMove.solitude => BoardSound.solitude,
      ElementMove.advance => BoardSound.advance,
      ElementMove.attract => BoardSound.attraction,
    };
    final count = move.resolutions.isEmpty ? 1 : move.resolutions.length;
    final offset = opening == BoardSound.card ? 0 : 1;
    final notes = move.cascades
        ? phrase(count - offset, position)
        : const <BoardNote>[];
    final waves = List<WaveAudio>.generate(count, (index) {
      final wave = move.resolutions.isEmpty ? null : move.resolutions[index];
      final board = wave?.refillBefore?.board ?? deal.board;
      final origin = wave?.origin;
      final rank = origin == null ? start.rank : board[origin].rank;
      final lead = notes.isNotEmpty && index >= offset
          ? notes[index - offset]
          : effect(
              opening,
              position,
              degree: opening == BoardSound.card ? (rank - 2) % 5 : 2,
              octave: opening == BoardSound.card && rank >= 7 ? 1 : 0,
            );
      final detail = _detail(deal, move, wave, board, index, lead.sound);
      return (
        lead: lead,
        detail: detail == null
            ? null
            : effect(detail, position, layer: SoundLayer.detail),
      );
    });
    if (move.cascades) {
      var selected = -1;
      var priority = _accents.length;
      for (final (i, wave) in waves.indexed) {
        final rank = _accentPriority[wave.detail?.sound];
        if (rank == null || rank >= priority) continue;
        selected = i;
        priority = rank;
        if (rank == 0) break;
      }
      for (final (i, wave) in waves.indexed) {
        if (i != selected &&
            wave.detail != null &&
            wave.detail?.sound.rings != true) {
          waves[i] = (lead: wave.lead, detail: null);
        }
      }
    }
    return waves;
  }

  BoardNote? spread(MercurySpread event, Duration position) {
    final sound = event.explosions.isNotEmpty
        ? BoardSound.explosion
        : event.converted.isNotEmpty
        ? BoardSound.spread
        : event.flames.isNotEmpty
        ? BoardSound.burn
        : null;
    return sound == null
        ? null
        : effect(sound, position, layer: SoundLayer.detail);
  }
}

BoardSound? _detail(
  ElementDeal deal,
  ElementStroke move,
  ElementResolution? wave,
  List<ElementTile> board,
  int index,
  BoardSound lead,
) {
  if (wave != null && wave.echoes.isNotEmpty) {
    final marks = wave.refillBefore?.bellMarks ?? deal.bellMarks;
    final ringing = wave.echoes.keys.map((i) => marks[i]! - wave.bellHits(i));
    if (ringing.contains(0)) return BoardSound.brokenBell;
    if (ringing.contains(1)) return BoardSound.crackedBell;
    return BoardSound.bell;
  }
  if (wave != null) {
    final half = wave.refillBefore?.halfOpenScrolls ?? deal.halfOpenScrolls;
    final spells = wave.refillBefore?.inscriptions ?? deal.inscriptions;
    for (final i in wave.vineHits.where(half.contains)) {
      if (spells[i] case final spell?) {
        final sound = switch (spell) {
          ScrollSpell.water => BoardSound.sweepRow,
          ScrollSpell.fire => BoardSound.sweepColumn,
          ScrollSpell.air || ScrollSpell.earth => BoardSound.spark,
        };
        if (lead != sound) return sound;
      }
    }
  }
  if (wave?.echoOrigin != null) return BoardSound.rite;
  if (wave != null && wave.zincArcs.isNotEmpty) return BoardSound.zincArc;
  if (wave?.vineHits.any(deal.vines.contains) == true) return BoardSound.root;
  if (move.kind
      case ElementMove.renew ||
          ElementMove.transmute ||
          ElementMove.grow ||
          ElementMove.equalize ||
          ElementMove.revolution) {
    return null;
  }
  final presses = wave?.refillBefore?.presses ?? deal.presses;
  final fences = wave?.refillBefore?.fences ?? deal.fences;
  final targets = wave?.targets ?? move.cells;
  final hits = <BoardSound>{
    if (presses.contains(wave?.origin) ||
        wave?.absorbed.keys.any(presses.contains) == true)
      BoardSound.press,
    if (wave?.absorbed.keys.any((i) => board[i] == ElementTile.cracked) == true)
      BoardSound.crack,
    if (index == 0 && move.path.any((i) => board[i] == ElementTile.wild))
      BoardSound.wild,
    if (wave?.blocked == true) BoardSound.block,
    if (wave?.reflectedPaths.isNotEmpty == true) BoardSound.reflect,
    if (wave?.absorbed.containsValue(ElementTile.nugget) == true)
      BoardSound.gold,
    if (wave?.absorbed.keys.any((i) => board[i].stamped) == true)
      BoardSound.stamp,
    if (wave?.absorbed.keys.any((i) => board[i] == ElementTile.blank) == true)
      BoardSound.absorb,
    if (index == move.resolutions.length - 1 && move.burnouts.isNotEmpty)
      BoardSound.burn,
  };
  for (final cell in targets) {
    final tile = board[cell];
    final gone =
        wave?.disappearing.contains(cell) ??
        (tile != ElementTile.stone ||
            deal.wallStrengthAt(cell) <= move.stoneDamage);
    if (tile == ElementTile.nugget) hits.add(BoardSound.nugget);
    if (tile == ElementTile.silver) hits.add(BoardSound.silver);
    if (tile == ElementTile.tin) hits.add(BoardSound.tin);
    if (tile.isIron) hits.add(gone ? BoardSound.breakIron : BoardSound.bend);
    if (tile == ElementTile.stone) {
      hits.add(gone ? BoardSound.breakStone : BoardSound.stone);
    }
    if (tile == ElementTile.mirror) hits.add(BoardSound.shatter);
    if (tile == ElementTile.shield) hits.add(BoardSound.shield);
    if (tile == ElementTile.cogwheel) hits.add(BoardSound.cogwheel);
    if (tile == ElementTile.antimony) hits.add(BoardSound.antimony);
    if (gone && (fences.any((e) => e.$1 == cell || e.$2 == cell))) {
      hits.add(BoardSound.root);
    }
    if (tile == ElementTile.wild) hits.add(BoardSound.wild);
    if (tile.grain) hits.add(gone ? BoardSound.salt : BoardSound.chip);
    if (tile.isPhosphorus) {
      hits.add(
        tile == ElementTile.phosphorusBlack
            ? BoardSound.flash
            : BoardSound.phosphorus,
      );
    }
    if (tile.isSulfur) hits.add(BoardSound.sulfur);
    if (tile.isCopper) hits.add(BoardSound.copper);
    if (tile == ElementTile.mercury) hits.add(BoardSound.mercury);
  }
  hits.remove(lead);
  if (lead == BoardSound.flash) hits.remove(BoardSound.phosphorus);
  return _accents.where(hits.contains).firstOrNull;
}

const _accents = [
  BoardSound.bell,
  BoardSound.sweepRow,
  BoardSound.sweepColumn,
  BoardSound.spark,
  BoardSound.rite,
  BoardSound.zincArc,
  BoardSound.silver,
  BoardSound.tin,
  BoardSound.shatter,
  BoardSound.shield,
  BoardSound.cogwheel,
  BoardSound.reflect,
  BoardSound.antimony,
  BoardSound.gold,
  BoardSound.nugget,
  BoardSound.stamp,
  BoardSound.crack,
  BoardSound.press,
  BoardSound.block,
  BoardSound.breakIron,
  BoardSound.breakStone,
  BoardSound.root,
  BoardSound.absorb,
  BoardSound.bend,
  BoardSound.stone,
  BoardSound.flash,
  BoardSound.phosphorus,
  BoardSound.chip,
  BoardSound.burn,
  BoardSound.wild,
  BoardSound.mercury,
  BoardSound.copper,
  BoardSound.sulfur,
  BoardSound.salt,
];

final _accentPriority = {
  for (final (rank, sound) in _accents.indexed) sound: rank,
};

int remainingLeadRows(ElementDeal deal) {
  if (!deal.level.hasLead) return 0;
  var rows = deal.pendingUnits(ElementTile.lead) * deal.size.rows;
  for (final (i, tile) in deal.board.indexed) {
    if (tile == ElementTile.lead) rows += deal.size.rows - deal.size.rowOf(i);
  }
  return rows;
}

BoardSound? leadLanding(ElementDeal deal, int previousRows) =>
    remainingLeadRows(deal) < previousRows ? BoardSound.leadDrop : null;

Set<int> inkBeforeFall(ElementDeal deal, ElementStroke move) {
  if (deal.stains.isEmpty) return const {};
  if (move.kind != ElementMove.revolution) return {...deal.stains};
  final turn = BoardTurn(deal.size, clockwise: move.path.length == 2);
  return deal.stains.map(turn.cell).toSet();
}

BoardSound? inkSound(Set<int> before, Set<int> after) {
  if (before.any((cell) => !after.contains(cell))) return BoardSound.wash;
  if (after.length > before.length) return BoardSound.ink;
  return null;
}

BoardSound? settlementSound(ElementDeal deal) {
  if (deal.level.crossesHatch(deal.fallRows)) return BoardSound.slide;
  if (deal.facing.keys.any((i) => deal.board[i] != ElementTile.shield)) {
    return BoardSound.ratchet;
  }
  final aged = deal.lastAged;
  if (aged.contains(ElementTile.coin)) return BoardSound.mint;
  if (aged.contains(ElementTile.crystal)) return BoardSound.crystal;
  if (aged.contains(ElementTile.copperIngot)) return BoardSound.ingot;
  if (aged.contains(ElementTile.burning) ||
      aged.contains(ElementTile.kindled)) {
    return BoardSound.kindle;
  }
  if (aged.contains(ElementTile.moltenCopper)) return BoardSound.melt;
  if (aged.contains(ElementTile.semi)) return BoardSound.salt;
  if (aged.any((tile) => tile.popess)) return BoardSound.turn;
  if (deal.fallRows.values.any((rows) => rows > 0)) return BoardSound.refill;
  return null;
}

class CompanionSounds {
  CompanionSounds(this.animal, int steps)
    : cycles = animal == Companion.lion ? 1 : CompanionMotion.cyclesFor(steps);

  final Companion animal;
  final int cycles;
  int _last = -1;
  bool _finished = false;

  static BoardNote arrival(Companion animal) => BoardNote(switch (animal) {
    Companion.puppy => BoardSound.puppyBark,
    Companion.kitten => BoardSound.kittenMeow,
    Companion.magpie => BoardSound.magpieCall,
    Companion.lion => BoardSound.lionRoar,
    Companion.squirrel => BoardSound.squirrelChirp,
    Companion.moth => BoardSound.mothArrival,
    Companion.owlet => BoardSound.owlHoot,
    Companion.eaglet => BoardSound.eagleCall,
    Companion.ram => BoardSound.ramBleat,
    Companion.elephant => BoardSound.elephantTrumpet,
    Companion.foals => BoardSound.foalArrival,
    Companion.serpents => BoardSound.serpentHiss,
  }, layer: SoundLayer.animalCall);

  BoardNote? advance(double fraction, {required bool arriving}) {
    if (_finished) return null;
    if (fraction >= 1) {
      _finished = true;
      return arriving ? arrival(animal) : null;
    }
    final (sound, onset, pitch) = switch (animal) {
      Companion.puppy => (BoardSound.pawStep, .76, 0),
      Companion.kitten => (BoardSound.pawStep, .72, 5),
      Companion.magpie => (BoardSound.wingBeat, .43, 6),
      Companion.lion => (BoardSound.heavyStep, .37, 3),
      Companion.squirrel => (BoardSound.pawStep, .68, 10),
      Companion.moth => (BoardSound.wingBeat, .36, 11),
      Companion.owlet => (BoardSound.wingBeat, .38, 3),
      Companion.eaglet => (BoardSound.wingBeat, .67, -4),
      Companion.ram => (BoardSound.hoofStep, .76, 0),
      Companion.elephant => (BoardSound.heavyStep, .65, 0),
      Companion.foals => (BoardSound.foalSteps, .38, 0),
      Companion.serpents => (BoardSound.slither, .2, 0),
    };
    final beat =
        ((fraction * cycles - onset) / (animal == Companion.eaglet ? 2 : 1))
            .floor();
    if (beat <= _last) return null;
    _last = beat;
    return BoardNote(
      sound,
      layer: SoundLayer.gait,
      semitones: pitch + (beat.isOdd ? -2 : 0),
    );
  }
}

class MarkSounds {
  MarkSounds(ElementDeal deal)
    : halfOpen = deal.halfOpenScrolls.length,
      scrolls = (deal.scrolls.length + deal.pendingUnits(ElementTile.scroll)),
      shutters =
          (deal.shutters.length + deal.pendingUnits(ElementTile.shutter)),
      opened = {...deal.openShutters},
      water = deal.filledCanalCells.length,
      gold = deal.gilded.length,
      flowers = (deal.flowers.length + deal.pendingUnits(ElementTile.flower));
  final int scrolls, shutters, gold, flowers, water;
  final int halfOpen;
  final Set<int> opened;

  Iterable<BoardSound> changes(ElementDeal deal) sync* {
    final released =
        scrolls - (deal.scrolls.length + deal.pendingUnits(ElementTile.scroll));
    if (halfOpen > released) {
      yield BoardSound.block;
    }
    if (released > 0 ||
        deal.halfOpenScrolls.isNotEmpty ||
        (deal.flowers.length + deal.pendingUnits(ElementTile.flower)) <
            flowers) {
      yield BoardSound.root;
    }
    if ((deal.shutters.length + deal.pendingUnits(ElementTile.shutter)) <
        shutters) {
      yield BoardSound.crack;
    } else if (opened.length != deal.openShutters.length ||
        !opened.containsAll(deal.openShutters)) {
      yield BoardSound.press;
    }
    if (deal.filledCanalCells.length > water) yield BoardSound.bubble;
    if (deal.gilded.length > gold) yield BoardSound.gold;
  }
}
