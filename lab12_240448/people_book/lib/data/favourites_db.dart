import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

class FavouritesDb {
  FavouritesDb(this._db);

  final Database _db;

  static const _table = 'favourites';

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) => db.execute('''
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
  saved_at INTEGER NOT NULL,
  note TEXT
)'''),
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE favourites ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb(db);
  }

  Future<void> add(Person person, {DateTime? savedAt}) => _db.insert(
        _table,
        {
          ...person.toMap(),
          'saved_at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC, rowid DESC');
    return rows.map(Person.fromMap).toList();
  }

  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> count() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) FROM favourites');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<List<Person>> search(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return all();
    final escaped = trimmed
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final pattern = '%$escaped%';
    final rows = await _db.query(
      _table,
      where: "first_name LIKE ? ESCAPE '\\' OR last_name LIKE ? ESCAPE '\\'",
      whereArgs: [pattern, pattern],
      orderBy: 'saved_at DESC, rowid DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<void> updateNote(String uuid, String? note) async {
    final value = (note == null || note.trim().isEmpty) ? null : note.trim();
    await _db.update(
      _table,
      {'note': value},
      where: 'uuid = ?',
      whereArgs: [uuid],
    );
  }

  Future<void> close() => _db.close();
}
