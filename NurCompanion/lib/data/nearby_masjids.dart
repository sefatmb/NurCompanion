import '../models/masjid_model.dart';

/// Masjids in Uttara and Bashundhara that are added to the Jamaat Times
/// screen the first time it opens. Every one is on Google Maps (the link
/// uses its Google place id).
///
/// Their jamaat times are ESTIMATES, based on a real masjid
/// ([referenceMasjidName]): each one is that masjid's time or a time 5-10
/// minutes from it, as allowed by [estimateSteps]. [offsets] picks which,
/// per masjid (a number 0-5 in the order fajr, dhuhr, asr, maghrib, isha;
/// the last entry marks Jumu'ah as estimated, which is always
/// [referenceJumuah]). Each time stays an estimate until the user sets it.
class NearbyMasjidSeed {
  const NearbyMasjidSeed({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.placeId,
    required this.offsets,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String? placeId; // Google Maps place id, if known
  final String offsets;

  /// With a place id, Google Maps opens the masjid's own page; without one
  /// it drops a pin on the masjid's coordinates.
  String get mapsUrl => placeId != null
      ? 'https://www.google.com/maps/search/?api=1'
            '&query=${Uri.encodeComponent(name)}'
            '&query_place_id=$placeId'
      : 'https://www.google.com/maps/search/?api=1'
            '&query=$latitude,$longitude';

  /// A Masjid row with placeholder times (filled in from [estimateSteps]).
  Masjid toMasjid() => Masjid(
    name: name,
    address: address,
    fajr: '00:00',
    dhuhr: '00:00',
    asr: '00:00',
    maghrib: '00:00',
    isha: '00:00',
    jumuah: referenceJumuah,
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

// ---------------- Added later: more well-known masjids ----------------
/// More well-known masjids in Ashulia, Uttara and Bashundhara, added once
/// after the first list (found on OpenStreetMap; the map link drops a pin on
/// each one). Times are estimates, the same way as [nearbyMasjids].
const List<NearbyMasjidSeed> moreNearbyMasjids = [
  // ---------------- Ashulia ----------------
  NearbyMasjidSeed(
    name: 'Ashulia Dakshin Para Jame Masjid',
    address: 'Dakshin Para, Ashulia, Savar, Dhaka',
    latitude: 23.89035,
    longitude: 90.32985,
    offsets: '1,0,1,0,2,0',
  ),
  NearbyMasjidSeed(
    name: 'Chairman Bari Jame Masjid',
    address: 'Chairman Bari, Ashulia, Savar, Dhaka',
    latitude: 23.9026,
    longitude: 90.32633,
    offsets: '0,0,2,1,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Sardar Bari Jame Masjid',
    address: 'Sardar Bari, Ashulia, Savar, Dhaka',
    latitude: 23.89905,
    longitude: 90.32861,
    offsets: '1,0,0,0,0,0',
  ),
  NearbyMasjidSeed(
    name: 'Khejur Bagan Jame Masjid',
    address: 'Khejur Bagan, Ashulia, Savar, Dhaka',
    latitude: 23.89154,
    longitude: 90.32672,
    offsets: '0,0,1,1,2,0',
  ),
  NearbyMasjidSeed(
    name: 'Baitun Noor Jame Masjid',
    address: 'Ashulia, Savar, Dhaka',
    latitude: 23.89047,
    longitude: 90.32215,
    offsets: '1,0,2,0,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Baitul Falah Somir Uddin Dewan Jame Masjid',
    address: 'Ashulia, Savar, Dhaka',
    latitude: 23.90973,
    longitude: 90.31964,
    offsets: '0,0,0,1,0,0',
  ),
  NearbyMasjidSeed(
    name: 'Zirabo Darus Salam Jame Masjid',
    address: 'Zirabo, Ashulia, Savar, Dhaka',
    latitude: 23.91346,
    longitude: 90.31829,
    offsets: '1,0,1,1,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Talbag Jame Masjid',
    address: 'Talbag, Ashulia, Savar, Dhaka',
    latitude: 23.91524,
    longitude: 90.31275,
    offsets: '0,0,2,0,2,0',
  ),
  // ---------------- Uttara ----------------
  NearbyMasjidSeed(
    name: 'Gausul Azam Jame Masjid',
    address: 'Sector 13, Uttara, Dhaka 1230',
    latitude: 23.87179,
    longitude: 90.38806,
    offsets: '1,0,1,0,0,0',
  ),
  NearbyMasjidSeed(
    name: 'Uttara Sector 14 Kabarsthan Masjid',
    address: 'Road 21, Sector 14, Uttara, Dhaka 1230',
    latitude: 23.86385,
    longitude: 90.38543,
    offsets: '0,0,2,1,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Abdullahpur Jame Masjid',
    address: 'Abdullahpur, Uttara, Dhaka 1230',
    latitude: 23.87936,
    longitude: 90.39502,
    offsets: '1,0,0,1,2,0',
  ),
  NearbyMasjidSeed(
    name: 'Sluice Gate Jame Masjid',
    address: 'Sluice Gate, Uttara, Dhaka 1230',
    latitude: 23.87985,
    longitude: 90.39194,
    offsets: '0,0,1,0,1,0',
  ),
  NearbyMasjidSeed(
    name: 'Haji Camp Jame Masjid',
    address: 'Ashkona Haji Camp, near Uttara Sector 1, Dhaka',
    latitude: 23.85053,
    longitude: 90.41152,
    offsets: '1,0,2,1,0,0',
  ),
  NearbyMasjidSeed(
    name: 'Biman Bandar (Airport) Jame Masjid',
    address: 'Airport Road, near Uttara Sector 1, Dhaka',
    latitude: 23.8503,
    longitude: 90.40576,
    offsets: '0,0,0,0,2,0',
  ),
  // ---------------- Bashundhara ----------------
  NearbyMasjidSeed(
    name: 'Bashundhara C Block Jame Masjid',
    address: 'Road 5/B, Block C, Bashundhara R/A, Dhaka',
    latitude: 23.81973,
    longitude: 90.42605,
    offsets: '1,0,1,1,2,0',
  ),
  NearbyMasjidSeed(
    name: 'Matbar Bari Jame Masjid',
    address: 'Block B, Bashundhara R/A, Dhaka',
    latitude: 23.81212,
    longitude: 90.42416,
    offsets: '0,0,2,0,0,0',
  ),
  NearbyMasjidSeed(
    name: 'Kuril Biswa Road Railgate Jame Masjid',
    address: 'Kuril, near Bashundhara R/A, Dhaka',
    latitude: 23.82127,
    longitude: 90.41935,
    offsets: '1,0,0,1,1,0',
  ),
];

// ---------------- Ashulia (real times) ----------------

/// A masjid whose real jamaat times the user collected. It is added to the
/// Jamaat Times screen once, with these times (not estimates), and the
/// estimated masjids above are modelled on it.
const String referenceMasjidName = 'Ashulia Bazar Kendrio Jame Masjid';
const String referenceMasjidAddress = 'Ashulia Bazar, Ashulia, Savar, Dhaka';

/// The general Ashulia area: the masjid's exact spot was not found on a map.
const double referenceMasjidLatitude = 23.90;
const double referenceMasjidLongitude = 90.32;

/// Its jamaat times ("HH:mm": fajr, dhuhr, asr, maghrib, isha), as collected
/// in December 2026. Update these when the masjid changes its times; the
/// estimated masjids follow them.
const List<String> referenceJamaat = [
  '05:50',
  '13:15',
  '16:00',
  '17:25',
  '19:50',
];

/// Friday jamaat for every masjid in this list.
const String referenceJumuah = '13:30';

/// The times an estimated masjid can have, in minutes from [referenceJamaat]
/// (fajr, dhuhr, asr, maghrib, isha). Masjids here change times in 5-minute
/// steps, so every choice is a multiple of 5 and within 10 minutes.
const List<List<int>> estimateSteps = [
  [0, -5], // Fajr: 5:50 or 5:45, never later
  [0], // Dhuhr: 1:15 everywhere
  [0, 5, 10], // Asr: 4:00, 4:05 or 4:10, never earlier
  [0, 5], // Maghrib: 5:25 or 5:30
  [-5, 0, 5], // Isha: 7:45, 7:50 or 7:55
];

/// The masjid as a row for the Jamaat Times screen.
Masjid referenceMasjid() => Masjid(
  name: referenceMasjidName,
  address: referenceMasjidAddress,
  fajr: referenceJamaat[0],
  dhuhr: referenceJamaat[1],
  asr: referenceJamaat[2],
  maghrib: referenceJamaat[3],
  isha: referenceJamaat[4],
  jumuah: referenceJumuah,
  latitude: referenceMasjidLatitude,
  longitude: referenceMasjidLongitude,
  mapsUrl:
      'https://www.google.com/maps/search/?api=1'
      '&query=${Uri.encodeComponent('$referenceMasjidName, Ashulia, Savar')}',
);
