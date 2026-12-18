import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import '../notifications/alert_scheduler.dart';
import '../notifications/alert_type_settings.dart';
import '../notifications/notification_service.dart';
import '../notifications/notification_sound.dart';
import '../notifications/scheduled_alert.dart';
import '../db/masjid_queries.dart';
import '../models/masjid_model.dart';

// Same palette as the dashboard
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

// Teal labels: "Notify me", "Sound", "Preview"
const TextStyle _labelTealStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w700,
  color: _teal,
  fontFamily: 'Inter',
);

// Chosen values: "At the time", "Alarm", "Azan 1"
const TextStyle _choiceStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: _textDark,
  fontFamily: 'Inter',
);

// Masjid names (teal) and their descriptions (dark)
const TextStyle _masjidNameStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _masjidSubStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: _textDark,
  fontFamily: 'Inter',
);

Widget _dropdownArrow({double size = 18, Color color = _teal}) => SvgPicture.asset(
      'assets/icons/down.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );

class _TypeUi {
  const _TypeUi({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
    required this.offsetOptions,
    this.svg,
    this.note,
  });

  final String id;
  final String title;
  final IconData icon; // fallback when there is no svg
  final String? svg; // asset path, used instead of icon when set
  final Map<String, String> items; // item id -> label
  final List<int> offsetOptions; // minutes before (negative = after)
  final String? note;
}

const Map<String, String> _prayerItems = {
  'fajr': 'Fajr',
  'dhuhr': 'Dhuhr',
  'asr': 'Asr',
  'maghrib': 'Maghrib',
  'isha': 'Isha',
};

/// To show a new notification type here, add one entry.
const List<_TypeUi> _types = [
  _TypeUi(
    id: AlertTypeIds.waqt,
    title: 'Prayer time alerts',
    icon: Icons.access_time,
    svg: 'assets/icons/prayer_times.svg',
    items: _prayerItems,
    offsetOptions: [30, 15, 10, 5, 0, -5, -10, -15, -30],
  ),
  _TypeUi(
    id: AlertTypeIds.jamaat,
    title: 'Jamaat alerts',
    icon: Icons.mosque,
    svg: 'assets/icons/mosque.svg',
    items: _prayerItems,
    offsetOptions: [60, 45, 30, 20, 15, 10, 5],
  ),
  _TypeUi(
    id: AlertTypeIds.sehri,
    title: 'Sehri reminder',
    icon: Icons.nightlight_round,
    svg: 'assets/icons/utensils.svg',
    items: {'sehri': 'Remind me for Sehri'},
    offsetOptions: [90, 75, 60, 45, 30, 20, 15, 10, 5, 0],
    note: 'Sehri ends when Fajr begins.',
  ),
  _TypeUi(
    id: AlertTypeIds.iftar,
    title: 'Iftar reminder',
    icon: Icons.restaurant,
    svg: 'assets/icons/glass.svg',
    items: {'iftar': 'Remind me for Iftar'},
    offsetOptions: [90, 75, 60, 45, 30, 20, 15, 10, 5, 0],
    note: 'Iftar is at Maghrib.',
  ),
];

String _offsetText(int m) {
  if (m == 0) return 'At the time';
  return m > 0 ? '$m min before' : '${-m} min after';
}

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, this.focusType});

  /// Which section starts expanded (an AlertTypeIds value), or null.
  final String? focusType;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  final Map<String, AlertTypeSettings> _settings = {};
  final Set<String> _expandedSections = {};
  List<Masjid> _masjids = [];
  Masjid? _alarmMasjid;
  bool _loading = true;
  late ThemeData _theme;
  ScaffoldMessengerState? _messenger;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.focusType != null) {
      _expandedSections.add(widget.focusType!);
    }
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final messenger = _messenger;
    // after this frame, because the widget tree is locked while disposing
    WidgetsBinding.instance
        .addPostFrameCallback((_) => messenger?.hideCurrentSnackBar());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system permission page: rebuild alerts so they can
    // use exact timing if that permission was just granted.
    if (state == AppLifecycleState.resumed) AlertScheduler.rescheduleAll();
  }

  Future<void> _load() async {
    for (final t in _types) {
      _settings[t.id] = await AlertSettingsStore.load(t.id);
    }

    _masjids = await MasjidQueries.getAllMasjids();
    final masjid = await SelectedMasjid.resolve();
    if (!mounted) return;
    setState(() {
      _alarmMasjid = masjid;
      _loading = false;
    });
  }

  /// Asks for the permissions alerts need. Returns false, and says why, when
  /// they are not given, so the caller can leave the switch off.
  Future<bool> _ensureAlertPermissions({bool forPreview = false}) async {
    final result = await NotificationService.instance.ensurePermissions(needExactAlarms: !forPreview);
    if (result == AlertPermission.granted) return true;
    if (!mounted) return false;

    final message = result == AlertPermission.notificationsDenied
        ? 'Allow notifications to use alerts and previews.'
        : 'Allow "Alarms & reminders" so alerts ring on time.';
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _teal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _teal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
                onPressed: () async {
                  messenger.hideCurrentSnackBar();
                  if (result == AlertPermission.exactAlarmsDenied) {
                    // straight to the "Alarms & reminders" page
                    NotificationService.instance.openExactAlarmSettings();
                  } else {
                    // straight to this app's notification settings page
                    final opened = await NotificationService.instance
                        .openNotificationSettings();
                    if (!opened) Geolocator.openAppSettings(); // fallback
                  }
                },
                child: const Text('Settings'),
              ),
            ],
          ),
        ),
      );
    return false;
  }

  Future<void> _update(
    String typeId,
    AlertTypeSettings s, {
    bool turnedOn = false,
  }) async {
    // Turning something on: ask first. If not allowed, leave it off so the
    // next tap asks again.
    if (turnedOn && !await _ensureAlertPermissions()) return;
    if (!mounted) return;

    setState(() => _settings[typeId] = s);
    await AlertSettingsStore.save(typeId, s);
    AlertScheduler.rescheduleAll();
  }

  Future<void> _preview(NotificationSound sound) async {
    // No permission, no preview: a sound with no notification can't be stopped
    if (!await _ensureAlertPermissions(forPreview: true)) return;
    await NotificationService.instance.showNow(
      ScheduledAlert(
        key: 'preview_sound',
        title: 'Sound preview',
        body: 'This is the ${sound.label.toLowerCase()} sound.',
        time: DateTime.now(),
        sound: sound,
      ),
    );
  }

  List<int> _offsetChoices(_TypeUi t, int current) {
    return {...t.offsetOptions, current}.toList()
      ..sort((a, b) => b.compareTo(a));
  }

  // ---------- Styling helpers ----------

  /// Round cream badge holding the section icon (svg if we have one).
  Widget _typeIcon(_TypeUi t) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: _cream, shape: BoxShape.circle),
      child: t.svg != null
          ? SvgPicture.asset(
              t.svg!,
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(_brown, BlendMode.srcIn),
            )
          : Icon(t.icon, color: _brown, size: 24),
    );
  }

  /// White rounded card with the dashboard's soft shadow.
  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }

  Widget _typeCard(_TypeUi t) {
    final s = _settings[t.id]!;

    // Jamaat alerts also get a Jumu'ah row when the alarm masjid has one.
    final items = Map<String, String>.from(t.items);
    if (t.id == AlertTypeIds.jamaat && _alarmMasjid?.jumuah != null) {
      items['jumuah'] = "Jumu'ah (Fridays)";
    }

    final multi = items.length > 1;
    final onCount = items.keys.where(s.isOn).length;
    final note = t.note;

    final isExpanded = _expandedSections.contains(t.id);

    return _card(
      child: ExpansionTile(
        initiallyExpanded: widget.focusType == t.id,
        onExpansionChanged: (expanded) {
          setState(() {
            if (expanded) {
              _expandedSections.add(t.id);
            } else {
              _expandedSections.remove(t.id);
            }
          });
        },
        trailing: SvgPicture.asset(
          isExpanded ? 'assets/icons/up.svg' : 'assets/icons/down.svg',
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(
            isExpanded ? _teal : _brown,
            BlendMode.srcIn,
          ),
        ),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        leading: _typeIcon(t),
        title: Text(
          t.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
            fontFamily: 'Inter',
          ),
        ),
        subtitle: Text(
          onCount == 0 ? 'Off' : '$onCount of ${items.length} on',
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Inter',
            fontWeight: onCount == 0 ? FontWeight.normal : FontWeight.w600,
            color: onCount == 0 ? const Color(0xFF7A7A7A) : _teal,
          ),
        ),
        children: [
          if (note != null && note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  note,
                  style: TextStyle(
                    color: const Color(0xFF6B6B6B),
                    fontSize: 13,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
          if (t.id == AlertTypeIds.jamaat) _masjidTile(),
          for (final e in items.entries)
            multi
                ? _prayerBlock(t, s, e.key, e.value)
                : _singleBlock(t, s, e.key, e.value),
        ],
      ),
    );
  }

  /// Shows the masjid used for jamaat alerts; tapping it opens the picker.
  Widget _masjidTile() {
    final m = _alarmMasjid;
    if (m == null) {
      return const ListTile(
        leading: Icon(Icons.mosque, color: _brown),
        title: Text('No masjid added yet'),
        subtitle: Text('Jamaat alerts will use the prayer time.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: ListTile(
        tileColor: _teal.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _teal.withValues(alpha: 0.35)),
        ),
        leading: const Icon(Icons.mosque, color: _teal),
        title: Text(m.name, style: _masjidNameStyle),
        subtitle: const Text(
          'Masjid used for Jamaat alerts · Tap to change',
          style: _masjidSubStyle,
        ),
        trailing: SvgPicture.asset(
          'assets/icons/right_left.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(_teal, BlendMode.srcIn),
        ),
        onTap: _pickMasjid,
      ),
    );
  }

  Future<void> _pickMasjid() async {
    final chosen = await showModalBottomSheet<Masjid>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Theme(
        data: _theme,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Masjid for jamaat alerts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _teal,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final m in _masjids)
                      ListTile(
                        leading: Icon(
                          m.id == _alarmMasjid?.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color:
                              m.id == _alarmMasjid?.id ? _teal : const Color(0xFF7A7A7A),
                        ),
                        title: Text(m.name, style: _masjidNameStyle),
                        subtitle: Text(m.address, style: _masjidSubStyle),
                        onTap: () => Navigator.pop(ctx, m),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (chosen == null || chosen.id == null) return;
    await SelectedMasjid.save(chosen.id!);
    if (!mounted) return;
    setState(() => _alarmMasjid = chosen);
    AlertScheduler.rescheduleAll();
  }

  /// A control with a small caption above it.
  Widget _labeled(String caption, Widget child) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(caption, style: _labelTealStyle),
        child,
      ],
    );
  }

  /// One of several prayers: its own switch, time and sound on compact rows.
  Widget _prayerBlock(
    _TypeUi t,
    AlertTypeSettings s,
    String item,
    String label,
  ) {
    final on = s.isOn(item);
    final minutes = s.minutesFor(item);

    // Dhuhr jamaat never rings on Fridays (Jumu'ah replaces it).
    final isJamaatDhuhr = t.id == AlertTypeIds.jamaat && item == 'dhuhr';
    final isFriday = DateTime.now().weekday == DateTime.friday;
    final disabled = isJamaatDhuhr && isFriday;
    final note = !isJamaatDhuhr
        ? null
        : isFriday
            ? "Today is Friday. Dhuhr jamaat doesn't ring on Fridays."
            : "Doesn't ring on Fridays.";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IgnorePointer(
          ignoring: disabled,
          child: Opacity(
            opacity: disabled ? 0.4 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: Text(label, style: _titleStyle),
                  value: on,
                  onChanged: (v) =>
                      _update(t.id, s.withItem(item, v), turnedOn: v),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _labeled(
                          'Notify me',
                          DropdownButton<int>(
                            isExpanded: true,
                            isDense: true,
                            style: _choiceStyle,
                            dropdownColor: Colors.white,
                            icon: _dropdownArrow(),
                            value: minutes,
                            items: [
                              for (final m in _offsetChoices(t, minutes))
                                DropdownMenuItem(
                                  value: m,
                                  child: Text(_offsetText(m),
                                      style: _choiceStyle),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                _update(t.id, s.withOffset(item, v));
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _labeled(
                          'Sound',
                          DropdownButton<NotificationSound>(
                            isExpanded: true,
                            isDense: true,
                            style: _choiceStyle,
                            dropdownColor: Colors.white,
                            icon: _dropdownArrow(),
                            value: s.soundFor(item),
                            items: [
                              for (final snd in NotificationSound.values)
                                DropdownMenuItem(
                                  value: snd,
                                  child: Text(snd.label, style: _choiceStyle),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                _update(t.id, s.withSound(item, v));
                              }
                            },
                          ),
                        ),
                      ),
                      _labeled(
                        'Preview',
                        IconButton(
                          icon: SvgPicture.asset(
                            'assets/icons/sound.svg',
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(
                              _brown,
                              BlendMode.srcIn,
                            ),
                          ),
                          tooltip: 'Preview sound',
                          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                          constraints: const BoxConstraints(),
                          onPressed: () => _preview(s.soundFor(item)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              note,
              style: _theme.textTheme.bodySmall?.copyWith(
                    color:
                        disabled ? Colors.orange.shade900 : const Color(0xFF6B6B6B),
                    fontWeight: disabled ? FontWeight.w600 : null,
                  ),
            ),
          ),
        const Divider(
          height: 1,
          indent: 16,
          endIndent: 16,
          color: Colors.black12,
        ),
      ],
    );
  }

  /// Label on the left, control on the right.
  Widget _settingRow(String label, Widget trailing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: _labelTealStyle.copyWith(fontSize: 15),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  /// A type with one item (Sehri, Iftar): switch, time, sound, preview.
  Widget _singleBlock(
    _TypeUi t,
    AlertTypeSettings s,
    String item,
    String label,
  ) {
    final minutes = s.minutesFor(item);

    return Column(
      children: [
        SwitchListTile(
          title: Text(label, style: _titleStyle),
          value: s.isOn(item),
          onChanged: (v) => _update(t.id, s.withItem(item, v), turnedOn: v),
        ),
        _settingRow(
          'Notify me',
          DropdownButton<int>(
            style: _choiceStyle,
            dropdownColor: Colors.white,
            icon: _dropdownArrow(),
            value: minutes,
            items: [
              for (final m in _offsetChoices(t, minutes))
                DropdownMenuItem(
                  value: m,
                  child: Text(_offsetText(m), style: _choiceStyle),
                ),
            ],
            onChanged: (v) {
              if (v != null) _update(t.id, s.withOffset(item, v));
            },
          ),
        ),
        _settingRow(
          'Sound',
          DropdownButton<NotificationSound>(
            style: _choiceStyle,
            dropdownColor: Colors.white,
            icon: _dropdownArrow(),
            value: s.soundFor(item),
            items: [
              for (final snd in NotificationSound.values)
                DropdownMenuItem(
                  value: snd,
                  child: Text(snd.label, style: _choiceStyle),
                ),
            ],
            onChanged: (v) {
              if (v != null) _update(t.id, s.withSound(item, v));
            },
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 8),
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: _teal),
              onPressed: () => _preview(s.soundFor(item)),
              icon: SvgPicture.asset(
                'assets/icons/sound.svg',
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  _brown,
                  BlendMode.srcIn,
                ),
              ),
              label: Text(
                'Preview sound',
                style: _labelTealStyle.copyWith(fontSize: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);

    // Screen-wide theme so every default widget picks up the dashboard look
    _theme = base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: _teal,
        onPrimary: Colors.white,
      ),
      textTheme: base.textTheme.apply(fontFamily: 'Inter'),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Inter'),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        iconColor: _teal,
        collapsedIconColor: _brown,
        textColor: Colors.black87,
        collapsedTextColor: Colors.black87,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? _teal : null,
        ),
      ),
    );

    return Theme(
      data: _theme,
      child: Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          title: const Text('Alarms & Notifications'),
          centerTitle: true,
          backgroundColor: _teal,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: SvgPicture.asset(
              'assets/icons/back.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
          ),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: _teal))
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 8, 4, 12),
                        child: Text(
                          'Prayer Times',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _teal,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      _typeCard(_types[0]),
                      _typeCard(_types[1]),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(8, 8, 4, 12),
                        child: Text(
                          'Sehri & Iftar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _teal,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      _typeCard(_types[2]),
                      _typeCard(_types[3]),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}