import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);

  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.notes,
    required this.count,
    required this.query,
  });

  final List<Person> people;
  final Set<String> uuids;
  final Map<String, String> notes;
  final int count;
  final String query;

  FavouritesLoaded withoutPerson(String uuid) => FavouritesLoaded(
        people: people.where((p) => p.uuid != uuid).toList(),
        uuids: {...uuids}..remove(uuid),
        notes: {...notes}..remove(uuid),
        count: count > 0 ? count - 1 : 0,
        query: query,
      );
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    try {
      final everyone = await _db.all();
      final visible =
          _query.trim().isEmpty ? everyone : await _db.search(_query);
      final count = await _db.count();
      if (isClosed) return;
      emit(
        FavouritesLoaded(
          people: visible,
          uuids: everyone.map((p) => p.uuid).toSet(),
          notes: {
            for (final p in everyone)
              if ((p.note ?? '').isNotEmpty) p.uuid: p.note!,
          },
          count: count,
          query: _query,
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(const FavouritesError('Could not read your favourites.'));
      }
    }
  }

  Future<void> search(String text) {
    _query = text;
    return load();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (!isClosed) {
        emit(const FavouritesError('Could not update your favourites.'));
      }
      return;
    }
    await load();
  }

  Future<void> toggle(Person person) => _run(() async {
        if (await _db.isFavourite(person.uuid)) {
          await _db.remove(person.uuid);
        } else {
          await _db.add(person);
        }
      });

  Future<void> remove(String uuid) {
    final current = state;
    if (current is FavouritesLoaded && !isClosed) {
      emit(current.withoutPerson(uuid));
    }
    return _run(() => _db.remove(uuid));
  }

  Future<void> setNote(String uuid, String note) =>
      _run(() => _db.updateNote(uuid, note));
}
