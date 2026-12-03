import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class AppAssets {
  static const paper = 'assets/paper-grain.png';
  static const foolBoard = 'assets/art/fool-cap.webp';

  static String salt(int hits) => switch (hits) {
    1 => 'assets/art/fresh-salt.webp',
    2 => 'assets/art/salt-partial.webp',
    3 => 'assets/art/salt-crystal.webp',
    _ => throw RangeError.range(hits, 1, 3, 'hits'),
  };
}

enum Art {
  scenicFoolCard(
    '00-the-fool',
    Size(384, 576),
    anchor: Offset.zero,
    folder: 'decks/scenic-marseille/illustrations',
  ),
  minimalFoolCard(
    '00-the-fool',
    Size(384, 576),
    anchor: Offset.zero,
    folder: 'decks/illustrated-marseille/illustrations',
  ),
  fool('fool', Size(66 * 766 / 1307, 66), anchor: Offset(33 * 766 / 1307, 65)),
  magician('magician', Size(44, 66)),
  walkingMagician('magician-walking', Size(528, 820), anchor: Offset(54, 813)),
  wand('wand', Size(44.35, 50)),
  cup('cup', Size(38.73, 50)),
  sword('sword', Size(46.13, 50)),
  coin('coin', Size(43.52, 45)),
  oilDrop('oil-drop', Size(19, 32)),
  waterDrop('water-drop', Size(20, 32)),
  hand('hand', Size(29, 59), anchor: Offset(17, 2)),
  marker('marker', Size(50, 52)),
  ruinedWall('ruined-wall', Size(109, 101)),
  lantern('lantern', Size(36, 58)),
  skiff('river-skiff', Size(66, 38)),
  bell('bell', Size(42, 48)),
  barrel('barrel', Size(46, 45)),
  basin('basin', Size(66, 43)),
  inlet('inlet', Size(50, 39)),
  cordPosts('cord-posts', Size(50, 39)),
  pan('pan', Size(51, 45)),
  gridInk('board-grid-ink', Size(717, 869)),
  water('river-water', Size.square(100));

  const Art(this.file, this.rasterSize, {this.anchor, this.folder = 'art'});

  final String file, folder;
  final Size rasterSize;
  final Offset? anchor;

  Offset get pivot => anchor ?? rasterSize.center(Offset.zero);
  String get path => 'assets/$folder/$file.webp';
}

class FoolFootingPainter extends CustomPainter {
  const FoolFootingPainter({this.character = Art.fool});

  final Art character;

  @override
  void paint(Canvas canvas, Size size) {
    const umber = Color(0xFF534333);
    void shadow(
      double x,
      double y,
      double width,
      double height,
      double opacity,
      double blur,
    ) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x * size.width, y * size.height),
          width: width * size.width,
          height: height * size.height,
        ),
        Paint()
          ..color = umber.withValues(alpha: opacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * size.height),
      );
    }

    if (character == Art.walkingMagician) {
      final boot = character.pivot;
      final x = boot.dx / character.rasterSize.width;
      final y = boot.dy / character.rasterSize.height;
      shadow(x + .16, y - .003, .55, .025, .18, .010);
      shadow(x, y, .19, .012, .56, .0027);
      return;
    }
    if (character == Art.magician) {
      shadow(.47, .980, .51, .028, .20, .011);
      shadow(.34, .984, .11, .012, .57, .0027);
      shadow(.66, .953, .13, .010, .34, .0027);
      return;
    }
    shadow(.58, .993, .75, .028, .20, .011);
    shadow(.75, .996, .26, .012, .57, .0027);
    shadow(.29, .988, .07, .008, .34, .0027);
  }

  @override
  bool shouldRepaint(FoolFootingPainter oldDelegate) =>
      oldDelegate.character != character;
}

class Artwork {
  Artwork._(this._images);

  final Map<Art, ui.Image> _images;
  static Future<Artwork>? _loading;
  static Future<Artwork> load() => _loading ??= _load();

  static Future<Artwork> _load() async {
    final images = <Art, ui.Image>{};
    await Future.wait(
      Art.values.map((art) async {
        final data = await rootBundle.load(art.path);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        try {
          images[art] = (await codec.getNextFrame()).image;
        } finally {
          codec.dispose();
        }
      }),
    );
    return Artwork._(images);
  }

  ui.Image image(Art art) => _images[art]!;

  void paint(
    Canvas canvas,
    Art art, {
    Offset origin = Offset.zero,
    double scale = 1,
    double opacity = 1,
    ColorFilter? colorFilter,
  }) {
    final sprite = image(art);
    final pixels = Size(sprite.width.toDouble(), sprite.height.toDouble());
    final size = applyBoxFit(
      BoxFit.contain,
      pixels,
      art.rasterSize,
    ).destination;
    final frame = (origin - art.pivot * scale) & (art.rasterSize * scale);
    canvas.drawImageRect(
      sprite,
      Offset.zero & pixels,
      Alignment.center.inscribe(size * scale, frame),
      Paint()
        ..color = Color.from(alpha: opacity, red: 1, green: 1, blue: 1)
        ..colorFilter = colorFilter
        ..filterQuality = FilterQuality.medium,
    );
  }
}
