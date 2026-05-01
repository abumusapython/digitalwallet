import 'dart:ui';
import 'package:flutter/material.dart';

class BlobBackground extends StatelessWidget {
  final AnimationController controller;
  final bool isDark;

  const BlobBackground({
    super.key,
    required this.controller,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;

        return Stack(
          children: [
            _Blob(
              x: lerpDouble(-0.15, 0.22, t)!,
              y: lerpDouble(-0.10, 0.16, 1 - t)!,
              size: 380,
              color: cs.primary.withValues(alpha: isDark ? 0.22 : 0.16),
            ),
            _Blob(
              x: lerpDouble(0.75, 0.58, t)!,
              y: lerpDouble(0.08, 0.18, t)!,
              size: 320,
              color: cs.tertiary.withValues(alpha: isDark ? 0.16 : 0.12),
            ),
            _Blob(
              x: lerpDouble(0.35, 0.52, t)!,
              y: lerpDouble(0.82, 0.70, 1 - t)!,
              size: 460,
              color: cs.secondary.withValues(alpha: isDark ? 0.14 : 0.10),
            ),
          ],
        );
      },
    );
  }
}

class _Blob extends StatelessWidget {
  final double x;
  final double y;
  final double size;
  final Color color;

  const _Blob({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final h = MediaQuery.sizeOf(context).height;

    return Positioned(
      left: w * x - size * 0.5,
      top: h * y - size * 0.5,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, Colors.transparent],
              stops: const [0, 0.78],
            ),
          ),
        ),
      ),
    );
  }
}
