import 'dart:math';
import 'dart:typed_data';

import 'cascade_audio.dart';

enum _Voice {
  clear(.008, .09, .0038, .54),
  round(.012, .22, .005, .34);

  const _Voice(this.glide, this.bend, this.attack, this.overtone);
  final double glide, bend, attack, overtone;

  double sample(double time, double ratio, bool held) {
    if (time <= 0) return 0;
    final duration = held ? .38 : .20;
    if (time >= duration) return 0;
    final phase =
        2 *
        pi *
        293.665 *
        ratio *
        (time - bend * glide * (1 - exp(-time / glide)));
    final envelope =
        pow(1 - exp(-time / attack), 1.7) *
        exp(-time / (held ? .065 : .034)) *
        min(1.0, (duration - time) / .023);
    final body = sin(phase) + overtone * sin(2 * phase) * exp(-time / .048);
    final texture = .085 * sin(3 * phase) * exp(-time / .018);
    return envelope * (body + texture);
  }
}

const _rate = 44100;

class _Sound {
  _Sound(BoardSound sound) : random = Random(sound.index);

  final Random random;
  final samples = Float64List(_rate);
  int frames = 0;

  void add(
    double at,
    double length,
    double Function(double t, double progress) sample,
  ) {
    final start = (at * _rate).round();
    final count = (length * _rate).round();
    frames = max(frames, start + count);
    for (var i = 0; i < count; i++) {
      samples[start + i] += sample(i / _rate, i / (count - 1));
    }
  }

  void tone(
    double at,
    double hz,
    double length,
    double level, {
    double attack = .003,
    double? end,
    double decay = 5,
  }) {
    add(at, length, (t, u) {
      final phase = 2 * pi * t * (hz + ((end ?? hz) - hz) * u / 2);
      return level *
          sin(phase) *
          (1 - exp(-t / attack)) *
          exp(-u * decay) *
          min(1.0, (1 - u) * 10);
    });
  }

  void voice(
    double at,
    double length,
    double start,
    double crest,
    double end, {
    double buzz = .3,
    double flutter = 0,
    double tremolo = 0,
  }) {
    var phase = 0.0;
    add(at, length, (t, u) {
      final pitch =
          start +
          (end - start) * u +
          (crest - (start + end) / 2) * 4 * u * (1 - u);
      final wobble = sin(2 * pi * flutter * t);
      phase += 2 * pi * pitch * (1 + .035 * wobble) / _rate;
      final envelope = min(1.0, u * 10) * min(1.0, (1 - u) * 4);
      return envelope *
          (1 + tremolo * wobble) *
          (sin(phase) +
              buzz *
                  (sin(2 * phase) +
                      .65 * sin(3 * phase) +
                      .4 * sin(5 * phase)));
    });
  }

  void brush(
    double at,
    double length,
    double low,
    double high,
    double level, {
    double crest = .3,
  }) {
    final a = 1 - exp(-2 * pi * low / _rate);
    final b = 1 - exp(-2 * pi * high / _rate);
    var bass = 0.0, treble = 0.0;
    add(at, length, (t, u) {
      final noise = random.nextDouble() * 2 - 1;
      bass += a * (noise - bass);
      treble += b * (noise - treble);
      final shape = u < crest ? u / crest : (1 - u) / (1 - crest);
      return level * (treble - bass) * shape * shape;
    });
  }

  void grains(
    double at,
    int count,
    double span,
    double hz, {
    double length = .028,
  }) {
    for (var i = 0; i < count; i++) {
      final offset = at + span * (i + random.nextDouble() * .8) / count;
      final frequency = hz * (.65 + random.nextDouble() * .8);
      tone(
        offset,
        frequency,
        length,
        .25 + random.nextDouble() * .65,
        attack: .001,
      );
      brush(
        offset,
        length * .6,
        frequency * .4,
        frequency * 2,
        1.1,
        crest: .12,
      );
    }
  }

  void bell(
    double at,
    double hz,
    double length, {
    double level = 1,
    double partial = 2.71,
  }) {
    tone(at, hz, length, level, decay: 3.7);
    tone(at, hz * partial, length * .54, level * .34);
    tone(at, hz * 4.08, length * .27, level * .13);
    tone(at, hz * 1.009, length * .88, level * .38);
  }

