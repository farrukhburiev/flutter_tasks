import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) => switch (state) {
          FavouritesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
          FavouritesError(:final message) => Center(child: Text(message)),
          FavouritesLoaded() => _buildLoaded(context, state),
        },
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, FavouritesLoaded state) {
    final cubit = context.read<FavouritesCubit>();
    final scheme = Theme.of(context).colorScheme;
    final background = Container(
      color: scheme.error,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(Icons.delete, color: scheme.onError),
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _controller,
            onChanged: cubit.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search by first or last name',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              state.count == 1 ? '1 favourite' : '${state.count} favourites',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        Expanded(
          child: state.people.isEmpty
              ? Center(
                  child: Text(
                    state.query.trim().isEmpty
                        ? 'No favourites yet. Tap the star on a person.'
                        : 'Nobody matches your search.',
                  ),
                )
              : ListView.builder(
                  itemCount: state.people.length,
                  itemBuilder: (context, index) {
                    final person = state.people[index];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: background,
                      secondaryBackground: background,
                      onDismissed: (_) => cubit.remove(person.uuid),
                      child: PersonTile(
                        person: person,
                        isFavourite: true,
                        note: person.note,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DetailsScreen(person: person),
                          ),
                        ),
                        onToggle: () => cubit.toggle(person),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
