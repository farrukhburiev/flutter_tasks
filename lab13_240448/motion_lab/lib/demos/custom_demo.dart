import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  // One repeating controller drives both the wave and the loading dots.
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  double _ringTarget = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Column(
          children: [
            const SizedBox(height: 24),
            // T16: progress ring animated with a TweenAnimationBuilder.
            GestureDetector(
              onTap: () => setState(
                () => _ringTarget = _ringTarget == 0.75 ? 0.25 : 0.75,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _ringTarget),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => SizedBox.square(
                  dimension: 160,
                  child: CustomPaint(
                    painter: RingPainter(value),
                    child: Center(
                      child: Text(
                        '${(value * 100).round()} %',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Tap the ring to change its target'),
            const SizedBox(height: 24),
            // T17: loading dots.
            CustomPaint(
              size: const Size(96, 32),
              painter: DotsPainter(_controller, Colors.teal),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      );
}
