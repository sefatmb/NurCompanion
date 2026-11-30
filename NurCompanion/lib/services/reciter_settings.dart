import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Reciter {
  final String name;
  final String folder; // folder name on everyayah.com
  const Reciter(this.name, this.folder);
}

class ReciterSettings {
  ReciterSettings._();
  static final ReciterSettings instance = ReciterSettings._();

  static const reciters = <Reciter>[
    Reciter('Mishary Alafasy', 'Alafasy_128kbps'),
    //Reciter('Mahmoud Khalil Al-Husary', 'Husary_128kbps'),
    Reciter('Abdul Basit (Murattal)', 'Abdul_Basit_Murattal_192kbps'),
    Reciter('Abdurrahman As-Sudais', 'Abdurrahmaan_As-Sudais_192kbps'),
    Reciter('Maher Al-Muaiqly', 'Maher_AlMuaiqly_64kbps'),
    Reciter('Muhammad Al-Minshawi (Murattal)', 'Minshawy_Murattal_128kbps'),   
    Reciter('Ali Al-Hudhaify', 'Hudhaify_128kbps'),
    Reciter('Saad Al-Ghamdi', 'Ghamadi_40kbps'),
    Reciter('Hani Ar-Rifai', 'Hani_Rifai_192kbps'),
  ];

  static const _key = 'quran_reciter';

  /// The selected reciter's folder. Screens listen to this to react to changes.
  final ValueNotifier<String> folder = ValueNotifier('Alafasy_128kbps');

  Reciter get current =>
      reciters.firstWhere((r) => r.folder == folder.value,
          orElse: () => reciters.first);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null && reciters.any((r) => r.folder == saved)) {
      folder.value = saved;
    }
  }

  Future<void> select(String newFolder) async {
    folder.value = newFolder;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, newFolder);
  }
}