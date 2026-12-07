import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with TickerProviderStateMixin {
  // Two Lottie files, each played by its own controller.
  late final AnimationController _lottie = AnimationController(vsync: this);
  late final AnimationController _like = AnimationController(vsync: this);
  bool _liked = false;

  // Rive state machine and the trigger we fire from Flutter.
  StateMachineController? _rive;
  SMITrigger? _trigger;
  int _fired = 0;

  @override
  void dispose() {
    _lottie.dispose();
    _like.dispose();
    _rive?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    // T18: first tap plays forward, second tap plays it back in reverse.
    setState(() => _liked = !_liked);
    _liked ? _like.forward() : _like.reverse();
  }

  void _onRiveInit(Artboard artboard) {
    // T19: attach the state machine and look up one of its inputs.
    final controller =
        StateMachineController.fromArtboard(artboard, 'State Machine 1');
    if (controller == null) return;
    artboard.addController(controller);
    final input = controller.findInput<bool>('Trigger 1');
    if (!mounted) return;
    setState(() {
      _rive = controller;
      _trigger = input is SMITrigger ? input : null;
    });
  }

  void _fire() {
    _trigger?.fire();
    setState(() => _fired++);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Lottie: exported from After Effects as JSON',
              style: textTheme.titleMedium),
          Lottie.asset(
            'assets/lottie/success.json',
            controller: _lottie,
            height: 160,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration
                ..forward();
            },
          ),
          Center(
            child: FilledButton(
              onPressed: () => _lottie.forward(from: 0),
              child: const Text('Play again'),
            ),
          ),
          const Divider(height: 32),
          Text('Lottie like button (tap: forward, tap again: reverse)',
              style: textTheme.titleMedium),
          Center(
            child: InkResponse(
              onTap: _toggleLike,
              radius: 90,
              child: Lottie.asset(
                'assets/lottie/like.json',
                controller: _like,
                height: 160,
                onLoaded: (composition) => _like.duration = composition.duration,
              ),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Not liked yet')),
          const Divider(height: 32),
          Text('Rive: a .riv file with its own state machine',
              style: textTheme.titleMedium),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/little_machine.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Center(
            child: FilledButton.icon(
              onPressed: _trigger == null ? null : _fire,
              icon: const Icon(Icons.bolt),
              label: Text('Fire "Trigger 1" ($_fired)'),
            ),
          ),
          if (_rive == null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Center(child: Text('Loading the state machine…')),
            ),
        ],
      ),
    );
  }
}
