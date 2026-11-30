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
  });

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
    );
  }
}