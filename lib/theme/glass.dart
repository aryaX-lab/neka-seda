import 'dart:ui';
import 'package:flutter/material.dart';

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final Color tint;
  final EdgeInsets padding;
  const Glass({
    super.key,
    required this.child,
    this.radius = 24,
    this.blur = 24,
    this.tint = const Color(0x330E6B5C),
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .14),
                tint.withValues(alpha: .25),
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