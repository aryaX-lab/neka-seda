import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
Future<Color?> dominantColor(String url) async {
  try {
    final r = await Dio().get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
    final codec = await ui.instantiateImageCodec(Uint8List.fromList(r.data!), targetWidth: 24, targetHeight: 24);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;
    int rr = 0, gg = 0, bb = 0, n = 0;
    for (var i = 0; i < data.lengthInBytes; i += 4) { rr += data.getUint8(i); gg += data.getUint8(i + 1); bb += data.getUint8(i + 2); n++; }
    if (n == 0) return null;
    return Color.fromARGB(255, (rr / n).round(), (gg / n).round(), (bb / n).round());
  } catch (e) { return null; }
}