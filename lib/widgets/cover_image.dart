import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class CoverImage extends StatelessWidget {
  final String url; final double size; final double radius;
  const CoverImage({super.key, required this.url, this.size = 100, this.radius = 16});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url, width: size, height: size, fit: BoxFit.cover, memCacheWidth: (size * 2).round(),
        placeholder: (c, u) => Container(width: size, height: size,
          color: const Color(0xFF151B19), child: const Icon(Icons.music_note, color: Colors.white38)),
        errorWidget: (c, u, e) => Container(width: size, height: size,
          color: const Color(0xFF151B19), child: const Icon(Icons.music_note, color: Colors.white38)),
      ),
    );
  }
}