import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppAssets {
  static const paper = 'assets/paper-grain.png';
  static const foolBoard = 'assets/art/fool-board.svg';
  static const foolCard = 'assets/art/fool-card-face.svg';
}

enum Art {
  ridge('ridge'),
  quaySky('quay-sky'),
  quayPier('quay-pier'),
  mill('mill'),
  foolJourney('fool-journey'),
  scenicFoolCard(
    '00-the-fool',
    Offset.zero,
    Size(384, 576),
    'decks/scenic-marseille/illustrations',
  ),
  minimalFoolCard(
    '00-the-fool',
    Offset.zero,
    Size(384, 576),
    'decks/illustrated-marseille/illustrations',
  ),
  fool('fool', Offset(24, 65), Size(66 * 574 / 800, 66)),
  trailSign('trail-sign-world', Offset(19, 60), Size(38, 61)),
  mooredBoat('moored-boat', Offset(8, 12)),
  riverSkiff('river-skiff', Offset(0, 20), Size(132, 24)),
  millWheel('mill-wheel', Offset(33, 33), Size(66, 66)),
  breadCanopy('bread-canopy', Offset.zero, Size(216, 38)),
  wand('wand', Offset(30, 30)),
  cup('cup', Offset(30, 30)),
  oilDrop('oil-drop', Offset(14, 16)),
  waterDrop('water-drop', Offset(14, 16)),
  sword('sword', Offset(30, 30)),
  coin('coin', Offset(30, 30)),
  hand('hand', Offset(21, 6)),
  marker('marker', Offset(26, 26)),
  ruinedWall('ruined-wall', Offset(68, 68)),
  lantern('lantern', Offset(24, 33));

  const Art(
    this.file, [
    this.pivot = Offset.zero,
    this.rasterSize,
    this.folder = 'art',
  ]);
  final String file;
  final Offset pivot;

  final Size? rasterSize;
  final String folder;

  String get path =>
      'assets/$folder/$file.${rasterSize == null ? 'svg' : 'webp'}';
}

class Artwork {
  Artwork._(
    this._pictures,
    this._images,
    this._minimalistPictures, {
    this.isMinimalist = false,
    this._foolScale = 1,
  });

  final bool isMinimalist;
  final double _foolScale;
  final Map<Art, PictureInfo> _minimalistPictures;
  late final Artwork minimalist = Artwork._(
    _pictures,
    _images,
    _minimalistPictures,
    isMinimalist: true,
    foolScale: _foolScale,
  );

  final Map<Art, PictureInfo> _pictures;
  final Map<Art, ui.Image> _images;
  static Future<Artwork>? _loading;

  Artwork withFoolScale(double scale) => scale == _foolScale
      ? this
      : Artwork._(
          _pictures,
          _images,
          _minimalistPictures,
          isMinimalist: isMinimalist,
          foolScale: scale,
        );

  static Future<Artwork> load() => _loading ??= _load();

  static Future<Artwork> _load() async {
    final pictures = <Art, PictureInfo>{};
    final images = <Art, ui.Image>{};
    await Future.wait(
      Art.values.map((art) async {
        if (art.rasterSize == null) {
          pictures[art] = await vg.loadPicture(SvgAssetLoader(art.path), null);
        } else {
          final data = await rootBundle.load(art.path);
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
          try {
            images[art] = (await codec.getNextFrame()).image;
          } finally {
            codec.dispose();
          }
        }
      }),
    );
    const originals = {
      Art.coin,
      Art.cup,
      Art.lantern,
      Art.marker,
      Art.mill,
      Art.mooredBoat,
      Art.quayPier,
      Art.sword,
      Art.wand,
      Art.fool,
    };
    final minimalistPictures = <Art, PictureInfo>{};
    await Future.wait(
      originals.map((art) async {
        final path = art == Art.fool
            ? 'assets/art/fool.svg'
            : 'assets/minimalist/${art.file}.svg';
        minimalistPictures[art] = await vg.loadPicture(
          SvgAssetLoader(path),
          null,
        );
      }),
    );
    return Artwork._(pictures, images, minimalistPictures);
  }

  void paint(
    Canvas canvas,
    Art art, {
    Offset origin = Offset.zero,
    double scale = 1,
    double opacity = 1,
    ColorFilter? colorFilter,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(art == Art.fool ? scale * _foolScale : scale);
    final pivot = isMinimalist && art == Art.fool
        ? const Offset(32, 56)
        : art.pivot;
    canvas.translate(-pivot.dx, -pivot.dy);
    final original = isMinimalist ? _minimalistPictures[art] : null;
    final image = original == null ? _images[art] : null;
    final tint = Paint()
      ..color = Color.from(alpha: opacity, red: 1, green: 1, blue: 1)
      ..colorFilter = colorFilter;
    if (image == null) {
      final asset = original ?? _pictures[art]!;
      final needsLayer = opacity < 1 || colorFilter != null;
      if (needsLayer) canvas.saveLayer(Offset.zero & asset.size, tint);
      canvas.drawPicture(asset.picture);
      if (needsLayer) canvas.restore();
    } else {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Offset.zero & art.rasterSize!,
        tint..filterQuality = FilterQuality.medium,
      );
    }
    canvas.restore();
  }
}
