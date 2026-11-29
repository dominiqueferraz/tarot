import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/widgets.dart';

import '../artwork.dart';
import '../visuals.dart';
import 'board_footprint.dart';
import 'puzzle_deal.dart';
import 'stroke.dart';
import 'target_counter.dart';

part 'cane_motion.dart';
part 'minimalist_scene.dart';
part 'help_board_art.dart';

const _tile = BoardStyle.tileUnits;
const _water = Color(0xFF528A8D);
const _waterline = Color(0xFFB6D6C9);

void _fitForeground(Canvas canvas, Size size, double left, double right) {
  final sceneWidth = right - left;
  final scale = math.min(
    size.width / sceneWidth,
    size.height / SceneLayout.height,
  );
  canvas.clipRect(Offset.zero & size);
  canvas.translate(
    (size.width - sceneWidth * scale) / 2 - left * scale,
    (size.height - SceneLayout.height * scale) * .78,
  );
  canvas.scale(scale);
}

void _fitMinimalistScene(Canvas canvas, Size size, {bool clip = true}) {
  canvas.scale(
    size.width / SceneLayout.width,
    size.height / SceneLayout.height,
  );
  if (clip) {
    canvas.clipRect(
      const Rect.fromLTWH(0, 0, SceneLayout.width, SceneLayout.height),
    );
  }
}

void _paintSkiff(
  Canvas canvas,
  Artwork artwork,
  Offset origin, {
  double scale = 1,
}) {
  artwork.paint(
    canvas,
    artwork.isMinimalist ? Art.mooredBoat : Art.riverSkiff,
    origin: origin,
    scale: scale,
  );
}

void _woodCourses(Canvas canvas, Rect frame, double spacing) {
  final seam = _pen(const Color(0x99634935), 1.4);
  final grain = _pen(const Color(0x88F4D39A), 1.2);
  for (var x = frame.left + spacing; x < frame.right; x += spacing) {
    canvas.drawLine(Offset(x, frame.top), Offset(x - 5, frame.bottom), seam);
    canvas.drawLine(
      Offset(x + 3, frame.center.dy),
      Offset(math.min(x + spacing - 4, frame.right), frame.center.dy - 1),
      grain,
    );
  }
}

void _lampStand(Canvas canvas, Offset lamp, Offset foot) {
  canvas.drawOval(
    Rect.fromCenter(center: foot, width: 34, height: 8),
    Paint()..color = const Color(0x66543B2B),
  );
  canvas.drawLine(lamp, foot, _pen(const Color(0xFF4D352A), 5));
  canvas.drawLine(
    lamp + const Offset(1.5, 0),
    foot + const Offset(1.5, 0),
    _pen(const Color(0xFFB98752), 1.6),
  );
  _rect(canvas, foot.dx - 8, foot.dy - 6, 16, 6, const Color(0xFF81614B));
}

class RidgePainter extends CustomPainter {
  const RidgePainter({
    required this.artwork,
    required this.light,
    required this.walk,
  });

  final Artwork artwork;
  final double light;
  final double walk;

  @override
  void paint(Canvas canvas, Size size) {
    if (artwork.isMinimalist) {
      _paintMinimalist(canvas, size);
      return;
    }
    canvas.save();
    final scale = size.width / SceneLayout.width;
    final height = size.height / scale;
    canvas.scale(scale, size.height / height);
    canvas.clipRect(Rect.fromLTWH(0, 0, SceneLayout.width, height));
    Offset place(Offset point) =>
        Offset(point.dx, height * (.24 + .64 * point.dy / SceneLayout.height));
    final spriteScale = (height / 106).clamp(.55, 2.45);
    final foot = place(SceneLayout.ridgeMarkerFoot);
    final signScale = math.min(
      spriteScale * (.91 + .12 * math.sqrt(light)),
      foot.dy / 60,
    );
    final center = foot - Offset(0, 41 * signScale);
    _sceneGlow(canvas, center, SceneLight.ridgeGlowRadius * signScale, light);
    artwork.paint(canvas, Art.trailSign, origin: foot, scale: signScale);
    _sceneFlare(canvas, center + Offset(5 * signScale, -7 * signScale), light);
    final feet = place(
      Offset.lerp(SceneLayout.ridgeTrail[0], SceneLayout.ridgeTrail[1], walk)!,
    );
    final bob =
        math.sin(walk * math.pi * 6).abs() * math.sin(walk * math.pi) * 4;
    artwork.paint(
      canvas,
      Art.fool,
      origin: feet - Offset(0, bob),
      scale: spriteScale,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(RidgePainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.light != light ||
      oldDelegate.walk != walk;
}

class QuayPainter extends CustomPainter {
  const QuayPainter({required this.artwork, required this.light});

  final Artwork artwork;
  final double light;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
    } else {
      _fitForeground(canvas, size, 90, 454);
    }
    if (light > 0) _paintReflection(canvas);
    if (artwork.isMinimalist) {
      artwork.paint(canvas, Art.quayPier);
    } else {
      _polygon(canvas, [
        115,
        71,
        274,
        71,
        296,
        80,
        131,
        87,
      ], const Color(0xFFB69364));
      _polygon(canvas, [
        131,
        87,
        296,
        80,
        291,
        89,
        132,
        96,
      ], const Color(0xFF5A432E));
      _woodCourses(canvas, const Rect.fromLTRB(133, 73, 281, 82), 20);
      _lampStand(canvas, const Offset(276, 32), SceneLayout.quayLampFoot);
    }
    final baseScale = artwork.isMinimalist ? SceneLight.lampScale : .94;
    final fullScale = artwork.isMinimalist ? SceneLight.lampFullScale : 1.24;
    final scale = baseScale + (fullScale - baseScale) * math.sqrt(light);
    final center =
        SceneLayout.quayLampFoot - Offset(0, SceneLight.lampFootOffset * scale);
    _sceneGlow(canvas, center, SceneLight.quayGlowRadius, light);
    _lantern(canvas, artwork, center, scale, light);
    _sceneFlare(canvas, center + Offset(8 * scale, -3 * scale), light);
    artwork.paint(canvas, Art.fool, origin: SceneLayout.quayFool, scale: .92);

    _paintSkiff(canvas, artwork, SceneLayout.quayMooring);
    canvas.restore();
  }

  void _paintReflection(Canvas canvas) {
    final reflection = Paint()..color = paleGold.withValues(alpha: .63 * light);
    for (var i = 0; i < 6; i++) {
      final run = (16 + i * 14) * light;
      final y = 81.0 + i * 5;
      final x = 287 + i * 12 * light;
      canvas.drawRect(Rect.fromLTWH(x, y, run, 2), reflection);
    }
  }

  @override
  bool shouldRepaint(QuayPainter oldDelegate) =>
      oldDelegate.artwork != artwork || oldDelegate.light != light;
}

class LampPathPainter extends CustomPainter {
  const LampPathPainter({
    required this.artwork,
    required this.light,
    required this.walk,
  });

  final Artwork artwork;
  final double light;
  final double walk;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.ridge);
    } else {
      _fitForeground(canvas, size, 92, 594);
    }
    const trail = SceneLayout.ridgeTrail;
    final lamp = Offset(397, artwork.isMinimalist ? 34 : 44);
    final route = _path(trail);
    if (artwork.isMinimalist) {
      canvas.drawPath(route, _pen(mutedInk.withValues(alpha: .65), 2));
    } else {
      _lampStand(canvas, lamp, const Offset(397, 82));
    }
    if (light > 0) {
      if (artwork.isMinimalist) {
        final metric = route.computeMetrics().single;
        canvas.drawPath(
          metric.extractPath(0, light * metric.length),
          _pen(paleGold, 3),
        );
      }
      _sceneGlow(canvas, lamp - const Offset(13, 0), 66, light);
    }
    _lantern(canvas, artwork, lamp, artwork.isMinimalist ? .92 : 1.27, light);
    final steps = walk * (trail.length - 1);
    final index = math.min(steps.floor(), trail.length - 2);
    final feet = Offset.lerp(trail[index], trail[index + 1], steps - index)!;
    artwork.paint(canvas, Art.fool, origin: feet);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LampPathPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.light != light ||
      oldDelegate.walk != walk;
}

class FishingLandingPainter extends CustomPainter {
  const FishingLandingPainter({
    required this.artwork,
    required this.water,
    required this.walk,
  });

  final Artwork artwork;
  final double water;
  final double walk;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size, clip: false);
      _minimalistFishingPier(canvas, artwork);
    } else {
      _fitForeground(canvas, size, 50, 548);
      _fishingPier(canvas);
    }
    _lantern(canvas, artwork, const Offset(118, 57), .53, 1);
    _landingBasin(
      canvas,
      const Offset(321, 64),
      artwork.isMinimalist ? 1.65 : 1.95,
      water,
    );
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(185 + 48 * walk, 91),
      scale: .92,
    );
    _paintSkiff(
      canvas,
      artwork,
      artwork.isMinimalist ? const Offset(445, 89) : const Offset(430, 88),
      scale: artwork.isMinimalist ? .76 : .94,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FishingLandingPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.water != water ||
      oldDelegate.walk != walk;
}

class DrawbridgePainter extends CustomPainter {
  const DrawbridgePainter({
    required this.artwork,
    required this.water,
    required this.motion,
    this.secondInlet,
  });

