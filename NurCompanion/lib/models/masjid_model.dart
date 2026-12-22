import 'package:flutter/material.dart';

class Masjid {
  final int? id;
  final String name;
  final String address;

  // Jamaat times stored as 24-hour "HH:mm" strings
  final String fajr;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;

  // Optional Friday prayer, kept separate from the five daily prayers
  final String? jumuah;

  // Where the masjid is (used for the Google Maps link and for estimates)
  final double? latitude;
  final double? longitude;
  final String? mapsUrl;

  /// Which times are still estimates, as "fajr,dhuhr,asr,maghrib,isha,jumuah"
  /// (e.g. "3,2,4,0,5,0"). A number means estimated: it picks one of the
  /// allowed times near the Ashulia masjid's (see
  /// MasjidQueries.withEstimatedTimes; the number is not used for Jumu'ah).
  /// "-" means the user set that time. null = all set.
  final String? estimatedOffsets;

  /// Order of the entries in [estimatedOffsets].
  static const List<String> slots = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
    "Jumu'ah",
  ];

  List<String> get _entries => estimatedOffsets == null
      ? const []
      : estimatedOffsets!.split(',').map((e) => e.trim()).toList();

  /// Is the time in this slot (0 = Fajr ... 5 = Jumu'ah) still an estimate?
  bool isSlotEstimated(int slot) {
    final e = _entries;
    if (e.isEmpty) return false;
    // Older rows had no Jumu'ah entry: treat it like the rest of the masjid.
    if (slot >= e.length) {
      return slot == 5 && e.any((x) => int.tryParse(x) != null);
    }
    return int.tryParse(e[slot]) != null;
  }

  bool isPrayerEstimated(String prayer) =>
      isSlotEstimated(slots.indexOf(prayer));

  /// True while any of the times is still an estimate.
  bool get isEstimated =>
      List.generate(slots.length, isSlotEstimated).any((x) => x);

  /// Minutes after the adhan for an estimated slot, null if the user set it.
  int? offsetFor(int slot) {
    final e = _entries;
    if (slot >= e.length) return null;
    return int.tryParse(e[slot]);
  }

  /// Marks one slot as set by the user. Returns the new [estimatedOffsets]
  /// (null when nothing is estimated any more).
  String? offsetsWithUserSet(int slot) {
    if (estimatedOffsets == null) return null;
    final e = List<String>.from(_entries);
    while (e.length < slots.length) {
      e.add(e.any((x) => int.tryParse(x) != null) ? '0' : '-');
    }
    e[slot] = '-';
    return e.every((x) => x == '-') ? null : e.join(',');
  }

  Masjid({
    this.id,
    required this.name,
    required this.address,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.jumuah,
    this.latitude,
    this.longitude,
    this.mapsUrl,
    this.estimatedOffsets,
  });

  /// The stored "HH:mm" for a slot (0 = Fajr ... 5 = Jumu'ah).
  String? timeForSlot(int slot) =>
      [fajr, dhuhr, asr, maghrib, isha, jumuah][slot];

  /// A copy with one time changed by the user (no longer an estimate).
  Masjid withUserTime(int slot, String time) {
    String pick(int i, String current) => i == slot ? time : current;
    return Masjid(
      id: id,
      name: name,
      address: address,
      fajr: pick(0, fajr),
      dhuhr: pick(1, dhuhr),
      asr: pick(2, asr),
      maghrib: pick(3, maghrib),
      isha: pick(4, isha),
      jumuah: slot == 5 ? time : jumuah,
      latitude: latitude,
      longitude: longitude,
      mapsUrl: mapsUrl,
      estimatedOffsets: offsetsWithUserSet(slot),
    );
  }

  Masjid copyWithTimes({
    required String fajr,
    required String dhuhr,
    required String asr,
    required String maghrib,
    required String isha,
    String? jumuah,
  }) {
    return Masjid(
      id: id,
      name: name,
      address: address,
      fajr: fajr,
      dhuhr: dhuhr,
      asr: asr,
      maghrib: maghrib,
      isha: isha,
      jumuah: jumuah ?? this.jumuah,
      latitude: latitude,
      longitude: longitude,
      mapsUrl: mapsUrl,
      estimatedOffsets: estimatedOffsets,
    );
  }

  /// The five daily prayers in order, as (name, "HH:mm").
  List<MapEntry<String, String>> get dailyJamaat => [
    MapEntry('Fajr', fajr),
    MapEntry('Dhuhr', dhuhr),
    MapEntry('Asr', asr),
    MapEntry('Maghrib', maghrib),
    MapEntry('Isha', isha),
  ];

  static String encode(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay decode(String s) {
    final parts = s.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'fajr': fajr,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
      'jumuah': jumuah,
      'latitude': latitude,
      'longitude': longitude,
      'maps_url': mapsUrl,
      'estimated_offsets': estimatedOffsets,
    };
  }

  factory Masjid.fromMap(Map<String, dynamic> map) {
    return Masjid(
      id: map['id'] as int?,
      name: map['name'] as String,
      address: map['address'] as String,
      fajr: map['fajr'] as String,
      dhuhr: map['dhuhr'] as String,
      asr: map['asr'] as String,
      maghrib: map['maghrib'] as String,
      isha: map['isha'] as String,
      jumuah: map['jumuah'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      mapsUrl: map['maps_url'] as String?,
      estimatedOffsets: map['estimated_offsets'] as String?,
    );
  }
}
