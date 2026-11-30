import 'package:sqflite/sqflite.dart';
import '../models/masjid_model.dart';
import 'database_helper.dart';

class MasjidQueries {
  static const String tableName = 'masjids';
  static const int maxMasjids = 32;

  static bool _ready = false;

  /// Kept under the old name in case other code calls it. It no longer seeds
  /// sample masjids. If the old schema (adhan offsets / jamaat delays) is
  /// found, the old table is dropped and recreated with the new schema.
  static Future<void> ensureTableAndSeed() async {
    await _db();
  }

  static Future<Database> _db() async {
    final db = await DatabaseHelper.instance.database;
    if (!_ready) {
      final cols = await db.rawQuery('PRAGMA table_info($tableName)');
      final names = cols.map((c) => c['name'] as String).toSet();

      // Old schema: only ever held the 3 seeded sample masjids (no edit UI)
      if (names.contains('fajr_adhan')) {
        await db.execute('DROP TABLE $tableName');
      }

      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableName (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          address TEXT NOT NULL,
          fajr TEXT NOT NULL,
          dhuhr TEXT NOT NULL,
          asr TEXT NOT NULL,
          maghrib TEXT NOT NULL,
          isha TEXT NOT NULL,
          jumuah TEXT
        )
      ''');
      _ready = true;
    }
    return db;
  }

  static Future<List<Masjid>> getAllMasjids() async {
    final db = await _db();
    final maps = await db.query(tableName, orderBy: 'name COLLATE NOCASE ASC');
    return maps.map((m) => Masjid.fromMap(m)).toList();
  }

  static Future<int> countMasjids() async {
    final db = await _db();
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $tableName'),
        ) ??
        0;
  }

  /// Returns the new row id, or -1 if the masjid limit has been reached.
  static Future<int> insertMasjid(Masjid masjid) async {
    final db = await _db();
    if (await countMasjids() >= maxMasjids) return -1;
    return await db.insert(tableName, masjid.toMap());
  }

  static Future<int> updateMasjid(Masjid masjid) async {
    final db = await _db();
    return await db.update(
      tableName,
      masjid.toMap(),
      where: 'id = ?',
      whereArgs: [masjid.id],
    );
  }

  static Future<int> deleteMasjid(int id) async {
    final db = await _db();
    return await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }
}