  final Artwork artwork;
  final double water;
  final double motion;
  final double? secondInlet;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 72, SceneLayout.width, 38, blue);
      _polygon(canvas, [0, 63, 252, 63, 237, 87, 0, 107], ink);
      _polygon(canvas, [600, 63, 397, 63, 410, 85, 600, 106], ink);
    } else {
      _fitForeground(canvas, size, 38, 562);
      _riverBanks(canvas, broken: false);
    }
    for (final (x, y) in [(260.0, 92.0), (314.0, 81.0), (349.0, 101.0)]) {
      canvas.drawLine(Offset(x, y), Offset(x + 36, y), _pen(_waterline, 1.4));
    }
    final otherWater = secondInlet;
    if (otherWater != null) {
      _inlet(canvas, const Offset(449, 57), .70, water, marked: true);
      _inlet(canvas, const Offset(506, 57), .70, otherWater, marked: true);
    } else if (artwork.isMinimalist) {
      _inlet(canvas, const Offset(480, 56), .85, water, marked: true);
    } else {
      _sluiceFloat(canvas, const Offset(480, 57), .66, water);
    }
    final walk = Curves.easeInOut.transform(motion);
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(206 + 225 * walk, 63),
      scale: .82,
    );
    canvas.save();
    canvas.translate(398, 62);
    canvas.rotate(
      (artwork.isMinimalist ? .41 : .34) *
          (1 - math.min(water, otherWater ?? water).clamp(0.0, 1.0)),
    );
    if (artwork.isMinimalist) {
      _rect(canvas, -146, -4, 146, 8, gold);
      canvas.drawLine(const Offset(-146, 4), const Offset(0, 4), _pen(ink, 3));
      for (var x = -136.0; x < 0; x += 13) {
        canvas.drawLine(Offset(x, -3), Offset(x, 3), _pen(ink, 1));
      }
    } else {
      _polygon(canvas, [
        -148,
        -9,
        0,
        -9,
        0,
        8,
        -148,
        8,
      ], const Color(0xFF5D4332));
      _polygon(canvas, [
        -148,
        -9,
        0,
        -9,
        0,
        2,
        -148,
        2,
      ], const Color(0xFFD4A25F));
      _woodCourses(canvas, const Rect.fromLTRB(-146, -9, -1, 2), 17);
      canvas.drawLine(
        const Offset(-147, -7),
        const Offset(0, -7),
        _pen(paleGold, 1.5),
      );
      canvas.drawCircle(Offset.zero, 7, Paint()..color = ink);
      canvas.drawCircle(Offset.zero, 4, Paint()..color = gold);
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(DrawbridgePainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      water != oldDelegate.water ||
      secondInlet != oldDelegate.secondInlet ||
      motion != oldDelegate.motion;
}

class LandingLightPainter extends CustomPainter {
  const LandingLightPainter({
    required this.artwork,
    required this.light,
    required this.travel,
    required this.walk,
  });

  final Artwork artwork;
  final double light;
  final double travel;
  final double walk;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 61, SceneLayout.width, 50, _water);
      _sceneWaterlines(canvas, const [
        (32.0, 78.0, 54.0),
        (115.0, 94.0, 28.0),
        (275.0, 89.0, 44.0),
        (379.0, 105.0, 66.0),
        (494.0, 72.0, 72.0),
        (530.0, 92.0, 46.0),
      ]);
      _polygon(canvas, [0, 91, 185, 84, 260, 91, 226, 110, 0, 110], ink);
    } else {
      _fitForeground(canvas, size, 74, 535);
      _fishingPier(canvas, widthScale: .63);
    }
    _polygon(canvas, [
      282,
      84,
      323,
      66,
      394,
      69,
      418,
      87,
      367,
      99,
      297,
      98,
    ], ink);
    _polygon(canvas, [
      295,
      86,
      328,
      72,
      389,
      75,
      401,
      85,
      365,
      94,
      304,
      93,
    ], const Color(0xFF6B6658));
    const positions = [Offset(477, 75), Offset(430, 84), Offset(501, 94)];
    final from = travel < 1 ? 0 : 1;
    final lantern = Offset.lerp(
      positions[from],
      positions[from + 1],
      travel - from,
    )!;
    if (walk > 0) {
      _polygon(canvas, [
        lantern.dx,
        lantern.dy,
        209,
        86,
        255,
        102,
      ], paleGold.withValues(alpha: .32 * walk));
    }
    canvas.drawOval(
      Rect.fromCenter(center: lantern.translate(0, 12), width: 30, height: 8),
      Paint()..color = ink,
    );
    _lantern(
      canvas,
      artwork,
      lantern,
      artwork.isMinimalist ? .72 : 1.32,
      light,
    );
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(
        133 + 69 * Curves.easeInOut.transform(walk),
        artwork.isMinimalist ? 65 : 90,
      ),
      scale: artwork.isMinimalist ? .75 : 1.12,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandingLightPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      light != oldDelegate.light ||
      travel != oldDelegate.travel ||
      walk != oldDelegate.walk;
}

class FarBankPainter extends CustomPainter {
  const FarBankPainter({
    required this.artwork,
    required this.light,
    required this.fare,
    required this.berth,
    this.cut,
  });

  final Artwork artwork;
  final double? light;
  final double? cut;
  final double fare;
  final Offset berth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 61, SceneLayout.width, 50, _water);
      _sceneWaterlines(canvas, const [
        (34.0, 75.0, 51.0),
        (243.0, 95.0, 65.0),
        (396.0, 73.0, 47.0),
        (479.0, 102.0, 68.0),
      ]);
      _polygon(canvas, [0, 82, 232, 82, 278, 95, 247, 110, 0, 110], ink);
    } else {
      _fitForeground(canvas, size, 80, 524);
      _fishingPier(canvas, widthScale: .62);
    }
    final skiff = Offset(326 + berth.dx * 14, 76 + berth.dy * 4);
    const lamp = Offset(195, 55);
    const fareBox = Offset(240, 79);
    final mooring = cut;
    if (mooring != null) {
      canvas.drawLine(
        const Offset(252, 95),
        skiff.translate(-31, 1),
        _pen(ink.withValues(alpha: 1 - mooring), 1.6),
      );
    }
    _paintSkiffFixture(canvas, artwork, skiff, fare, waiting: false);
    artwork.paint(canvas, Art.fool, origin: const Offset(132, 88));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: fareBox, width: 22, height: 17),
        const Radius.circular(2),
      ),
      Paint()..color = Color.lerp(const Color(0xFF9C7045), gold, fare)!,
    );
    canvas.drawLine(
      fareBox.translate(-5, -2),
      fareBox.translate(5, -2),
      _pen(ink, 2.5),
    );
    final lampProgress = light;
    if (lampProgress != null) {
      _lampStand(canvas, lamp, const Offset(195, 92));
      _lantern(canvas, artwork, lamp, .9, lampProgress);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FarBankPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      light != oldDelegate.light ||
      cut != oldDelegate.cut ||
      fare != oldDelegate.fare ||
      berth != oldDelegate.berth;
}

class SharedBerthPainter extends CustomPainter {
  const SharedBerthPainter({
    required this.artwork,
    required this.cut,
    required this.outerFare,
    required this.innerFare,
    required this.outerBerth,
    required this.innerBerth,
  });

  final Artwork artwork;
  final double cut;
  final double outerFare;
  final double innerFare;
  final Offset outerBerth;
  final Offset innerBerth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _fitMinimalistScene(canvas, size);
    artwork.paint(canvas, Art.quaySky);
    _rect(canvas, 0, 61, SceneLayout.width, 50, _water);
    _sceneWaterlines(canvas, const [
      (15.0, 76.0, 89.0),
      (259.0, 101.0, 71.0),
      (389.0, 73.0, 64.0),
      (468.0, 102.0, 75.0),
    ]);
    _polygon(canvas, [0, 90, 216, 90, 256, 101, 222, 110, 0, 110], ink);
    _polygon(canvas, [438, 54, 600, 54, 600, 71, 438, 71], ink);
    const post = Offset(210, 95);
    canvas.drawLine(post, post.translate(0, -18), _pen(ink, 5));
    final rope = Path()
      ..moveTo(post.dx + 4, post.dy - 8)
      ..quadraticBezierTo(post.dx - 2, post.dy - 4, post.dx - 6, post.dy - 8)
      ..quadraticBezierTo(
        post.dx - 15,
        post.dy - 14,
        post.dx - 27,
        post.dy - 1,
      );
    canvas.drawPath(rope, _pen(paleGold.withValues(alpha: 1 - cut), 2.8));
    artwork.paint(canvas, Art.fool, origin: const Offset(153, 95));

    final outer = Offset(293 + (outerBerth.dx - 4) * 80, 71);
    final inner = Offset(373, 71 - innerBerth.dy * 33);
    _paintSkiffFixture(
      canvas,
      artwork,
      inner,
      innerFare,
      waiting: false,
      inner: true,
    );
    _paintSkiffFixture(canvas, artwork, outer, outerFare, waiting: false);
    canvas.restore();
  }

  @override
  bool shouldRepaint(SharedBerthPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      cut != oldDelegate.cut ||
      outerFare != oldDelegate.outerFare ||
      innerFare != oldDelegate.innerFare ||
      outerBerth != oldDelegate.outerBerth ||
      innerBerth != oldDelegate.innerBerth;
}

class WeirPainter extends CustomPainter {
  const WeirPainter({
    required this.artwork,
    required this.cut,
    required this.water,
    required this.barrelPosition,
    required this.settle,
  });

  final Artwork artwork;
  final double? cut;
  final double water;
  final Offset barrelPosition;
  final double settle;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 55, SceneLayout.width, 55, _water);
      _sceneWaterlines(canvas, const [
        (179.0, 67.0, 49.0),
        (274.0, 58.0, 88.0),
        (313.0, 96.0, 113.0),
        (387.0, 74.0, 45.0),
        (232.0, 102.0, 52.0),
      ]);
      _polygon(canvas, [0, 66, 124, 60, 210, 88, 158, 110, 0, 110], ink);
      _polygon(canvas, [600, 53, 502, 54, 434, 83, 491, 110, 600, 110], ink);
    } else {
      _fitForeground(canvas, size, 83, 519);
      _fishingPier(canvas, widthScale: .43);
    }
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(132, artwork.isMinimalist ? 57 : 88),
      scale: artwork.isMinimalist ? .69 : 1.06,
    );
    final gateCut = cut;
    if (gateCut != null) {
      _rect(canvas, 246, 33, 7, 59, ink);
      _rect(canvas, 270, 33, 7, 59, ink);
      canvas.save();
      canvas.translate(249, 39);
      canvas.rotate(-1.07 * gateCut);
      for (final x in [0.0, 7.0, 14.0, 21.0]) {
        _rect(canvas, x, 0, 3.5, 45, gold);
      }
      _rect(canvas, 0, 7, 24, 4, ink);
      _rect(canvas, 0, 33, 24, 4, ink);
      canvas.restore();
    }

    final barrel = Offset(
      150 + barrelPosition.dx * 80,
      43 + barrelPosition.dy * 7,
    );
    _barrel(
      canvas,
      barrel.translate(0, settle * 3),
      artwork.isMinimalist ? .58 : 1.05,
      water,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(WeirPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      cut != oldDelegate.cut ||
      water != oldDelegate.water ||
      barrelPosition != oldDelegate.barrelPosition ||
      settle != oldDelegate.settle;
}

void _sceneWaterlines(Canvas canvas, List<(double, double, double)> lines) {
  final paint = _pen(_waterline, 1.4);
  for (final (x, y, length) in lines) {
    canvas.drawLine(Offset(x, y), Offset(x + length, y), paint);
  }
}

class BrokenRoadPainter extends CustomPainter {
  const BrokenRoadPainter({
    required this.artwork,
    required this.rung,
    required this.motion,
    this.nearBellRung,
  });

  final Artwork artwork;
  final bool rung;
  final double motion;
  final bool? nearBellRung;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 67, SceneLayout.width, 43, blue);
      _polygon(canvas, [
        0,
        63,
        258,
        63,
        249,
        74,
        260,
        81,
        237,
        88,
        0,
        104,
      ], ink);
      _polygon(canvas, [
        600,
        60,
        383,
        60,
        394,
        72,
        381,
        81,
        402,
        88,
        600,
        105,
      ], ink);
      canvas.drawPath(
        _path(const [Offset(0, 63), Offset(258, 63), Offset(249, 74)]),
        _pen(const Color(0xFFB39D73), 3.5),
      );
      canvas.drawPath(
        _path(const [Offset(394, 72), Offset(383, 60), Offset(600, 60)]),
        _pen(const Color(0xFFB39D73), 3.5),
      );
    } else {
      _fitForeground(canvas, size, 38, 562);
      _riverBanks(canvas, broken: true);
    }
    for (final (x, y, width) in [
      (268.0, 80.0, 30.0),
      (329.0, 90.0, 37.0),
      (243.0, 101.0, 60.0),
      (385.0, 103.0, 50.0),
    ]) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x + width, y),
        _pen(_waterline.withValues(alpha: .55), 1.5),
      );
    }
    final boatX = 361 - 58 * Curves.easeInOut.transform(motion);
    _paintSkiff(
      canvas,
      artwork,
      artwork.isMinimalist ? Offset(boatX, 97) : Offset(boatX - 16, 96),
      scale: artwork.isMinimalist ? .72 : .85,
    );
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(196 + 30 * motion, 62),
      scale: .86,
    );
    canvas.drawLine(const Offset(480, 23), const Offset(480, 60), _pen(ink, 5));
    canvas.drawLine(const Offset(451, 23), const Offset(482, 23), _pen(ink, 5));
    if (!artwork.isMinimalist) {
      canvas.drawLine(
        const Offset(480, 39),
        const Offset(465, 23),
        _pen(const Color(0xFF886040), 3.5),
      );
      canvas.drawLine(
        const Offset(481, 22),
        const Offset(481, 60),
        _pen(gold, 1.5),
      );
    }
    final swing = math.sin(motion * 6 * math.pi) * (1 - motion) * .39;
    final near = nearBellRung;
    if (near != null) {
      canvas.drawLine(
        const Offset(151, 23),
        const Offset(151, 61),
        _pen(ink, 4),
      );
      canvas.drawLine(
        const Offset(151, 23),
        const Offset(175, 23),
        _pen(ink, 4),
      );
      _bell(
        canvas,
        const Offset(174, 42),
        scale: .75,
        rung: near,
        swing: swing,
      );
    }
    _bell(
      canvas,
      const Offset(451, 45),
      scale: artwork.isMinimalist ? .84 : 1.03,
      rung: rung,
      swing: swing,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrokenRoadPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      rung != oldDelegate.rung ||
      nearBellRung != oldDelegate.nearBellRung ||
      motion != oldDelegate.motion;
}

