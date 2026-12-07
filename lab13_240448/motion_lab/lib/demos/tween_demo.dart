import 'dart:math' as math;

import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  static const curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _target),
          duration: const Duration(seconds: 1),
          curve: _curve,
          builder: (context, value, child) => Transform.translate(
            offset: Offset(value * 160 - 80, 0),
            child: Transform.rotate(angle: value * 2 * math.pi, child: child),
          ),
          // T6: a ColorTween from grey to teal behind the logo.
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(
              begin: Colors.grey,
              end: _target == 0 ? Colors.grey : Colors.teal,
            ),
            duration: const Duration(seconds: 1),
            builder: (context, color, child) => DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: child,
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: FlutterLogo(size: 80),
            ),
          ),
        ),
      ),
      floatingActionButton: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Curve: '),
              DropdownButton<Curve>(
                value: _curve,
                underline: const SizedBox.shrink(),
                items: [
                  for (final e in curves.entries)
                    DropdownMenuItem(value: e.value, child: Text(e.key)),
                ],
                onChanged: (c) => _run(c ?? Curves.linear),
              ),
              IconButton(
                tooltip: 'Run again',
                onPressed: () => _run(_curve),
                icon: const Icon(Icons.play_arrow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
