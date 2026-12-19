// lib/services/palette.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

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
    final step = math.max(1, total ~/ 4000);
    final buckets = <int, int>{};
    for (var i = 0; i < total; i += step) {
      final o = i * 4;
      final r = bytes[o], g = bytes[o + 1], b = bytes[o + 2], a = bytes[o + 3];
      if (a < 200) continue;
      final mx = math.max(r, math.max(g, b));
      final mn = math.min(r, math.min(g, b));
      if (mx < 42 || mn > 226) continue;
      final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
      buckets[key] = (buckets[key] ?? 0) + 1;
    }
    if (buckets.isEmpty) return null;
    final best = buckets.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    return Color.fromARGB(255, ((best >> 8) & 0xF) * 17, ((best >> 4) & 0xF) * 17, (best & 0xF) * 17);
  } catch (_) {
    return null;
  }
}