void _riverBanks(Canvas canvas, {required bool broken}) {
  final west = broken ? 258.0 : 252.0;
  final east = broken ? 383.0 : 397.0;
  const facing = Color(0xFF8A7657);
  const bank = Color(0xFFC2A77E);
  const edge = Color(0xFFE4CC98);
  _polygon(canvas, [
    32,
    73,
    56,
    63,
    west,
    63,
    west - 10,
    75,
    west - 3,
    81,
    west - 26,
    92,
    133,
    103,
    73,
    98,
    46,
    89,
  ], facing);
  _polygon(canvas, [
    40,
    72,
    58,
    60,
    111,
    56,
    179,
    60,
    west,
    63,
    west - 10,
    75,
    165,
    82,
    105,
    82,
    59,
    80,
  ], bank);
  _polygon(canvas, [
    east,
    63,
    519,
    62,
    556,
    74,
    574,
    91,
    541,
    99,
    482,
    100,
    east + 22,
    94,
    east - 2,
    82,
    east + 10,
    74,
  ], facing);
  _polygon(canvas, [
    east,
    63,
    453,
    56,
    511,
    58,
    553,
    68,
    567,
    83,
    522,
    87,
    463,
    81,
    east + 10,
    74,
  ], bank);
  canvas.drawPath(
    _path([
      const Offset(58, 60),
      const Offset(111, 56),
      const Offset(179, 60),
      Offset(west, 63),
      Offset(west - 10, 75),
    ]),
    _pen(edge, 2.5),
  );
  canvas.drawPath(
    _path([
      Offset(east + 10, 74),
      Offset(east, 63),
      const Offset(453, 56),
      const Offset(511, 58),
      const Offset(553, 68),
    ]),
    _pen(edge, 2.5),
  );
}

class NightFishingPainter extends CustomPainter {
  const NightFishingPainter({
    required this.artwork,
    required this.light,
    required this.cut,
    required this.sail,
  });

  final Artwork artwork;
  final double light;
  final double cut;
  final double sail;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size, clip: false);
      _minimalistFishingPier(canvas, artwork);
    } else {
      _fitForeground(canvas, size, 46, 600);
      _fishingPier(canvas);
    }
    _landingBasin(
      canvas,
      const Offset(307, 64),
      artwork.isMinimalist ? 1.65 : 1.85,
      1,
    );
    artwork.paint(canvas, Art.fool, origin: const Offset(157, 90), scale: .92);

    const lamp = Offset(219, 54);
    _sceneGlow(canvas, lamp, 55, light);
    canvas.drawLine(lamp, const Offset(219, 84), _pen(ink, 4));
    _lantern(canvas, artwork, lamp, artwork.isMinimalist ? .83 : 1.04, light);

    const post = Offset(366, 79);
    final boat = Offset(381 + 118 * Curves.easeInOut.transform(sail), 91);
    canvas.drawLine(
      post - const Offset(0, 7),
      post + const Offset(0, 16),
      _pen(ink, 5),
    );
    final rope = Path()..moveTo(post.dx, post.dy);
    if (cut >= 1) {
      rope.quadraticBezierTo(
        post.dx + 7,
        post.dy + 6,
        post.dx + 4,
        post.dy + 12,
      );
    } else {
      rope.quadraticBezierTo(post.dx + 8, boat.dy + 3, boat.dx + 3, boat.dy);
    }
    canvas.drawPath(rope, _pen(paleGold, 2.9 - 1.5 * cut));

    canvas.translate(boat.dx, boat.dy);
    for (final (x, coat) in [(24.0, rust), (53.0, _water)]) {
      canvas.drawCircle(Offset(x, -21), 4, Paint()..color = paleGold);
      _polygon(canvas, [x - 5, 2, x - 3, -16, x + 4, -16, x + 8, 2], coat);
    }
    if (artwork.isMinimalist) {
      _polygon(canvas, [
        0,
        -4,
        21,
        1,
        68,
        0,
        86,
        -8,
        74,
        11,
        21,
        13,
        9,
        8,
      ], ink);
      _polygon(canvas, [
        8,
        0,
        22,
        4,
        67,
        3,
        78,
        -2,
        69,
        8,
        23,
        10,
      ], const Color(0xFF947255));
    } else {
      _paintSkiff(canvas, artwork, const Offset(0, 8), scale: .88);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(NightFishingPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.light != light ||
      oldDelegate.cut != cut ||
      oldDelegate.sail != sail;
}

void _fishingPier(Canvas canvas, {double widthScale = 1}) {
  canvas.save();
  canvas.scale(widthScale, 1);
  const feet = [90.0, 167.0, 273.0, 365.0];
  for (final x in feet) {
    canvas.drawLine(Offset(x, 86), Offset(x, 106), _pen(ink, 5));
  }
  _polygon(canvas, [62, 81, 362, 76, 411, 93, 87, 98], const Color(0xFFA68460));
  _polygon(canvas, [
    87,
    98,
    411,
    93,
    408,
    99,
    85,
    104,
  ], const Color(0xFF50402F));
  canvas.save();
  canvas.clipPath(
    _path(const [
      Offset(62, 81),
      Offset(362, 76),
      Offset(411, 93),
      Offset(87, 98),
    ])..close(),
  );
  _woodCourses(canvas, const Rect.fromLTRB(62, 76, 411, 98), 23);
  canvas.restore();
  for (final (left, right) in [
    (const Offset(72, 86), const Offset(380, 82)),
    (const Offset(80, 91), const Offset(396, 87)),
  ]) {
    canvas.drawLine(left, right, _pen(const Color(0xFF715338), 1.6));
  }
  canvas.restore();
}

class MillPainter extends CustomPainter {
  const MillPainter({
    required this.artwork,
    required this.water,
    required this.motion,
  });

  final Artwork artwork;
  final double water;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
    } else {
      _fitForeground(canvas, size, 45, 522);
    }
    if (artwork.isMinimalist) {
      artwork.paint(canvas, Art.mill);
    } else {
      _polygon(canvas, [
        69,
        81,
        117,
        72,
        176,
        76,
        192,
        87,
        173,
        94,
        111,
        89,
        76,
        95,
        52,
        91,
      ], const Color(0xFFBCA177));
      _polygon(canvas, [
        285,
        70,
        419,
        65,
        449,
        78,
        412,
        95,
        300,
        96,
      ], const Color(0xFFA18A64));
      canvas.drawLine(
        const Offset(311, 79),
        const Offset(429, 73),
        _pen(paleGold, 2.1),
      );
    }
    final channel = Path()
      ..moveTo(174, 78)
      ..lineTo(279, 84)
      ..lineTo(300, 101)
      ..lineTo(179, 100)
      ..close();
    canvas.drawPath(channel, Paint()..color = const Color(0xFF373E35));
    canvas.save();
    canvas.clipPath(channel);
    if (water > 0) {
      final surface = 100 - 18 * water;
      _rect(canvas, 170, surface, 132, 23, _water);
      canvas.drawLine(
        Offset(173, surface),
        Offset(301, surface),
        _pen(_waterline, 1.5),
      );
    }
    canvas.restore();
    canvas.drawPath(channel, _pen(const Color(0xFFC5AC7E), 2));

    _paintWheel(canvas);
    _inlet(canvas, const Offset(174, 87), .65, water);
    artwork.paint(canvas, Art.fool, origin: const Offset(124, 83), scale: .82);
    canvas.restore();
  }

  void _paintWheel(Canvas canvas) {
    const center = Offset(300, 75);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi * (water / 2 + 2 * motion));
    if (!artwork.isMinimalist) {
      artwork.paint(canvas, Art.millWheel);
      canvas.restore();
      return;
    }
    canvas.drawCircle(
      Offset.zero,
      23,
      Paint()..color = const Color(0xFF42372D),
    );
    canvas.drawCircle(
      Offset.zero,
      19,
      Paint()..color = const Color(0xFF78664C),
    );
    for (var spoke = 0; spoke < 8; spoke++) {
      canvas.drawLine(const Offset(0, 0), const Offset(0, -18), _pen(ink, 2));
      canvas.drawLine(
        const Offset(-4, -21),
        const Offset(4, -21),
        _pen(const Color(0xFFD4B781), 2),
      );
      canvas.rotate(math.pi / 4);
    }
    canvas.drawCircle(Offset.zero, 5, Paint()..color = ink);
    canvas.drawCircle(Offset.zero, 2, Paint()..color = const Color(0xFFD4B781));
    canvas.restore();
  }

  @override
  bool shouldRepaint(MillPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.water != water ||
      oldDelegate.motion != motion;
}

class DockPainter extends CustomPainter {
  const DockPainter({
    required this.artwork,
    required this.bow,
    required this.stern,
    required this.motion,
  });

  final Artwork artwork;
  final double bow;
  final double? stern;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 0, 600, 70, const Color(0x337B4640));
    } else {
      _fitForeground(canvas, size, 86, 556);
    }
    _polygon(canvas, [
      110,
      53,
      505,
      52,
      536,
      65,
      130,
      68,
    ], const Color(0xFFC2AC82));
    _polygon(canvas, [130, 68, 536, 65, 525, 75, 137, 77], ink);
    if (!artwork.isMinimalist) {
      canvas.save();
      canvas.clipPath(
        _path(const [
          Offset(110, 53),
          Offset(505, 52),
          Offset(536, 65),
          Offset(130, 68),
        ])..close(),
      );
      _woodCourses(canvas, const Rect.fromLTRB(109, 52, 537, 69), 31);
      canvas.restore();
    }
    for (final x in [154.0, 262.0, 430.0, 509.0]) {
      _rect(canvas, x, 65, 7, 23, ink);
    }
    artwork.paint(canvas, Art.fool, origin: const Offset(170, 59), scale: .80);

    final drift = -120 * Curves.easeInOut.transform(motion);
    _tether(canvas, const Offset(254, 60), Offset(295 + drift, 89), bow, gold);
    final sternProgress = stern;
    if (sternProgress != null) {
      _tether(
        canvas,
        const Offset(436, 60),
        Offset(413 + drift, 86),
        sternProgress,
        _waterline,
      );
    }
    canvas.save();
    canvas.translate(drift, 0);
    if (!artwork.isMinimalist) {
      _paintSkiff(canvas, artwork, const Offset(278, 96), scale: 1.28);
      canvas.restore();
      canvas.restore();
      return;
    }
    _polygon(canvas, [
      281,
      83,
      315,
      86,
      402,
      82,
      420,
      75,
      418,
      92,
      403,
      101,
      315,
      102,
    ], ink);
    _polygon(canvas, [
      287,
      85,
      321,
      88,
      402,
      84,
      417,
      79,
      406,
      91,
      321,
      96,
    ], const Color(0xFF947255));
    canvas.drawLine(
      const Offset(319, 92),
      const Offset(396, 88),
      _pen(paleGold, 1.4),
    );
    canvas.restore();
    canvas.restore();
  }

  void _tether(
    Canvas canvas,
    Offset post,
    Offset boat,
    double cut,
    Color color,
  ) {
    canvas.drawLine(
      post - const Offset(0, 10),
      post + const Offset(0, 13),
      _pen(ink, 5),
    );
    final end = cut >= 1 ? post + const Offset(3, 13) : boat;
    canvas.drawLine(post, end, _pen(color, cut >= 1 ? 1.6 : 3 - 1.5 * cut));
  }

  @override
  bool shouldRepaint(DockPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.bow != bow ||
      oldDelegate.stern != stern ||
      oldDelegate.motion != motion;
}

