import 'package:shared_preferences/shared_preferences.dart';
import '../models/masjid_model.dart';

/// Remembers which masjids were opened most recently (newest first).
class MasjidRecents {
  static const String _key = 'masjid_recent_ids';
  static const int _maxRemembered = 64;

  static Future<List<int>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    return raw.map(int.tryParse).whereType<int>().toList();
  }

  /// Marks [id] as the most recently opened masjid.
  static Future<void> markOpened(int id) async {
    final ids = await _load();
    ids.remove(id);
    ids.insert(0, id);
    if (ids.length > _maxRemembered) {
      ids.removeRange(_maxRemembered, ids.length);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [for (final i in ids) i.toString()]);
  }

  /// Most recently opened first. Masjids never opened keep their current
  /// order and come after.
  static Future<List<Masjid>> sorted(List<Masjid> masjids) async {
    final ids = await _load();
    final rank = {for (var i = 0; i < ids.length; i++) ids[i]: i};
    final recent = masjids.where((m) => rank.containsKey(m.id)).toList()
      ..sort((a, b) => rank[a.id]!.compareTo(rank[b.id]!));
    final others = masjids.where((m) => !rank.containsKey(m.id));
    return [...recent, ...others];
  }
}