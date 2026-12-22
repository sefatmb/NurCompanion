import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../db/masjid_queries.dart';
import '../models/masjid_model.dart';
import 'masjid_form_screen.dart';
import '../notifications/alert_scheduler.dart';
import 'notification_settings_screen.dart';
import '../notifications/alert_type_settings.dart';
import '../db/masjid_recents.dart';
import '../widgets/app_time_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _red = Color(0xFFC0392B);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _timeStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: _teal,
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

const _AppIcon _backIcon = _AppIcon(
  Icons.arrow_back,
  svg: 'assets/icons/back.svg',
);
const _AppIcon _alarmIcon = _AppIcon(Icons.alarm, svg: 'assets/icons/bell.svg');
const _AppIcon _searchIcon = _AppIcon(
  Icons.search,
  svg: 'assets/icons/search.svg',
);
const _AppIcon _mosqueIcon = _AppIcon(
  Icons.mosque,
  svg: 'assets/icons/mosque.svg',
);
const _AppIcon _addIcon = _AppIcon(Icons.add, svg: 'assets/icons/add.svg');
const _AppIcon _editIcon = _AppIcon(
  Icons.edit_outlined,
  svg: 'assets/icons/edit.svg',
);
const _AppIcon _jumuahIcon = _AppIcon(
  Icons.event,
  svg: 'assets/icons/calendar.svg',
);
const _AppIcon _mapIcon = _AppIcon(
  Icons.location_on_outlined,
  svg: 'assets/icons/location.svg',
);
const _AppIcon _checkIcon = _AppIcon(
  Icons.check,
  svg: 'assets/icons/check.svg',
);

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(
  _AppIcon icon, {
  required double size,
  required Color color,
}) {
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

class MasjidTimingsScreen extends StatefulWidget {
  const MasjidTimingsScreen({super.key});

  @override
  State<MasjidTimingsScreen> createState() => _MasjidTimingsScreenState();
}

class _MasjidTimingsScreenState extends State<MasjidTimingsScreen> {
  List<Masjid> _allMasjids = [];
  int? _selectedId;
  bool _isLoading = true;

  Masjid? get _selectedMasjid {
    for (final m in _allMasjids) {
      if (m.id == _selectedId) return m;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({int? selectId}) async {
    // A masjid that was just added or edited counts as the most recent one.
    if (selectId != null) await MasjidRecents.markOpened(selectId);

    final masjids = await MasjidRecents.sorted(
      await MasjidQueries.getAllMasjids(),
    );
    if (!mounted) return;
    setState(() {
      _allMasjids = masjids;

      final wanted = selectId ?? _selectedId;
      if (masjids.any((m) => m.id == wanted)) {
        _selectedId = wanted;
      } else {
        // Nothing selected yet: open the most recently used masjid.
        _selectedId = masjids.isNotEmpty ? masjids.first.id : null;
      }
      _isLoading = false;
    });

    AlertScheduler.rescheduleAll();
  }

  Future<void> _select(Masjid masjid) async {
    setState(() => _selectedId = masjid.id);
    if (masjid.id != null) await MasjidRecents.markOpened(masjid.id!);
  }

  void _openAlarms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const NotificationSettingsScreen(focusType: AlertTypeIds.jamaat),
      ),
    );
  }

  Future<void> _openForm({Masjid? masjid}) async {
    if (masjid == null && _allMasjids.length >= MasjidQueries.maxMasjids) {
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

    final savedId = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => MasjidFormScreen(masjid: masjid)),
    );
    if (savedId != null) {
      await _loadData(selectId: savedId);
    }
  }

  Future<void> _confirmDelete(Masjid masjid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Remove masjid?',
          style: TextStyle(
            color: _teal,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        content: Text(
          '"${masjid.name}" and its jamaat times will be removed.',
          style: const TextStyle(
            color: Color(0xFF3D4A49),
            fontWeight: FontWeight.w600,
            height: 1.4,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: _teal,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Remove',
              style: TextStyle(
                color: _red,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await MasjidQueries.deleteMasjid(masjid.id!);
      if (!mounted) return;
      await _loadData();
    }
  }

  // ---------- Styling pieces ----------

  static const TextStyle _nameStyle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.bold,
    color: _textDark,
    fontFamily: 'Inter',
  );

  static const TextStyle _subStyle = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: Color(0xFF5C6A68),
    fontFamily: 'Inter',
  );

  static const TextStyle _sectionStyle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Color(0xFF1E2A29),
    fontFamily: 'Inter',
  );

  /// White rounded card with the app's soft shadow.
  Widget _card({
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
  }) {
    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: kCardShadow,
      ),
      child: child,
    );
  }

  /// Cream round badge with a brown icon.
  Widget _badge(_AppIcon icon, {double size = 40}) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.all(Radius.circular(14))),
      child: _iconWidget(icon, size: size * 0.55, color: _brown),
    );
  }

  /// Teal filled button with an icon (same look as the other screens).
  Widget _filledButton(String label, VoidCallback onPressed) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      onPressed: onPressed,
      icon: _iconWidget(_addIcon, size: 22, color: Colors.white),
      label: Text(label),
    );
  }

  /// Small section heading above a card.
  Widget _section(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
    child: Text(text, style: _sectionStyle),
  );

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    final hasMasjids = _allMasjids.isNotEmpty;
    final selected = _selectedMasjid;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Jamaat Times'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: AppColors.textDark,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
        leading: IconButton(
          icon: _iconWidget(_backIcon, size: 24, color: AppColors.textDark),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: _iconWidget(_alarmIcon, size: 24, color: AppColors.textDark),
            tooltip: 'Alarms',
            onPressed: _openAlarms,
          ),
          // Adding, editing and removing masjids live here, out of the way.
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert, color: AppColors.textDark),
            onSelected: (v) {
              switch (v) {
                case 'add':
                  _openForm();
                case 'edit':
                  if (selected != null) _openForm(masjid: selected);
                case 'remove':
                  if (selected != null) _confirmDelete(selected);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'add', child: Text('Add masjid')),
              if (selected != null) ...[
                const PopupMenuItem(value: 'edit', child: Text('Edit masjid')),
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove masjid', style: TextStyle(color: _red)),
                ),
              ],
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : !hasMasjids
          ? _buildEmptyState()
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: _buildContent(),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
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
                _iconWidget(_mosqueIcon, size: 56, color: _brown),
                const SizedBox(height: 16),
                const Text(
                  'No masjids added yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add your masjid and its jamaat times to see them here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3D4A49),
                    height: 1.4,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 20),
                _filledButton('Add a masjid', () => _openForm()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final selected = _selectedMasjid;
    if (selected == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _buildMasjidCard(selected),
        _section('Daily Jamaat'),
        _card(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < 5; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                _buildTimeRow(selected, i),
              ],
            ],
          ),
        ),
        _section('Friday'),
        _card(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _buildTimeRow(selected, 5),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(6, 4, 6, 0),
          child: Text(
            'Tap a time to change it. Jamaat times can change, so confirm '
            'with the masjid.',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF7E8C8A),
              height: 1.4,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    );
  }

  /// The selected masjid, with its map link and a button to pick another.
  Widget _buildMasjidCard(Masjid m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _badge(_mosqueIcon, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: _nameStyle),
                const SizedBox(height: 2),
                Text(m.address, style: _subStyle),
                if (m.mapsUrl != null) ...[
                  const SizedBox(height: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _openMap(m.mapsUrl!),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _iconWidget(_mapIcon, size: 16, color: _teal),
                          const SizedBox(width: 4),
                          const Text(
                            'Open in Google Maps',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: _teal,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (_allMasjids.length > 1)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _teal,
                side: const BorderSide(color: _teal),
                minimumSize: const Size(48, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
              onPressed: _pickMasjid,
              child: const Text('Change'),
            ),
        ],
      ),
    );
  }

  /// Which area a masjid is in, from its address (for grouping the list).
  static String _areaOf(Masjid m) {
    final a = '${m.address} ${m.name}'.toLowerCase();
    for (final area in const ['Ashulia', 'Uttara', 'Bashundhara']) {
      if (a.contains(area.toLowerCase())) return area;
    }
    return 'Other';
  }

  /// A list of all masjids, grouped by area, with a search box.
  Future<void> _pickMasjid() async {
    final picked = await showModalBottomSheet<Masjid>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _MasjidPicker(
        masjids: _allMasjids,
        selectedId: _selectedId,
        areaOf: _areaOf,
      ),
    );
    if (picked != null && mounted) await _select(picked);
  }

  /// Opens the masjid in Google Maps (app if installed, else the browser).
  Future<void> _openMap(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open Google Maps")),
      );
    }
  }

  /// Change one jamaat time straight from the list (no need for the form).
  Future<void> _editTime(Masjid m, int slot) async {
    final name = Masjid.slots[slot];
    final current = m.timeForSlot(slot);
    final picked = await showAppTimePicker(
      context: context,
      initialTime: current != null
          ? Masjid.decode(current)
          : const TimeOfDay(hour: 13, minute: 30),
      helpText: slot == 5
          ? "Jumu'ah jamaat time (Friday)"
          : 'Jamaat time for $name',
    );
    if (picked == null || !mounted) return;

    await MasjidQueries.updateMasjid(
      m.withUserTime(slot, Masjid.encode(picked)),
    );
    if (!mounted) return;
    final label = picked.format(context);
    await _loadData(selectId: m.id); // also reschedules the alarms
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$name jamaat set to $label')));
  }

  /// One row: the prayer's name on the left, its jamaat time on the right.
  /// Tapping it changes the time. Slot 5 is Jumu'ah.
  Widget _buildTimeRow(Masjid m, int slot) {
    final name = slot == 5 ? "Jumu'ah" : Masjid.slots[slot];
    final time = m.timeForSlot(slot);

    return Semantics(
      button: true,
      label: time == null ? 'Add $name time' : 'Change $name jamaat time',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _editTime(m, slot),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                if (slot == 5) ...[
                  _iconWidget(_jumuahIcon, size: 22, color: _brown),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                Text(
                  time == null
                      ? 'Add time'
                      : Masjid.decode(time).format(context),
                  style: _timeStyle,
                ),
                const SizedBox(width: 8),
                _iconWidget(
                  _editIcon,
                  size: 16,
                  color: _teal.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet listing the masjids by area, with a search box.
class _MasjidPicker extends StatefulWidget {
  const _MasjidPicker({
    required this.masjids,
    required this.selectedId,
    required this.areaOf,
  });

  final List<Masjid> masjids;
  final int? selectedId;
  final String Function(Masjid) areaOf;

  @override
  State<_MasjidPicker> createState() => _MasjidPickerState();
}

class _MasjidPickerState extends State<_MasjidPicker> {
  // Areas in a fixed order, so the tabs never move around.
  static const List<String> _areaOrder = [
    'Ashulia',
    'Uttara',
    'Bashundhara',
    'Other',
  ];
  static const String _all = 'All';

  String _query = '';
  late String _area;

  @override
  void initState() {
    super.initState();
    // Open on the area of the masjid that is selected now.
    final current = widget.masjids.where((m) => m.id == widget.selectedId);
    _area = current.isEmpty ? _all : widget.areaOf(current.first);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final searching = q.isNotEmpty;

    // How many masjids each area has (for the tab labels).
    final counts = <String, int>{};
    for (final m in widget.masjids) {
      counts.update(widget.areaOf(m), (n) => n + 1, ifAbsent: () => 1);
    }
    final areas = [
      for (final a in _areaOrder)
        if ((counts[a] ?? 0) > 0) a,
    ];

    // A search looks through every area; otherwise only the chosen tab.
    final shown =
        widget.masjids.where((m) {
          if (searching) {
            return m.name.toLowerCase().contains(q) ||
                m.address.toLowerCase().contains(q);
          }
          return _area == _all || widget.areaOf(m) == _area;
        }).toList()..sort(
          (x, y) => x.name.toLowerCase().compareTo(y.name.toLowerCase()),
        );

    final groups = <String, List<Masjid>>{
      for (final a in areas) a: [],
    };
    for (final m in shown) {
      groups[widget.areaOf(m)]!.add(m);
    }
    groups.removeWhere((_, list) => list.isEmpty);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          const SizedBox(height: 10),
          const NurSheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Choose a masjid',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                Text(
                  '${widget.masjids.length} masjids',
                  style: _MasjidTimingsScreenState._subStyle,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              cursorColor: _teal,
              decoration: InputDecoration(
                hintText: 'Search all masjids',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _iconWidget(_searchIcon, size: 20, color: _brown),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Area tabs (hidden while searching, since search covers all)
          if (!searching)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final a in [...areas, _all])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _areaChip(
                        a,
                        a == _all ? widget.masjids.length : counts[a]!,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Expanded(
            child: shown.isEmpty
                ? const Center(
                    child: Text(
                      'No masjid found.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5C6A68),
                        fontFamily: 'Inter',
                      ),
                    ),
                  )
                : ListView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      for (final g in groups.entries) ...[
                        // Area heading only when more than one area shows
                        if (groups.length > 1)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
                            child: Text(
                              g.key,
                              style: _MasjidTimingsScreenState._sectionStyle,
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(kCardRadius),
                            boxShadow: kCardShadow,
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < g.value.length; i++) ...[
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    indent: 16,
                                    endIndent: 16,
                                  ),
                                _tile(g.value[i]),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// One area tab: teal when chosen, white otherwise.
  Widget _areaChip(String area, int count) {
    final selected = area == _area;
    return Material(
      color: selected ? _teal : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _area = area),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Text(
              '$area  $count',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : _textDark,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// "Road 5/B, Block C, Bashundhara R/A, Dhaka" -> "Road 5/B, Block C,
  /// Bashundhara R/A": the city is the same for all, so it is left out.
  static String _shortAddress(String address) => address
      .replaceAll(RegExp(r',\s*Dhaka( \d{4})?$'), '')
      .replaceAll(RegExp(r',\s*Savar$'), '');

  Widget _tile(Masjid m) {
    final selected = m.id == widget.selectedId;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.pop(context, m),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: selected ? _teal : _textDark,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _shortAddress(m.address),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _MasjidTimingsScreenState._subStyle.copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                _iconWidget(_checkIcon, size: 20, color: _teal),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
