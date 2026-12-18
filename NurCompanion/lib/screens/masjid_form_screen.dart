import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../db/masjid_queries.dart';
import '../models/masjid_model.dart';
import '../widgets/app_time_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _red = Color(0xFFC0392B);
const Color _textDark = Color(0xFF1F1F1F);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _headingStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _hintStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: Color(0xFF3A3A3A),
  height: 1.4,
  fontFamily: 'Inter',
);

// ===================================================================
// ICONS
// To change an svg, edit the path on that line. Without an svg path,
// the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon = _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _mosqueIcon = _AppIcon(Icons.mosque, svg: 'assets/icons/mosque.svg');
const _AppIcon _locationIcon = _AppIcon(Icons.location_on_outlined, svg: 'assets/icons/location.svg');
const _AppIcon _calendarIcon = _AppIcon(Icons.event, svg: 'assets/icons/calendar.svg');
const _AppIcon _clockIcon = _AppIcon(Icons.access_time, svg: 'assets/icons/clock.svg');
const _AppIcon _checkIcon = _AppIcon(Icons.check, svg: 'assets/icons/check.svg');
const _AppIcon _clearIcon = _AppIcon(Icons.close, svg: 'assets/icons/x.svg');

// Per-prayer icons (key = the label shown on the tile)
const Map<String, _AppIcon> _prayerIcons = {
  'Fajr': _AppIcon(Icons.wb_twilight, svg: 'assets/icons/sunrise.svg'),
  'Dhuhr': _AppIcon(Icons.wb_sunny_outlined, svg: 'assets/icons/sun.svg'),
  'Asr': _AppIcon(Icons.wb_cloudy_outlined, svg: 'assets/icons/cloud.svg'),
  'Maghrib': _AppIcon(Icons.nights_stay_outlined, svg: 'assets/icons/sunset.svg'),
  'Isha': _AppIcon(Icons.bedtime_outlined, svg: 'assets/icons/moon.svg'),
  "Jumu'ah": _AppIcon(Icons.wb_sunny_outlined, svg: 'assets/icons/sun.svg'),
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

class MasjidFormScreen extends StatefulWidget {
  /// null = adding a new masjid, otherwise editing this one.
  final Masjid? masjid;

  const MasjidFormScreen({super.key, this.masjid});

  @override
  State<MasjidFormScreen> createState() => _MasjidFormScreenState();
}

class _MasjidFormScreenState extends State<MasjidFormScreen> {
  static const Map<String, TimeOfDay> _defaults = {
    'Fajr': TimeOfDay(hour: 5, minute: 0),
    'Dhuhr': TimeOfDay(hour: 13, minute: 15),
    'Asr': TimeOfDay(hour: 16, minute: 30),
    'Maghrib': TimeOfDay(hour: 18, minute: 0),
    'Isha': TimeOfDay(hour: 20, minute: 0),
  };
  static const TimeOfDay _jumuahDefault = TimeOfDay(hour: 13, minute: 15);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  final Map<String, TimeOfDay?> _times = {
    'Fajr': null,
    'Dhuhr': null,
    'Asr': null,
    'Maghrib': null,
    'Isha': null,
  };
  TimeOfDay? _jumuah;
  bool _showTimeErrors = false;
  bool _saving = false;

  bool get _isEditing => widget.masjid != null;

  @override
  void initState() {
    super.initState();
    final m = widget.masjid;
    _nameController = TextEditingController(text: m?.name ?? '');
    _addressController = TextEditingController(text: m?.address ?? '');
    if (m != null) {
      for (final e in m.dailyJamaat) {
        _times[e.key] = Masjid.decode(e.value);
      }
      _jumuah = m.jumuah == null ? null : Masjid.decode(m.jumuah!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(String prayer) async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _times[prayer] ?? _defaults[prayer]!,
      helpText: 'Jamaat time for $prayer',
    );
    if (picked != null) setState(() => _times[prayer] = picked);
  }

  Future<void> _pickJumuah() async {
    final picked = await showAppTimePicker(
      context: context,
      initialTime: _jumuah ?? _jumuahDefault,
      helpText: "Jumu'ah jamaat time (Friday)",
    );
    if (picked != null) setState(() => _jumuah = picked);
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    final allTimesSet = _times.values.every((t) => t != null);
    if (!formValid || !allTimesSet) {
      setState(() => _showTimeErrors = true);
      return;
    }

    setState(() => _saving = true);

    final newTimes = <String?>[
      Masjid.encode(_times['Fajr']!),
      Masjid.encode(_times['Dhuhr']!),
      Masjid.encode(_times['Asr']!),
      Masjid.encode(_times['Maghrib']!),
      Masjid.encode(_times['Isha']!),
      _jumuah == null ? null : Masjid.encode(_jumuah!),
    ];

    // Times the user changed here are theirs; untouched estimated times stay
    // estimated (and keep updating every day).
    String? offsets;
    final old = widget.masjid;
    if (old != null && old.isEstimated) {
      var marked = old;
      for (var i = 0; i < newTimes.length; i++) {
        final t = newTimes[i];
        if (t != null && t != old.timeForSlot(i)) marked = marked.withUserTime(i, t);
      }
      offsets = marked.estimatedOffsets;
    }

    final masjid = Masjid(
      id: widget.masjid?.id,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      fajr: Masjid.encode(_times['Fajr']!),
      dhuhr: Masjid.encode(_times['Dhuhr']!),
      asr: Masjid.encode(_times['Asr']!),
      maghrib: Masjid.encode(_times['Maghrib']!),
      isha: Masjid.encode(_times['Isha']!),
      jumuah: _jumuah == null ? null : Masjid.encode(_jumuah!),
      // Keep where it is on the map.
      latitude: widget.masjid?.latitude,
      longitude: widget.masjid?.longitude,
      mapsUrl: widget.masjid?.mapsUrl,
      estimatedOffsets: offsets,
    );

    int savedId;
    if (_isEditing) {
      await MasjidQueries.updateMasjid(masjid);
      savedId = masjid.id!;
    } else {
      savedId = await MasjidQueries.insertMasjid(masjid);
      if (savedId == -1) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'You can save up to ${MasjidQueries.maxMasjids} masjids. '
              'Remove one to add another.',
            ),
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    Navigator.pop(context, savedId);
  }

  // ---------- Styling pieces ----------

  /// Cream round badge with a brown icon.
  Widget _badge(_AppIcon icon) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: _cream, shape: BoxShape.circle),
      child: _iconWidget(icon, size: 22, color: _brown),
    );
  }

  /// Text field look shared by the name and address fields.
  InputDecoration _fieldDecoration(String label, _AppIcon icon) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: _hintStyle,
      floatingLabelStyle: const TextStyle(
        color: _teal,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      errorStyle: const TextStyle(
        color: _red,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
      counterStyle: _hintStyle,
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: _iconWidget(icon, size: 22, color: _brown),
      ),
      border: border(Colors.black12),
      enabledBorder: border(Colors.black12),
      focusedBorder: border(_teal, 2),
      errorBorder: border(_red),
      focusedErrorBorder: border(_red, 2),
    );
  }

  /// One tappable row: badge, label, time (or "Set time") and optional clear.
  Widget _timeTile({
    required String label,
    required _AppIcon icon,
    required TimeOfDay? value,
    required VoidCallback onTap,
    VoidCallback? onClear,
    String? subtitle,
    bool required = true,
  }) {
    final hasError = required && _showTimeErrors && value == null;

    Widget? subtitleWidget;
    if (subtitle != null) {
      subtitleWidget = Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _teal,
          fontFamily: 'Inter',
        ),
      );
    } else if (hasError) {
      subtitleWidget = const Text(
        'Please set a time',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _red,
          fontFamily: 'Inter',
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: hasError ? _red : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                _badge(icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: _titleStyle),
                      if (subtitleWidget != null) ...[
                        const SizedBox(height: 2),
                        subtitleWidget,
                      ],
                    ],
                  ),
                ),
                Text(
                  value == null ? 'Set time' : value.format(context),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: value == null ? Colors.black38 : _teal,
                    fontFamily: 'Inter',
                  ),
                ),
                if (onClear != null && value != null)
                  IconButton(
                    icon: _iconWidget(_clearIcon, size: 20, color: Colors.black45),
                    tooltip: 'Remove',
                    onPressed: onClear,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Masjid' : 'Add Masjid'),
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
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 60,
                  cursorColor: _teal,
                  style: const TextStyle(
                    color: _textDark,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                  decoration: _fieldDecoration('Masjid name', _mosqueIcon),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a name'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _addressController,
                  textCapitalization: TextCapitalization.words,
                  keyboardType: TextInputType.streetAddress,
                  textInputAction: TextInputAction.done,
                  maxLength: 120,
                  minLines: 1,
                  maxLines: 2,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  cursorColor: _teal,
                  style: const TextStyle(
                    color: _textDark,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                  decoration: _fieldDecoration('Address', _locationIcon),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter an address'
                      : null,
                ),
                const SizedBox(height: 12),
                const Text('Daily jamaat times', style: _headingStyle),
                const SizedBox(height: 4),
                const Text(
                  'Tap each prayer to set when jamaat starts.',
                  style: _hintStyle,
                ),
                const SizedBox(height: 12),
                for (final prayer in _times.keys)
                  _timeTile(
                    label: prayer,
                    icon: _prayerIcons[prayer] ?? _clockIcon,
                    value: _times[prayer],
                    onTap: () => _pickTime(prayer),
                  ),
                const SizedBox(height: 4),
                const Divider(color: Colors.black12),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _iconWidget(_calendarIcon, size: 24, color: _brown),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        "Jumu'ah (Friday prayer)",
                        style: _headingStyle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Optional. This is separate from Dhuhr and only applies on Fridays.',
                  style: _hintStyle,
                ),
                const SizedBox(height: 12),
                _timeTile(
                  label: "Jumu'ah",
                  icon: _prayerIcons["Jumu'ah"]!,
                  value: _jumuah,
                  onTap: _pickJumuah,
                  onClear: () => setState(() => _jumuah = null),
                  subtitle: 'Friday only',
                  required: false,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                    onPressed: _saving ? null : _save,
                    icon: _iconWidget(_checkIcon, size: 22, color: Colors.white),
                    label: Text(_isEditing ? 'Save changes' : 'Add masjid'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}