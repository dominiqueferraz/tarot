import 'dart:ui';

import 'package:tarot_squared/fool/chapter_painting.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';

Size expectedPanoramaSize(ChapterPanorama scene, bool landscape) {
  final (nearWidth, wideWidth) = switch (scene) {
    ChapterPanorama.lamplight => (4502, 5490),
    ChapterPanorama.doorway => (4497, 5551),
    ChapterPanorama.curtain => (4644, 5734),
    ChapterPanorama.span => (4487, 5539),
    ChapterPanorama.stair => (4142, 5114),
    ChapterPanorama.pages => (4096, 5057),
    ChapterPanorama.blossom => (4666, 5760),
    ChapterPanorama.steps => (4391, 5420),
    ChapterPanorama.arcade => (4290, 5296),
    ChapterPanorama.scroll => (4276, 5279),
    ChapterPanorama.mountains => (4608, 5689),
    ChapterPanorama.orchard => (4138, 5108),
    ChapterPanorama.roots => (4443, 5485),
    ChapterPanorama.wind => (4232, 5224),
    ChapterPanorama.pear => (4692, 5793),
    ChapterPanorama.lamp => (4443, 5485),
    ChapterPanorama.tree => (4372, 5397),
    ChapterPanorama.pier => (4096, 5057),
    ChapterPanorama.arches => (5212, 6434),
    ChapterPanorama.hoist => (4769, 5887),
    ChapterPanorama.keystones => (4232, 5224),
    ChapterPanorama.crossing => (4613, 5695),
    ChapterPanorama.echo => (4142, 5114),
    ChapterPanorama.note => (4448, 5491),
    ChapterPanorama.chapel => (4831, 5964),
    ChapterPanorama.spiral => (4791, 5915),
    ChapterPanorama.peal => (4467, 5515),
    ChapterPanorama.pool => (4096, 5057),
    ChapterPanorama.landings => (4433, 5473),
    ChapterPanorama.invitation => (4267, 5268),
    ChapterPanorama.current => (4096, 5057),
    ChapterPanorama.dance => (4714, 5820),
    ChapterPanorama.ingots => (4096, 5057),
    ChapterPanorama.stables => (5026, 6205),
    ChapterPanorama.advance => (5348, 6602),
    ChapterPanorama.descent => (4335, 5352),
    ChapterPanorama.harbour => (4831, 5964),
    _ when scene.chapter == ChapterPainting.fool => (4096, 4996),
    _ when scene.chapter == ChapterPainting.magician => (4096, 5057),
    _ when scene.chapter == ChapterPainting.justice => (5252, 6484),
    _ when scene.chapter == ChapterPainting.hermit => (4848, 5985),
    _ when scene.chapter == ChapterPainting.wheel => (4996, 6167),
    _ when scene.chapter == ChapterPainting.strength => (4996, 6167),
    _ => (4096, 4096),
  };
  final width = landscape ? wideWidth : nearWidth;
  return Size(width.toDouble(), (width * 887 / 4096).ceilToDouble());
}
