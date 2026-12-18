import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../data/nearby_masjids.dart';
import '../models/masjid_model.dart';
import '../services/prayer_settings.dart';
import '../services/prayer_time_service.dart';
import 'database_helper.dart';

class MasjidQueries {
  static const String tableName = 'masjids';
  static const int maxMasjids = 32;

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
          await db.execute('ALTER TABLE $tableName ADD COLUMN ${e.key} ${e.value}');
        }
      }

      _ready = true; // set before adding masjids (insert uses _db too)
      await _addNearbyMasjidsOnce(db);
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

    final existing = (await db.query(tableName, columns: ['name']))
        .map((r) => (r['name'] as String).toLowerCase())
        .toSet();
    final settings = await PrayerSettings.load();
    final service = PrayerTimeService();
    var count = existing.length;

    for (final seed in nearbyMasjids) {
      if (count >= maxMasjids) break;
      if (existing.contains(seed.name.toLowerCase())) continue;
      final masjid = _withEstimatedTimes(seed.toMasjid(), settings, service);
      await db.insert(tableName, masjid.toMap()..remove('id'));
      count++;
    }
    await prefs.setBool(_nearbyAddedKey, true);
  }

  /// "HH:mm" for [minutes] after the adhan. The adhan is first rounded up to
  /// the whole minute, so an estimate is never before the adhan.
  static String _jamaatAfter(DateTime adhan, int minutes) {
    var t = DateTime(adhan.year, adhan.month, adhan.day, adhan.hour, adhan.minute);
    if (adhan.isAfter(t)) t = t.add(const Duration(minutes: 1));
    t = t.add(Duration(minutes: minutes));
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  /// Today's estimated jamaat times for a masjid with offsets and a location.
  static Masjid _withEstimatedTimes(
    Masjid m,
    PrayerSettings settings,
    PrayerTimeService service,
  ) {
    if (!m.isEstimated || m.latitude == null || m.longitude == null) return m;
    final t = service.getTodayTimes(m.latitude!, m.longitude!, settings);
    // Estimated slots follow today's prayer time; times the user set stay.
    const keys = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    String slot(int i, String current) {
      final off = m.offsetFor(i);
      if (off == null) return current;
      return _jamaatAfter(t[keys[i]]!, off.clamp(0, 5));
    }
    // Added before Jumu'ah times existed: fill in the estimated one.
    String? jumuah;
    if (m.jumuah == null && m.isSlotEstimated(5)) {
      for (final seed in nearbyMasjids) {
        if (seed.name.toLowerCase() == m.name.toLowerCase()) jumuah = seed.jumuah;
      }
    }
    return m.copyWithTimes(
      jumuah: jumuah,
      fajr: slot(0, m.fajr),
      dhuhr: slot(1, m.dhuhr),
      asr: slot(2, m.asr),
      maghrib: slot(3, m.maghrib),
      isha: slot(4, m.isha),
    );
  }

  /// Brings estimated times up to date for today (prayer times move a little
  /// every day) and saves any that changed.
  static Future<List<Masjid>> _refreshEstimates(
    Database db,
    List<Masjid> masjids,
  ) async {
    if (!masjids.any((m) => m.isEstimated)) return masjids;
    final settings = await PrayerSettings.load();
    final service = PrayerTimeService();
    final out = <Masjid>[];
    for (final m in masjids) {
      final u = _withEstimatedTimes(m, settings, service);
      if (u.fajr != m.fajr ||
          u.dhuhr != m.dhuhr ||
          u.asr != m.asr ||
          u.maghrib != m.maghrib ||
          u.isha != m.isha ||
          u.jumuah != m.jumuah) {
        await db.update(tableName, u.toMap(), where: 'id = ?', whereArgs: [u.id]);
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