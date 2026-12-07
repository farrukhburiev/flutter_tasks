import 'package:flutter/material.dart';

const _radius = BorderRadius.all(Radius.circular(24));

class HeroDemo extends StatelessWidget {
  const HeroDemo({super.key});

  static const colors = [Colors.red, Colors.green, Colors.blue, Colors.amber];
  static const names = ['Red', 'Green', 'Blue', 'Amber'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared element (Hero)')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (i, color) in colors.indexed)
            GestureDetector(
              key: ValueKey('hero-tile-$i'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => HeroDetail(
                  tag: 'box-$i',
                  titleTag: 'title-$i',
                  name: names[i],
                  color: color,
                ),
              )),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'box-$i',
                    // T12: same ClipRRect on both routes keeps the corners round in flight.
                    child: ClipRRect(
                      borderRadius: _radius,
                      child: Container(color: color),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 12,
                    child: Hero(
                      tag: 'title-$i',
                      child: _HeroLabel(names[i]),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A transparent Material keeps the text style during the flight (in flight
/// the Hero is shown in the Overlay, outside the Scaffold's Material).
class _HeroLabel extends StatelessWidget {
  const _HeroLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}

class HeroDetail extends StatelessWidget {
  const HeroDetail({
    super.key,
    required this.tag,
    required this.titleTag,
    required this.name,
    required this.color,
  });

  final String tag;
  final String titleTag;
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tag)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: tag,
                    child: ClipRRect(
                      borderRadius: _radius,
                      child: Container(color: color),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    bottom: 20,
                    child: Hero(tag: titleTag, child: _HeroLabel(name)),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Same tag on two routes: Flutter flies the widget between them.',
            ),
          ),
        ],
      ),
    );
  }
}
