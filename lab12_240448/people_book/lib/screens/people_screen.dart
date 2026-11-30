import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      listenWhen: (previous, current) =>
          previous.pageSize != current.pageSize ||
          !listEquals(previous.nationalities, current.nationalities),
      listener: (context, settings) => context.read<PeopleCubit>().load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People Book'),
          actions: [
            IconButton(
              tooltip: 'Favourites',
              icon: const Icon(Icons.star),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavouritesScreen(),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              ),
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) => switch (state) {
            PeopleLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            PeopleError(:final message) => _ErrorView(
                message: message,
                onRetry: () => context.read<PeopleCubit>().load(),
              ),
            PeopleLoaded() => _PeopleList(state: state),
          },
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});

  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesCubit>().state;
    final saved =
        favourites is FavouritesLoaded ? favourites.uuids : const <String>{};
    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.people.length + 1,
        itemBuilder: (context, index) {
          if (index == state.people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: state.loadingMore
                    ? null
                    : () => context.read<PeopleCubit>().loadMore(),
                child: state.loadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Load more (${state.people.length} shown)'),
              ),
            );
          }
          final person = state.people[index];
          return PersonTile(
            person: person,
            isFavourite: saved.contains(person.uuid),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DetailsScreen(person: person),
              ),
            ),
            onToggle: () => context.read<FavouritesCubit>().toggle(person),
          );
        },
      ),
    );
  }
}
