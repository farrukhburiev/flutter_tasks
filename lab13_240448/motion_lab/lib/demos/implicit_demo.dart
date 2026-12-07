import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                key: const ValueKey('implicit-box'),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: _big ? 220 : 100,
                height: _big ? 220 : 100,
                decoration: BoxDecoration(
                  color: _big ? Colors.teal : Colors.orange,
                  borderRadius: BorderRadius.circular(_big ? 48 : 8),
                ),
              ),
              const SizedBox(height: 24),
              AnimatedOpacity(
                opacity: _big ? 1.0 : 0.2,
                duration: const Duration(milliseconds: 400),
                child: const Text('Hello, motion!'),
              ),
              const SizedBox(height: 16),

              // T5: a changing number. The ValueKey tells AnimatedSwitcher that
              // a new number is a new child; without it, Text(1) and Text(2)
              // look like the same widget and no transition runs.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Minus one',
                    onPressed: () => setState(() => _count--),
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 64,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: Text(
                        '$_count',
                        key: ValueKey(_count),
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Plus one',
                    onPressed: () => setState(() => _count++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // T4: more implicit widgets driven by the same _big flag.
              AnimatedPadding(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                padding: EdgeInsets.symmetric(horizontal: _big ? 48 : 0),
                child: Container(
                  height: 32,
                  color: Colors.teal.shade100,
                  alignment: Alignment.center,
                  child: const Text('AnimatedPadding'),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: 260,
                height: 56,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack, // overshoots, then settles
                  alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.star, color: Colors.amber, size: 32),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 500),
                style: _big
                    ? const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      )
                    : const TextStyle(fontSize: 16, color: Colors.black54),
                child: const Text('AnimatedDefaultTextStyle'),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
