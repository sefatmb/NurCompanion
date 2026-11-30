import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../services/location_service.dart';
import '../services/prayer_time_service.dart';
import '../services/prayer_tracker_service.dart';
import '../services/prayer_settings.dart';
import '../services/location_access.dart';
import 'package:geocoding/geocoding.dart';
import '../notifications/alert_scheduler.dart';
import 'notification_settings_screen.dart';
import '../notifications/alert_type_settings.dart';
import '../widgets/prayer_settings_sheet.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _textDark = Color(0xFF1F1F1F);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _timeStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _headingStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _teal,
  fontFamily: 'Inter',
);

// ===================================================================
// ICONS
// Every icon on this screen is listed here. To use your own svg, add
//   svg: 'assets/icons/your_file.svg'
// to that line. Without it, the Material icon is used.
// (svgs are tinted automatically, so single-colour svgs work best)
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

// App bar
const _AppIcon _backIcon = _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _alarmIcon = _AppIcon(Icons.alarm,svg: 'assets/icons/bell.svg');
const _AppIcon _settingsIcon = _AppIcon(Icons.tune,svg: 'assets/icons/settings.svg');

// Header and misc
const _AppIcon _locationIcon = _AppIcon(Icons.location_on_outlined, svg: 'assets/icons/location.svg');
const _AppIcon _checkIcon = _AppIcon(Icons.check, svg: 'assets/icons/check.svg');
const _AppIcon _errorIcon = _AppIcon(Icons.location_off_outlined, svg: 'assets/icons/location_off.svg');
const _AppIcon _defaultPrayerIcon = _AppIcon(Icons.access_time, svg: 'assets/icons/clock.svg');

// The five prayers (key = lowercase prayer name)
const Map<String, _AppIcon> _prayerIcons = {
  'fajr': _AppIcon(Icons.wb_twilight,svg: 'assets/icons/sunrise.svg'),
  'dhuhr': _AppIcon(Icons.wb_sunny_outlined,svg: 'assets/icons/sun.svg'),
  'asr': _AppIcon(Icons.wb_cloudy_outlined,svg: 'assets/icons/cloud.svg'),
  'maghrib': _AppIcon(Icons.nights_stay_outlined,svg: 'assets/icons/sunset.svg'),
  'isha': _AppIcon(Icons.bedtime_outlined,svg: 'assets/icons/moon.svg'),
};

