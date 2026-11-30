import 'package:url_launcher/url_launcher.dart';

class NearbyMosqueService {
  /// Opens Google Maps with a "mosque" search around the phone's
  /// current location. Falls back to the Maps website in the browser
  /// if the Maps app can't handle it. Returns false if both fail.
  static Future<bool> openNearbyMosques() async {
    // 1) Maps app directly (geo intent)
    final geoUri = Uri.parse('geo:0,0?q=${Uri.encodeComponent('nearby mosque')}');
    try {
      if (await launchUrl(geoUri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {}

    // 2) Fallback: Google Maps website search
    final webUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('mosque near me')}',
    );
    try {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}