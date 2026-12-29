import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'chapter_painting.dart';

enum ChapterPanorama {
  willow(
    1,
    Color(0xFFFDE2D8),
    Rect.fromLTRB(1381, 129, 2715, 701),
    Rect.fromLTRB(1447, 208, 2541, 678),
  ),
  lamplight(
    6,
    Color(0xFFFDE5DA),
    Rect.fromLTRB(1426, 89, 2671, 741),
    Rect.fromLTRB(1483, 175, 2505, 710),
  ),
  waves(
    11,
    Color(0xFFFEE3D9),
    Rect.fromLTRB(1396, 107, 2700, 723),
    Rect.fromLTRB(1459, 190, 2529, 696),
  ),
  bridge(
    16,
    Color(0xFFFEE3D9),
    Rect.fromLTRB(1261, 125, 2835, 706),
    Rect.fromLTRB(1348, 204, 2640, 681),
  ),
  reeds(
    21,
    Color(0xFFFDE3D9),
    Rect.fromLTRB(1372, 87, 2725, 744),
    Rect.fromLTRB(1439, 173, 2550, 713),
  ),
  bank(
    24,
    Color(0xFFFEE3D9),
    Rect.fromLTRB(1373, 86, 2723, 745),
    Rect.fromLTRB(1440, 173, 2548, 714),
  ),
  rooftops(
    25,
    Color(0xFFF9E9F8),
    Rect.fromLTRB(1391, 123, 2706, 707),
    Rect.fromLTRB(1461, 206, 2527, 680),
  ),
  doorway(
    30,
    Color(0xFFFAEAF9),
    Rect.fromLTRB(1417, 92, 2679, 738),
    Rect.fromLTRB(1483, 181, 2505, 705),
  ),
  paper(
    35,
    Color(0xFFFAEAF9),
    Rect.fromLTRB(1368, 106, 2729, 725),
    Rect.fromLTRB(1443, 192, 2546, 694),
  ),
  curtain(
    40,
    Color(0xFFFAEAF9),
    Rect.fromLTRB(1497, 92, 2600, 738),
    Rect.fromLTRB(1547, 182, 2441, 705),
  ),
  span(
    45,
    Color(0xFFFAEAF9),
    Rect.fromLTRB(1384, 92, 2712, 738),
    Rect.fromLTRB(1456, 181, 2532, 705),
  ),
  stair(
    50,
    Color(0xFFFAEAF9),
    Rect.fromLTRB(1321, 92, 2775, 738),
    Rect.fromLTRB(1405, 181, 2583, 704),
  ),
  pages(
    51,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1432, 146, 2664, 684),
    Rect.fromLTRB(1495, 225, 2494, 661),
  ),
  blossom(
    56,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1421, 93, 2675, 737),
    Rect.fromLTRB(1486, 182, 2502, 705),
  ),
  steps(
    61,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1383, 93, 2713, 737),
    Rect.fromLTRB(1455, 182, 2533, 705),
  ),
  arcade(
    66,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1323, 93, 2774, 738),
    Rect.fromLTRB(1406, 181, 2582, 704),
  ),
  scroll(
    71,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1362, 92, 2735, 737),
    Rect.fromLTRB(1438, 182, 2550, 704),
  ),
  mountains(
    75,
    Color(0xFFDAF2EE),
    Rect.fromLTRB(1357, 93, 2739, 737),
    Rect.fromLTRB(1434, 181, 2554, 704),
  ),
  orchard(
    76,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1436, 93, 2659, 737),
    Rect.fromLTRB(1499, 182, 2489, 704),
  ),
  roots(
    81,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1417, 92, 2680, 737),
    Rect.fromLTRB(1482, 182, 2506, 704),
  ),
  wind(
    86,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1340, 93, 2757, 738),
    Rect.fromLTRB(1421, 182, 2568, 704),
  ),
  pear(
    91,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1516, 93, 2580, 738),
    Rect.fromLTRB(1563, 182, 2425, 704),
  ),
  lamp(
    96,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1309, 93, 2787, 737),
    Rect.fromLTRB(1395, 182, 2593, 704),
  ),
  tree(
    100,
    Color(0xFFFBFAF8),
    Rect.fromLTRB(1330, 92, 2766, 737),
    Rect.fromLTRB(1412, 182, 2575, 705),
  ),
  pier(
    101,
    Color(0xFFEEF2F6),
    Rect.fromLTRB(1429, 125, 2668, 705),
    Rect.fromLTRB(1492, 208, 2496, 679),
  ),
  arches(
    106,
    Color(0xFFEEF2F6),
    Rect.fromLTRB(1365, 106, 2732, 706),
    Rect.fromLTRB(1440, 193, 2547, 679),
  ),
  hoist(
    111,
    Color(0xFFEEF2F6),
    Rect.fromLTRB(1429, 93, 2667, 737),
    Rect.fromLTRB(1492, 182, 2495, 704),
  ),
  keystones(
    116,
    Color(0xFFEEF2F6),
    Rect.fromLTRB(1336, 93, 2759, 738),
    Rect.fromLTRB(1418, 182, 2571, 704),
  ),
  crossing(
    120,
    Color(0xFFEEF2F6),
    Rect.fromLTRB(1307, 84, 2788, 745),
    Rect.fromLTRB(1394, 176, 2594, 711),
  ),
  echo(
    121,
    Color(0xFFFDDFE2),
    Rect.fromLTRB(1429, 99, 2668, 731),
    Rect.fromLTRB(1492, 186, 2496, 698),
  ),
  note(
    126,
    Color(0xFFFDDFE2),
    Rect.fromLTRB(1407, 99, 2688, 731),
    Rect.fromLTRB(1475, 186, 2513, 698),
  ),
  chapel(
    131,
    Color(0xFFFDDFE2),
    Rect.fromLTRB(1506, 99, 2589, 731),
    Rect.fromLTRB(1555, 186, 2433, 698),
  ),
  spiral(
    136,
    Color(0xFFFDDFE2),
    Rect.fromLTRB(1380, 99, 2716, 731),
    Rect.fromLTRB(1453, 186, 2535, 698),
  ),
  peal(
    140,
    Color(0xFFFDDFE2),
    Rect.fromLTRB(1409, 100, 2688, 731),
    Rect.fromLTRB(1476, 186, 2513, 698),
  ),
  pool(
    141,
    Color(0xFFFDE6E0),
    Rect.fromLTRB(1425, 104, 2671, 727),
    Rect.fromLTRB(1489, 189, 2499, 695),
  ),
  landings(
    146,
    Color(0xFFFDE6E0),
    Rect.fromLTRB(1328, 100, 2768, 730),
    Rect.fromLTRB(1410, 187, 2577, 697),
  ),
  invitation(
    151,
    Color(0xFFFDE6E0),
    Rect.fromLTRB(1433, 99, 2662, 731),
    Rect.fromLTRB(1496, 186, 2492, 698),
  ),
  current(
    156,
    Color(0xFFFDE6E0),
    Rect.fromLTRB(1339, 101, 2758, 729),
    Rect.fromLTRB(1419, 187, 2569, 697),
  ),
  dance(
    160,
    Color(0xFFFDE6E0),
    Rect.fromLTRB(1499, 99, 2597, 731),
    Rect.fromLTRB(1549, 186, 2438, 698),
  ),
  ingots(
    161,
    Color(0xFFE4F0F7),
    Rect.fromLTRB(1492, 111, 2604, 719),
    Rect.fromLTRB(1544, 196, 2444, 688),
  ),
  stables(
    166,
    Color(0xFFE4F0F7),
    Rect.fromLTRB(1579, 104, 2517, 726),
    Rect.fromLTRB(1614, 190, 2374, 694),
  ),
  advance(
    171,
    Color(0xFFE4F0F7),
    Rect.fromLTRB(1641, 99, 2455, 731),
    Rect.fromLTRB(1665, 186, 2323, 698),
  ),
  descent(
    176,
    Color(0xFFE4F0F7),
    Rect.fromLTRB(1458, 101, 2638, 729),
    Rect.fromLTRB(1516, 188, 2472, 696),
  ),
  harbour(
    180,
    Color(0xFFE4F0F7),
    Rect.fromLTRB(1490, 100, 2606, 730),
    Rect.fromLTRB(1542, 187, 2446, 697),
  ),
  tollBridge(
    181,
    Color(0xFFFDEAD5),
    Rect.fromLTRB(1453, 120, 2643, 758),
    Rect.fromLTRB(1512, 184, 2476, 700),
  ),
  assayOffice(
    186,
    Color(0xFFFDEAD5),
    Rect.fromLTRB(1453, 114, 2643, 752),
    Rect.fromLTRB(1512, 184, 2476, 700),
  ),
  royalMint(
    191,
    Color(0xFFFDEAD5),
    Rect.fromLTRB(1453, 132, 2643, 770),
    Rect.fromLTRB(1512, 184, 2476, 700),
  ),
  tribunal(
    196,
    Color(0xFFFDEAD5),
    Rect.fromLTRB(1453, 108, 2643, 746),
    Rect.fromLTRB(1512, 184, 2476, 700),
  ),
  seal(
    200,
    Color(0xFFFDEAD5),
    Rect.fromLTRB(1453, 100, 2643, 738),
    Rect.fromLTRB(1512, 184, 2476, 700),
  ),
  quay(
    201,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1503, 121, 2592, 709),
    Rect.fromLTRB(1552, 204, 2435, 681),
  ),
  cliff(
    206,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1542, 101, 2555, 729),
    Rect.fromLTRB(1584, 188, 2405, 698),
  ),
  cottage(
    211,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1517, 107, 2578, 723),
    Rect.fromLTRB(1564, 193, 2424, 692),
  ),
  staircase(
    216,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1467, 87, 2628, 744),
    Rect.fromLTRB(1524, 177, 2464, 709),
  ),
  beacon(
    220,
    Color(0xFFE0F4F4),
    Rect.fromLTRB(1483, 109, 2613, 720),
    Rect.fromLTRB(1537, 195, 2452, 691),
  ),
  sunrise(
    221,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1531, 103, 2565, 728),
    Rect.fromLTRB(1575, 190, 2413, 696),
  ),
  workshop(
    226,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1586, 91, 2510, 740),
    Rect.fromLTRB(1620, 180, 2369, 706),
  ),
  clockwork(
    231,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1632, 95, 2464, 736),
    Rect.fromLTRB(1657, 183, 2331, 703),
  ),
  dial(
    236,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1559, 86, 2537, 744),
    Rect.fromLTRB(1598, 173, 2390, 713),
  ),
  hour(
    240,
    Color(0xFFFFE3C7),
    Rect.fromLTRB(1574, 92, 2522, 738),
    Rect.fromLTRB(1610, 181, 2378, 704),
  ),
  caravan(
    241,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1547, 128, 2549, 703),
    Rect.fromLTRB(1588, 210, 2400, 676),
  ),
  thornwood(
    246,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1381, 115, 2716, 716),
    Rect.fromLTRB(1454, 200, 2535, 686),
  ),
  sanctuary(
    251,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1541, 121, 2555, 710),
    Rect.fromLTRB(1583, 204, 2404, 681),
  ),
  gatehouse(
    256,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1501, 107, 2594, 723),
    Rect.fromLTRB(1551, 193, 2437, 692),
  ),
  valley(
    260,
    Color(0xFFFCEAE6),
    Rect.fromLTRB(1558, 90, 2538, 739),
    Rect.fromLTRB(1597, 180, 2391, 706),
  );

  const ChapterPanorama(this.start, this.paperColor, this.near, this.wide);

  final int start;
  final Color paperColor;
  final Rect near, wide;

  static const sheet = Size(4096, 887);
  static const sampling = FilterQuality.high;

  static Rect textureSource(Rect source, Size texture) {
    if (texture == sheet) return source;
    final scale = math.min(
      texture.width / sheet.width,
      texture.height / sheet.height,
    );
    final offset = source.center - sheet.center(Offset.zero);
    return Rect.fromCenter(
      center: texture.center(Offset.zero) + offset * scale,
      width: source.width * scale,
      height: source.height * scale,
    );
  }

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
    final source = textureSource(
      view.source,
      Size(image.width.toDouble(), image.height.toDouble()),
    );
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
      source,
      strip,
      Paint()..filterQuality = sampling,
    );
    canvas.saveLayer(strip, Paint()..blendMode = BlendMode.dstIn);
    canvas.drawImageRect(
      image,
      source,
      strip,
      Paint()
        ..filterQuality = sampling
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
