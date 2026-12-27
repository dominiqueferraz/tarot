import 'dart:math' as math;

import 'element_level.dart';

typedef CompanionPose = ({int frame, double lift, double sway, double tilt});

extension CompanionMotion on Companion {
  static int cyclesFor(int steps) => math.min(steps, 8);

  CompanionPose? movingPose(double progress, int steps, {bool red = false}) {
    if (progress <= 0 || progress >= steps) return null;
    final cycles = cyclesFor(steps);
    final travel = progress / steps;
    final beat = travel * cycles;
    final phase = beat % 1;
    final arc = 4 * phase * (1 - phase);
    final wave = math.sin(beat * math.pi);
    final endEase = math.min(1.0, math.min(beat, cycles - beat) * 3);
    final wings = math.sin(2 * math.pi * beat);
    return switch (this) {
      Companion.lion => (
        frame: travel < .5 ? 24 : 25,
        lift: .22 * math.sin(math.pi * travel),
        sway: 0.0,
        tilt: -.17 * math.cos(math.pi * travel),
      ),
      Companion.squirrel => (
        frame: phase < .5 ? 22 : 23,
        lift: .21 * arc,
        sway: 0.0,
        tilt: -.18 * wings,
      ),
      Companion.puppy => (
        frame: phase < .60 ? 0 : 1,
        lift: .12 * arc,
        sway: 0.0,
        tilt: -.085 * wings,
      ),
      Companion.kitten => (
        frame: phase < .48 ? 2 : 3,
        lift: .16 * arc,
        sway: 0.0,
        tilt: -.13 * wings,
      ),
      Companion.moth => (
        frame: phase < .5 ? 20 : 21,
        lift: (.15 + .06 * wings) * endEase,
        sway: 0.0,
        tilt: .12 * wave,
      ),
      Companion.magpie => (
        frame: phase < .5 ? 18 : 19,
        lift: (.15 - .04 * wings) * endEase,
        sway: 0.0,
        tilt: .06 * wave,
      ),
      Companion.owlet => (
        frame: phase < .5 ? 4 : 5,
        lift: (.17 - .045 * wings) * endEase,
        sway: 0.0,
        tilt: .055 * wave,
      ),
      Companion.eaglet => (
        frame: beat % 2 < .8 ? 6 : 7,
        lift: (.12 + .10 * math.sin(math.pi * travel)) * endEase,
        sway: 0.0,
        tilt: -.1 * math.sin(2 * math.pi * travel),
      ),
      Companion.ram => (
        frame: phase < .54 ? 8 : 9,
        lift: .14 * arc,
        sway: 0.0,
        tilt: -.11 * wings,
      ),
      Companion.elephant => (
        frame: beat.floor().isEven ? 10 : 11,
        lift: .045 * arc,
        sway: 0.0,
        tilt: .055 * wave,
      ),
      Companion.foals => (
        frame: phase < .52 ? 16 : 17,
        lift: .09 * arc,
        sway: 0.0,
        tilt: -.07 * wings,
      ),
      Companion.serpents => (
        frame: (red ? 14 : 12) + (wave > 0 ? 1 : 0),
        lift: 0.0,
        sway:
            .09 * wave * math.min(1.0, (progress - progress.round()).abs() * 6),
        tilt: .09 * wings,
      ),
    };
  }
}
