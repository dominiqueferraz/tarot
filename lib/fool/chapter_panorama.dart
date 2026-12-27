import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'chapter_painting.dart';

enum ChapterPanorama {
  willow(
    1,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1482, 226, 2614, 679),
    Rect.fromLTRB(1485, 320, 2099, 578),
  ),
  lamplight(
    6,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1508, 225, 2588, 710),
    Rect.fromLTRB(1506, 310, 2078, 592),
  ),
  waves(
    11,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1466, 150, 2630, 730),
    Rect.fromLTRB(1472, 298, 2112, 596),
  ),
  bridge(
    16,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1475, 170, 2621, 722),
    Rect.fromLTRB(1472, 292, 2112, 600),
  ),
  reeds(
    21,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1413, 186, 2683, 683),
    Rect.fromLTRB(1239, 290, 2345, 596),
  ),
  bank(
    24,
    Color(0xFFFCE0D7),
    Rect.fromLTRB(1522, 122, 2574, 761),
    Rect.fromLTRB(1391, 314, 2193, 659),
  ),
  rooftops(
    25,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1407, 168, 2689, 716),
    Rect.fromLTRB(1339, 290, 2245, 620),
  ),
  doorway(
    30,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1428, 130, 2668, 760),
    Rect.fromLTRB(1453, 288, 2131, 632),
  ),
  paper(
    35,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1423, 180, 2673, 737),
    Rect.fromLTRB(1394, 300, 2190, 650),
  ),
  curtain(
    40,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1473, 213, 2623, 698),
    Rect.fromLTRB(1409, 308, 2175, 586),
  ),
  span(
    45,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1315, 201, 2781, 715),
    Rect.fromLTRB(1259, 285, 2325, 626),
  ),
  stair(
    50,
    Color(0xFFEBD6F4),
    Rect.fromLTRB(1385, 160, 2711, 760),
    Rect.fromLTRB(1423, 295, 2161, 612),
  ),
  pages(
    51,
    Color(0xFFDFECEF),
    Rect.fromLTRB(1453, 197, 2643, 680),
    Rect.fromLTRB(1401, 318, 2183, 619),
  ),
  blossom(
    56,
    Color(0xFFDDEBEE),
    Rect.fromLTRB(1478, 155, 2618, 720),
    Rect.fromLTRB(1440, 299, 2144, 606),
  ),
  steps(
    61,
    Color(0xFFD9ECEC),
    Rect.fromLTRB(1455, 182, 2641, 735),
    Rect.fromLTRB(1438, 337, 2146, 648),
  ),
  arcade(
    66,
    Color(0xFFDEEBF0),
    Rect.fromLTRB(1408, 188, 2688, 722),
    Rect.fromLTRB(1393, 340, 2191, 625),
  ),
  scroll(
    71,
    Color(0xFFD9ECEC),
    Rect.fromLTRB(1440, 142, 2656, 730),
    Rect.fromLTRB(1440, 286, 2144, 600),
  ),
  mountains(
    75,
    Color(0xFFDDEFF0),
    Rect.fromLTRB(1397, 215, 2699, 697),
    Rect.fromLTRB(1381, 306, 2203, 609),
  ),
  orchard(
    76,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1517, 238, 2579, 650),
    Rect.fromLTRB(1468, 344, 2116, 578),
  ),
  roots(
    81,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1414, 145, 2682, 740),
    Rect.fromLTRB(1392, 262, 2192, 608),
  ),
  wind(
    86,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1385, 170, 2711, 750),
    Rect.fromLTRB(1398, 314, 2186, 624),
  ),
  pear(
    91,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1558, 179, 2538, 750),
    Rect.fromLTRB(1476, 310, 2108, 650),
  ),
  lamp(
    96,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1417, 165, 2679, 685),
    Rect.fromLTRB(1308, 286, 2276, 608),
  ),
  tree(
    100,
    Color(0xFFE8EAE2),
    Rect.fromLTRB(1421, 184, 2675, 730),
    Rect.fromLTRB(1449, 309, 2135, 603),
  ),
  pier(
    101,
    Color(0xFFDCE4F2),
    Rect.fromLTRB(1464, 180, 2632, 694),
    Rect.fromLTRB(1427, 319, 2157, 598),
  ),
  arches(
    106,
    Color(0xFFDCE4F2),
    Rect.fromLTRB(1463, 172, 2633, 729),
    Rect.fromLTRB(1365, 309, 2219, 605),
  ),
  hoist(
    111,
    Color(0xFFDCE4F2),
    Rect.fromLTRB(1494, 135, 2602, 720),
    Rect.fromLTRB(1451, 278, 2133, 637),
  ),
  keystones(
    116,
    Color(0xFFDCE4F2),
    Rect.fromLTRB(1433, 160, 2663, 726),
    Rect.fromLTRB(1458, 294, 2126, 609),
  ),
  crossing(
    120,
    Color(0xFFDCE4F2),
    Rect.fromLTRB(1423, 169, 2673, 720),
    Rect.fromLTRB(1456, 301, 2128, 594),
  ),
  echo(
    121,
    Color(0xFFF6D9E7),
    Rect.fromLTRB(1488, 190, 2608, 718),
    Rect.fromLTRB(1433, 268, 2151, 600),
  ),
  note(
    126,
    Color(0xFFF6D9E7),
    Rect.fromLTRB(1374, 115, 2722, 756),
    Rect.fromLTRB(1356, 291, 2228, 638),
  ),
  chapel(
    131,
    Color(0xFFF6D9E7),
    Rect.fromLTRB(1420, 139, 2676, 752),
    Rect.fromLTRB(1368, 283, 2216, 641),
  ),
  spiral(
    136,
    Color(0xFFF6D9E7),
    Rect.fromLTRB(1458, 137, 2638, 750),
    Rect.fromLTRB(1471, 282, 2113, 609),
  ),
  peal(
    140,
    Color(0xFFF6D9E7),
    Rect.fromLTRB(1387, 133, 2709, 756),
    Rect.fromLTRB(1393, 291, 2191, 644),
  ),
  pool(
    141,
    Color(0xFFFBECEC),
    Rect.fromLTRB(1518, 202, 2578, 737),
    Rect.fromLTRB(1262, 216, 2322, 706),
  ),
  landings(
    146,
    Color(0xFFFDEDEE),
    Rect.fromLTRB(1518, 194, 2578, 691),
    Rect.fromLTRB(1262, 204, 2322, 684),
  ),
  invitation(
    151,
    Color(0xFFFBEEED),
    Rect.fromLTRB(1656, 231, 2440, 655),
    Rect.fromLTRB(1400, 231, 2184, 655),
  ),
  current(
    156,
    Color(0xFFFDEEEE),
    Rect.fromLTRB(1558, 235, 2538, 652),
    Rect.fromLTRB(1302, 235, 2282, 652),
  ),
  dance(
    160,
    Color(0xFFFCEEEE),
    Rect.fromLTRB(1508, 109, 2588, 734),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  ingots(
    161,
    Color(0xFFEAEEF7),
    Rect.fromLTRB(1510, 120, 2586, 735),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  stables(
    166,
    Color(0xFFE6ECF9),
    Rect.fromLTRB(1510, 120, 2586, 735),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  advance(
    171,
    Color(0xFFE2E9F5),
    Rect.fromLTRB(1510, 120, 2586, 735),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  descent(
    176,
    Color(0xFFE7ECF8),
    Rect.fromLTRB(1510, 120, 2586, 735),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  harbour(
    180,
    Color(0xFFE6EFF7),
    Rect.fromLTRB(1510, 120, 2586, 735),
    Rect.fromLTRB(1378, 187, 2206, 667),
  ),
  tollBridge(
    181,
    Color(0xFFFDEDD2),
    Rect.fromLTRB(1535, 120, 2705, 735),
    Rect.fromLTRB(1398, 187, 2298, 667),
  ),
  assayOffice(
    186,
    Color(0xFFFFEFD5),
    Rect.fromLTRB(1437, 120, 2607, 735),
    Rect.fromLTRB(1322, 187, 2222, 667),
  ),
  royalMint(
    191,
    Color(0xFFFEEDD8),
    Rect.fromLTRB(1472, 120, 2642, 735),
    Rect.fromLTRB(1349, 187, 2249, 667),
  ),
  tribunal(
    196,
    Color(0xFFFDEDD2),
    Rect.fromLTRB(1439, 120, 2609, 735),
    Rect.fromLTRB(1324, 187, 2224, 667),
  ),
  seal(
    200,
    Color(0xFFFEEED4),
    Rect.fromLTRB(1439, 120, 2609, 735),
    Rect.fromLTRB(1324, 187, 2224, 667),
  ),
  quay(
    201,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  cliff(
    206,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  cottage(
    211,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  staircase(
    216,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  beacon(
    220,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  sunrise(
    221,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  workshop(
    226,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  clockwork(
    231,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  dial(
    236,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  hour(
    240,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  caravan(
    241,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  thornwood(
    246,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  sanctuary(
    251,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  gatehouse(
    256,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  ),
  valley(
    260,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1463, 120, 2633, 735),
    Rect.fromLTRB(1342, 187, 2242, 667),
  );

  const ChapterPanorama(this.start, this.paperColor, this.near, this.wide);

  final int start;
  final Color paperColor;
  final Rect near, wide;

  static const sheet = Size(4096, 887);

  static ChapterPanorama forLevel(int level) =>
      values.lastWhere((scene) => scene.start <= level);

  ChapterPainting get chapter => ChapterPainting.forLevel(start)!;

  String assetFor(bool landscape) {
    final suffix = landscape ? '-wide' : '';
    return 'assets/art/panoramas/${chapter.setting(start)}$suffix.webp';
  }

  Rect previewCrop({required bool hasStars}) {
    const ratio = ChapterPainting.aspectRatio;
    final height = math.max(near.width / (ratio * .92), near.height / .78);
    final center =
        (chapter == ChapterPainting.justice ||
                chapter == ChapterPainting.hermit ||
                chapter == ChapterPainting.wheel ||
                chapter == ChapterPainting.strength) &&
            !hasStars
        ? .5
        : .46;
    final top = (near.center.dy - height * center).clamp(
      0.0,
      sheet.height - height,
    );
    return Rect.fromLTWH(
      near.center.dx - height * ratio / 2,
      top,
      height * ratio,
      height,
    );
  }

  Rect frame(Rect header, Rect window, {double? centerX}) {
    final top = header.bottom + 3;
    final bottom = window.bottom - 3;
    if (bottom <= top || window.isEmpty) return Rect.zero;
    final center = centerX ?? window.center.dx;
    final offset = (center - window.center.dx).abs();
    if (window.width <= 2 * offset) return Rect.zero;
    return Rect.fromCenter(
      center: Offset(center, (top + bottom) / 2),
      width: window.width + 2 * offset,
      height: bottom - top,
    );
  }

  Rect stageFrame(Rect stage, Size viewport) {
    final screenWidth = viewport.width;
    return Rect.fromCenter(
      center: stage.center,
      width: 2 * math.max(stage.center.dx, screenWidth - stage.center.dx),
      height: stage.height - 6,
    );
  }

  ({Rect source, Rect destination}) framing(
    Rect frame, {
    required Size viewport,
    required double subjectWidth,
  }) {
    final focus = viewport.width > viewport.height ? wide : near;
    final scale = math.min(
      (subjectWidth - 6) / focus.width,
      frame.height * .8 / focus.height,
    );
    final centre = focus.center;
    final height = math.min(
      frame.height / scale,
      2 * math.min(centre.dy, sheet.height - centre.dy),
    );
    final top = centre.dy - height / 2;
    final halfWidth = frame.width / (2 * scale);
    final source = Rect.fromLTRB(
      math.max(0.0, centre.dx - halfWidth),
      top,
      math.min(sheet.width, centre.dx + halfWidth),
      top + height,
    );
    final destination = Rect.fromLTWH(
      frame.center.dx - (centre.dx - source.left) * scale,
      frame.center.dy - height * scale / 2,
      source.width * scale,
      height * scale,
    );
    return (source: source, destination: destination);
  }

  static const _steps = 16;
  static final _ramp = [
    for (var i = 0; i <= _steps; i++)
      Color.fromRGBO(255, 255, 255, Curves.easeInOut.transform(i / _steps)),
  ];
  static final _fadeColors = [..._ramp, ..._ramp.reversed];
  static final _curtainColors = _ramp.reversed.toList();
  static final _curtainStops = [
    for (var i = 0; i <= _steps; i++) .42 + .58 * i / _steps,
  ];

  static ui.Shader _fade(Offset start, Offset end, double depth) =>
      ui.Gradient.linear(start, end, _fadeColors, [
        for (var i = 0; i <= _steps; i++) depth * i / _steps,
        for (var i = _steps; i >= 0; i--) 1 - depth * i / _steps,
      ]);

  void paint(
    Canvas canvas,
    ui.Image image,
    Rect frame, {
    required Size viewport,
    required double subjectWidth,
  }) {
    final view = framing(frame, viewport: viewport, subjectWidth: subjectWidth);
    final strip = view.destination;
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
      555,
    ]);
    canvas.save();
    canvas.clipRect(strip, doAntiAlias: false);
    canvas.saveLayer(strip, Paint());
    canvas.drawImageRect(
      image,
      view.source,
      strip,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.saveLayer(strip, Paint()..blendMode = BlendMode.dstIn);
    canvas.drawImageRect(
      image,
      view.source,
      strip,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ink,
    );
    canvas.drawPaint(
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = _fade(strip.topCenter, strip.bottomCenter, .08),
    );
    if (this == curtain) {
      final center = frame.center.dx;
      final radius = math.min(
        math.min(center, viewport.width - center),
        math.min(center - strip.left, strip.right - center),
      );
      canvas.save();
      canvas.translate(center, strip.center.dy);
      canvas.scale(radius, strip.height / 2);
      canvas.drawPaint(
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            1,
            _curtainColors,
            _curtainStops,
          ),
      );
      canvas.restore();
    } else {
      final backgroundDepth = (32 / strip.height).clamp(.32, .44);
      canvas.drawPaint(
        Paint()
          ..shader = _fade(
            strip.topCenter,
            strip.bottomCenter,
            backgroundDepth,
          ),
      );
    }
    canvas.restore();
    if (strip.left > frame.left + .01 || strip.right < frame.right - .01) {
      canvas.drawPaint(
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = _fade(strip.centerLeft, strip.centerRight, .12),
      );
    }
    canvas.restore();
    canvas.restore();
  }
}
