import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T17: three loading dots that grow and shrink one after another, all from
/// one repeating controller. Dot i uses sin((progress + i / 3) * 2π).
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const count = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final gap = size.width / count;
    final maxRadius = math.min(gap, size.height) / 2 * 0.8;
    for (var i = 0; i < count; i++) {
      final wave = math.sin((progress.value + i / count) * 2 * math.pi);
      // map -1..1 to 30 %..100 % of the max radius
      final radius = maxRadius * (0.65 + 0.35 * wave);
      canvas.drawCircle(Offset(gap * (i + 0.5), size.height / 2), radius, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
