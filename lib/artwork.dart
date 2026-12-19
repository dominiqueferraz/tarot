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
  engravedFoolCard(
    '00-the-fool',
    Size(384, 576),
    anchor: Offset.zero,
    folder: 'decks/engraved/illustrations',
  ),
  fool(
    'fool',
    Size(66 * 761 / 1307, 66),
    anchor: Offset(33 * 761 / 1307, 65),
    soles: [(Offset(.25, .990), .12), (Offset(.76, .996), .32)],
  ),
  archivist(
    'archivist',
    Size(66 * 385 / 820, 66),
    soles: [(Offset(.35, .996), .15), (Offset(.61, .990), .26)],
  ),
  pope(
    'pope',
    Size(66 * 388 / 820, 66),
    soles: [(Offset(.36, .993), .16), (Offset(.60, .984), .26)],
  ),
  emperor(
    'emperor',
    Size(66 * 449 / 820, 66),
    soles: [(Offset(.28, .998), .16), (Offset(.69, .991), .28)],
  ),
  empress(
    'empress',
    Size(66 * 367 / 820, 66),
    soles: [(Offset(.33, .997), .19), (Offset(.66, .984), .33)],
  ),
  magician(
    'magician',
    Size(66 * 412 / 820, 66),
    soles: [(Offset(.33, .996), .16), (Offset(.72, .975), .24)],
  ),
  walkingFool(
    'fool-walking',
    Size(972, 1619),
    anchor: Offset(793, 1551),
    soles: [(Offset(.22, .955), .09), (Offset(.81, .957), .21)],
  ),
  walkingMagician(
    'magician-walking',
    Size(600, 1000),
    anchor: Offset(67, 961),
    soles: [
      (Offset(.11, .961), .09),
      (Offset(.21, .958), .024),
      (Offset(.65, .956), .07),
    ],
  ),
  walkingPopess(
    'archivist-walking',
    Size(600, 1000),
    anchor: Offset(94, 956),
    soles: [(Offset(.157, .956), .17), (Offset(.696, .956), .08)],
  ),
  walkingEmpress(
    'empress-walking',
    Size(600, 1000),
    anchor: Offset(64, 975),
    soles: [
      (Offset(.106, .975), .11),
      (Offset(.215, .973), .035),
      (Offset(.74, .97), .095),
    ],
  ),
  walkingEmperor(
    'emperor-walking',
    Size(600, 1000),
    anchor: Offset(102, 967),
    soles: [(Offset(.17, .967), .23), (Offset(.78, .965), .085)],
  ),
  walkingPope(
    'pope-walking',
    Size(600, 1000),
    anchor: Offset(79, 971),
    soles: [(Offset(.132, .971), .175), (Offset(.72, .971), .086)],
  ),
  walkingLovers(
    'lovers-walking',
    Size(1358, 1159),
    anchor: Offset(96, 1134),
    soles: [
      (Offset(.071, .978), .10),
      (Offset(.332, .971), .045),
      (Offset(.472, .978), .095),
      (Offset(.707, .972), .045),
      (Offset(.879, .978), .078),
    ],
  ),
  wand('wand', Size(42.25, 48)),
  cup('cup', Size(38.88, 46.8)),
  sword('sword', Size(47.13, 48)),
  coin('coin', Size.square(43)),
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

  const Art(
    this.file,
    this.rasterSize, {
    this.anchor,
    this.folder = 'art',
    this.soles = const [],
  });

  final String file, folder;
  final Size rasterSize;
  final Offset? anchor;

  final List<(Offset, double)> soles;

  Offset get pivot => anchor ?? rasterSize.center(Offset.zero);
  String get path => 'assets/$folder/$file.webp';

  void paintFooting(Canvas canvas, Rect bounds) {
    final contacts = soles.isEmpty
        ? [
            (
              Offset(pivot.dx / rasterSize.width, pivot.dy / rasterSize.height),
              .20,
            ),
          ]
        : soles;
    final ink = switch (this) {
      Art.magician || Art.walkingMagician => const Color(0xFF5C606F),
      Art.archivist || Art.walkingPopess => const Color(0xFF50494E),
      _ => const Color(0xFF59432F),
    };
    final wash = Paint()
      ..color = ink.withValues(alpha: .32)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, bounds.height * .013);
    final contact = Paint()
      ..color = ink.withValues(alpha: .59)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, bounds.height * .0035);

    for (final (sole, width) in contacts) {
      final center =
          bounds.topLeft +
          Offset(sole.dx * bounds.width, sole.dy * bounds.height);
      canvas.drawOval(
        Rect.fromCenter(
          center: center.translate(bounds.height * .016, 0),
          width: width * bounds.width + bounds.height * .10,
          height: bounds.height * .036,
        ),
        wash,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: width * bounds.width,
          height: bounds.height * .012,
        ),
        contact,
      );
    }
  }
}

class PathFootingPainter extends CustomPainter {
  const PathFootingPainter(this.art);

  final Art art;

  @override
  void paint(Canvas canvas, Size size) =>
      art.paintFooting(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(PathFootingPainter oldDelegate) => oldDelegate.art != art;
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
