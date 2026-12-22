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
import 'screens/ask_nur_screen.dart';
import 'notifications/notification_service.dart';
import 'notifications/alert_scheduler.dart';
import 'widgets/prayer_settings_sheet.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/nur_ui.dart';
import 'theme/app_theme.dart';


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
      title: kAppName,
      builder: (context, child) => SafeArea(
        top: false, // AppBars and the dashboard header handle the top themselves
        child: child!,
      ),
      theme: buildAppTheme(),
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
  String _currentPrayerText = '';
  String _currentPrayer = ''; // highlighted in the header's prayer row
  // Today's prayer times, kept so the two lines above stay up to date.
  Map<String, DateTime?> _todayTimes = {};
  
  Map<String, String> _prayerTimesStr = {
    'Fajr': '--:--', 'Sunrise': '--:--', 'Dhuhr': '--:--', 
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
        if (_todayTimes.isNotEmpty) _calculateNextPrayerText(_todayTimes);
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
            'Fajr': fajr != null ? DateFormat('h:mm').format(fajr) : '--:--',
            'Sunrise': sunrise != null ? DateFormat('h:mm').format(sunrise) : '--:--',
            'Dhuhr': zuhr != null ? DateFormat('h:mm').format(zuhr) : '--:--',
            'Asr': asr != null ? DateFormat('h:mm').format(asr) : '--:--',
            'Maghrib': maghrib != null ? DateFormat('h:mm').format(maghrib) : '--:--',
            'Isha': isha != null ? DateFormat('h:mm').format(isha) : '--:--',
          };

          _todayTimes = {
            'Fajr': fajr, 'Sunrise': sunrise, 'Dhuhr': zuhr,
            'Asr': asr, 'Maghrib': maghrib, 'Isha': isha,
          };
          _calculateNextPrayerText(_todayTimes);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentLocation = 'Location unavailable';
          _nextPrayerText = 'Unable to calculate times';
          _currentPrayerText = '';
          _todayTimes = {};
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

  /// Sets the "Currently it's ... time" and "Next prayer is ... away" lines.
  void _calculateNextPrayerText(Map<String, DateTime?> orderedTimes) {
    DateTime now = DateTime.now();
    DateTime? nextPrayerTime;

    // The current waqt is the last one that has started. Before Fajr it is
    // still last night's Isha. Between sunrise and Dhuhr there is no prayer.
    String current = 'Isha';
    for (final entry in orderedTimes.entries) {
      if (entry.value != null && !entry.value!.isAfter(now)) current = entry.key;
    }
    _currentPrayer = current;
    _currentPrayerText = current == 'Sunrise'
        ? 'Currently no prayer time (after sunrise)'
        : "Currently it's $current time";
    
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
  static const Color _teal = AppColors.primary;
  static const Color _errorRed = Color(0xFFFFB4AB);

  // How far the white features sheet slides up over the teal header.
  static const double _sheetOverlap = 28;

  // The six times shown in the header, with an icon for each.
  static const List<(String, String)> _prayerIcons = [
    ('Fajr', 'assets/icons/moon.svg'),
    ('Sunrise', 'assets/icons/sunrise.svg'),
    ('Dhuhr', 'assets/icons/sun.svg'),
    ('Asr', 'assets/icons/sun.svg'),
    ('Maghrib', 'assets/icons/sunset.svg'),
    ('Isha', 'assets/icons/moon.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    // Only bump sizes up on tablets; phones (portrait or landscape) keep original sizes
    final scale = mq.size.shortestSide >= 600 ? 1.3 : 1.0;

    return Scaffold(
      backgroundColor: AppColors.background,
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
                // Teal header with the mosque skyline
                NurHeaderBackground(
                  showMoon: true,
                  skylineHeight: 90 * scale,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    mq.padding.top + 14,
                    20,
                    20 + _sheetOverlap,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: _buildHeaderContent(scale),
                    ),
                  ),
                ),

                // Light sheet that slides up over the header
                Transform.translate(
                  offset: const Offset(0, -_sheetOverlap),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(kPagePadding, 12, kPagePadding, 0),
                          child: Column(
                            children: [
                              const NurSheetHandle(),
                              const SizedBox(height: 14),
                              _buildToolsCard(scale),
                              const SizedBox(height: 16),
                              _buildAskNurCard(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0,),
    );
  }

  // ---------- Header (date, location, time, prayer row) ----------

  Widget _buildHeaderContent(double scale) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Date and location on the left, alarms on the right
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateToggle(scale),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/location.svg',
                        width: 15 * scale,
                        height: 15 * scale,
                        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      ),
                      SizedBox(width: 5 * scale),
                      Flexible(
                        child: Text(
                          _currentLocation,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15 * scale,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: Colors.white.withValues(alpha: 0.18),
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: IconButton(
                tooltip: 'Alarms & notifications',
                icon: SvgPicture.asset(
                  'assets/icons/bell.svg',
                  width: 22 * scale,
                  height: 22 * scale,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 22 * scale),
        if (_currentPrayerText.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 5 * scale),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentPrayerText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.5 * scale,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
              ),
            ),
          ),
        SizedBox(height: 6 * scale),
        Text(
          _currentTime,
          style: TextStyle(
            color: Colors.white,
            fontSize: 50 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            fontFamily: 'Inter',
          ),
        ),
        Text(
          _nextPrayerText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
            fontFamily: 'Inter',
          ),
        ),
        if (_usingDefaultLocation) ...[
          const SizedBox(height: 6),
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
        SizedBox(height: 22 * scale),
        // Six prayer times; the current one is highlighted
        Row(
          children: [
            for (final (name, icon) in _prayerIcons)
              Expanded(
                child: _buildPrayerTimeCol(name, icon, _prayerTimesStr[name]!, scale),
              ),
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
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, ?current],
          ),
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
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13 * scale,
              fontWeight: FontWeight.w500,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerTimeCol(String name, String icon, String time, double scale) {
    final isCurrent = name == _currentPrayer;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: EdgeInsets.symmetric(vertical: 10 * scale),
      decoration: BoxDecoration(
        color: isCurrent ? Colors.white.withValues(alpha: 0.22) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5 * scale,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
          SizedBox(height: 6 * scale),
          SvgPicture.asset(
            icon,
            width: 22 * scale,
            height: 22 * scale,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          SizedBox(height: 6 * scale),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              time,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13 * scale,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Features (always 3 x 2) ----------

  Widget _buildToolsCard(double scale) {
    return NurCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const NurSectionTitle('All Features', padding: EdgeInsets.fromLTRB(6, 0, 6, 16)),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 104 * scale,
              mainAxisSpacing: 12,
              crossAxisSpacing: 8,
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
        ],
      ),
    );
  }

  /// Full-width entry to Ask Nur, below the six features.
  Widget _buildAskNurCard() {
    return NurCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AskNurScreen()),
      ),
      child: Row(
        children: [
          const NurIconBadge(asset: 'assets/icons/quran.svg', size: 50),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ask Nur',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    fontFamily: 'Inter',
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Answers from the Quran & Hadith',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(color: _teal, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
          ),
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
    return NurFeatureTile(
      label: title,
      asset: iconPath,
      scale: scale,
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
    );
  }
}