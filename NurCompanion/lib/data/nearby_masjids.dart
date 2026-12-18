import '../models/masjid_model.dart';

/// Masjids in Uttara and Bashundhara that are added to the Jamaat Times
/// screen the first time it opens. Every one is on Google Maps (the link
/// uses its Google place id).
///
/// Their jamaat times are ESTIMATES: each day they are set to that day's
/// calculated prayer time plus a few minutes ([offsets], 0-5 minutes, in the
/// order fajr, dhuhr, asr, maghrib, isha; the last entry marks Jumu'ah as
/// estimated too). Each time shows as estimated until the user sets it.
class NearbyMasjidSeed {
  const NearbyMasjidSeed({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.placeId,
    required this.offsets,
    this.jumuah = '13:30',
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String placeId; // Google Maps place id
  final String offsets;

  /// Friday jamaat ("HH:mm"). Masjids fix this themselves, so it is not
  /// calculated: 13:30 is a common time in Dhaka (also an estimate).
  final String jumuah;

  String get mapsUrl => 'https://www.google.com/maps/search/?api=1'
      '&query=${Uri.encodeComponent(name)}'
      '&query_place_id=$placeId';

  /// A Masjid row with placeholder times (filled in from the prayer times).
  Masjid toMasjid() => Masjid(
        name: name,
        address: address,
        fajr: '00:00',
        dhuhr: '00:00',
        asr: '00:00',
        maghrib: '00:00',
        isha: '00:00',
        jumuah: jumuah,
        latitude: latitude,
        longitude: longitude,
        mapsUrl: mapsUrl,
        estimatedOffsets: offsets,
      );
}

const List<NearbyMasjidSeed> nearbyMasjids = [
  // ---------------- Uttara ----------------
  NearbyMasjidSeed(
    name: 'Uttara 1 No. Sector Jame Masjid',
    address: 'Sector 1, Uttara, Dhaka 1230',
    latitude: 23.8548281,
    longitude: 90.4045492,
    placeId: 'ChIJx7ZsKhXHVTcR_sSK_uZUUyA',
    offsets: '3,2,4,1,5,0',
  ),
  NearbyMasjidSeed(
    name: 'Uttara 4 No. Sector Jame Masjid',
    address: '13 Road 8, Sector 4, Uttara, Dhaka 1230',
    latitude: 23.8617235,
    longitude: 90.4030247,
    placeId: 'ChIJwX6efizFVTcR6ajwiiOmCPI',
    offsets: '5,3,2,0,4,0',
  ),
  NearbyMasjidSeed(
    name: 'Uttara 7 No. Sector Jame Masjid',
    address: 'House 13, Road 1, Sector 7, Uttara, Dhaka 1230',
    latitude: 23.8695983,
    longitude: 90.3977706,
    placeId: 'ChIJc1VomW3FVTcRy7L29LRkRE4',
    offsets: '2,5,3,1,3,0',
  ),
  NearbyMasjidSeed(
    name: 'Uttara Sector 10 Central Jame Mosque',
    address: 'Plot 01/A, Road 2, Sector 10, Uttara, Dhaka 1230',
    latitude: 23.8805243,
    longitude: 90.3913534,
    placeId: 'ChIJRwB43hTEVTcRxZMjcisiuo4',
    offsets: '4,1,5,2,2,0',
  ),
  NearbyMasjidSeed(
    name: 'Uttara Sector 11 Baitun Nur Jame Masjid',
    address: '1 Garib-E-Newaz Avenue, Sector 11, Uttara, Dhaka 1230',
    latitude: 23.8757843,
    longitude: 90.3905213,
    placeId: 'ChIJRfRoXUPFVTcRDMeJ92HC-8I',
    offsets: '1,4,2,0,5,0',
  ),

  // ---------------- Bashundhara ----------------
  NearbyMasjidSeed(
    name: 'Bashundhara Boro Masjid',
    address: 'F/22 Road 1, Bashundhara R/A, Dhaka',
    latitude: 23.8169403,
    longitude: 90.4324754,
    placeId: 'ChIJ-SgzDTbGVTcR8p1W0cEDJDc',
    offsets: '5,2,3,1,4,0',
    jumuah: '13:00', // visitors on Google Maps report Jumu'ah at 1 PM
  ),
  NearbyMasjidSeed(
    name: 'SBG Corporate Jame Masjid',
    address: 'Bashundhara R/A, Dhaka',
    latitude: 23.8167117,
    longitude: 90.4364852,
    placeId: 'ChIJEUWJMQDHVTcRkVFVluGvcek',
    offsets: '3,5,1,2,3,0',
  ),
  NearbyMasjidSeed(
    name: 'Rajbari Baitul Mamur Jame Masjid',
    address: 'Bashundhara R/A, Dhaka',
    latitude: 23.8110155,
    longitude: 90.426514,
    placeId: 'ChIJVdXbp0zGVTcRho8ZC49RKIE',
    offsets: '2,3,4,0,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Baitus Sobhan Jame Mosque',
    address: 'Bashundhara R/A, Dhaka',
    latitude: 23.8112293,
    longitude: 90.4427388,
    placeId: 'ChIJUyazFeTHVTcR_tPOH-iwaPs',
    offsets: '4,4,2,3,5,0',
  ),
  NearbyMasjidSeed(
    name: 'Faqihul Millat Mufti Abdur Rahman Jame Masjid',
    address: 'Block N, Bashundhara R/A, Dhaka',
    latitude: 23.8138914,
    longitude: 90.4639407,
    placeId: 'ChIJsy76eonIVTcRoKe5kLv3Q64',
    offsets: '1,2,5,1,2,0',
  ),
];
