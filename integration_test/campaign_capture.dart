import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> captureCampaignBoard(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('campaign-replay-surface')),
  );
  final image = await boundary.toImage(pixelRatio: 2);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('${Directory.systemTemp.path}/$name.png')
        .writeAsBytes(data!.buffer.asUint8List());
  } finally {
    image.dispose();
  }
}

Future<void> captureChapterScene(
  WidgetTester tester,
  String chapter,
  String name,
) async {
  if (RegExp(r'^(scenic|minimal)-[0-9]{3}(-preview)?$').hasMatch(name)) {
    await captureCampaignBoard(tester, '$chapter-$name');
  }
}
