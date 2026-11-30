import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/note_dialog.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  Future<void> _editNote(BuildContext context, String current) async {
    final cubit = context.read<FavouritesCubit>();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => NoteDialog(initial: current),
    );
    if (text != null) await cubit.setNote(person.uuid, text);
  }

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<FavouritesCubit>().state;
    final isFavourite =
        favourites is FavouritesLoaded && favourites.uuids.contains(person.uuid);
    final note =
        favourites is FavouritesLoaded ? favourites.notes[person.uuid] : null;
    final birthday = person.birthday.toLocal().toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          IconButton(
            tooltip:
                isFavourite ? 'Remove from favourites' : 'Add to favourites',
            icon: Icon(isFavourite ? Icons.star : Icons.star_border),
            onPressed: () => context.read<FavouritesCubit>().toggle(person),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  width: 160,
                  height: 160,
                  child: Icon(Icons.person, size: 80),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(person.email),
            subtitle: const Text('Email'),
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: Text(person.phone),
            subtitle: const Text('Phone'),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text('${person.city}, ${person.country} ${person.postcode}'),
            subtitle: const Text('Address'),
          ),
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: Text('$birthday (age ${person.age})'),
            subtitle: const Text('Birthday'),
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(
              '${person.latitude.toStringAsFixed(4)}, ${person.longitude.toStringAsFixed(4)}',
            ),
            subtitle: const Text('Coordinates'),
          ),
          if (isFavourite)
            Card(
              child: ListTile(
                leading: const Icon(Icons.edit_note),
                title: const Text('Note'),
                subtitle: Text(note ?? 'No note yet'),
                trailing: const Icon(Icons.edit),
                onTap: () => _editNote(context, note ?? ''),
              ),
            ),
        ],
      ),
    );
  }
}
