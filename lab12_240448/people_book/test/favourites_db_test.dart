import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _person(String uuid, String first, {String last = 'Smith'}) => Person(
      uuid: uuid,
      firstName: first,
      lastName: last,
      email: '$first@example.com',
      phone: '555-0100',
      city: 'Leeds',
      country: 'United Kingdom',
      postcode: 'LS1 4AP',
      nat: 'GB',
      age: 30,
      thumbnail: 't.jpg',
      picture: 'l.jpg',
      birthday: DateTime.utc(1996, 1, 1),
      latitude: 53.8,
      longitude: -1.5,
    );

DateTime _at(int millis) => DateTime.fromMillisecondsSinceEpoch(millis);

void main() {
  setUpAll(sqfliteFfiInit);

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('all returns the newest first and a duplicate keeps count at 2', () async {
    await db.add(_person('a', 'Amelia'), savedAt: _at(1000));
    await db.add(_person('b', 'Bruno'), savedAt: _at(2000));
    expect((await db.all()).map((person) => person.uuid), ['b', 'a']);
    await db.add(_person('a', 'Amelia'), savedAt: _at(3000));
    expect(await db.count(), 2);
    expect((await db.all()).first.uuid, 'a');
  });

  test('remove makes isFavourite false', () async {
    await db.add(_person('a', 'Amelia'));
    expect(await db.isFavourite('a'), isTrue);
    await db.remove('a');
    expect(await db.isFavourite('a'), isFalse);
  });

  test('search works with an apostrophe and notes can be saved', () async {
    await db.add(_person('a', 'Cian', last: "O'Brien"));
    await db.add(_person('b', 'Bruno'));
    final found = await db.search("O'Brien");
    expect(found.map((person) => person.uuid), ['a']);
    await db.updateNote('a', 'met at the lab');
    expect((await db.all()).firstWhere((person) => person.uuid == 'a').note,
        'met at the lab');
  });

  test('upgrading a version 1 database keeps rows and adds the note column',
      () async {
    final dir = Directory.systemTemp.createTempSync('people_book_');
    final path = p.join(dir.path, 'v1.db');
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) => database.execute('''
CREATE TABLE favourites (
  uuid TEXT PRIMARY KEY,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  city TEXT NOT NULL,
  country TEXT NOT NULL,
  postcode TEXT NOT NULL,
  nat TEXT NOT NULL,
  age INTEGER NOT NULL,
  thumbnail TEXT NOT NULL,
  picture TEXT NOT NULL,
  birthday INTEGER NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  id_value TEXT,
  saved_at INTEGER NOT NULL
)'''),
      ),
    );
    await v1.insert('favourites', {..._person('a', 'Amelia').toMap(), 'saved_at': 1});
    await v1.close();

    final upgraded = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: path,
    );
    expect(await upgraded.count(), 1);
    await upgraded.updateNote('a', 'kept');
    expect((await upgraded.all()).single.note, 'kept');
    await upgraded.close();
    dir.deleteSync(recursive: true);
  });
}