// Sun and Fasting rows (key = the row label shown on screen)
const Map<String, _AppIcon> _extraIcons = {
  'Sunrise': _AppIcon(Icons.light_mode_outlined,svg: 'assets/icons/sunrise.svg'),
  'Sunset': _AppIcon(Icons.wb_twilight,svg: 'assets/icons/sunset.svg'),
  'Sehri ends': _AppIcon(Icons.nightlight_round,svg: 'assets/icons/utensils.svg'),
  'Iftar': _AppIcon(Icons.restaurant,svg: 'assets/icons/glass.svg'),
};

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(_AppIcon icon, {required double size, required Color color}) {
  final svg = icon.svg;
  if (svg == null) {
    return Icon(icon.fallback, size: size, color: color);
  }
  return SvgPicture.asset(
    svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen>
    with WidgetsBindingObserver {
  final _locationService = LocationService();
  final _prayerService = PrayerTimeService();
  final Geocoding geocoding = Geocoding();

  bool _loading = true;
  bool _usingDefault = false;
  String? _error;
  LocationIssue? _issue;
  String _locationText = '';
  Map<String, DateTime> _times = {};
  Map<String, bool> _done = {};
  PrayerSettings _settings = const PrayerSettings();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _loading) return;

    if (_usingDefault) _retryIfLocationFixed();
    if (_times.isEmpty) return;

    // New calendar day since the times were loaded: reload everything.
    // Otherwise just re-check the tracking day (we may have crossed Fajr).
    if (DateUtils.isSameDay(_times.values.first, DateTime.now())) {
      _refreshTracker();
    } else {
      _load();
    }
  }

  DateTime? _fajrTime(Map<String, DateTime> times) {
    for (final e in times.entries) {
      if (e.key.toLowerCase() == 'fajr') return e.value;
    }
    return null;
  }

  Future<void> _refreshTracker() async {
    final fajr = _fajrTime(_times);
    if (fajr == null) return;
    final done = await PrayerTrackerService.load(DateTime.now(), fajr);
    if (mounted) setState(() => _done = done);
  }

  Future<void> _toggle(String name) async {
    final id = name.toLowerCase();
    final value = !(_done[id] ?? false);
    setState(() => _done[id] = value);
    await PrayerTrackerService.setDone(id, value);
  }

  Future<String> _getPlaceName(double lat, double lng) async {
    try {
      final placemarks = await geocoding
          .placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 5));
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[];
        for (final s in [p.subLocality, p.locality, p.administrativeArea]) {
          if (s != null && s.isNotEmpty && !parts.contains(s)) parts.add(s);
        }
        // Keep it short: neighborhood + city, or city + region if neighborhood is missing
        if (parts.isNotEmpty) return parts.take(2).join(', ');
      }
    } catch (_) {
      // offline, timeout, or no geocoder available: fall through to coordinates
    }
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _settings = await PrayerSettings.load();

      double lat;
      double lng;
      String placeName;
      LocationIssue? issue; // stays null when the location worked
      var usedDefault = false;

      try {
        final position = await _locationService.getCurrentPosition();
        lat = position.latitude;
        lng = position.longitude;
        await LastLocation.save(lat, lng);
        placeName = await _getPlaceName(lat, lng);
      } catch (_) {
        // No location (not allowed, GPS off...): show default times.
        // The default place is NOT saved, so alarms never use it.
        usedDefault = true;
        issue = await LocationAccess.check();
        lat = LocationAccess.fallbackLat;
        lng = LocationAccess.fallbackLng;
        placeName = LocationAccess.fallbackName;
      }

      final times = _prayerService.getTodayTimes(lat, lng, _settings);
      final fajr = _fajrTime(times);
      final done = fajr == null
          ? <String, bool>{}
          : await PrayerTrackerService.load(DateTime.now(), fajr);
      if (!mounted) return;
      setState(() {
        _times = times;
        _done = done;
        _locationText = placeName;
        _usingDefault = usedDefault;
        _issue = issue;
        _loading = false;
      });
      if (!usedDefault) AlertScheduler.rescheduleAll();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _openAlarms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationSettingsScreen(
          focusType: AlertTypeIds.waqt,
        ),
      ),
    );
  }

  Future<void> _enableLocation() async {
    final granted = await LocationAccess.enable();
    if (granted) {
      _load();
    } else {
      final issue = await LocationAccess.check();
      if (mounted) setState(() => _issue = issue);
    }
  }

  // Back from settings: reload only if location works now (this never
  // shows a permission popup by itself)
  Future<void> _retryIfLocationFixed() async {
    if (await LocationAccess.check() == LocationIssue.none) _load();
  }

  Future<void> _openSettings() async {
    final applied = await showPrayerSettingsSheet(context);
    if (applied) _load();
  }

  // ---------- Styling pieces ----------

  /// White rounded card with the app's soft shadow.
  Widget _card({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Cream round badge with a brown icon (same as the notifications screen).
  Widget _badge(_AppIcon icon) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: _cream, shape: BoxShape.circle),
      child: _iconWidget(icon, size: 22, color: _brown),
    );
  }

  Widget _buildTick(bool done, VoidCallback onTap) {
    return InkResponse(
      onTap: onTap,
      radius: 26,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? _teal : Colors.transparent,
          border: Border.all(color: _teal, width: 2),
        ),
        child: done
            ? _iconWidget(_checkIcon, size: 20, color: Colors.white)
            : null,
      ),
    );
  }

  /// Teal header card: date, location and calculation method.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _teal,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('EEEE, d MMMM y').format(DateTime.now()),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _iconWidget(_locationIcon, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _locationText,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Method: ${_settings.methodName} · ${_settings.hanafi ? "Hanafi" : "Standard"} Asr',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  /// One of the five tracked prayers: badge, name, time, tick.
  Widget _buildPrayerCard(String name, DateTime time) {
    final id = name.toLowerCase();
    return _card(
      child: Row(
        children: [
          _badge(_prayerIcons[id] ?? _defaultPrayerIcon),
          const SizedBox(width: 14),
          Expanded(child: Text(name, style: _titleStyle)),
          Text(DateFormat.jm().format(time), style: _timeStyle),
          const SizedBox(width: 14),
          _buildTick(_done[id] ?? false, () => _toggle(name)),
        ],
      ),
    );
  }

  /// Extra times (no tracker circles) under their own heading, one card each.
  Widget _buildExtraSection(String heading, Map<String, DateTime?> rows) {
    final entries = rows.entries.where((e) => e.value != null).toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 4, 12),
          child: Text(heading, style: _headingStyle),
        ),
        for (final e in entries)
          _card(
            child: Row(
              children: [
                _badge(_extraIcons[e.key] ?? _defaultPrayerIcon),
                const SizedBox(width: 14),
                Expanded(child: Text(e.key, style: _titleStyle)),
                Text(DateFormat.jm().format(e.value!), style: _timeStyle),
              ],
            ),
          ),
      ],
    );
  }

  /// "Prayer" on the left, "Tracker" over the tick buttons on the right.
  Widget _buildPrayerHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
      child: Row(
        children: [
          const Expanded(child: Text('Prayer', style: _headingStyle)),
          Text(
            'Tracker',
            style: _headingStyle.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: _card(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _iconWidget(_errorIcon, size: 40, color: _brown),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: _titleStyle,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed:
                      LocationAccess.needsHelp(_issue) ? _enableLocation : _load,
                  child: Text(
                    LocationAccess.needsHelp(_issue)
                        ? LocationAccess.buttonLabel(_issue)
                        : 'Try again',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Shown at the very top while default times are on screen.
  Widget _buildLocationBanner() {
    final needsHelp = LocationAccess.needsHelp(_issue);
    final message = _issue == LocationIssue.serviceOff
        ? 'Location is turned off. Showing default times.'
        : needsHelp
            ? 'Location access is disabled. Showing default times.'
            : "Couldn't get your location. Showing default times.";

    return _card(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _iconWidget(_errorIcon, size: 36, color: _brown),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: _titleStyle),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: needsHelp ? _enableLocation : _load,
            child: Text(
              needsHelp ? LocationAccess.buttonLabel(_issue) : 'Try again',
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Prayer Times'),
        centerTitle: true,
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        leading: IconButton(
          icon: _iconWidget(_backIcon, size: 24, color: Colors.white),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: _iconWidget(_alarmIcon, size: 24, color: Colors.white),
            tooltip: 'Alarms',
            onPressed: _openAlarms,
          ),
          IconButton(
            icon: _iconWidget(_settingsIcon, size: 24, color: Colors.white),
            tooltip: 'Calculation settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : _error != null
              ? _buildError()
              : Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                      children: [
                        if (_usingDefault) _buildLocationBanner(),
                        _buildHeader(),
                        _buildPrayerHeading(),
                        ..._times.entries
                            .where((e) => PrayerTrackerService.prayers
                                .contains(e.key.toLowerCase()))
                            .map((e) => _buildPrayerCard(e.key, e.value)),
                        _buildExtraSection('Sun', {
                          'Sunrise': _times['Sunrise'],
                          'Sunset': _times['Sunset'],
                        }),
                        _buildExtraSection('Fasting', {
                          'Sehri ends': _times['Fajr'],
                          'Iftar': _times['Maghrib'],
                        }),
                      ],
                    ),
                  ),
                ),
    );
  }
}