class MarketPainter extends CustomPainter {
  const MarketPainter({
    required this.artwork,
    required this.targets,
    required this.motion,
  });

  final Artwork artwork;
  final List<({PuzzleTarget target, double progress})> targets;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
    } else {
      _fitForeground(canvas, size, 81, 484);
    }
    _polygon(canvas, [93, 85, 441, 85, 469, 94, 109, 97], parchment);
    _polygon(canvas, [109, 97, 469, 94, 461, 101, 116, 105], ink);
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(187 + 37 * Curves.easeInOut.transform(motion), 89),
      scale: .86,
    );

    if (targets.length == 2 &&
        targets.every((entry) => entry.target.kind == TargetKind.pan)) {
      _paintScale(canvas, targets.first.progress, targets.last.progress);
    } else {
      final spacing = 176 / targets.length;
      for (final (index, entry) in targets.indexed) {
        _paintFixture(
          canvas,
          artwork,
          entry.target,
          Offset(251 + (index + .5) * spacing, 56),
          entry.progress,
        );
      }
    }
    canvas.restore();
  }

  void _paintScale(Canvas canvas, double west, double east) {
    const pivot = Offset(337, 33);
    final tilt = 13 * (west - east);
    final westHook = pivot + Offset(-64, tilt);
    final eastHook = pivot + Offset(64, -tilt);
    final support = _pen(ink, 7);
    canvas.drawLine(pivot, const Offset(337, 87), support);
    canvas.drawLine(const Offset(319, 88), const Offset(355, 88), support);
    if (!artwork.isMinimalist) {
      canvas.drawLine(
        pivot,
        const Offset(337, 86),
        _pen(const Color(0xFFC38D4C), 3),
      );
      canvas.drawLine(
        const Offset(318, 86),
        const Offset(356, 86),
        _pen(gold, 2.2),
      );
      canvas.drawCircle(
        pivot - const Offset(0, 5),
        8,
        _pen(const Color(0xFF775033), 3),
      );
    }
    canvas.drawLine(westHook, eastHook, support);
    canvas.drawLine(westHook, eastHook, _pen(gold, 2.5));
    canvas.drawCircle(pivot, 5, Paint()..color = paleGold);
    for (final (hook, amount) in [(westHook, west), (eastHook, east)]) {
      canvas.drawLine(hook, hook + const Offset(0, 10), _pen(paleGold, 1.5));
      _scalePan(canvas, hook + const Offset(0, 27), amount);
    }
  }

  @override
  bool shouldRepaint(MarketPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      !listEquals(oldDelegate.targets, targets) ||
      oldDelegate.motion != motion;
}

class BreadStallPainter extends CustomPainter {
  const BreadStallPainter({
    required this.artwork,
    required this.light,
    required this.water,
    required this.payment,
    required this.motion,
  });

  final Artwork artwork;
  final double light;
  final double water;
  final double payment;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
    } else {
      _fitForeground(canvas, size, 15, 568);
    }
    if (artwork.isMinimalist) {
      artwork.paint(
        canvas,
        Art.mooredBoat,
        origin: const Offset(29, 84),
        scale: .80,
      );
    }
    _polygon(canvas, [97, 85, 523, 85, 552, 94, 112, 99], parchment);
    _polygon(canvas, [112, 99, 552, 94, 545, 101, 119, 106], ink);

    final walk = Curves.easeInOut.transform(motion);
    artwork.paint(
      canvas,
      Art.fool,
      origin: Offset(182 + 57 * walk, 90),
      scale: .89,
    );

    _rect(canvas, 272, 31, 177, 57, const Color(0xFF6D503C));
    const window = Rect.fromLTWH(289, 33, 142, 36);
    final opening = Curves.easeOut.transform(motion);
    canvas.save();
    canvas.clipRect(window);
    canvas.drawRect(window, Paint()..color = const Color(0xFFDDA761));
    final apron = Paint()..color = const Color(0xFF3B5B51);
    canvas.drawOval(const Rect.fromLTWH(368, 52, 37, 30), apron);
    canvas.drawCircle(
      const Offset(386, 48),
      9,
      Paint()..color = const Color(0xFF9E694A),
    );
    canvas.drawOval(
      const Rect.fromLTWH(375, 37, 22, 9),
      Paint()..color = paper,
    );
    _loaf(canvas, const Offset(334, 63));
    _loaf(canvas, const Offset(358, 63));
    final shutterHeight = window.height * (1 - opening);
    _rect(
      canvas,
      window.left,
      window.top,
      window.width,
      shutterHeight,
      const Color(0xFFB08C66),
    );
    for (var y = window.top + 7; y < window.top + shutterHeight; y += 7) {
      canvas.drawLine(
        Offset(window.left, y),
        Offset(window.right, y),
        _pen(ink, 1),
      );
    }
    canvas.restore();
    canvas.drawRect(window, _pen(ink, 2));
    _rect(canvas, 276, 69, 169, 7, const Color(0xFFCEAA76));
    if (artwork.isMinimalist) {
      _polygon(canvas, [266, 18, 452, 18, 469, 35, 253, 35], rust);
      for (var x = 277.0; x < 450; x += 32) {
        canvas.drawLine(Offset(x, 21), Offset(x + 2, 32), _pen(paleGold, 2));
      }
      canvas.drawLine(
        const Offset(254, 35),
        const Offset(468, 35),
        _pen(ink, 2),
      );
    } else {
      artwork.paint(canvas, Art.breadCanopy, origin: const Offset(258, 1));
      _woodCourses(canvas, const Rect.fromLTRB(277, 69, 444, 77), 25);
    }

    const lantern = Offset(271, 54);
    _sceneGlow(canvas, lantern, 44, light);
    _lantern(canvas, artwork, lantern, .55, light);
    _inlet(canvas, const Offset(480, 72), .86, water);
    _scalePan(canvas, const Offset(428, 55), payment);

    if (motion > .28) {
      final handoff = const Interval(
        .28,
        1,
        curve: Curves.easeInOut,
      ).transform(motion);
      final point = Offset.lerp(
        const Offset(310, 63),
        Offset(193 + 57 * walk, 70),
        handoff,
      )!;
      _loaf(canvas, point);
    }
    canvas.restore();
  }

  void _loaf(Canvas canvas, Offset center) {
    final shape = Rect.fromCenter(center: center, width: 23, height: 12);
    canvas.drawOval(shape, Paint()..color = const Color(0xFFE9AF59));
    canvas.drawOval(shape, _pen(ink, 1.5));
    for (final x in [-4.0, 3.0]) {
      canvas.drawLine(
        center + Offset(x + 2, -4),
        center + Offset(x, 1),
        _pen(paper, 1.5),
      );
    }
  }

  @override
  bool shouldRepaint(BreadStallPainter oldDelegate) =>
      oldDelegate.artwork != artwork ||
      oldDelegate.light != light ||
      oldDelegate.water != water ||
      oldDelegate.payment != payment ||
      oldDelegate.motion != motion;
}

void _sceneGlow(Canvas canvas, Offset center, double fullRadius, double light) {
  if (light == 0) return;
  final reach = math.sqrt(light);
  final radius = fullRadius * reach;
  final shader = RadialGradient(
    colors: [
      paleGold.withValues(alpha: .95 * light),
      gold.withValues(alpha: .56 * light),
      gold.withValues(alpha: 0),
    ],
    stops: SceneLight.glowStops,
  ).createShader(Rect.fromCircle(center: center, radius: radius));
  canvas.drawCircle(center, radius, Paint()..shader = shader);
}

void _sceneFlare(Canvas canvas, Offset center, double light) {
  if (light <= SceneLight.flareThreshold) return;
  final strength =
      (light - SceneLight.flareThreshold) / (1 - SceneLight.flareThreshold);
  final reach = SceneLight.flareFullRadius * strength;
  final core = reach * .20;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  _polygon(canvas, [
    0,
    -reach,
    core,
    -core,
    reach,
    0,
    core,
    core,
    0,
    reach,
    -core,
    core,
    -reach,
    0,
    -core,
    -core,
  ], paper.withValues(alpha: strength));
  canvas.restore();
}

class SluicePainter extends CustomPainter {
  const SluicePainter({
    required this.artwork,
    required this.west,
    required this.east,
    required this.motion,
  });

  final Artwork artwork;
  final double west;
  final double east;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (artwork.isMinimalist) {
      _fitMinimalistScene(canvas, size);
      artwork.paint(canvas, Art.quaySky);
      _rect(canvas, 0, 83, SceneLayout.width, 27, _water);
    } else {
      _fitForeground(canvas, size, 31, 569);
    }
    for (final (x, y) in [(8.0, 93.0), (116.0, 104.0), (467.0, 100.0)]) {
      canvas.drawLine(Offset(x, y), Offset(x + 64, y), _pen(_waterline, 1.6));
    }

    const stone = Color(0xFFBAA17A);
    _polygon(canvas, [84, 45, 516, 45, 550, 94, 50, 94], stone);
    if (!artwork.isMinimalist) {
      const masonry = Color(0xFF837253);
      for (final y in [53.0, 62.0, 83.0]) {
        final span = (y - 45) * .62;
        canvas.drawLine(
          Offset(84 - span, y),
          Offset(516 + span, y),
          _pen(masonry, 1.4),
        );
        for (var x = 100.0 + y % 18; x < 512; x += 33) {
          canvas.drawLine(
            Offset(x, y),
            Offset(x - 3, y + 8),
            _pen(masonry, 1.1),
          );
        }
      }
    }
    canvas.drawPath(
      _path(const [
        Offset(50, 94),
        Offset(84, 45),
        Offset(516, 45),
        Offset(550, 94),
      ]),
      _pen(ink, 2),
    );
    _rect(canvas, 50, 88, 500, 7, ink);

