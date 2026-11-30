# NOTES.md: Lab 12, People Book

## Part 1: Setup and first request

**1. Same seed vs no seed.** With `seed=lab12` the three people are identical on every run (same names, same uuids). Without a seed every request returns a new random set. A seed matters for paging because `page=2` only means "the second slice of the same sequence" when the sequence is fixed; without a seed, page 2 is just another random group. It matters for tests because the data becomes repeatable, so assertions and bug reproductions are stable.

**2. Shapes in people.json.**
- Nested two levels deep: `location.coordinates.latitude` (also `location.street.name`).
- A number sent as a string: `location.coordinates.latitude` and `longitude`, for example `"-69.8246"`.
- A unique id: `login.uuid`. `id.value` is not usable (it is `null` for some nationalities).

**3. Postcode types with `results=20&nat=us,gb,nl`.** Two types appear: `int` (for example US codes such as 73949) and `String` (GB and NL codes such as `LS1 4AP`, `1234 AB`). That is why the model uses `postcode.toString()`.

**4. `gender=female` with a seed.** The filter is respected together with the seed: every person is female and the list is still repeatable. It is a different list from the same seed without the filter.

**5. No `total` in `info`.** The API is a generator, not a table, so the client can never know the last page. Load more must stay available; the app cannot disable it based on a count.

## Part 2: Models and API

**1. `"-69.8246" as double`** throws a `TypeError` (`String` is not a subtype of `double`). The right call is `double.parse(value.toString())`, which accepts both a string and a number.

**2. Why ignore unneeded keys.** A model that reads only what it needs cannot leak or store sensitive data (`login.password` and its hashes never enter the app, logs, UI or database), does not break when the API adds fields, and stays small. Least data in, least risk.

## Part 3: Cubit

**1. Retry vs refresh.** Retry means "the same request failed, try again", so it must keep the seed and show the same list the user was trying to get. Pull to refresh means "show me different people", so it must create a new seed.

**2. Why no second request here.** The list response of randomuser.me already contains every field the details screen needs, and the API has no endpoint to fetch one person by id. In Lab 11 the list gave a summary and the details endpoint gave more, so a second request made sense.

## Part 4: shared_preferences

**1. What belongs in shared_preferences.**
- Theme: belongs. A tiny setting, one bool.
- Login token: does not belong. It is a secret and preferences are not encrypted; use secure storage (Keystore/Keychain).
- 500 favourite people: does not belong. Structured records that need sorting, searching and counting; preferences load everything into memory and have no queries.
- Last seed: belongs. One small string.

**2. Misspelled key in one getter.** The compiler does not complain because a key is only a string. The getter reads a key nobody wrote, gets `null`, and returns the default, so the user sees the setting forgotten after a restart. Constants for keys prevent it.

**3. File on the device.** Android Device Explorer: `/data/data/<package>/shared_prefs/FlutterSharedPreferences.xml`. It is an XML file. Keys appear with a `flutter.` prefix, for example `<boolean name="flutter.dark_mode" value="true" />`, `<int name="flutter.page_size" value="50" />`, `<string name="flutter.seed">...</string>`. A list is stored as a string with a marker prefix followed by JSON.

**4. Uninstall and reinstall.** Everything is gone: the app-private storage is deleted, so theme, page size, nationalities and seed return to defaults (light, 20, all, new seed). The SQLite favourites file is deleted as well.

## Part 5: SQLite

**1. `O'Brien` with interpolation.** The apostrophe closes the SQL string early, so the query becomes invalid (syntax error near `Brien`), and a crafted input could change the meaning of the query (SQL injection). With `whereArgs`, the value travels separately as data and is never parsed as SQL, so `O'Brien` just works.

**2. `no such column` after T16.** `onCreate` runs only when the database file does not exist. The phone already had the old file with the old table, and the version did not change, so the new columns were never created. Two fixes: uninstall the app (or clear its data) so `onCreate` runs again, or raise the version and write `onUpgrade` with `ALTER TABLE ... ADD COLUMN`. The migration is the acceptable one for real users, because reinstalling deletes their data.

**3. Why store the whole person.** The API cannot return one person by id and a seed/page combination is not a stable address for a favourite. The favourites screen must work offline, so the row must hold everything the screen draws. A uuid alone could not rebuild the person.

**4. `SELECT nat, COUNT(*) FROM favourites GROUP BY nat`.** Run on the database from my phone (`people_book.db`, version 2):

```
nat | COUNT(*)
----+---------
ES  | 1
IE  | 1
```

One row per nationality; two favourites in total.

**T16 decision, birthday.** Stored as `INTEGER`: UTC milliseconds since epoch (`birthday.toUtc().millisecondsSinceEpoch`), read back with `DateTime.fromMillisecondsSinceEpoch(value, isUtc: true)`. Integers sort and compare correctly, take little space and avoid text-format parsing. Latitude and longitude are `REAL`; `id_value` is nullable `TEXT`.

## Checkpoint questions

**1. One person from response to screen after a restart with no network.**
1. `PeopleApi._get` (`data/people_api.dart`): HTTP response `String`/bytes, decoded by `jsonDecode` into a `Map<String, dynamic>`.
2. `PeoplePage.fromJson` and `Person.fromJson` (`models/`): the map becomes a flat `Person`.
3. `PeopleCubit` (`cubit/people_cubit.dart`): `Person` goes into the `PeopleLoaded` state.
4. The star calls `FavouritesCubit.toggle`; `FavouritesDb.add` (`data/favourites_db.dart`) turns the `Person` into a `Map<String, Object?>` with `toMap` and inserts a row.
5. After a restart, `FavouritesDb.all` reads rows (`List<Map<String, Object?>>`), `Person.fromMap` rebuilds `Person` objects, `FavouritesCubit.load` puts them into `FavouritesLoaded`, and `FavouritesScreen` draws the state. Photos that need the network show the fallback icon.

**2. Three places for data.**
- Network (randomuser.me): the fresh people. Not in preferences or SQLite, because it is the source of truth and the app does not own it; copies would go stale.
- shared_preferences: theme, page size, nationalities, seed. Not in the network, because the API cannot store anything; not in SQLite, because small key/value settings do not need a table and must be readable synchronously before the first frame.
- SQLite: favourites with notes. Not in the network, because the API is read-only and cannot return one person; not in preferences, because they are records that must be sorted, searched, counted and migrated.

**3. Seed and page.** Together they address one deterministic list: the same seed always gives the same sequence, and `page` picks a slice of it, so page 2 continues page 1. The app saves the seed so that after a restart the user sees the same people and Load more keeps continuing the same list; refresh replaces it on purpose.

**4. `onCreate` and `onUpgrade`.** `onCreate` runs only when the database file does not exist yet. `onUpgrade` runs when an existing file has a lower version than the one passed to `openDatabase`. If the fix for a schema change is to reinstall the app, the user loses all saved favourites and notes (and the settings too).

**5. `?` and constant keys.** Every query value must go through `?` so the database treats it as data; otherwise a value like `O'Brien` breaks the query and a malicious value can inject SQL. Preference keys are constants because a typo in a string key is not a compile error: the read silently returns `null` and the write goes to a second key nobody reads.
