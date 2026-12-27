import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/companion_motion.dart';
import 'package:tarot_squared/fool/element_level.dart';

void main() {
  test('each animal travels in two poses and rests at both ends', () {
    final frames = <int>{};
    for (final animal in Companion.values) {
      for (final steps in [2, 5, 15]) {
        expect(animal.movingPose(0, steps), isNull);
        expect(animal.movingPose(steps.toDouble(), steps), isNull);
        final samples = [
          for (var i = 1; i < 100; i++)
            animal.movingPose(i * steps / 100, steps)!,
        ];
        final poses = samples.map((sample) => sample.frame).toSet();
        expect(poses, hasLength(2), reason: animal.name);
        frames.addAll(poses);
        for (final sample in samples) {
          expect(sample.lift, inInclusiveRange(0, .23));
          if (animal == Companion.serpents) {
            expect(sample.lift, 0);
          } else {
            expect(sample.sway, 0);
          }
        }
      }
    }
    expect(
      frames,
      unorderedEquals([
        ...List.generate(14, (i) => i),
        16,
        17,
        18,
        19,
        20,
        21,
        22,
        23,
        24,
        25,
      ]),
    );
    expect(Companion.serpents.movingPose(.5, 2, red: true)!.frame, 15);
    expect(Companion.serpents.movingPose(1.5, 2, red: true)!.frame, 14);
  });

  test(
    'birds stay airborne and the elephant has a lower step than the puppy',
    () {
      for (final bird in [
        Companion.owlet,
        Companion.eaglet,
        Companion.magpie,
      ]) {
        expect(bird.movingPose(1, 3)!.lift, greaterThan(.1));
      }
      expect(Companion.puppy.movingPose(1, 3)!.lift, 0);
      expect(
        Companion.elephant.movingPose(.5, 3)!.lift,
        lessThan(Companion.puppy.movingPose(.5, 3)!.lift),
      );
      expect(Companion.serpents.movingPose(.5, 3)!.sway, greaterThan(0));
      expect(Companion.serpents.movingPose(1.5, 3)!.sway, lessThan(0));
    },
  );
}