    final channel = Path()
      ..addPolygon(const [
        Offset(174, 67),
        Offset(426, 67),
        Offset(439, 82),
        Offset(325, 82),
        Offset(341, 110),
        Offset(259, 110),
        Offset(275, 82),
        Offset(161, 82),
      ], true);
    canvas.drawPath(channel, Paint()..color = const Color(0xFF33423E));
    canvas.save();
    canvas.clipPath(channel);
    if (motion > 0) {
      final arms = const Interval(
        0,
        .55,
        curve: Curves.easeOut,
      ).transform(motion);
      final outlet = const Interval(
        .45,
        1,
        curve: Curves.easeOut,
      ).transform(motion);
      final reach = 141 * arms;
      _rect(canvas, 159, 68, reach, 14, _water);
      _rect(canvas, 441 - reach, 68, reach, 14, _water);
      _rect(canvas, 257, 80, 86, 30 * outlet, _water);
      final surface = _pen(_waterline, 1.5);
      canvas.drawLine(const Offset(159, 74), Offset(159 + reach, 74), surface);
      canvas.drawLine(Offset(441 - reach, 74), const Offset(441, 74), surface);
      canvas.drawLine(
        const Offset(300, 80),
        Offset(300, 80 + 30 * outlet),
        surface,
      );
    }
    canvas.restore();
    canvas.drawPath(channel, _pen(ink, 2));

    if (artwork.isMinimalist) {
      _inlet(canvas, const Offset(174, 65), 1.32, west, marked: true);
      _inlet(canvas, const Offset(426, 65), 1.32, east, marked: true);
    } else {
      _sluiceFloat(canvas, const Offset(174, 65), 1.0, west);
      _sluiceFloat(canvas, const Offset(426, 65), 1.0, east);
    }
    artwork.paint(
      canvas,
      Art.fool,
      origin: const Offset(86, 86),
      scale: artwork.isMinimalist ? .71 : .89,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(SluicePainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      west != oldDelegate.west ||
      east != oldDelegate.east ||
      motion != oldDelegate.motion;
}

class TableauPainter extends CustomPainter {
  TableauPainter({
    required this.board,
    this.values = const {},
    this.powers = const {},
    required this.artwork,
    required this.puzzle,
    required this.path,
    required this.preview,
    required this.demonstration,
    required this.guideTime,
    required this.progress,
    this.targetPlacements = const {},
    this.devicePixelRatio = 1,
    this.turn,
    this.link,
    this.markerPositions = const {},
    this.turnProgress = 1,
    this.fadeProgress = 1,
    this.fadedCells = const [],
    this.keyboardCell,
    this.reducedMotion = false,
    this.rejected = false,
  });

  final List<Suit?> board;
  final Map<int, int> values;
  final Map<int, BoardPower> powers;
  final Artwork artwork;
  final PuzzleDefinition puzzle;
  final List<int> path;
  final Stroke? preview;
  final Stroke? demonstration;
  final double guideTime;
  final Map<int, double> progress;
  final Map<int, BoardTargetPlacement> targetPlacements;
  final double devicePixelRatio;
  final Turn? turn;
  final TargetLink? link;
  final Map<int, Offset> markerPositions;
  final double turnProgress;
  final double fadeProgress;
  final Iterable<int> fadedCells;
  final int? keyboardCell;
  final bool reducedMotion;
  final bool rejected;

  BoardSize get _size => puzzle.size;

  Offset _center(int cell) => Offset(
    (_size.columnOf(cell) + .5) * _tile,
    (_size.rowOf(cell) + .5) * _tile,
  );

  Offset _fixtureCenter(int cell) {
    final position = markerPositions[cell];
    return position == null
        ? _center(cell)
        : (position + const Offset(.5, .5)) * _tile;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    final width = _tile * _size.columns;
    final height = _tile * _size.rows;
    canvas.clipRect(Offset.zero & size);
    final footprint = BoardFootprintPainter(
      puzzle: puzzle,
      abstractStyle: artwork.isMinimalist,
      devicePixelRatio: devicePixelRatio,
    );
    footprint.paint(canvas, size);
    canvas.scale(size.width / width, size.height / height);

    final pieceBounds = footprint.playableClip(size, Size(width, height));
    for (final cell in puzzle.masked) {
      if (!puzzle.isWaterGap(cell)) {
        artwork.paint(canvas, Art.ruinedWall, origin: _center(cell));
      }
    }
    canvas.save();
    canvas.clipPath(pieceBounds, doAntiAlias: false);
    final activeTurn = turn;
    final release = BoardMotion.releaseFraction(
      activeTurn?.stroke.hasCaneMotion ?? false,
    );
    final caneMotion =
        activeTurn != null &&
            activeTurn.stroke.hasCaneMotion &&
            turnProgress < release
        ? _CaneMotion(activeTurn.stroke, _size, turnProgress / release)
        : null;
    if (activeTurn == null) {
      for (var cell = 0; cell < board.length; cell++) {
        final suit = board[cell];
        if (powers[cell] case final power?) {
          _paintPowerPiece(canvas, power, _center(cell));
        } else if (suit != null) {
          _paintPiece(canvas, suit, _center(cell), value: values[cell] ?? 1);
        }
      }
    } else {
      _paintFall(canvas, activeTurn, release, caneMotion);
    }
    canvas.restore();
    if (caneMotion != null) {
      _paintCaneMotion(canvas, activeTurn!, caneMotion);
    }
    for (final entry in puzzle.targets.entries) {
      final center = _fixtureCenter(entry.key);
      final amount = progress[entry.key]!;
      final marker = puzzle.movingMarkers[entry.key];
      final gate = marker is MarkerCircuit ? marker.gate : null;
      final waiting = gate != null && progress[gate]! < 1;
      final target = entry.value;
      canvas.save();
      if (target.kind != TargetKind.skiff) {
        canvas.clipPath(pieceBounds, doAntiAlias: false);
      }
      _paintBoardFixture(
        canvas,
        artwork,
        target,
        center,
        amount,
        placement: _placementFor(entry),
        marked: puzzle.fillTogether,
        waiting: waiting,
        cordGateProgress:
            waiting && puzzle.targets[gate]!.kind == TargetKind.cord
            ? progress[gate]
            : null,
      );
      canvas.restore();
    }
    final activeLink = link;
    if (activeLink != null) _paintLink(canvas, activeLink);
    if (fadeProgress < 1) {
      final strength = 1 - Curves.easeOut.transform(fadeProgress);
      final halo = _pen(
        gold.withValues(alpha: strength * BoardStyle.fadeHaloOpacity),
        BoardStyle.fadeHaloStroke,
      );
      for (final cell in fadedCells) {
        canvas.drawCircle(
          _center(cell) - const Offset(0, 7),
          BoardStyle.fadeHaloRadius + BoardStyle.fadeHaloTravel * strength,
          halo,
        );
      }
    }
    if (activeTurn == null) {
      if (demonstration != null && path.isEmpty) {
        _paintDemonstration(canvas, demonstration!);
      }
      if (path.isNotEmpty) {
        canvas.save();
        if (puzzle.rankLimit == null || preview == null || preview!.isShape) {
          canvas.clipPath(pieceBounds, doAntiAlias: false);
        }
        final diagonal =
            puzzle.allowsDiamonds &&
            path.length > 1 &&
            _size.strokeAxis(path[0], path[1]) == StrokeAxis.diagonal;
        _paintStroke(
          canvas,
          preview?.path ?? path,
          rejected ? rust : const Color(0xFFA2462C),
          markPieces: !diagonal && demonstration?.isDiamond != true,
          hops: puzzle.rankLimit != null && preview?.isShape == false,
        );
        canvas.restore();
        final stroke = preview;
        if (stroke != null && stroke.isDiamond) {
          for (final cell in stroke.cleared) {
            canvas.drawCircle(_center(cell), 39, _pen(traceCopper, 3));
          }
        }
        if (stroke != null) {
          _paintPowerPreview(canvas, stroke);
        }
        if (stroke != null && !stroke.isShape) {
          for (final MapEntry(key: cell, value: rank) in {
            ...stroke.packed,
            if (stroke.delivery != null) stroke.cards.last: ?stroke.card,
          }.entries) {
            final point = _center(cell);
            canvas.drawCircle(point, 36, Paint()..color = paleGold);
            _paintPips(
              canvas,
              artwork,
              board[cell] ?? stroke.suit,
              rank,
              _pipBounds(point),
            );
          }
          _paintAim(canvas, stroke, traceCopper);
          for (final MapEntry(key: cell, value: piece)
              in stroke.effect.entries) {
            final point = _center(cell);
            canvas.drawCircle(
              point,
              36,
              Paint()..color = paleGold.withValues(alpha: .85),
            );
            _paintPips(
              canvas,
              artwork,
              piece.suit,
              piece.rank,
              _pipBounds(point),
            );
          }
          if (puzzle.markerPowers && stroke.delivery != null) {
            for (final cell in stroke.cleared.difference(stroke.path.toSet())) {
              canvas.drawCircle(_center(cell), 36, _pen(rust, 4));
            }
          }
        }
      }
    }
    if (keyboardCell != null) {
      canvas.drawRect(
        Rect.fromCenter(center: _center(keyboardCell!), width: 92, height: 92),
        _pen(blue, 4),
      );
    }
    canvas.restore();
  }

  void _paintPiece(
    Canvas canvas,
    Suit suit,
    Offset point, {
    double scale = 1,
    double opacity = 1,
    int value = 1,
  }) {
    if (value > 1) {
      _paintPips(
        canvas,
        artwork,
        suit,
        value,
        _pipBounds(point, scale),
        opacity: opacity,
      );
      return;
    }
    final pieceScale =
        scale *
        (artwork.isMinimalist
            ? BoardStyle.abstractPieceScale
            : BoardStyle.pieceScale);
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: point - _suitSilhouette(artwork, suit).center * pieceScale,
      scale: pieceScale,
      opacity: opacity,
    );
  }

  BoardTargetPlacement _placementFor(MapEntry<int, PuzzleTarget> entry) =>
      targetPlacements[entry.key] ??
      (entry.value.isExact
          ? BoardTargetPlacement.exact
          : BoardTargetPlacement.footer);

  void _paintLink(Canvas canvas, TargetLink link) {
    final stroke = turn?.stroke;
    final sharing =
        stroke != null && !stroke.isShape && stroke.gains.length > 1;
    final connecting = stroke?.linkedTargets.isNotEmpty ?? false;
    final flash = reducedMotion || !(sharing || connecting)
        ? 0.0
        : math.sin(math.pi * turnProgress);
    final color = Color.lerp(blue, const Color(0xFF2F97BC), flash)!;
    final points = link.cells.map(_fixtureCenter).toList();
    canvas.save();
    for (final entry in puzzle.targets.entries) {
      final center = _fixtureCenter(entry.key);
      final origin = center - const Offset(_tile / 2, _tile / 2);
      canvas.clipRect(
        targetCellRect(
          _placementFor(entry).suitBounds,
          _tile,
          origin: origin,
        ).inflate(1),
        clipOp: ClipOp.difference,
      );
    }
    const ringRadius = 42.0;
    final ring = _pen(color, 3 + flash * 2);
    for (final point in points) {
      canvas.drawCircle(point, ringRadius, ring);
    }
    final connections = points.length == 2 ? 1 : points.length;
    for (var i = 0; i < connections; i++) {
      final from = points[i];
      final to = points[(i + 1) % points.length];
      final direction = (to - from) / (to - from).distance;
      final normal = Offset(-direction.dy, direction.dx);
      final start = from + direction * ringRadius;
      final end = to - direction * ringRadius;
      final bolt = _path([
        start,
        Offset.lerp(start, end, .32)! + normal * 11,
        Offset.lerp(start, end, .43)! - normal * 9,
        Offset.lerp(start, end, .68)! + normal * 12,
        end,
      ]);
      canvas.drawPath(bolt, _pen(paper, 7));
      canvas.drawPath(bolt, _pen(color, 3 + flash * 2));
    }
    canvas.restore();
  }

  void _paintPowerPiece(
    Canvas canvas,
    BoardPower power,
    Offset point, {
    double scale = 1,
    double opacity = 1,
  }) {
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.scale(scale);
    if (power == BoardPower.fool) {
      final plaque = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-30, -35, 60, 70),
        const Radius.circular(11),
      );
      canvas.drawRRect(
        plaque,
        Paint()..color = paleGold.withValues(alpha: opacity),
      );
      canvas.drawRRect(plaque, _pen(blue.withValues(alpha: opacity), 3.2));
      artwork.paint(
        canvas,
        Art.fool,
        origin: const Offset(0, 25),
        scale: .74,
        opacity: opacity,
      );
    } else {
      _paintCane(canvas, opacity);
    }
    canvas.restore();
  }

  void _paintPowerPreview(Canvas canvas, Stroke stroke) {
    for (final cell in stroke.caneLines) {
      canvas.drawCircle(
        _center(cell),
        37,
        _pen(blue.withValues(alpha: .75), 3),
      );
    }
    for (final cell in stroke.powerReplacements) {
      canvas.drawCircle(_center(cell), 32, _pen(gold, 4));
    }
  }

  void _paintFall(
    Canvas canvas,
    Turn turn,
    double release,
    _CaneMotion? caneMotion,
  ) {
    if (turnProgress < release) {
      final fraction = turnProgress / release;
      final dissolve = caneMotion == null
          ? fraction
          : (fraction * 3).clamp(0.0, 1.0);
      final rectangle = turn.stroke.isRectangle;
      for (var cell = 0; cell < turn.before.length; cell++) {
        final suit = turn.before[cell];
        final consumed =
            turn.stroke.cleared.contains(cell) ||
            turn.stroke.powerReplacements.contains(cell);
        final power = turn.powersBefore[cell];
        final impact = caneMotion?.impact(cell, power);
        final disappearance = !consumed
            ? 0.0
            : impact == null
            ? dissolve
            : caneMotion!.since(impact, .22);
        if (disappearance == 1) continue;
        if (power != null) {
          _paintPowerPiece(
            canvas,
            power,
            _center(cell),
            scale: 1 - .57 * disappearance,
            opacity: 1 - disappearance,
          );
        }
        if (suit == null) continue;
        if (consumed) {
          final size = 1 - .57 * disappearance;
          _paintPiece(
            canvas,
            suit,
            _center(cell),
            scale: size,
            opacity: 1 - disappearance,
            value: turn.valuesBefore[cell] ?? 1,
          );
          if (impact == null &&
              !turn.stroke.isDiamond &&
              (!rectangle || turn.stroke.path.contains(cell))) {
            canvas.drawCircle(
              _center(cell),
              22 + dissolve * 15,
              _pen(gold.withValues(alpha: 1 - dissolve), 2.4),
            );
          }
        } else {
          _paintPiece(
            canvas,
            suit,
            _center(cell),
            value: turn.valuesBefore[cell] ?? 1,
          );
        }
      }
      if (turn.stroke.aimedCell case final aim? when dissolve < 1) {
        final point = Offset.lerp(
          _center(turn.stroke.cards.last),
          _center(aim),
          dissolve,
        )!;
        if (turn.stroke.delivery != null || turn.stroke.deliveries.isNotEmpty) {
          final rank =
              turn.stroke.card ?? turn.valuesBefore[turn.stroke.path.last] ?? 1;
          _paintPips(
            canvas,
            artwork,
            turn.stroke.suit,
            rank,
            _pipBounds(point, .8),
          );
        } else if (turn.stroke.suit == Suit.cup) {
          artwork.paint(
            canvas,
            (puzzle.targets[aim] ??
                            puzzle.targets[turn.stroke.gains.keys.first])!
                        .kind ==
                    TargetKind.lantern
                ? Art.oilDrop
                : Art.waterDrop,
            origin: point,
          );
        } else if (turn.stroke.suit == Suit.sword) {
          artwork.paint(canvas, Art.sword, origin: point, scale: .75);
        } else if (turn.stroke.suit == Suit.coin) {
          artwork.paint(canvas, Art.coin, origin: point, scale: .68);
        } else {
          canvas.drawCircle(point, 12, Paint()..color = paleGold);
        }
      }
      return;
    }
    final swaps = turn.markerSwaps;
    final fallEnd = swaps.isEmpty ? 1.0 : BoardMotion.markerSwapStart(release);
    final t = ((turnProgress - release) / (fallEnd - release)).clamp(0.0, 1.0);
    final eased = 1 - math.pow(1 - t, 2).toDouble();
    for (final tile in turn.falls) {
      var point = Offset(
        (tile.column + .5) * _tile,
        (tile.fromRow + (tile.toRow - tile.fromRow) * eased + .5) * _tile,
      );
      var cell = _size.cellAt(tile.column, tile.toRow);
      for (final (index, swap) in swaps.indexed) {
        if (cell != swap.to) continue;
        final fraction = BoardMotion.markerSwapProgress(
          turnProgress,
          index,
          swaps.length,
          release: release,
        );
        point = Offset.lerp(point, _center(swap.from), fraction)!;
        if (fraction < 1) break;
        cell = swap.from;
      }
      if (tile.power case final power?) {
        _paintPowerPiece(canvas, power, point);
      } else {
        _paintPiece(canvas, tile.suit!, point, value: tile.value);
      }
    }
  }

  void _paintDemonstration(Canvas canvas, Stroke clue) {
    _paintPowerPreview(canvas, clue);
    final points = clue.path.map(_center).toList();
    if (clue.merge case final merge? when puzzle.rankLimit != null) {
      final secondTap =
          reducedMotion ||
          guideTime >= BoardMotion.guideLead + BoardMotion.guideStep;
      final point = secondTap ? points.last : points.first;
      for (final center in points) {
        canvas.drawCircle(center, 39, _pen(blue, center == point ? 5 : 2));
      }
      if (secondTap) {
        canvas.drawCircle(point, 35, Paint()..color = paleGold);
        _paintPips(canvas, artwork, clue.suit, merge.value, _pipBounds(point));
      }
      _paintHand(canvas, point);
      return;
    }
    final guide = clue.card == null ? _path(points) : _hopPath(points);
    final metric = guide.computeMetrics().single;
    final guideInk = _pen(blue.withValues(alpha: .68), 4);
    for (var index = 0.0; index < metric.length; index += 20) {
      canvas.drawPath(
        metric.extractPath(index, math.min(index + 10, metric.length)),
        guideInk,
      );
    }
    final corners = clue.isShape
        ? points.take(points.length - 1)
        : [points.first, points.last];
    if (!clue.isDiamond) {
      for (final corner in corners) {
        canvas.drawCircle(corner, 38, _pen(blue.withValues(alpha: .55), 2.6));
      }
    }
    final progress = reducedMotion
        ? 0.0
        : ((guideTime - BoardMotion.guideLead) /
                  ((points.length - 1) * BoardMotion.guideStep))
              .clamp(0.0, 1.0);
    final segment = math.min(
      points.length - 2,
      (progress * (points.length - 1)).floor(),
    );
    final tip = Offset.lerp(
      points[segment],
      points[segment + 1],
      progress * (points.length - 1) - segment,
    )!;
    final active = _path([...points.take(segment + 1), tip]);
    canvas.drawPath(active, _pen(blue, 6));
    if (clue.card case final card?
        when clue.delivery != null && (progress >= 1 || reducedMotion)) {
      final point = _center(clue.cards.last);
      canvas.drawCircle(point, 36, Paint()..color = paleGold);
      _paintPips(canvas, artwork, clue.suit, card, _pipBounds(point));
    }
    if (clue.aimedCell != null) {
      _paintAim(canvas, clue, rust);
    } else if (!clue.isShape || reducedMotion) {
      _arrow(canvas, points[points.length - 2], points.last, blue, .5);
    }
    _paintHand(canvas, tip);
  }

  void _paintHand(Canvas canvas, Offset tip) {
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    if (tip.dx > _tile * _size.columns - 60) canvas.scale(-1, 1);
    if (tip.dy > _tile * _size.rows - 60) canvas.scale(1, -1);
    canvas.scale(.80);
    artwork.paint(canvas, Art.hand, origin: const Offset(2, 3), opacity: .24);
    artwork.paint(canvas, Art.hand);
    canvas.restore();
  }

  void _paintStroke(
    Canvas canvas,
    List<int> cells,
    Color color, {
    required bool markPieces,
    required bool hops,
  }) {
    final points = cells.map(_center).toList();
    final outline = hops ? _hopPath(points) : _path(points);
    const halo = Color(0xFFFFF3D8);
    canvas.drawPath(outline, _pen(halo, 12));
    canvas.drawPath(outline, _pen(color, 6));
    if (!markPieces) return;
    for (final cell in cells) {
      if (puzzle.masked.contains(cell)) continue;
      final point = _center(cell);
      canvas.drawCircle(
        point,
        39,
        Paint()..color = paleGold.withValues(alpha: .24),
      );
      canvas.drawCircle(point, 39, _pen(halo, 5));
      canvas.drawCircle(point, 39, _pen(color, 2.6));
    }
  }

  void _paintAim(Canvas canvas, Stroke stroke, Color color) {
    final aim = stroke.aimedCell;
    if (aim == null) return;
    final from = _center(stroke.cards.last);
    final to = _center(aim);
    final fraction = 1 - 25 / (to - from).distance;
    _arrow(canvas, from, to, color, fraction, scale: 1.2);
  }

  @override
  bool shouldRepaint(TableauPainter oldDelegate) => true;
}

