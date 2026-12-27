import '../campaign/cascade_audio.dart';
import 'companion_motion.dart';
import 'element_deal.dart';
import 'element_level.dart';

typedef WaveAudio = ({BoardNote lead, BoardNote? detail});

extension ElementAudio on CascadeSounds {
  List<WaveAudio> stroke(
    ElementDeal deal,
    ElementStroke move,
    Duration position,
  ) {
    final start = deal.board[move.path.first];
    final opening = switch (move.kind) {
      ElementMove.rectangle => BoardSound.shape,
      ElementMove.diamond => BoardSound.diamond,
      ElementMove.tap when start == ElementTile.antimony => BoardSound.crystal,
      ElementMove.tap => BoardSound.card,
      ElementMove.crackFire => BoardSound.crack,
      ElementMove.make =>
        deal.presses.contains(move.path.last)
            ? BoardSound.press
            : BoardSound.fill,
      ElementMove.trace => switch (start.base) {
        ElementTile.salt => BoardSound.salt,
        ElementTile.sulfur => BoardSound.sulfur,
        ElementTile.mercury => BoardSound.mercury,
        ElementTile.copperOre => BoardSound.copper,
        ElementTile.phosphorus => BoardSound.crystal,
        _ => BoardSound.trace,
      },
      ElementMove.spark => BoardSound.spark,
      ElementMove.renew => BoardSound.shuffle,
      ElementMove.transmute => BoardSound.transmute,
      ElementMove.sweep =>
        start == ElementTile.popessRow
            ? BoardSound.sweepRow
            : BoardSound.sweepColumn,
      ElementMove.equalize || ElementMove.grow => BoardSound.grow,
      ElementMove.order => BoardSound.order,
      ElementMove.revolution => BoardSound.turn,
      ElementMove.solitude => BoardSound.silver,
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
              degree: opening == BoardSound.card ? (rank - 2).clamp(0, 4) : 2,
              gain: switch ((opening, rank)) {
                (BoardSound.card, 7) => 1.12,
                (BoardSound.card, 8) => 1.2,
                _ => 1,
              },
            );
      final detail = _detail(deal, move, wave, board, index);
      return (
        lead: lead,
        detail: detail == null || detail == lead.sound
            ? null
            : effect(detail, position, layer: SoundLayer.detail),
      );
    });
    if (move.cascades) {
      final accent = _accents
          .where((sound) => waves.any((wave) => wave.detail?.sound == sound))
          .firstOrNull;
      final selected = waves.indexWhere((wave) => wave.detail?.sound == accent);
      for (final (i, wave) in waves.indexed) {
        if (i != selected && wave.detail != null) {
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
) {
  if (wave?.absorbed.containsValue(ElementTile.nugget) == true) {
    return BoardSound.ingot;
  }
  if (wave?.echoOrigin != null) return BoardSound.rite;
  final presses = wave?.refillBefore?.presses ?? deal.presses;
  if (presses.contains(wave?.origin)) return BoardSound.press;
  if (index == 0 && move.kind == ElementMove.renew) return null;
  if (index == 0 && move.path.any((i) => board[i] == ElementTile.wild)) {
    return BoardSound.wild;
  }
  final roots = wave?.refillBefore?.rooted ?? deal.rooted;
  final targets = wave?.targets ?? move.cells;
  final hits = <BoardSound>{};
  for (final cell in targets) {
    final tile = board[cell];
    final gone = wave?.disappearing.contains(cell) ?? true;
    if (tile == ElementTile.nugget) return BoardSound.mint;
    if (tile == ElementTile.silver) return BoardSound.silver;
    if (tile == ElementTile.tin) hits.add(BoardSound.tin);
    if (tile.isIron) hits.add(gone ? BoardSound.breakIron : BoardSound.bend);
    if (tile == ElementTile.stone) {
      hits.add(gone ? BoardSound.breakStone : BoardSound.stone);
    }
    if (tile.frozen || tile == ElementTile.mirror) hits.add(BoardSound.ice);
    if (tile == ElementTile.shield) hits.add(BoardSound.breakIron);
    if (roots.contains(cell) && gone) hits.add(BoardSound.root);
    if (tile == ElementTile.wild) hits.add(BoardSound.wild);
    if (tile.grain) hits.add(gone ? BoardSound.salt : BoardSound.chip);
    if (tile.isPhosphorus) hits.add(BoardSound.crystal);
    if (tile.isSulfur) hits.add(BoardSound.sulfur);
    if (tile.isCopper) hits.add(BoardSound.copper);
    if (tile == ElementTile.mercury) hits.add(BoardSound.mercury);
  }
  if (wave != null && wave.absorbed.isNotEmpty) hits.add(BoardSound.absorb);
  if (index == move.resolutions.length - 1 && move.burnouts.isNotEmpty) {
    hits.add(BoardSound.burn);
  }
  return _accents.where(hits.contains).firstOrNull;
}

const _accents = [
  BoardSound.rite,
  BoardSound.silver,
  BoardSound.tin,
  BoardSound.press,
  BoardSound.breakIron,
  BoardSound.breakStone,
  BoardSound.ice,
  BoardSound.root,
  BoardSound.absorb,
  BoardSound.bend,
  BoardSound.stone,
  BoardSound.crystal,
  BoardSound.chip,
  BoardSound.burn,
  BoardSound.wild,
  BoardSound.mercury,
  BoardSound.copper,
  BoardSound.sulfur,
  BoardSound.salt,
];

int remainingLeadRows(ElementDeal deal) {
  if (!deal.level.hasLead) return 0;
  var rows = 0;
  for (final (i, tile) in deal.board.indexed) {
    if (tile == ElementTile.lead) rows += deal.size.rows - deal.size.rowOf(i);
  }
  return rows;
}

BoardSound? leadLanding(ElementDeal deal, int previousRows) =>
    remainingLeadRows(deal) < previousRows ? BoardSound.leadDrop : null;

BoardSound? settlementSound(ElementDeal deal) {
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
    : cycles = CompanionMotion.cyclesFor(steps);

  final Companion animal;
  final int cycles;
  int _last = -1;
  bool _finished = false;

  static BoardNote arrival(Companion animal) => BoardNote(switch (animal) {
    Companion.puppy => BoardSound.puppyBark,
    Companion.kitten => BoardSound.kittenMeow,
    Companion.magpie => BoardSound.magpieCall,
    Companion.squirrel => BoardSound.crystal,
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
