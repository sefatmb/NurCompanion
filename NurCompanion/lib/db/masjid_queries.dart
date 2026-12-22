import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/nearby_masjids.dart';
import '../models/masjid_model.dart';
import 'database_helper.dart';

class MasjidQueries {
  static const String tableName = 'masjids';
  static const int maxMasjids = 60;

  static bool _ready = false;

  /// Makes sure the table exists. If the old schema (adhan offsets / jamaat
  /// delays) is found, the old table is dropped and recreated. The first time,
  /// masjids from Uttara and Bashundhara are added with estimated times.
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
          jumuah TEXT,
          latitude REAL,
          longitude REAL,
          maps_url TEXT,
          estimated_offsets TEXT
        )
      ''');

      // Tables made by older versions: add the newer columns.
      final now = (await db.rawQuery('PRAGMA table_info($tableName)'))
          .map((c) => c['name'] as String)
          .toSet();
      const extra = {
        'latitude': 'REAL',
        'longitude': 'REAL',
        'maps_url': 'TEXT',
        'estimated_offsets': 'TEXT',
      };
      for (final e in extra.entries) {
        if (!now.contains(e.key)) {
          await db.execute(
            'ALTER TABLE $tableName ADD COLUMN ${e.key} ${e.value}',
          );
        }
      }

      _ready = true; // set before adding masjids (insert uses _db too)
      await _addNearbyMasjidsOnce(db);
      await _addReferenceMasjidOnce(db);
      await _addSeedsOnce(db, _moreAddedKey, moreNearbyMasjids);
      await _fillReferenceJumuahOnce(db);
    }
    return db;
  }

  // ---------- Masjids in Uttara and Bashundhara (estimated times) ----------

  static const String _nearbyAddedKey = 'nearby_masjids_added_v1';

  /// Adds the Uttara and Bashundhara masjids the first time only, so a
  /// masjid the user removes doesn't come back.
  static Future<void> _addNearbyMasjidsOnce(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_nearbyAddedKey) ?? false) return;

    final existing = (await db.query(
      tableName,
      columns: ['name'],
    )).map((r) => (r['name'] as String).toLowerCase()).toSet();
    var count = existing.length;

    for (final seed in nearbyMasjids) {
      if (count >= maxMasjids) break;
      if (existing.contains(seed.name.toLowerCase())) continue;
      final masjid = withEstimatedTimes(seed.toMasjid());
      await db.insert(tableName, masjid.toMap()..remove('id'));
      count++;
    }
    await prefs.setBool(_nearbyAddedKey, true);
  }

  static const String _moreAddedKey = 'more_masjids_added_v1';

  /// Adds a later list of masjids the first time only (skipping any with a
  /// name already saved), so masjids the user removes don't come back.
  static Future<void> _addSeedsOnce(
    Database db,
    String key,
    List<NearbyMasjidSeed> seeds,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(key) ?? false) return;
    final existing = (await db.query(
      tableName,
      columns: ['name'],
    )).map((r) => (r['name'] as String).toLowerCase()).toSet();
    var count = existing.length;
    for (final seed in seeds) {
      if (count >= maxMasjids) break;
      if (existing.contains(seed.name.toLowerCase())) continue;
      await db.insert(
        tableName,
        withEstimatedTimes(seed.toMasjid()).toMap()..remove('id'),
      );
      count++;
    }
    await prefs.setBool(key, true);
  }

  static const String _referenceAddedKey = 'ashulia_masjid_added_v1';

  /// Adds the Ashulia masjid (real times) the first time only.
  static Future<void> _addReferenceMasjidOnce(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_referenceAddedKey) ?? false) return;
    final names = (await db.query(
      tableName,
      columns: ['name'],
    )).map((r) => (r['name'] as String).toLowerCase()).toSet();
    if (names.length < maxMasjids &&
        !names.contains(referenceMasjidName.toLowerCase())) {
      await db.insert(tableName, referenceMasjid().toMap()..remove('id'));
    }
    await prefs.setBool(_referenceAddedKey, true);
  }

  static const String _referenceJumuahKey = 'ashulia_jumuah_added_v1';

  /// The Ashulia masjid was first added without a Jumu'ah time: add it once.
  static Future<void> _fillReferenceJumuahOnce(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_referenceJumuahKey) ?? false) return;
    await db.update(
      tableName,
      {'jumuah': referenceJumuah},
      where: 'LOWER(name) = ? AND jumuah IS NULL',
      whereArgs: [referenceMasjidName.toLowerCase()],
    );
    await prefs.setBool(_referenceJumuahKey, true);
  }

  /// [hhmm] moved by [minutes].
  static String _shift(String hhmm, int minutes) {
    final p = hhmm.split(':');
    final total =
        (int.parse(p[0]) * 60 + int.parse(p[1]) + minutes) % (24 * 60);
    final h = (total ~/ 60).toString().padLeft(2, '0');
    final m = (total % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// The estimated jamaat times for a masjid: each estimated time is the
  /// Ashulia masjid's time moved by one of the [estimateSteps] (the masjid's
  /// offset picks which), and Jumu'ah is [referenceJumuah]. Times the user
  /// set stay as they are.
  static Masjid withEstimatedTimes(Masjid m) {
    if (!m.isEstimated) return m;
    String slot(int i, String current) {
      final off = m.offsetFor(i);
      if (off == null) return current;
      final steps = estimateSteps[i];
      return _shift(referenceJamaat[i], steps[off.abs() % steps.length]);
    }

    return m.copyWithTimes(
      jumuah: m.isSlotEstimated(5) ? referenceJumuah : null,
      fajr: slot(0, m.fajr),
      dhuhr: slot(1, m.dhuhr),
      asr: slot(2, m.asr),
      maghrib: slot(3, m.maghrib),
      isha: slot(4, m.isha),
    );
  }

  /// Brings estimated times in line with the Ashulia masjid's times (they
  /// change when those are updated) and saves any that changed.
  static Future<List<Masjid>> _refreshEstimates(
    Database db,
    List<Masjid> masjids,
  ) async {
    if (!masjids.any((m) => m.isEstimated)) return masjids;
    final out = <Masjid>[];
    for (final m in masjids) {
      final u = withEstimatedTimes(m);
      if (u.fajr != m.fajr ||
          u.dhuhr != m.dhuhr ||
          u.asr != m.asr ||
          u.maghrib != m.maghrib ||
          u.isha != m.isha ||
          u.jumuah != m.jumuah) {
        await db.update(
          tableName,
          u.toMap(),
          where: 'id = ?',
          whereArgs: [u.id],
        );
      }
      out.add(u);
    }
    return out;
  }

  static Future<List<Masjid>> getAllMasjids() async {
    final db = await _db();
    final maps = await db.query(tableName, orderBy: 'name COLLATE NOCASE ASC');
    final masjids = maps.map((m) => Masjid.fromMap(m)).toList();
    return _refreshEstimates(db, masjids);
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
