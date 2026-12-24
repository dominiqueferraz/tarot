import 'dart:ui';

class BoardMetrics {
  BoardMetrics(this.data);

  final Map<String, dynamic> data;
  final decision = Stopwatch();

  void count(String category, String key) {
    final counts = data.putIfAbsent(category, () => <String, dynamic>{}) as Map;
    counts[key] = (counts[key] ?? 0) + 1;
  }

  void frames(List<FrameTiming> timings) {
    final values = data.putIfAbsent('frames', () => <String, dynamic>{}) as Map;
    values['count'] = (values['count'] ?? 0) + timings.length;
    for (final timing in timings) {
      final build = timing.buildDuration.inMicroseconds;
      final raster = timing.rasterDuration.inMicroseconds;
      if (build > (values['maxBuildUs'] ?? 0)) values['maxBuildUs'] = build;
      if (raster > (values['maxRasterUs'] ?? 0)) values['maxRasterUs'] = raster;
      if (build > 16667 || raster > 16667) {
        values['slow'] = (values['slow'] ?? 0) + 1;
      }
      if (build > 50000 || raster > 50000) {
        values['stalls'] = (values['stalls'] ?? 0) + 1;
      }
    }
  }
}
