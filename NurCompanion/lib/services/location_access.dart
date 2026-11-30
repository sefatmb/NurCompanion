import 'package:geolocator/geolocator.dart';

/// Why the location can't be used right now.
enum LocationIssue {
  /// Nothing is wrong with permission or the GPS switch.
  none,

  /// The phone's location (GPS) switch is off.
  serviceOff,

  /// Permission not granted yet, but the system popup can still be shown.
  denied,

  /// Permission refused for good: the popup will not show any more,
  /// the only way is the app's settings page.
  deniedForever,
}

class LocationAccess {
  /// When the location can't be used, prayer times are shown for this place
  /// (Dhaka) so the screens are never empty.
  static const double fallbackLat = 23.8103;
  static const double fallbackLng = 90.4125;
  static const String fallbackName = 'Location Disabled';

  /// Finds out what (if anything) is stopping us from getting the location.
  static Future<LocationIssue> check() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationIssue.serviceOff;
    }
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      return LocationIssue.deniedForever;
    }
    if (permission == LocationPermission.denied) {
      return LocationIssue.denied;
    }
    return LocationIssue.none;
  }

  /// True when the user can do something about it (so show the button).
  static bool needsHelp(LocationIssue? issue) =>
      issue != null && issue != LocationIssue.none;

  /// Text for the button.
  static String buttonLabel(LocationIssue? issue) =>
      issue == LocationIssue.serviceOff ? 'Turn on location' : 'Enable location';

  /// What the button does:
  /// - permission can still be asked: shows the system permission popup
  /// - permission refused for good: opens this app's settings page
  /// - GPS switch off: opens the phone's location settings
  /// Returns true if the location can be used right away.
  static Future<bool> enable() async {
    switch (await check()) {
      case LocationIssue.none:
        return true;
      case LocationIssue.serviceOff:
        await Geolocator.openLocationSettings();
        return false;
      case LocationIssue.denied:
        // On Android, "denied for good" is often reported as plain "denied"
        // until a request is made. In that case the request comes back
        // instantly with no popup, so send the user to the settings page.
        final watch = Stopwatch()..start();
        final result = await Geolocator.requestPermission();
        if (result == LocationPermission.whileInUse ||
            result == LocationPermission.always) {
          return true;
        }
        if (result == LocationPermission.deniedForever &&
            watch.elapsedMilliseconds < 500) {
          await Geolocator.openAppSettings();
        }
        return false;
      case LocationIssue.deniedForever:
        await Geolocator.openAppSettings();
        return false;
    }
  }
}