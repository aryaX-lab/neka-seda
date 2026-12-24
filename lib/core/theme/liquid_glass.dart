import 'package:flutter/material.dart';

class Glass extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final Color tint;
  final EdgeInsets padding;
  final double borderOpacity;
  const Glass({super.key, required this.child, this.radius = 26, this.blur = 20, this.tint = const Color(0xFF047857), this.padding = const EdgeInsets.all(14), this.borderOpacity = 0.18});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            tint.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.08),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: borderOpacity), width: 1.2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8)),
          BoxShadow(color: tint.withValues(alpha: 0.15), blurRadius: 30, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color color;
  final EdgeInsets padding;
  const GlassCard({super.key, required this.child, this.radius = 24, this.color = const Color(0xFF1E293B), this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: color.withValues(alpha: 0.6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}