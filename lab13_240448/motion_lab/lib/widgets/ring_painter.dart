import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16: a grey full circle with a teal arc from 12 o'clock.
/// [sweep] goes from 0 (empty) to 1 (full circle).
class RingPainter extends CustomPainter {
  RingPainter(
    this.sweep, {
    this.color = Colors.teal,
    this.trackColor = const Color(0xFFE0E0E0),
    this.strokeWidth = 14,
  });

  final double sweep;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      rect,
      -math.pi / 2, // start at the top
      2 * math.pi * sweep.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