Path _hopPath(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 1; i < points.length; i++) {
    final from = points[i - 1];
    final to = points[i];
    final step = to - from;
    if (step.distance <= _tile * 1.01) {
      path.lineTo(to.dx, to.dy);
      continue;
    }
    final lift = Offset(-step.dy.abs(), -step.dx.abs()) * .32;
    final control = from + step / 2 + lift;
    path.quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
  }
  return path;
}

Rect _pipBounds(Offset center, [double scale = 1]) =>
    Rect.fromCenter(center: center, width: 77 * scale, height: 77 * scale);

void _paintPips(
  Canvas canvas,
  Artwork artwork,
  Suit suit,
  int rank,
  Rect bounds, {
  double opacity = 1,
}) {
  const spread = .28;
  const fiveSpread = 1 / 3;
  final positions = switch (rank) {
    1 => const [Offset.zero],
    2 => const [Offset(0, -spread), Offset(0, spread)],
    3 => const [
      Offset(0, -spread),
      Offset(-spread, spread),
      Offset(spread, spread),
    ],
    4 => const [
      Offset(-spread, -spread),
      Offset(spread, -spread),
      Offset(-spread, spread),
      Offset(spread, spread),
    ],
    _ => const [
      Offset(-fiveSpread, -fiveSpread),
      Offset(fiveSpread, -fiveSpread),
      Offset.zero,
      Offset(-fiveSpread, fiveSpread),
      Offset(fiveSpread, fiveSpread),
    ],
  };
  final extent = switch (rank) {
    1 => .68,
    2 => .42,
    5 => .25,
    _ => .40,
  };
  final silhouette = _suitSilhouette(artwork, suit);
  final scale = bounds.shortestSide * extent / silhouette.longestSide;
  for (final position in positions) {
    final center =
        bounds.center +
        Offset(position.dx * bounds.width, position.dy * bounds.height);
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: center - silhouette.center * scale,
      scale: scale,
      opacity: opacity,
    );
  }
}

