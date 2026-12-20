import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

Future<Color?> dominantColor(String url) async {
  try {
    final provider = NetworkImage(url);
    final stream = provider.resolve(const ImageConfiguration());
    final completer = Completer<ui.Image>();
    late ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      if (!completer.isCompleted) completer.complete(info.image);
      stream.removeListener(listener);
    }, onError: (e, s) {
      if (!completer.isCompleted) completer.completeError(e);
      stream.removeListener(listener);
    });
    stream.addListener(listener);
    final image = await completer.future.timeout(const Duration(seconds: 6));
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;

    final bytes = data.buffer.asUint8List();
    final total = image.width * image.height;
    final step = (total / 4000).ceil();
    final pixels = <int>[];

    for (var i = 0; i < total; i += step) {
      final o = i * 4;
      final r = bytes[o], g = bytes[o + 1], b = bytes[o + 2], a = bytes[o + 3];
      if (a < 200) continue;
      // تبدیل به ARGB int
      pixels.add((0xFF << 24) | (r << 16) | (g << 8) | b);
    }

    if (pixels.isEmpty) return null;

    // Score.score یک Map<int,int> می‌گیرد (color → population)
    final population = <int, int>{};
    for (final p in pixels) {
      population[p] = (population[p] ?? 0) + 1;
    }

    final result = Score.score(population, desired: 128);
    if (result.isEmpty) return null;

    return Color(result.first);
  } catch (_) {
    return null;
  }
}