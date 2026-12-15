import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'chapter_painting.dart';

class PanoramaBand {
  const PanoramaBand(this.top, this.bottom, this.focus, this.gain);

  final double top, bottom;
  final Rect focus;
  final (double, double, double) gain;

  ColorFilter get balance {
    final (red, green, blue) = gain;
    return ColorFilter.matrix([
      red,
      0,
      0,
      0,
      0,
      0,
      green,
      0,
      0,
      0,
      0,
      0,
      blue,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  Rect get bounds => Rect.fromLTRB(0, top, ChapterPanorama.sheet.width, bottom);
}

enum ChapterPanorama {
  willow(
    1,
    PanoramaBand(0, 419, Rect.fromLTRB(811, 23, 1806, 404), (
      0.978,
      0.981,
      0.983,
    )),
    PanoramaBand(423, 607, Rect.fromLTRB(973, 431, 1408, 597), (
      0.961,
      0.955,
      0.954,
    )),
    PanoramaBand(611, 724, Rect.fromLTRB(1026, 630, 1240, 714), (
      0.967,
      0.949,
      0.94,
    )),
  ),
  lamplight(
    6,
    PanoramaBand(0, 426, Rect.fromLTRB(625, 8, 1447, 399), (
      0.99,
      1.054,
      1.073,
    )),
    PanoramaBand(431, 605, Rect.fromLTRB(880, 433, 1245, 594), (
      0.99,
      1.056,
      1.072,
    )),
    PanoramaBand(610, 724, Rect.fromLTRB(980, 618, 1173, 706), (
      0.995,
      1.059,
      1.072,
    )),
  ),
  waves(
    11,
    PanoramaBand(0, 423, Rect.fromLTRB(792, 22, 1715, 413), (
      0.98,
      0.993,
      0.995,
    )),
    PanoramaBand(427, 609, Rect.fromLTRB(966, 449, 1388, 605), (
      0.97,
      0.966,
      0.962,
    )),
    PanoramaBand(613, 724, Rect.fromLTRB(1020, 639, 1240, 715), (
      0.971,
      0.966,
      0.96,
    )),
  ),
  bridge(
    16,
    PanoramaBand(0, 417, Rect.fromLTRB(838, 21, 1654, 397), (
      0.983,
      1.005,
      1.002,
    )),
    PanoramaBand(421, 599, Rect.fromLTRB(1000, 439, 1342, 590), (
      0.978,
      0.994,
      0.988,
    )),
    PanoramaBand(603, 724, Rect.fromLTRB(1045, 627, 1201, 699), (
      0.98,
      0.99,
      0.98,
    )),
  ),
  reeds(
    21,
    PanoramaBand(0, 401, Rect.fromLTRB(854, 17, 1476, 379), (
      0.98,
      1.007,
      1.023,
    )),
    PanoramaBand(405, 599, Rect.fromLTRB(1034, 434, 1326, 578), (
      0.97,
      0.996,
      1.011,
    )),
    PanoramaBand(603, 724, Rect.fromLTRB(1060, 631, 1221, 704), (
      0.969,
      0.99,
      1.003,
    )),
  ),
  bank(
    24,
    PanoramaBand(0, 444, Rect.fromLTRB(508, 9, 1373, 415), (
      0.975,
      1.004,
      1.013,
    )),
    PanoramaBand(448, 632, Rect.fromLTRB(810, 458, 1259, 623), (
      0.968,
      1.002,
      1.011,
    )),
    PanoramaBand(636, 724, Rect.fromLTRB(951, 642, 1177, 718), (
      0.975,
      1.007,
      1.009,
    )),
  ),
  rooftops(
    25,
    PanoramaBand(0, 430, Rect.fromLTRB(248, 6, 1425, 413), (
      1.002,
      1.019,
      1.003,
    )),
    PanoramaBand(435, 616, Rect.fromLTRB(490, 438, 1250, 612), (
      1.003,
      1.019,
      1.002,
    )),
    PanoramaBand(621, 724, Rect.fromLTRB(735, 632, 1168, 714), (
      1.009,
      1.025,
      1.005,
    )),
  ),
  doorway(
    30,
    PanoramaBand(0, 425, Rect.fromLTRB(737, 10, 1517, 414), (
      1.001,
      1.003,
      0.989,
    )),
    PanoramaBand(429, 606, Rect.fromLTRB(936, 434, 1324, 604), (
      1.001,
      1.005,
      0.987,
    )),
    PanoramaBand(610, 724, Rect.fromLTRB(1010, 631, 1199, 716), (
      1.009,
      1.014,
      0.993,
    )),
  ),
  paper(
    35,
    PanoramaBand(0, 415, Rect.fromLTRB(515, 6, 1414, 401), (
      0.996,
      1.009,
      1.001,
    )),
    PanoramaBand(419, 616, Rect.fromLTRB(743, 428, 1260, 609), (
      0.987,
      0.996,
      0.988,
    )),
    PanoramaBand(620, 724, Rect.fromLTRB(956, 639, 1151, 713), (
      0.99,
      1.0,
      0.989,
    )),
  ),
  curtain(
    40,
    PanoramaBand(0, 439, Rect.fromLTRB(570, 24, 1306, 419), (
      1.005,
      1.009,
      0.994,
    )),
    PanoramaBand(443, 628, Rect.fromLTRB(888, 449, 1237, 619), (
      0.99,
      0.991,
      0.98,
    )),
    PanoramaBand(632, 724, Rect.fromLTRB(978, 634, 1162, 717), (
      0.971,
      0.966,
      0.962,
    )),
  ),
  span(
    45,
    PanoramaBand(0, 438, Rect.fromLTRB(624, 8, 1486, 432), (
      0.999,
      1.017,
      1.001,
    )),
    PanoramaBand(442, 608, Rect.fromLTRB(897, 451, 1320, 603), (
      0.994,
      1.01,
      0.993,
    )),
    PanoramaBand(612, 724, Rect.fromLTRB(1001, 638, 1252, 710), (
      1.001,
      1.02,
      0.999,
    )),
  ),
  stair(
    50,
    PanoramaBand(0, 401, Rect.fromLTRB(493, 7, 1390, 395), (
      0.974,
      0.972,
      0.97,
    )),
    PanoramaBand(405, 603, Rect.fromLTRB(732, 410, 1291, 599), (
      0.971,
      0.969,
      0.967,
    )),
    PanoramaBand(607, 724, Rect.fromLTRB(864, 615, 1205, 719), (
      0.972,
      0.97,
      0.966,
    )),
  ),
  pages(
    51,
    PanoramaBand(0, 419, Rect.fromLTRB(868, 17, 1800, 398), (
      0.998,
      1.003,
      1.019,
    )),
    PanoramaBand(424, 598, Rect.fromLTRB(992, 427, 1476, 590), (
      0.987,
      0.994,
      1.008,
    )),
    PanoramaBand(603, 724, Rect.fromLTRB(1044, 613, 1325, 711), (
      0.985,
      0.993,
      1.005,
    )),
  ),
  blossom(
    56,
    PanoramaBand(0, 419, Rect.fromLTRB(622, 15, 1377, 403), (
      1.032,
      1.014,
      1.006,
    )),
    PanoramaBand(423, 604, Rect.fromLTRB(878, 438, 1214, 595), (
      1.041,
      1.018,
      1.012,
    )),
    PanoramaBand(608, 724, Rect.fromLTRB(986, 623, 1146, 694), (
      1.055,
      1.027,
      1.021,
    )),
  ),
  steps(
    61,
    PanoramaBand(0, 404, Rect.fromLTRB(796, 11, 1627, 390), (
      1.003,
      0.989,
      0.988,
    )),
    PanoramaBand(408, 594, Rect.fromLTRB(939, 416, 1344, 585), (
      1.008,
      0.99,
      0.989,
    )),
    PanoramaBand(598, 724, Rect.fromLTRB(1012, 613, 1200, 699), (
      1.043,
      1.008,
      1.009,
    )),
  ),
  arcade(
    66,
    PanoramaBand(0, 417, Rect.fromLTRB(864, 10, 1956, 405), (
      0.997,
      0.994,
      0.992,
    )),
    PanoramaBand(421, 612, Rect.fromLTRB(991, 434, 1719, 609), (
      0.991,
      0.988,
      0.984,
    )),
    PanoramaBand(616, 724, Rect.fromLTRB(1036, 631, 1571, 719), (
      1.001,
      0.992,
      0.987,
    )),
  ),
  scroll(
    71,
    PanoramaBand(0, 440, Rect.fromLTRB(861, 10, 1816, 430), (
      1.007,
      0.994,
      0.998,
    )),
    PanoramaBand(444, 623, Rect.fromLTRB(1026, 448, 1457, 615), (
      1.017,
      1.0,
      1.006,
    )),
    PanoramaBand(627, 724, Rect.fromLTRB(1056, 641, 1223, 714), (
      1.026,
      1.003,
      1.013,
    )),
  ),
  mountains(
    75,
    PanoramaBand(0, 431, Rect.fromLTRB(509, 5, 1238, 417), (
      0.984,
      0.976,
      0.972,
    )),
    PanoramaBand(435, 616, Rect.fromLTRB(797, 439, 1182, 608), (
      0.987,
      0.977,
      0.97,
    )),
    PanoramaBand(620, 724, Rect.fromLTRB(924, 631, 1137, 715), (
      0.991,
      0.977,
      0.968,
    )),
  ),
  orchard(
    76,
    PanoramaBand(0, 418, Rect.fromLTRB(606, 20, 1360, 412), (
      1.037,
      1.043,
      1.071,
    )),
    PanoramaBand(423, 604, Rect.fromLTRB(778, 433, 1228, 601), (
      1.028,
      1.033,
      1.055,
    )),
    PanoramaBand(608, 724, Rect.fromLTRB(909, 617, 1163, 709), (
      1.032,
      1.035,
      1.058,
    )),
  ),
  roots(
    81,
    PanoramaBand(0, 403, Rect.fromLTRB(574, 17, 1339, 394), (
      0.962,
      0.97,
      0.983,
    )),
    PanoramaBand(407, 599, Rect.fromLTRB(839, 421, 1223, 598), (
      0.954,
      0.961,
      0.966,
    )),
    PanoramaBand(603, 724, Rect.fromLTRB(960, 615, 1155, 707), (
      0.947,
      0.952,
      0.949,
    )),
  ),
  wind(
    86,
    PanoramaBand(0, 419, Rect.fromLTRB(501, 4, 1358, 410), (
      0.982,
      0.98,
      1.015,
    )),
    PanoramaBand(424, 608, Rect.fromLTRB(660, 431, 1233, 601), (
      0.97,
      0.967,
      0.992,
    )),
    PanoramaBand(613, 724, Rect.fromLTRB(832, 622, 1167, 712), (
      0.962,
      0.96,
      0.978,
    )),
  ),
  pear(
    91,
    PanoramaBand(0, 439, Rect.fromLTRB(557, 9, 1306, 431), (
      0.988,
      0.998,
      1.015,
    )),
    PanoramaBand(443, 610, Rect.fromLTRB(894, 451, 1196, 609), (
      0.995,
      1.002,
      1.019,
    )),
    PanoramaBand(614, 724, Rect.fromLTRB(1008, 635, 1138, 711), (
      0.992,
      0.997,
      1.008,
    )),
  ),
  lamp(
    96,
    PanoramaBand(0, 408, Rect.fromLTRB(777, 14, 1681, 389), (
      0.993,
      0.997,
      0.995,
    )),
    PanoramaBand(412, 602, Rect.fromLTRB(971, 416, 1399, 592), (
      0.989,
      0.992,
      0.988,
    )),
    PanoramaBand(606, 724, Rect.fromLTRB(1038, 619, 1250, 699), (
      0.988,
      0.991,
      0.986,
    )),
  ),
  tree(
    100,
    PanoramaBand(0, 422, Rect.fromLTRB(487, 4, 1416, 414), (
      0.923,
      0.937,
      0.895,
    )),
    PanoramaBand(427, 604, Rect.fromLTRB(791, 429, 1254, 602), (
      0.904,
      0.917,
      0.864,
    )),
    PanoramaBand(609, 724, Rect.fromLTRB(933, 619, 1158, 708), (
      0.913,
      0.924,
      0.875,
    )),
  ),
  pier(
    101,
    PanoramaBand(0, 443, Rect.fromLTRB(882, 17, 1728, 388), (
      0.974,
      0.978,
      0.964,
    )),
    PanoramaBand(450, 621, Rect.fromLTRB(1023, 465, 1489, 605), (
      0.955,
      0.957,
      0.944,
    )),
    PanoramaBand(628, 724, Rect.fromLTRB(1050, 655, 1312, 713), (
      0.953,
      0.954,
      0.941,
    )),
  ),
  arches(
    106,
    PanoramaBand(0, 439, Rect.fromLTRB(560, 19, 1320, 425), (
      0.99,
      0.994,
      0.99,
    )),
    PanoramaBand(443, 614, Rect.fromLTRB(680, 450, 1221, 610), (
      0.982,
      0.986,
      0.982,
    )),
    PanoramaBand(618, 724, Rect.fromLTRB(780, 642, 1169, 716), (
      0.988,
      0.993,
      0.987,
    )),
  ),
  hoist(
    111,
    PanoramaBand(0, 435, Rect.fromLTRB(580, 5, 1369, 422), (
      0.967,
      0.959,
      0.96,
    )),
    PanoramaBand(441, 614, Rect.fromLTRB(875, 444, 1214, 609), (
      0.963,
      0.954,
      0.954,
    )),
    PanoramaBand(618, 724, Rect.fromLTRB(1003, 638, 1151, 713), (
      0.979,
      0.971,
      0.967,
    )),
  ),
  keystones(
    116,
    PanoramaBand(0, 416, Rect.fromLTRB(878, 11, 1754, 385), (
      0.981,
      0.981,
      0.966,
    )),
    PanoramaBand(420, 591, Rect.fromLTRB(1024, 432, 1384, 579), (
      0.978,
      0.977,
      0.963,
    )),
    PanoramaBand(595, 724, Rect.fromLTRB(1056, 622, 1186, 687), (
      0.983,
      0.984,
      0.969,
    )),
  ),
  crossing(
    120,
    PanoramaBand(0, 427, Rect.fromLTRB(870, 15, 1795, 422), (
      0.996,
      1.002,
      0.984,
    )),
    PanoramaBand(433, 607, Rect.fromLTRB(1025, 447, 1393, 603), (
      0.987,
      0.992,
      0.972,
    )),
    PanoramaBand(611, 724, Rect.fromLTRB(1032, 632, 1208, 705), (
      0.988,
      0.992,
      0.972,
    )),
  ),
  echo(
    121,
    PanoramaBand(0, 428, Rect.fromLTRB(751, 6, 1736, 418), (
      0.995,
      1.026,
      1.027,
    )),
    PanoramaBand(432, 616, Rect.fromLTRB(957, 439, 1304, 612), (
      1.003,
      1.045,
      1.042,
    )),
    PanoramaBand(620, 724, Rect.fromLTRB(1035, 633, 1207, 706), (
      1.004,
      1.036,
      1.032,
    )),
  ),
  note(
    126,
    PanoramaBand(0, 447, Rect.fromLTRB(680, 8, 1385, 433), (
      1.041,
      1.076,
      1.083,
    )),
    PanoramaBand(452, 615, Rect.fromLTRB(882, 454, 1225, 612), (
      1.028,
      1.053,
      1.061,
    )),
    PanoramaBand(621, 724, Rect.fromLTRB(994, 632, 1178, 717), (
      1.024,
      1.042,
      1.048,
    )),
  ),
  chapel(
    131,
    PanoramaBand(0, 414, Rect.fromLTRB(808, 14, 1440, 402), (
      0.984,
      1.0,
      0.989,
    )),
    PanoramaBand(418, 607, Rect.fromLTRB(972, 426, 1280, 603), (
      0.984,
      0.987,
      0.973,
    )),
    PanoramaBand(611, 724, Rect.fromLTRB(1032, 623, 1155, 710), (
      0.981,
      0.976,
      0.963,
    )),
  ),
  spiral(
    136,
    PanoramaBand(0, 408, Rect.fromLTRB(861, 7, 1766, 403), (
      0.997,
      1.009,
      1.006,
    )),
    PanoramaBand(412, 606, Rect.fromLTRB(1008, 426, 1398, 605), (
      0.984,
      0.983,
      0.982,
    )),
    PanoramaBand(610, 724, Rect.fromLTRB(1070, 627, 1267, 715), (
      0.983,
      0.983,
      0.984,
    )),
  ),
  peal(
    140,
    PanoramaBand(0, 447, Rect.fromLTRB(725, 15, 1726, 440), (
      1.004,
      1.042,
      1.04,
    )),
    PanoramaBand(453, 614, Rect.fromLTRB(951, 462, 1356, 612), (
      0.999,
      1.031,
      1.028,
    )),
    PanoramaBand(618, 724, Rect.fromLTRB(1041, 642, 1194, 708), (
      0.999,
      1.031,
      1.026,
    )),
  );

  const ChapterPanorama(this.start, this.near, this.wide, this.distant);

  final int start;
  final PanoramaBand near, wide, distant;

  static const sheet = Size(2172, 724);

  static ChapterPanorama forLevel(int level) =>
      values.lastWhere((scene) => scene.start <= level);

  ChapterPainting get chapter => ChapterPainting.forLevel(start)!;

  String get asset =>
      'assets/art/panoramas/${start.toString().padLeft(3, '0')}.webp';

  ({PanoramaBand band, Rect source, Rect destination}) framing(
    Rect frame,
    double width,
  ) {
    final ratio = width / frame.height;
    final band = [near, wide, distant].firstWhere(
      (view) => view.bounds.width / (view.focus.height + 6) >= ratio,
      orElse: () => distant,
    );
    final bounds = band.bounds;
    final height = math.min(
      bounds.height,
      math.max(band.focus.height + 2, bounds.width / ratio),
    );
    final span = math.min(
      bounds.width,
      math.max(ratio * height, band.focus.width * 1.06),
    );
    final left = (band.focus.center.dx - span / 2).clamp(
      0.0,
      bounds.width - span,
    );
    final top = (band.focus.center.dy - height / 2).clamp(
      bounds.top,
      math.max(bounds.top, bounds.bottom - height),
    );
    final source = Rect.fromLTWH(left.toDouble(), top.toDouble(), span, height);
    final destination = Rect.fromCenter(
      center: Offset(width / 2, frame.center.dy),
      width: width,
      height: width / source.size.aspectRatio,
    );
    return (band: band, source: source, destination: destination);
  }

  void paint(Canvas canvas, ui.Image image, Rect frame, double width) {
    final view = framing(frame, width);
    final strip = view.destination;
    final focus = view.band.focus;
    final top = math.min(
      .085,
      (focus.top - view.source.top) / view.source.height,
    );
    final bottom = math.min(
      .085,
      (view.source.bottom - focus.bottom) / view.source.height,
    );
    const clear = Color(0x00FFFFFF);
    const soft = Color(0x36FFFFFF);
    const mid = Color(0xD9FFFFFF);
    const opaque = Color(0xFFFFFFFF);
    canvas.save();
    canvas.clipRect(strip, doAntiAlias: false);
    canvas.saveLayer(strip, Paint());
    canvas.drawImageRect(
      image,
      view.source,
      strip,
      Paint()
        ..filterQuality = FilterQuality.low
        ..colorFilter = view.band.balance,
    );
    if (top < .075 || bottom < .075) {
      canvas.saveLayer(strip, Paint()..blendMode = BlendMode.dstIn);
      const ink = ColorFilter.matrix([
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        -1,
        -1,
        -1,
        0,
        550,
      ]);
      canvas.drawImageRect(
        image,
        view.source,
        strip,
        Paint()
          ..filterQuality = FilterQuality.low
          ..colorFilter = ink,
      );
      canvas.drawPaint(
        Paint()
          ..shader = ui.Gradient.linear(
            strip.topCenter,
            strip.bottomCenter,
            const [clear, soft, mid, opaque, opaque, mid, soft, clear],
            const [0, .025, .08, .115, .885, .92, .975, 1],
          ),
      );
      canvas.restore();
    }
    canvas.drawPaint(
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(
          strip.topCenter,
          strip.bottomCenter,
          const [clear, soft, mid, opaque, opaque, mid, soft, clear],
          [0, top * .35, top, .15, .85, 1 - bottom, 1 - bottom * .35, 1],
        ),
    );
    canvas.restore();
    canvas.restore();
  }
}