Rect _boardFixtureBounds(Offset center) => Rect.fromCenter(
  center: center,
  width: _tile,
  height: _tile,
).deflate(_tile * BoardStyle.fixtureInset);

Rect _fixtureSuitBounds(Offset center) {
  final bounds = _boardFixtureBounds(center);
  return Rect.fromLTWH(bounds.right - 47, bounds.top, 47, 38);
}

void _paintFixtureSuit(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center, {
  bool complete = false,
  bool highlight = false,
}) {
  final bounds = _fixtureSuitBounds(center);
  if (highlight) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, const Radius.circular(7)),
      _pen(gold, 1.5),
    );
  }
  _paintPips(
    canvas,
    artwork,
    target.suit,
    target.requirements.values.singleOrNull ?? 1,
    bounds.deflate(2),
    opacity: complete ? .55 : 1,
  );
}

class RankedPipsPainter extends CustomPainter {
  const RankedPipsPainter(
    this.artwork,
    this.suit,
    this.rank, {
    this.opacity = 1,
  });

  final Artwork artwork;
  final Suit suit;
  final int rank;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    _paintPips(
      canvas,
      artwork,
      suit,
      rank,
      Offset.zero & size,
      opacity: opacity,
    );
  }

  @override
  bool shouldRepaint(RankedPipsPainter oldDelegate) =>
      artwork != oldDelegate.artwork ||
      suit != oldDelegate.suit ||
      rank != oldDelegate.rank ||
      opacity != oldDelegate.opacity;
}

class SuitPainter extends CustomPainter {
  const SuitPainter(this.artwork, this.suits);

  final Artwork artwork;
  final Set<Suit> suits;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = suits.length == 1 ? 1 : 2;
    final rows = (suits.length + columns - 1) ~/ columns;
    final pitch = size.shortestSide / columns;
    final center = size.center(Offset.zero);
    for (final (index, suit) in suits.indexed) {
      final row = index ~/ columns;
      final inRow = math.min(columns, suits.length - row * columns);
      artwork.paint(
        canvas,
        _suitArt(suit),
        origin:
            center +
            Offset(
              (index % columns + .5 - inRow / 2) * pitch,
              (row + .5 - rows / 2) * pitch,
            ),
        scale: pitch / 60,
      );
    }
  }

  @override
  bool shouldRepaint(SuitPainter oldDelegate) =>
      artwork != oldDelegate.artwork || !setEquals(suits, oldDelegate.suits);
}

Rect _suitSilhouette(Artwork artwork, Suit suit) =>
    switch ((artwork.isMinimalist, suit)) {
      (false, Suit.wand) => const Rect.fromLTRB(-18, -25.4, 24.5, 25.4),
      (false, Suit.cup) => const Rect.fromLTRB(-21.4, -13.25, 21.4, 25),
      (false, Suit.sword) => const Rect.fromLTRB(-17, -26.6, 16.1, 26.1),
      (false, Suit.coin) => const Rect.fromLTRB(-20.9, -20.75, 20.9, 22.5),
      (true, Suit.wand) => const Rect.fromLTRB(-17.25, -25.1, 28, 25.1),
      (true, Suit.cup) => const Rect.fromLTRB(-23, -12, 23, 24),
      (true, Suit.sword) => const Rect.fromLTRB(-17.25, -26.6, 15.6, 25.9),
      (true, Suit.coin) => const Rect.fromLTRB(-20, -20, 20, 20),
    };

class ScoringSuitPainter extends CustomPainter {
  const ScoringSuitPainter(this.artwork, this.suit);

  final Artwork artwork;
  final Suit suit;

  Rect get _bounds => _suitSilhouette(artwork, suit);

  double _scaleFor(double height) => height * .8 / _bounds.longestSide;

  double widthFor(double height) => _bounds.width * _scaleFor(height);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = _scaleFor(size.height);
    artwork.paint(
      canvas,
      _suitArt(suit),
      origin: size.center(Offset.zero) - _bounds.center * scale,
      scale: scale,
    );
  }

  @override
  bool shouldRepaint(ScoringSuitPainter oldDelegate) =>
      artwork != oldDelegate.artwork || suit != oldDelegate.suit;
}

void _paintSkiffFixture(
  Canvas canvas,
  Artwork artwork,
  Offset center,
  double fare, {
  required bool waiting,
  bool onBoard = false,
  bool inner = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (onBoard) {
    canvas.drawPath(
      Path()
        ..moveTo(-33, 7)
        ..quadraticBezierTo(-17, 17, 3, 14)
        ..moveTo(8, 14)
        ..quadraticBezierTo(23, 12, 32, 5),
      _pen(_waterline.withValues(alpha: .72), 2.3),
    );
    canvas.rotate(-math.pi / 9);
  }

  final opacity = waiting ? (onBoard ? .86 : .65) : 1.0;
  Color finish(Color color) => color.withValues(alpha: opacity);
  final hull = Path()
    ..moveTo(-29, -8)
    ..cubicTo(-12, -17, 17, -16, 35, -5)
    ..cubicTo(24, 8, 3, 16, -22, 13)
    ..quadraticBezierTo(-33, 9, -29, -8)
    ..close();
  canvas.drawPath(hull, Paint()..color = finish(const Color(0xFFD6A060)));
  canvas.drawPath(hull, _pen(finish(const Color(0xFF3B2B21)), 3.5));

  final gunwale = Path()
    ..moveTo(-26, -6)
    ..cubicTo(-12, -13, 14, -13, 29, -5)
    ..cubicTo(18, 3, 1, 9, -23, 7)
    ..quadraticBezierTo(-28, 5, -26, -6)
    ..close();
  canvas.drawPath(gunwale, Paint()..color = finish(const Color(0xFF634334)));
  canvas.drawPath(gunwale, _pen(finish(const Color(0xFFF1C481)), 2));

  final sheer = Path()
    ..moveTo(-24, 10)
    ..quadraticBezierTo(4, 15, 26, 3);
  canvas.drawPath(sheer, _pen(finish(const Color(0xFF855632)), 2.4));

  canvas.save();
  canvas.clipPath(gunwale);
  final planks = _pen(finish(const Color(0xFFAD7246)), 1.7);
  canvas.drawLine(const Offset(-24, 4), const Offset(26, -4), planks);
  final thwarts = _pen(
    finish(inner ? const Color(0xFF8DC3BD) : const Color(0xFFEBC18A)),
    4,
  );
  canvas.drawLine(const Offset(-13, -11), const Offset(-12, 7), thwarts);
  canvas.drawLine(const Offset(8, -11), const Offset(11, 5), thwarts);
  canvas.restore();
  canvas.restore();

  if (!onBoard && fare > 0) {
    artwork.paint(
      canvas,
      Art.coin,
      origin: center.translate(1, -4),
      scale: .32,
    );
  }
}

void _paintFixture(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center,
  double amount, {
  bool marked = false,
  bool waiting = false,
  bool showAim = true,
}) {
  switch (target.kind) {
    case TargetKind.marker:
      if (artwork.isMinimalist) {
        _minimalistMarker(canvas, artwork, center, 24, amount);
      } else {
        _marker(canvas, artwork, center, 24, amount);
      }
    case TargetKind.lantern:
      _lantern(
        canvas,
        artwork,
        center,
        target.aimDirection == null ? 1 : .85,
        amount,
      );
    case TargetKind.inlet when target.label == TargetLabel.landingBasin:
      _landingBasin(canvas, center, 1, amount);
    case TargetKind.inlet:
      _inlet(canvas, center, 1, amount, marked: marked);
    case TargetKind.cord:
      _cord(
        canvas,
        center,
        amount,
        target.label == TargetLabel.sternCord ? _water : gold,
      );
    case TargetKind.pan:
      _scalePan(canvas, center, amount);
    case TargetKind.bell:
      _bell(canvas, center, rung: amount >= 1);
    case TargetKind.barrel:
      _barrel(canvas, center, 1, amount);
    case TargetKind.skiff:
      _paintSkiffFixture(
        canvas,
        artwork,
        center,
        amount,
        waiting: waiting,
        onBoard: true,
        inner: target.label == TargetLabel.innerTender,
      );
  }
  if (showAim) _paintFixtureAim(canvas, target, center);
}

void _paintBoardFixture(
  Canvas canvas,
  Artwork artwork,
  PuzzleTarget target,
  Offset center,
  double amount, {
  BoardTargetPlacement? placement,
  bool marked = false,
  bool waiting = false,
  double? cordGateProgress,
}) {
  final scale = switch (target.kind) {
    TargetKind.marker => 1.44,
    TargetKind.lantern => 1.52,
    TargetKind.inlet when target.label == TargetLabel.landingBasin => 1.32,
    TargetKind.inlet || TargetKind.cord || TargetKind.barrel => 1.72,
    TargetKind.pan => 1.68,
    TargetKind.bell => 1.42,
    TargetKind.skiff => 1.5,
  };
  final tile = _boardFixtureBounds(center);
  if (target.kind != TargetKind.skiff) {
    final marker = RRect.fromRectAndRadius(
      tile,
      Radius.circular(artwork.isMinimalist ? 3 : 10),
    );
    canvas.drawRRect(
      marker,
      Paint()..color = Color.lerp(paper, paleGold, .35)!,
    );
    canvas.drawRRect(marker, _pen(mutedInk, 2.4));
  }
  final area = placement?.fixtureBounds;
  final bounds = area == null
      ? tile
      : targetCellRect(
          area,
          _tile,
          origin: center - const Offset(_tile / 2, _tile / 2),
        );
  final fit = bounds.shortestSide / tile.shortestSide;
  canvas.save();
  canvas.clipRect(bounds);
  canvas.translate(bounds.center.dx, bounds.center.dy);
  canvas.scale(fit);
  canvas.save();
  canvas.translate(0, -3);
  canvas.scale(scale * (1 - BoardStyle.fixtureInset));
  _paintFixture(
    canvas,
    artwork,
    target,
    Offset.zero,
    amount,
    marked: marked,
    waiting: waiting,
    showAim: false,
  );
  canvas.restore();
  if (target.kind == TargetKind.barrel && cordGateProgress != null) {
    final rail = _pen(ink.withValues(alpha: 1 - cordGateProgress), 3.5);
    const foot = Offset(0, 14);
    for (final x in [-21.0, 0.0, 21.0]) {
      canvas.drawLine(foot.translate(x, 0), foot.translate(x, -23), rail);
    }
    canvas.drawLine(foot.translate(-21, -4), foot.translate(21, -4), rail);
  }
  canvas.restore();
  _paintFixtureAim(canvas, target, center);
}

void _paintFixtureAim(Canvas canvas, PuzzleTarget target, Offset center) {
  final aim = target.aimDirection;
  if (aim != null) {
    final direction = Offset(aim.dx.toDouble(), aim.dy.toDouble());
    _arrow(
      canvas,
      center - direction * 40,
      center - direction * 24,
      blue,
      1,
      scale: .65,
    );
  }
}

Art _suitArt(Suit suit) => switch (suit) {
  Suit.wand => Art.wand,
  Suit.cup => Art.cup,
  Suit.sword => Art.sword,
  Suit.coin => Art.coin,
};

void _bell(
  Canvas canvas,
  Offset center, {
  double scale = 1,
  required bool rung,
  double swing = 0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  if (rung) {
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(24 * side, -7),
        Offset(31 * side, -11),
        _pen(gold, 3),
      );
      canvas.drawLine(
        Offset(25 * side, 4),
        Offset(33 * side, 5),
        _pen(gold, 3),
      );
    }
  }
  canvas.translate(0, -22);
  canvas.rotate(swing);
  canvas.translate(0, 22);
  canvas.drawCircle(const Offset(0, -23), 4, _pen(ink, 2.5));
  canvas.drawCircle(const Offset(0, 15), 5, Paint()..color = ink);
  final shell = Path()
    ..moveTo(-20, 12)
    ..quadraticBezierTo(-13, 5, -12, -7)
    ..quadraticBezierTo(-11, -19, 0, -19)
    ..quadraticBezierTo(11, -19, 12, -7)
    ..quadraticBezierTo(13, 5, 20, 12)
    ..close();
  canvas.drawPath(shell, Paint()..color = rung ? paleGold : gold);
  canvas.drawPath(shell, _pen(ink, 2.5));
  canvas.drawPath(
    _path(const [Offset(-7, -11), Offset(-9, -2), Offset(-11, 5)]),
    _pen(paleGold, 2.5),
  );
  canvas.restore();
}