  void drop(double at, double hz, double level) {
    tone(at, hz, .108, level, end: hz * 2.45, attack: .005);
    tone(at, hz * 1.95, .055, .24 * level, end: hz * 3.8);
  }

  void pluck(double at, double hz, double length, double level) {
    for (var i = 1; i <= 5; i++) {
      tone(at, hz * i, length / sqrt(i), level / i, attack: .0018);
    }
    brush(at, .024, 300, 2900, .26 * level, crest: .12);
  }

  Uint8List render(BoardSound sound) {
    const d = 293.665;
    switch (sound) {
      case BoardSound.trace ||
          BoardSound.leadDrop ||
          BoardSound.foalSteps ||
          BoardSound.foalArrival ||
          BoardSound.advance:
        throw ArgumentError('$sound is a recording');
      case BoardSound.ceramic ||
          BoardSound.ceramicEnd ||
          BoardSound.bubble ||
          BoardSound.bubbleEnd:
        final held =
            sound == BoardSound.ceramicEnd || sound == BoardSound.bubbleEnd;
        final voice =
            sound == BoardSound.ceramic || sound == BoardSound.ceramicEnd
            ? _Voice.clear
            : _Voice.round;
        add(0, held ? .38 : .20, (t, u) => voice.sample(t, 1, held));

      case BoardSound.card:
        brush(0, .086, 320, 2100, 1.4);
        tone(.019, 255, .09, .32, end: 130);
      case BoardSound.shape:
        pluck(0, d, .26, 1);
        pluck(.038, d * 1.5, .26, .75);
      case BoardSound.diamond:
        bell(0, d * 2, .36, partial: 2);
        bell(.064, d * 3, .24, level: .52, partial: 2);
      case BoardSound.fill:
        brush(0, .14, 320, 1600, 1.8, crest: .7);
        pluck(.089, d, .18, .63);
      case BoardSound.stamp:
        brush(0, .074, 200, 2600, 1.8, crest: .12);
        tone(0, 225, .105, .9, end: 102);
        pluck(.056, d * 2, .12, .46);
      case BoardSound.slide:
        brush(0, .135, 650, 3100, 1, crest: .65);
        brush(.085, .115, 210, 1400, .8);
        tone(.125, 385, .09, .22, end: 195);
      case BoardSound.crack:
        grains(0, 6, .058, 1270);
        tone(.039, 198, .125, .64, end: 88);
      case BoardSound.press:
        brush(0, .051, 200, 1800, 1, crest: .15);
        tone(0, 215, .086, .6, end: 141);
        bell(.074, 220, .105, partial: 3.2);
      case BoardSound.absorb:
        tone(0, 180, .155, .48, end: 615, attack: .053, decay: 1.7);
        brush(0, .15, 380, 1900, .65, crest: .8);
      case BoardSound.shuffle:
        for (final delay in [0.0, .051, .092, .128, .158, .187, .211]) {
          brush(delay, .068, 530, 2300, 1, crest: .18);
          tone(delay, 310, .04, .08, end: 163);
        }
      case BoardSound.transmute:
        tone(0, d, .33, .68, end: d * 2, attack: .065, decay: 1.9);
        tone(.025, d * 1.5, .34, .34, end: d * 3, attack: .078, decay: 2);
        grains(.13, 8, .20, 1550, length: .063);
      case BoardSound.sweepRow || BoardSound.sweepColumn:
        final row = sound == BoardSound.sweepRow;
        brush(
          0,
          .325,
          row ? 430 : 140,
          row ? 2200 : 1100,
          1,
          crest: row ? .34 : .68,
        );
        brush(.042, .184, 800, 3400, .34, crest: row ? .73 : .24);
        tone(
          0,
          row ? 200 : 510,
          .31,
          .09,
          end: row ? 510 : 200,
          attack: .06,
          decay: 2,
        );
      case BoardSound.grow:
        for (final (i, ratio) in [1.0, 1.5, 2.0].indexed) {
          final at = i * .073;
          tone(at, d * ratio, .34, 1 / ratio, attack: .054, decay: 2.5);
          tone(at, d * ratio * 1.012, .32, .4 / ratio, attack: .068, decay: 2);
        }
        brush(0, .44, 270, 1320, .58, crest: .48);
      case BoardSound.equalize:
        for (final ratio in [.75, 1.25]) {
          tone(0, d * ratio, .24, .8, end: d * (2 - ratio), decay: 1.6);
        }
        bell(.12, d * 2, .32, level: .55, partial: 2);
      case BoardSound.solitude:
        brush(0, .37, 410, 1720, .58, crest: .32);
        tone(.035, d * 2, .52, .84, attack: .046, decay: 3.5);
        tone(.035, d * 4, .29, .19, attack: .034);
      case BoardSound.revolution:
        brush(0, .405, 85, 1290, 1.7, crest: .57);
        for (final at in [0.0, .081, .14, .19, .236, .29, .36]) {
          tone(at, 418, .07, .47, end: 208);
          brush(at, .04, 390, 3100, 1, crest: .12);
        }
        tone(.36, 165, .154, 1, end: 88);
      case BoardSound.order:
        for (final at in [0.0, .142]) {
          tone(at, 186, .192, 1, end: 83, attack: .002);
          tone(at, 280, .12, .42, end: 184);
          brush(at, .086, 70, 950, 1.25, crest: .09);
        }
        bell(.146, d, .275, level: .52);
      case BoardSound.attraction:
        pluck(0, d, .18, 1);
        tone(.027, d * .75, .16, .56, attack: .022, end: d * 2, decay: 1.6);
        brush(.03, .14, 640, 3800, .18);
        tone(.175, d * 2, .14, .20);
      case BoardSound.bell:
        bell(0, d, .68, partial: 2.38);
        tone(0, d * .5, .61, .53, attack: .006, decay: 3);
        tone(0, d * 3.02, .34, .22, decay: 4);
      case BoardSound.crackedBell:
      case BoardSound.brokenBell:
        final split = sound == BoardSound.crackedBell ? .035 : .083;
        bell(0, d, .56, partial: 2.38 + split * 4);
        bell(.006, d * (1 + split), .41, level: .58, partial: 2.38 - split * 3);
        tone(0, d * .5, .46, .48, attack: .004, decay: 3);
      case BoardSound.rite:
        bell(0, d * 1.5, .62, partial: 2.02);
        bell(.163, d * 1.5, .425, level: .33, partial: 2.02);
        tone(0, d * .75, .52, .43, attack: .025, decay: 3);
      case BoardSound.wild:
        tone(0, 430, .094, .76, end: 890);
        tone(.062, 885, .126, .56, end: 470);
      case BoardSound.salt:
        grains(0, 17, .147, 1610, length: .021);
        brush(0, .16, 990, 3500, .66);
      case BoardSound.crystal:
        bell(0, d * 3, .30, partial: 1.5);
        bell(.063, d * 4, .32, level: .58, partial: 1.5);
      case BoardSound.chip:
        grains(0, 4, .031, 1570);
        tone(.007, 745, .088, .52);
      case BoardSound.sulfur ||
          BoardSound.kindle ||
          BoardSound.burn ||
          BoardSound.spark:
        final (length, count, crest) = switch (sound) {
          BoardSound.spark => (.103, 3, .09),
          BoardSound.kindle => (.19, 5, .73),
          BoardSound.burn => (.31, 8, .21),
          _ => (.162, 4, .43),
        };
        brush(0, length, 420, 2900, 1.9, crest: crest);
        brush(0, length, 90, 640, 2.5, crest: crest);
        grains(0, count, length * .86, 790, length: .014);
        if (sound == BoardSound.spark) tone(0, 1260, .075, .39, end: 340);
      case BoardSound.mercury:
        drop(0, 458, 1);
        drop(.086, 292, .79);
      case BoardSound.spread:
        for (final (i, hz) in [258.0, 314.0, 451.0, 565.0].indexed) {
          drop(.057 * i, hz, 1 - i * .12);
        }
        brush(0, .26, 100, 1100, .58);
      case BoardSound.explosion:
        tone(0, 191, .24, .75, end: 48);
        brush(0, .265, 55, 1200, 2.5, crest: .085);
        grains(.018, 8, .13, 580);
        drop(.145, 243, .5);
      case BoardSound.ink:
        brush(0, .245, 130, 980, 1.8, crest: .68);
        tone(.034, 325, .216, .54, end: 86, attack: .034, decay: 2);
        drop(.165, 146, .34);
      case BoardSound.wash:
        brush(0, .22, 450, 3200, 1.6, crest: .19);
        tone(0, 187, .148, .42, end: 561);
        drop(.051, 324, .28);
      case BoardSound.gold:
        tone(0, 240, .14, .85, end: 104);
        grains(.012, 9, .12, 1100, length: .058);
        for (final (i, ratio) in [1.0, 1.5, 2.0].indexed) {
          bell(.044 + .053 * i, d * ratio, .21, level: .65, partial: 3.1);
        }
      case BoardSound.nugget:
        bell(0, d * 2, .19, partial: 3.1);
        pluck(.051, d * 3, .12, .53);
      case BoardSound.phosphorus:
        tone(0, d * 1.5, .192, .8, end: d * 3, attack: .012, decay: 2.1);
        brush(.016, .14, 900, 4600, .47, crest: .72);
      case BoardSound.flash:
        brush(0, .17, 720, 4800, 1.1, crest: .14);
        grains(.019, 8, .091, 1810);
        bell(0, d * 3, .28, partial: 2.1);
      case BoardSound.zincArc:
        for (final at in [0.0, .039, .092]) {
          brush(at, .044, 940, 6700, .88, crest: .16);
          tone(at, 1850, .067, .42, end: 510, decay: 3.2);
        }
        bell(.11, d * 4, .175, level: .37);
      case BoardSound.elastic:
        tone(0, d * .5, .103, .74, end: d * 3, decay: 1.4);
        tone(.09, d * 3, .2, .8, end: d * .5, decay: 2.9);
        brush(.09, .037, 380, 3600, 1, crest: .15);
      case BoardSound.whirlwind:
        brush(0, .35, 460, 5900, .96, crest: .42);
        tone(.04, d * 3, .27, .47, end: d, attack: .053);
        bell(.24, d * 2, .23, partial: 3.1, level: .72);
      case BoardSound.antimony:
        tone(0, d * .75, .164, .84, end: d * 5, decay: 1.7);
        brush(0, .146, 690, 4350, 1, crest: .7);
        bell(.129, d * 3, .193, level: .57);
      case BoardSound.copper:
        bell(0, d, .24, partial: 2.43);
        brush(0, .04, 100, 1750, .96, crest: .19);
      case BoardSound.melt:
        tone(0, 470, .236, .7, end: 122, attack: .018, decay: 2.3);
        brush(0, .21, 270, 2200, .84, crest: .58);
      case BoardSound.ingot:
        tone(0, 161, .139, 1, end: 124);
        bell(.021, 359, .176, level: .63);
      case BoardSound.mint:
        for (final (i, offset) in [0.0, .087, .142, .179].indexed) {
          bell(offset, 880, .13, level: 1 - i * .21, partial: 1.63);
        }
      case BoardSound.silver:
        bell(0, d * 4, .15, partial: 2.49);
        bell(.083, d * 6, .205, level: .45, partial: 2);
      case BoardSound.tin:
        bell(0, d * 2, .245, partial: 2.18);
        bell(.048, d * 3, .27, level: .61, partial: 1.68);
      case BoardSound.stone || BoardSound.breakStone:
        brush(0, .095, 75, 880, 1.9, crest: .11);
        tone(.002, 176, .103, .55, end: 82);
        if (sound == BoardSound.breakStone) {
          grains(.034, 14, .172, 378, length: .044);
        }
      case BoardSound.block:
        brush(0, .068, 150, 1610, 1.4, crest: .1);
        tone(0, 270, .104, .93, end: 176);
        tone(0, 680, .067, .26);
      case BoardSound.shield:
        bell(0, 238, .28, partial: 3.82);
        brush(0, .074, 160, 2700, 1.6, crest: .13);
        tone(.054, 152, .17, .68, end: 68);
      case BoardSound.reflect:
        tone(0, d * 2, .084, .71, end: d * 5, decay: 2);
        tone(.058, d * 5, .133, .59, end: d * 2, decay: 2);
      case BoardSound.shatter:
        bell(0, d * 4, .102, partial: 1.64);
        grains(.012, 19, .194, 2460, length: .071);
        brush(.009, .224, 670, 5200, 1.12, crest: .13);
      case BoardSound.ratchet || BoardSound.cogwheel:
        for (final at in [0.0, .041, .093]) {
          brush(at, .045, 280, 3100, 1.2, crest: .1);
          tone(at, 545, .055, .56, end: 355);
        }
        if (sound == BoardSound.cogwheel) {
          bell(.101, 193, .214, partial: 3.5);
          grains(.115, 6, .106, 610, length: .04);
        }
      case BoardSound.root:
        for (final at in [0.0, .046, .119]) {
          brush(at, .071, 135, 1420, 1.2, crest: .3);
          tone(at, 364, .047, .23, end: 131);
        }
      case BoardSound.bend:
        tone(0, 262, .232, 1, end: 145, attack: .018, decay: 2.7);
        tone(0, 489, .186, .35, end: 237, attack: .016, decay: 2.5);
      case BoardSound.breakIron:
        bell(0, 174, .21, partial: 3.36);
        brush(.015, .065, 180, 2210, 1.6, crest: .1);
        bell(.078, 370, .152, level: .59);
      case BoardSound.turn:
        brush(0, .18, 670, 2850, 1, crest: .6);
        brush(.098, .092, 130, 930, 1.4, crest: .21);
      case BoardSound.refill:
        brush(0, .12, 260, 1460, 1, crest: .55);
        brush(.039, .097, 620, 2050, .61, crest: .65);
      case BoardSound.wheel:
        brush(0, .18, 200, 1940, .96);
        tone(0, 240, .185, .3, end: 485, attack: .027, decay: 2.4);
      case BoardSound.select:
        pluck(0, d * 2, .077, .68);
      case BoardSound.place:
        brush(0, .12, 160, 1390, 1.7, crest: .24);
        pluck(.05, d, .151, .57);
      case BoardSound.award:
        pluck(0, d, .27, 1);
        bell(.096, d * 2, .39, level: .76, partial: 2);
      case BoardSound.charge:
        tone(0, 242, .117, .54, end: 395, attack: .018);
      case BoardSound.undo:
        brush(0, .088, 610, 2420, 1, crest: .76);
      case BoardSound.miss:
        tone(0, 188, .097, 1, end: 120);
        tone(.063, 146, .10, .55, end: 96);
      case BoardSound.squareClose:
        pluck(0, d, .112, 1);
        tone(0, d * .5, .085, .48, end: 110);
      case BoardSound.diamondClose:
        bell(0, d * 3, .127, partial: 2.36);
        bell(.032, d * 4, .123, level: .62, partial: 2.36);
      case BoardSound.pawStep:
        brush(0, .052, 460, 3600, .84);
        tone(.012, 340, .078, .7, end: 145);
        brush(.025, .052, 180, 1220, 1);
      case BoardSound.hoofStep:
        tone(0, 620, .064, .86, end: 365);
        tone(.018, 355, .09, .93, end: 215);
        brush(0, .05, 760, 4750, .85);
      case BoardSound.heavyStep:
        brush(0, .132, 110, 940, 1.3);
        tone(.009, 178, .155, 1, end: 78, decay: 4);
        tone(.018, 288, .112, .42, end: 150);
      case BoardSound.wingBeat:
        brush(0, .146, 120, 1650, 1, crest: .44);
        brush(.062, .105, 620, 3100, .28);
      case BoardSound.slither:
        brush(0, .15, 1650, 5500, .72, crest: .42);
        brush(.06, .118, 710, 3100, .65, crest: .54);
      case BoardSound.puppyBark:
        brush(0, .15, 410, 3200, 1.2);
        voice(.014, .144, 550, 810, 335, buzz: .74, flutter: 29, tremolo: .14);
      case BoardSound.kittenMeow:
        voice(0, .345, 495, 794, 388, buzz: .46, flutter: 6);
        brush(.22, .14, 350, 2300, .32);
      case BoardSound.owlHoot:
        voice(0, .105, 610, 695, 645, buzz: .07);
        voice(.153, .264, 576, 552, 460, buzz: .09);
        brush(.13, .31, 260, 1400, .48);
      case BoardSound.mothArrival:
        for (final start in [0.0, .055, .10]) {
          brush(start, .075, 1450, 5100, .6, crest: .36);
        }
        tone(.09, 1350, .24, .47, end: 1340, decay: 4);
      case BoardSound.lionRoar:
        voice(0, .39, 125, 185, 78, buzz: 1.3, flutter: 27, tremolo: .41);
        brush(0, .41, 115, 980, .94, crest: .3);
      case BoardSound.squirrelChirp:
        for (final start in [0.0, .093]) {
          voice(start, .078, 1610, 1870, 1030, buzz: .19, flutter: 38);
          brush(start, .068, 1500, 4900, .4);
        }
      case BoardSound.magpieCall:
        for (final start in [0.0, .085, .17]) {
          voice(start, .071, 1170, 1620, 890, buzz: .4, flutter: 32);
          brush(start, .055, 1680, 4400, .27);
        }
      case BoardSound.eagleCall:
        voice(0, .205, 1260, 1930, 900, buzz: .11, flutter: 18);
        voice(.22, .095, 1630, 1570, 1070, buzz: .08);
      case BoardSound.ramBleat:
        voice(0, .335, 305, 378, 264, buzz: 1, flutter: 15, tremolo: .37);
      case BoardSound.elephantTrumpet:
        brush(0, .29, 340, 2750, .96);
        voice(.018, .37, 284, 635, 510, buzz: 1.2, flutter: 23, tremolo: .1);
      case BoardSound.serpentHiss:
        brush(0, .24, 2600, 8500, .91, crest: .42);
        brush(.122, .232, 2200, 6450, .76, crest: .37);
      case BoardSound.clear:
        pluck(0, d, .29, .9);
        pluck(.11, d * 1.5, .29, .7);
        bell(.25, d * 2, .43, level: .67, partial: 2);
        tone(.25, d, .37, .63, attack: .018, decay: 3);
      case BoardSound.fail:
        tone(0, d, .28, .8, attack: .023, decay: 3);
        tone(.152, d * .75, .364, .73, attack: .04, decay: 3);
    }
    const window = _rate ~/ 10;
    var peak = 0.0, energy = 0.0, maxEnergy = 0.0;
    for (var i = 0; i < frames; i++) {
      final sample = samples[i];
      peak = max(peak, sample.abs());
      energy += sample * sample;
      if (i >= window) {
        final previous = samples[i - window];
        energy -= previous * previous;
      }
      maxEnergy = max(maxEnergy, energy);
    }
    final target = switch (sound) {
      BoardSound.undo || BoardSound.miss => .032,
      _ => .045,
    };
    final gain = min(.24 / peak, target / sqrt(maxEnergy / window));
    return _wav(samples, frames, gain);
  }
}

Map<BoardSound, Uint8List> synthesizeEffects() => {
  for (final sound in BoardSound.values)
    if (!sound.recorded) sound: _Sound(sound).render(sound),
};

Uint8List _wav(Float64List samples, int frames, double gain) {
  const rate = _rate;
  final data = ByteData(44 + frames * 4);
  void tag(int offset, String text) =>
      data.buffer.asUint8List().setAll(offset, text.codeUnits);
  tag(0, 'RIFF');
  data.setUint32(4, data.lengthInBytes - 8, Endian.little);
  tag(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 2, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 4, Endian.little);
  data.setUint16(32, 4, Endian.little);
  data.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, frames * 4, Endian.little);
  for (var i = 0; i < frames; i++) {
    final sample = samples[i] * gain;
    final pcm = (sample.clamp(-1, 1) * 32767).round();
    data.setInt16(44 + i * 4, pcm, Endian.little);
    data.setInt16(46 + i * 4, pcm, Endian.little);
  }
  return data.buffer.asUint8List();
}
