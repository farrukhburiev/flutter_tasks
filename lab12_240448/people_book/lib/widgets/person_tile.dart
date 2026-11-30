import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.isFavourite,
    required this.onTap,
    required this.onToggle,
    this.note,
  });

  final Person person;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final hasNote = note != null && note!.isNotEmpty;
    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.person),
          ),
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text(
        hasNote
            ? '${person.city}, ${person.country} · ${person.nat}\n$note'
            : '${person.city}, ${person.country} · ${person.nat}',
      ),
      isThreeLine: hasNote,
      trailing: IconButton(
        tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
        icon: Icon(isFavourite ? Icons.star : Icons.star_border),
        onPressed: onToggle,
      ),
      onTap: onTap,
    );
  }
}