void _marker(
  Canvas canvas,
  Artwork artwork,
  Offset point,
  double radius,
  double fraction,
) {
  canvas.save();
  canvas.translate(point.dx, point.dy);
  canvas.scale(radius / 24);
  artwork.paint(canvas, Art.marker);
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 20)),
  );
  _rect(canvas, -20, 20 - fraction * 40, 40, fraction * 40, paleGold);
  canvas.restore();
  final diamond = Path()
    ..addPolygon(const [
      Offset(0, -10),
      Offset(8, 0),
      Offset(0, 10),
      Offset(-8, 0),
    ], true);
  canvas.drawPath(diamond, Paint()..color = const Color(0xFFF9E6AD));
  canvas.drawPath(diamond, _pen(const Color(0xFF4F3427), 1.65));
  canvas.restore();
}

void _lantern(
  Canvas canvas,
  Artwork artwork,
  Offset center,
  double scale,
  double light,
) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  if (light > 0) {
    canvas.drawCircle(
      Offset.zero,
      24,
      Paint()..color = gold.withValues(alpha: .2 * light),
    );
  }
  artwork.paint(canvas, Art.lantern);
  _polygon(canvas, [
    -12,
    13 - 22 * light,
    12,
    13 - 22 * light,
    10,
    13,
    -10,
    13,
  ], paleGold);
  canvas.drawLine(const Offset(0, -8), const Offset(0, 14), _pen(ink, 2));
  canvas.restore();
}

void _barrel(Canvas canvas, Offset center, double scale, double water) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  final shell = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-23, -19, 46, 38),
    const Radius.circular(10),
  );
  canvas.drawRRect(shell, Paint()..color = gold);
  canvas.save();
  canvas.clipRRect(shell);
  _rect(canvas, -23, 18 - water * 36, 46, water * 36, _water);
  for (final x in [-8.0, 8.0]) {
    canvas.drawLine(
      Offset(x, -20),
      Offset(x, 20),
      _pen(ink.withValues(alpha: .38), 2),
    );
  }
  canvas.restore();
  canvas.drawRRect(shell, _pen(ink, 3));
  for (final y in [-11.0, 11.0]) {
    canvas.drawLine(Offset(-21, y), Offset(21, y), _pen(ink, 3));
  }
  canvas.restore();
}

void _landingBasin(Canvas canvas, Offset center, double scale, double water) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);

  final bowl = Path()
    ..moveTo(-33, -11)
    ..cubicTo(-30, 5, -23, 15, -13, 18)
    ..quadraticBezierTo(0, 21, 13, 18)
    ..cubicTo(23, 15, 30, 5, 33, -11)
    ..close();
  canvas.drawPath(bowl, Paint()..color = const Color(0xFFA97850));
  canvas.drawPath(bowl, _pen(ink, 2.5));

  const rim = Rect.fromLTRB(-33, -23, 33, 1);
  const opening = Rect.fromLTRB(-27, -18, 27, -4);
  canvas.drawOval(rim, Paint()..color = const Color(0xFFE1BD83));
  canvas.drawOval(opening, Paint()..color = const Color(0xFF4F4338));
  if (water > 0) {
    final spread = math.sqrt(water);
    final surface = Rect.fromCenter(
      center: Offset(0, -8 - 3 * water),
      width: 53 * spread,
      height: 13 * spread,
    );
    canvas.drawOval(surface, Paint()..color = _water);
    canvas.drawArc(
      surface,
      math.pi * 1.13,
      math.pi * .49,
      false,
      _pen(_waterline, 1.4),
    );
  }
  canvas.drawOval(rim, _pen(ink, 2.5));
  canvas.restore();
}

void _sluiceFloat(Canvas canvas, Offset center, double scale, double water) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  const bowl = Rect.fromLTRB(-37, -11, 37, 16);
  final rim = RRect.fromRectAndRadius(bowl, const Radius.circular(8));
  canvas.drawRRect(rim, Paint()..color = const Color(0xFFBD9967));
  canvas.drawRRect(rim, _pen(const Color(0xFF4F3D2E), 2));
  final fill = Rect.fromLTRB(-31, -6, 31, 10);
  canvas.drawRRect(
    RRect.fromRectAndRadius(fill, const Radius.circular(5)),
    Paint()..color = const Color(0xFF38585A),
  );
  if (water > 0) {
    _rect(canvas, -29, 8 - 12 * water, 58, 12 * water, _water);
    canvas.drawLine(
      Offset(-28, 8 - 12 * water),
      Offset(28, 8 - 12 * water),
      _pen(_waterline, 1.8),
    );
  }
  for (final x in [-22.0, 22.0]) {
    canvas.drawLine(Offset(x, -27), Offset(x, 2), _pen(ink, 4));
    canvas.drawLine(Offset(x + 1, -25), Offset(x + 1, 1), _pen(gold, 1.5));
    canvas.drawLine(Offset(x - 4, -21), Offset(x + 4, -21), _pen(paleGold, 2));
  }
  final floatY = 6 - water * 25;
  final float = Rect.fromCenter(
    center: Offset(0, floatY),
    width: 39,
    height: 8,
  );
  canvas.drawOval(float, Paint()..color = const Color(0xFFE0B36D));
  canvas.drawOval(float, _pen(ink, 1.8));
  canvas.restore();
}

void _inlet(
  Canvas canvas,
  Offset center,
  double scale,
  double water, {
  bool marked = false,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);
  RRect basin(Rect rect) =>
      RRect.fromRectAndRadius(rect, const Radius.circular(3));
  final frame = basin(const Rect.fromLTRB(-24, -19, 24, 19));
  final channel = basin(const Rect.fromLTRB(-15, -11, 15, 14));
  canvas.drawRRect(frame, Paint()..color = const Color(0xFFBAA17A));
  canvas.drawRRect(frame, _pen(ink, 2));
  canvas.drawLine(
    const Offset(-18, -14),
    const Offset(18, -14),
    _pen(paper, 1.5),
  );
  canvas.drawRRect(channel, Paint()..color = const Color(0xFF33423E));
  const mark = -2.5;
  const bottom = 14.0;
  final surface = bottom - (marked ? bottom - mark : 25) * water;
  if (water > 0) {
    canvas.save();
    canvas.clipRRect(channel);
    _rect(canvas, -16, surface, 32, bottom - surface, _water);
    canvas.drawLine(
      Offset(-14, surface + 1),
      Offset(14, surface + 1),
      _pen(_waterline, 2),
    );
    canvas.restore();
  }
  if (marked) {
    for (final x in [-15.0, 9.0]) {
      canvas.drawLine(Offset(x, mark), Offset(x + 6, mark), _pen(paleGold, 2));
    }
    final floatHeight = (surface - 2).clamp(-8.0, 10.0);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, floatHeight), width: 13, height: 5),
      Paint()..color = paleGold,
    );
  }
  canvas.drawRRect(channel, _pen(ink, 1.5));
  canvas.restore();
}

void _cord(Canvas canvas, Offset center, double cut, Color color) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTRB(-25, -19, 25, 19),
      const Radius.circular(3),
    ),
    Paint()..color = ink,
  );
  for (final x in [-17.0, 17.0]) {
    canvas.drawCircle(Offset(x, 0), 5, Paint()..color = paleGold);
  }
  for (var strand = 0; strand < 5; strand++) {
    if (strand < (1 - cut) * 5) {
      final y = (strand - 2) * 3.0;
      canvas.drawLine(Offset(-17, y), Offset(17, y), _pen(color, 2));
    }
  }
  if (cut == 1) {
    canvas.drawLine(const Offset(-17, 0), const Offset(-8, 9), _pen(color, 2));
    canvas.drawLine(const Offset(17, 0), const Offset(8, -9), _pen(color, 2));
  }
  canvas.restore();
}

void _scalePan(Canvas canvas, Offset center, double fill) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  final hanger = _path([
    const Offset(-24, 10),
    const Offset(0, -17),
    const Offset(24, 10),
  ]);
  canvas.drawPath(hanger, _pen(ink, 3.5));
  canvas.drawPath(hanger, _pen(gold, 1.6));
  final bowl = Path()
    ..moveTo(-25, 10)
    ..lineTo(25, 10)
    ..quadraticBezierTo(20, 24, 0, 25)
    ..quadraticBezierTo(-20, 24, -25, 10)
    ..close();
  canvas.drawPath(bowl, Paint()..color = gold);
  canvas.drawPath(bowl, _pen(ink, 2.5));
  if (fill > 0) {
    final stack = RRect.fromRectAndRadius(
      Rect.fromLTRB(-11, 9 - 17 * fill, 11, 10),
      const Radius.circular(2),
    );
    canvas.drawRRect(stack, Paint()..color = paleGold);
    canvas.drawRRect(stack, _pen(ink, 2));
    for (var y = 5.0; y > stack.top + 2; y -= 4) {
      canvas.drawLine(Offset(-9, y), Offset(9, y), _pen(gold, 1.3));
    }
  }
  canvas.restore();
}

void _arrow(
  Canvas canvas,
  Offset a,
  Offset b,
  Color color,
  double fraction, {
  double scale = 1,
}) {
  final direction = (b - a) / (b - a).distance;
  final normal = Offset(-direction.dy, direction.dx);
  final tip = Offset.lerp(a, b, fraction)!;
  final back = tip - direction * (10 * scale);
  final wing = normal * (8 * scale);
  final stem = _path([tip - direction * (21 * scale), tip]);
  final head = _path([back + wing, tip, back - wing]);
  final outline = _pen(paper, 12 * scale);
  final fill = _pen(color, 5 * scale);
  canvas.drawPath(stem, outline);
  canvas.drawPath(head, outline);
  canvas.drawPath(stem, fill);
  canvas.drawPath(head, fill);
}

Paint _pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Path _path(List<Offset> points) => Path()..addPolygon(points, false);

void _rect(Canvas canvas, double x, double y, double w, double h, Color color) {
  canvas.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
}

void _polygon(Canvas canvas, List<double> coordinates, Color color) {
  final path = Path()
    ..addPolygon([
      for (var i = 0; i < coordinates.length; i += 2)
        Offset(coordinates[i], coordinates[i + 1]),
    ], true);
  canvas.drawPath(path, Paint()..color = color);
}
