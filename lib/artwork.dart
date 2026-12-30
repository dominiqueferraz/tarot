import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class AppAssets {
  static const paper = 'assets/paper-grain.png';
  static String board(Enum piece) => 'assets/art/board-${piece.name}.webp';
}

Widget boardIcon(Enum piece) => Image.asset(
  AppAssets.board(piece),
  fit: BoxFit.contain,
  excludeFromSemantics: true,
);

enum Art {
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
    anchor: Offset(55, 974),
    soles: [
      (Offset(.092, .974), .1),
      (Offset(.197, .967), .04),
      (Offset(.715, .967), .06),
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
  foalTeam('foal-team', Size(1024, 512)),
  foals('foals', Size.square(1024)),
  magpie('magpie', Size(1536, 1024)),
  moth('moth', Size.square(1024)),
  squirrel('squirrel', Size.square(1024)),
  stone('board-stone', Size.square(224)),
  ink('board-ink', Size.square(224)),
  lion('lion', Size.square(1024)),
  walkingStrength(
    'strength-walking',
    Size(667, 1000),
    anchor: Offset(80, 952),
    soles: [(Offset(.120, .952), .2), (Offset(.731, .950), .073)],
  ),
  walkingWheel(
    'wheel-walking',
    Size(667, 1000),
    anchor: Offset(133, 947),
    soles: [(Offset(.2, .947), .19), (Offset(.768, .932), .065)],
  ),
  walkingHermit(
    'hermit-walking',
    Size(778, 1000),
    anchor: Offset(112, 969),
    soles: [(Offset(.144, .969), .12), (Offset(.632, .97), .07)],
  ),
  walkingJustice(
    'justice-walking',
    Size(600, 1000),
    anchor: Offset(80, 918),
    soles: [(Offset(.133, .918), .2), (Offset(.666, .908), .08)],
  ),
  walkingChariot(
    'chariot-walking',
    Size(600, 1000),
    anchor: Offset(154, 975),
    soles: [(Offset(.257, .975), .2), (Offset(.72, .96), .1)],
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
  hand('hand', Size(29, 59), anchor: Offset(17, 2)),
  ruinedWall('ruined-wall', Size(109, 101)),
  mercury('board-mercury', Size.square(224)),
  connectedIron('connected-iron', Size.square(1792)),
  connectedVine('connected-vine', Size(896, 1792)),
  companionMotion('companion-motion', Size.square(1254), extension: 'png'),
  companions('companions', Size.square(1254), extension: 'png');

  const Art(
    this.file,
    this.rasterSize, {
    this.anchor,
    this.extension = 'webp',
    this.soles = const [],
  });

  final String file, extension;
  final Size rasterSize;
  final Offset? anchor;

  final List<(Offset, double)> soles;

  Offset get pivot => anchor ?? rasterSize.center(Offset.zero);
  String get path => 'assets/art/$file.$extension';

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
      Art.walkingMagician => const Color(0xFF5C606F),
      Art.walkingPopess => const Color(0xFF50494E),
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
      Art.values.where((art) => art.soles.isEmpty).map((art) async {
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
