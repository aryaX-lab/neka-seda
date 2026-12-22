import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';

/// Liquid Glass: blur + saturation + tint (فرمول iOS 26)
class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final Color tint;
  final EdgeInsets padding;
  const Glass({
    super.key,
    required this.child,
    this.radius = 26,
    this.blur = 20,
    this.tint = const Color(0xFF047857),
    this.padding = const EdgeInsets.all(14),
  });

  static ImageFilter _filter(double blur) {
    // افزایش saturation روی backdrop
    const s = 1.35;
    final inv = 1 - s;
    final r = 0.2126 * inv, g = 0.7152 * inv, b = 0.0722 * inv;
    final sat = <double>[
      r + s, g, b, 0, 0,
      r, g + s, b, 0, 0,
      r, g, b + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
    return ImageFilter.compose(
      outer: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      inner: ImageFilter.matrix(Float64List.fromList(sat)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: _filter(blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .14),
                tint.withValues(alpha: .22),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: .18), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}