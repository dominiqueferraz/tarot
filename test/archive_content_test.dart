import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/chapter_panorama.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final readme = File('README.md').readAsStringSync();

  test('local README links resolve', () {
    for (final link in RegExp(r'\]\(([^)]+)\)').allMatches(readme)) {
      final uri = Uri.parse(link[1]!);
      if (uri.hasScheme || uri.path.isEmpty) continue;
      final path = Uri.decodeComponent(uri.path);
      expect(
        FileSystemEntity.typeSync(path),
        isNot(FileSystemEntityType.notFound),
        reason: path,
      );
    }
  });

  test('the bundle contains only the playable catalog', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      manifest.listAssets().where((path) => path.startsWith('assets/puzzles/')),
      [PuzzleCatalog.assetPath],
    );
    expect(
      () => PuzzleCatalog.parse('{"version":2,"puzzles":[]}'),
      throwsFormatException,
    );
  });

  test('README and paintings cover the playable campaign', () async {
    final catalog = PuzzleCatalog.parse(
      await rootBundle.loadString('assets/puzzles/elements.json'),
    );
    expect(
      readme,
      contains('through ${catalog.puzzles.length} playable levels'),
    );
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    expect(
      assets.where((path) => path.startsWith('assets/art/chapters/')),
      isEmpty,
    );
    for (final puzzle in catalog.puzzles) {
      final level = int.parse(puzzle.id);
      final scene = ChapterPanorama.forLevel(level);
      expect(File(scene.chapter.asset(level)).existsSync(), isTrue);
      for (final path in [scene.assetFor(false), scene.assetFor(true)]) {
        expect(assets.contains(path), isTrue, reason: path);
      }
    }
  });
}
