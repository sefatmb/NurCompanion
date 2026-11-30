import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';
import 'services/location_service.dart';
import 'services/prayer_time_service.dart';
import 'services/prayer_settings.dart';
import 'services/nearby_mosque_service.dart';
import 'services/location_access.dart';
import 'screens/prayer_times_screen.dart';
import 'screens/athkar_selection_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/masjid_timings_screen.dart';
import 'screens/notification_settings_screen.dart';
import 'screens/duas_list_screen.dart';
import 'screens/splash_screen.dart';
import 'notifications/notification_service.dart';
import 'notifications/alert_scheduler.dart';
import 'widgets/prayer_settings_sheet.dart';
import 'widgets/app_bottom_nav.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  HijriCalendar.setLocal('en'); 

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Muslim Pro',
      builder: (context, child) => SafeArea(
        top: false, // AppBars and the dashboard header handle the top themselves
        child: child!,
      ),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto', 
      ),
      home: SplashScreen(
        next: const DashboardScreen(),
        onStart: () async {
          await NotificationService.instance.init();
          AlertScheduler.rescheduleAll();
        },
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver{
  late Timer _timer;
  
  // Custom Services
  final _locationService = LocationService();
  final _prayerService = PrayerTimeService();
  final Geocoding _geocoding = Geocoding();
  PrayerSettings _settings = const PrayerSettings();
  
  // Dynamic Variables
  String _currentTime = '';
  String _currentLocation = 'Locating...'; 
  bool _showHijri = false;
  bool _usingDefaultLocation = false;
  LocationIssue? _locationIssue; // Gregorian by default
  Timer? _dateToggleTimer;

  String get _gregorianText => DateFormat('dd MMMM yyyy').format(DateTime.now());
  String get _hijriText => HijriCalendar.now().toFormat("dd MMMM yyyy AH");
  String _nextPrayerText = 'Calculating next prayer...';
  
  Map<String, String> _prayerTimesStr = {
    'Fazr': '--:--', 'Sunrise': '--:--', 'Zuhr': '--:--', 
    'Asr': '--:--', 'Maghrib': '--:--', 'Isha': '--:--',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    prayerSettingsChanged.addListener(_loadDashboardData);
    _updateTime();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDashboardData();
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
    _startDateAutoToggle();
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateFormat('h:mm a').format(DateTime.now());
      });
    }
  }

  Future<String> _getPlaceName(double lat, double lng) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 5));
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[];
        for (final s in [p.subLocality, p.locality, p.administrativeArea]) {
          if (s != null && s.isNotEmpty && !parts.contains(s)) parts.add(s);
        }
        if (parts.isNotEmpty) return parts.take(2).join(', ');
      }
    } catch (_) {}
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  DateTime? _extractTime(Map<String, DateTime> times, List<String> possibleKeys) {
    for (final e in times.entries) {
      if (possibleKeys.contains(e.key.toLowerCase())) return e.value;
    }
    return null;
  }

  Future<void> _loadDashboardData() async {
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
        placeName = await _getPlaceName(lat, lng);
      } catch (_) {
        // No location (not allowed, GPS off...): show default times
        usedDefault = true;
        issue = await LocationAccess.check();
        lat = LocationAccess.fallbackLat;
        lng = LocationAccess.fallbackLng;
        placeName = LocationAccess.fallbackName;
      }

      final Map<String, DateTime> times =
          _prayerService.getTodayTimes(lat, lng, _settings);

      final fajr = _extractTime(times, ['fajr', 'fazr']);
      final sunrise = _extractTime(times, ['sunrise']);
      final zuhr = _extractTime(times, ['zuhr', 'dhuhr']);
      final asr = _extractTime(times, ['asr']);
      final maghrib = _extractTime(times, ['maghrib']);
      final isha = _extractTime(times, ['isha']);

      if (mounted) {
        setState(() {
          _currentLocation = placeName;
          _usingDefaultLocation = usedDefault;
          _locationIssue = issue;

          _prayerTimesStr = {
            'Fazr': fajr != null ? DateFormat('h:mm').format(fajr) : '--:--',
            'Sunrise': sunrise != null ? DateFormat('h:mm').format(sunrise) : '--:--',
            'Zuhr': zuhr != null ? DateFormat('h:mm').format(zuhr) : '--:--',
            'Asr': asr != null ? DateFormat('h:mm').format(asr) : '--:--',
            'Maghrib': maghrib != null ? DateFormat('h:mm').format(maghrib) : '--:--',
            'Isha': isha != null ? DateFormat('h:mm').format(isha) : '--:--',
          };

          _calculateNextPrayerText({
            'Fazr': fajr, 'Sunrise': sunrise, 'Zuhr': zuhr,
            'Asr': asr, 'Maghrib': maghrib, 'Isha': isha,
          });
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentLocation = 'Location unavailable';
          _nextPrayerText = 'Unable to calculate times';
        });
      }
    }
  }

  bool get _needsLocationHelp => LocationAccess.needsHelp(_locationIssue);

  String get _locationHelpText {
    if (_locationIssue == LocationIssue.serviceOff) {
      return 'Location is off. Showing default times.';
    }
    if (LocationAccess.needsHelp(_locationIssue)) {
      return 'Location premissions disabled. Showing default times.';
    }
    return "Couldn't get your location. Showing default times.";
  }

  Future<void> _enableLocation() async {
    final granted = await LocationAccess.enable();
    if (granted) {
      _loadDashboardData();
    } else {
      final issue = await LocationAccess.check();
      if (mounted) setState(() => _locationIssue = issue);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _retryIfLocationFixed();
  }

  // Back from settings: reload only if location works now (this never
  // shows a permission popup by itself)
  Future<void> _retryIfLocationFixed() async {
    if (!_usingDefaultLocation) return;
    if (await LocationAccess.check() == LocationIssue.none) {
      _loadDashboardData();
    }
  }

  Widget _buildEnableLocationButton(double scale) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: _teal,
        padding: EdgeInsets.symmetric(
          horizontal: 14 * scale,
          vertical: 8 * scale,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        textStyle: TextStyle(
          fontSize: 12 * scale,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      onPressed: _enableLocation,
      icon: SvgPicture.asset(
        'assets/icons/location.svg',
        width: 16 * scale,
        height: 16 * scale,
        colorFilter: const ColorFilter.mode(_teal, BlendMode.srcIn),
      ),
      label: Text(LocationAccess.buttonLabel(_locationIssue)),
    );
  }

  /// Pull-down refresh: update the clock, recalculate location and prayer
  /// times, and reschedule alerts. It doesn't restart the app.
  Future<void> _onRefresh() async {
    _updateTime();
    await _loadDashboardData();
    AlertScheduler.rescheduleAll();
  }

  void _calculateNextPrayerText(Map<String, DateTime?> orderedTimes) {
    DateTime now = DateTime.now();
    DateTime? nextPrayerTime;
    
    for (var entry in orderedTimes.entries) {
      if (entry.value != null && entry.value!.isAfter(now)) {
        nextPrayerTime = entry.value;
        break;
      }
    }
    
    if (nextPrayerTime != null) {
      final diff = nextPrayerTime.difference(now);
      if (diff.inMinutes > 60) {
        _nextPrayerText = 'Next prayer is ${diff.inHours}h ${diff.inMinutes % 60}m away';
      } else {
        _nextPrayerText = 'Next prayer is ${diff.inMinutes} minutes away';
      }
    } else {
      _nextPrayerText = 'Next prayer waqt starts tomorrow';
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _dateToggleTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    prayerSettingsChanged.removeListener(_loadDashboardData);
    super.dispose();    
  }

  void _startDateAutoToggle() {
    _dateToggleTimer?.cancel();
    _dateToggleTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() => _showHijri = !_showHijri);
      }
    });
  }

  void _onDateTapped() {
    setState(() => _showHijri = !_showHijri);
    _startDateAutoToggle(); // restart the 5 second countdown
  }

  // ---------- Responsive layout ----------
  static const Color _teal = Color(0xFF336B79);
  static const Color _cream = Color(0xFFF7F4EB);
  static const Color _errorRed = Color(0xFFFF8A80);
  static const double _cardOverlap = 40;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    // Only bump sizes up on tablets; phones (portrait or landscape) keep original sizes
    final scale = mq.size.shortestSide >= 600 ? 1.3 : 1.0;

    return Scaffold(
      backgroundColor: _cream,
      body: TabSwipe(
        currentIndex: 0,
        child: RefreshIndicator(
          color: _teal,
          backgroundColor: Colors.white,
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Teal header
                Container(
                  width: double.infinity,
                  color: _teal,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    mq.padding.top + 20,
                    20,
                    20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: _buildHeaderContent(scale),
                    ),
                  ),
                ),

                // White tools card overlapping the header
                Stack(
                  children: [
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: _cardOverlap,
                      child: ColoredBox(
                        color: _teal,
                      ),
                    ),

                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            24,
                          ),
                          child: _buildToolsCard(scale),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0,),
    );
  }

  // ---------- Header (location, dates, time, prayer row) ----------

  Widget _buildHeaderContent(double scale) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/location.svg',
                      width: 16 * scale,
                      height: 16 * scale,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 6 * scale),
                    Flexible(
                      child: Text(
                        _currentLocation,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/bell.svg',
                width: 28 * scale,
                height: 28 * scale,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildDateToggle(scale),
        Text(
          _currentTime,
          style: TextStyle(
              color: Colors.white,
              fontSize: 48 * scale,
              fontWeight: FontWeight.w400,
              fontFamily: 'Inter'),
        ),
        Text(
          _nextPrayerText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inter',
          ),
        ),
        if (_usingDefaultLocation) ...[
          const SizedBox(height: 4),
          Text(
            _locationHelpText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _errorRed,
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          if (_needsLocationHelp) ...[
            const SizedBox(height: 10),
            _buildEnableLocationButton(scale),
          ],
        ],
        SizedBox(height: _usingDefaultLocation ? 14 : 24),
        const Divider(color: Colors.white30, thickness: 1),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final name in const ['Fazr', 'Sunrise', 'Zuhr', 'Asr', 'Maghrib', 'Isha'])
              Expanded(child: _buildPrayerTimeCol(name, _prayerTimesStr[name]!, scale)),
          ],
        ),
      ],
    );
  }

  Widget _buildDateToggle(double scale) {
    final key = ValueKey<bool>(_showHijri);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onDateTapped,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        child: ClipRect(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              final isIncoming = child.key == key;
              // Incoming text rises from below; outgoing text slides up and out
              final offset = Tween<Offset>(
                begin: isIncoming ? const Offset(0, 0.6) : const Offset(0, -0.6),
                end: Offset.zero,
              ).animate(animation);
              return SlideTransition(
                position: offset,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Text(
              _showHijri ? _hijriText : _gregorianText,
              key: key,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18 * scale,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerTimeCol(String name, String time, double scale) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(name,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 13 * scale,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter')
           ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(time,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter')),
        ),
      ],
    );
  }

  // ---------- Tools card (grid adapts to available width) ----------

    Widget _buildToolsCard(double scale) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              offset: const Offset(0, 5)),
        ],
      ),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // always 3 x 2
          mainAxisExtent: 100 * scale,
          mainAxisSpacing: 16,
          crossAxisSpacing: 10,
        ),
        children: [
          _buildGridItem(context, 'Prayer Times', 'assets/icons/prayer_times.svg', const PrayerTimesScreen(), scale),
          _buildGridItem(context, 'Zikr', 'assets/icons/tasbeeh.svg', const AthkarSelectionScreen(), scale),
          _buildGridItem(context, 'Jamaat Times', 'assets/icons/mosque.svg', const MasjidTimingsScreen(), scale),
          _buildGridItem(context, 'Nearby Mosques', 'assets/icons/nearby.svg', null, scale, isMosqueTool: true),
          _buildGridItem(context, 'Qibla', 'assets/icons/qibla.svg', const QiblaScreen(), scale),
          _buildGridItem(context, 'Duas', 'assets/icons/dua.svg', const DuasListScreen(), scale),
        ],
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context,
    String title,
    String iconPath,
    Widget? targetScreen,
    double scale, {
    bool isMosqueTool = false,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        if (isMosqueTool) {
          final messenger = ScaffoldMessenger.of(context);
          final opened = await NearbyMosqueService.openNearbyMosques();
          if (!opened) {
            messenger.showSnackBar(const SnackBar(
                content: Text('Could not open Google Maps. Check your internet connection.')));
          }
        } else if (targetScreen != null) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => targetScreen),
          );
          if (mounted) {
            _loadDashboardData();
          }
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 40 * scale,
            height: 40 * scale,
            colorFilter: const ColorFilter.mode(Color(0xFFA57D5C), BlendMode.srcIn),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12 * scale, color: Colors.black87, fontFamily: 'Kay Pho Du'),
          ),
        ],
      ),
    );
  }
}