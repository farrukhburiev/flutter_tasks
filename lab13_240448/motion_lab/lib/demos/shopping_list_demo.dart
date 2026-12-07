import 'package:flutter/material.dart';

class ShoppingItem {
  ShoppingItem(this.name, this.note) : id = _nextId++;
  static int _nextId = 0;

  final int id;
  final String name;
  final String note;
}

/// T14: a shopping list on AnimatedList (or AnimatedGrid with the toggle).
///
/// Items slide in from the right, fade and shrink on removal (still showing
/// their own name), and "Clear all" removes them one by one, 80 ms apart.
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _insertDuration = Duration(milliseconds: 350);
  static const _removeDuration = Duration(milliseconds: 300);
  static const _clearGap = Duration(milliseconds: 80);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _field = TextEditingController();
  final _items = <ShoppingItem>[
    ShoppingItem('Milk', '2 litres'),
    ShoppingItem('Bread', 'whole wheat'),
    ShoppingItem('Apples', '6 green'),
    ShoppingItem('Rice', '1 kg'),
  ];

  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  // AnimatedListState and AnimatedGridState share a private base class, so
  // each call is sent to whichever of the two is on screen.
  void _insertAt(int index) => _grid
      ? _gridKey.currentState?.insertItem(index, duration: _insertDuration)
      : _listKey.currentState?.insertItem(index, duration: _insertDuration);

  void _removeAt(int index) {
    final removed = _items[index];
    setState(() => _items.removeAt(index));
    Widget builder(BuildContext context, Animation<double> animation) =>
        _buildItem(removed, animation, removing: true);
    _grid
        ? _gridKey.currentState
            ?.removeItem(index, builder, duration: _removeDuration)
        : _listKey.currentState
            ?.removeItem(index, builder, duration: _removeDuration);
  }

  void _add() {
    final text = _field.text.trim();
    if (text.isEmpty) return;
    // "Milk, 2 litres" -> name "Milk", note "2 litres".
    final comma = text.indexOf(',');
    final name = comma < 0 ? text : text.substring(0, comma).trim();
    final note = comma < 0 ? 'just added' : text.substring(comma + 1).trim();
    setState(() => _items.insert(0, ShoppingItem(name, note)));
    _insertAt(0);
    _field.clear();
  }

  Future<void> _clearAll() async {
    setState(() => _clearing = true);
    while (_items.isNotEmpty) {
      _removeAt(0);
      await Future<void>.delayed(_clearGap);
      if (!mounted) return;
    }
    setState(() => _clearing = false);
  }

  Widget _buildItem(ShoppingItem item, Animation<double> animation,
      {bool removing = false}) {
    final tile = Card(
      child: ListTile(
        leading: Icon(
          Icons.radio_button_unchecked,
          color: removing ? Colors.grey.shade400 : null,
        ),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                tooltip: 'Remove ${item.name}',
                icon: const Icon(Icons.close),
                onPressed: () {
                  final index = _items.indexOf(item);
                  if (index >= 0) _removeAt(index);
                },
              ),
      ),
    );

    if (removing) {
      // Fade and shrink, still showing its own name.
      return FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, child: tile),
      );
    }
    // Slide in from the right.
    return SlideTransition(
      position: animation.drive(
        Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: tile,
    );
  }

  Widget _buildCollection() {
    if (_grid) {
      return AnimatedGrid(
        key: _gridKey,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        initialItemCount: _items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.4,
        ),
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      );
    }
    return AnimatedList(
      key: _listKey,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      initialItemCount: _items.length,
      itemBuilder: (context, index, animation) =>
          _buildItem(_items[index], animation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: _clearing ? null : () => setState(() => _grid = !_grid),
          ),
          TextButton(
            onPressed: _clearing || count == 0 ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                _buildCollection(),
                if (count == 0 && !_clearing)
                  const Center(
                    child: Text('Your list is empty. Add something above.'),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.primary),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                count == 0
                    ? 'No items'
                    : '$count ${count == 1 ? 'item' : 'items'}',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
