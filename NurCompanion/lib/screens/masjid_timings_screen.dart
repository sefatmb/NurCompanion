import 'package:flutter/material.dart';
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
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _red = Color(0xFFC0392B);
const Color _textDark = Color(0xFF1F1F1F);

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

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _alarmIcon = _AppIcon(Icons.alarm, svg: 'assets/icons/bell.svg');
const _AppIcon _searchIcon = _AppIcon(Icons.search, svg: 'assets/icons/search.svg');
const _AppIcon _mosqueIcon = _AppIcon(Icons.mosque, svg: 'assets/icons/mosque.svg');
const _AppIcon _addIcon = _AppIcon(Icons.add, svg: 'assets/icons/add.svg');
const _AppIcon _editIcon = _AppIcon(Icons.edit_outlined, svg: 'assets/icons/edit.svg');
const _AppIcon _deleteIcon = _AppIcon(Icons.delete_outline, svg: 'assets/icons/trash.svg');
const _AppIcon _jumuahIcon = _AppIcon(Icons.event, svg: 'assets/icons/calendar.svg');
const _AppIcon _mapIcon = _AppIcon(Icons.location_on_outlined, svg: 'assets/icons/location.svg');
const _AppIcon _infoIcon = _AppIcon(Icons.info_outline, svg: 'assets/icons/info.svg');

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

class MasjidTimingsScreen extends StatefulWidget {
  const MasjidTimingsScreen({super.key});

  @override
  State<MasjidTimingsScreen> createState() => _MasjidTimingsScreenState();
}

class _MasjidTimingsScreenState extends State<MasjidTimingsScreen> {
  List<Masjid> _allMasjids = [];
  List<Masjid> _filteredMasjids = [];
  int? _selectedId;
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter(String query) {
    final q = query.toLowerCase();
    _filteredMasjids = _allMasjids.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.address.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _loadData({int? selectId}) async {
    // A masjid that was just added or edited counts as the most recent one.
    if (selectId != null) await MasjidRecents.markOpened(selectId);

    final masjids =
        await MasjidRecents.sorted(await MasjidQueries.getAllMasjids());
    if (!mounted) return;
    setState(() {
      _allMasjids = masjids;
      _applyFilter(_searchController.text);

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

  void _onSearchChanged(String query) {
    setState(() {
      _applyFilter(query);
      if (_filteredMasjids.isNotEmpty &&
          !_filteredMasjids.any((m) => m.id == _selectedId)) {
        _selectedId = _filteredMasjids.first.id;
      }
    });
  }

  void _openAlarms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationSettingsScreen(
          focusType: AlertTypeIds.jamaat,
        ),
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
            color: Color(0xFF3A3A3A),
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

  /// White rounded card with the app's soft shadow.
  Widget _card({
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    Color? color,
    Border? border,
  }) {
    return Container(
      width: double.infinity,
      margin: margin ?? const EdgeInsets.only(bottom: 12),
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: border,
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

  /// Cream round badge with a brown icon.
  Widget _badge(_AppIcon icon, {double size = 40}) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: _cream, shape: BoxShape.circle),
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

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    final hasMasjids = _allMasjids.isNotEmpty;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text(
          'Masjid & Jamaat Timings',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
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
        ],
      ),
      bottomNavigationBar: (!_isLoading && hasMasjids)
          ? SafeArea(
              child: Center(
                heightFactor: 1, // shrink to the button's height
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: _filledButton('Add masjid', () => _openForm()),
                    ),
                  ),
                ),
              ),
            )
          : null,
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
                    color: Color(0xFF3A3A3A),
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

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Container(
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
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              cursorColor: _teal,
              style: const TextStyle(
                color: _textDark,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
              decoration: InputDecoration(
                hintText: 'Search masjid by name or address...',
                hintStyle: const TextStyle(
                  color: Colors.black38,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _iconWidget(_searchIcon, size: 22, color: _brown),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),

        // Masjid selector
        SizedBox(
          height: 52,
          child: _filteredMasjids.isEmpty
              ? const Center(
                  child: Text(
                    'No masjid found matching your search.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3A3A3A),
                      fontFamily: 'Inter',
                    ),
                  ),
                )
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredMasjids.length,
                  itemBuilder: (context, index) {
                    final masjid = _filteredMasjids[index];
                    final isSelected = masjid.id == _selectedId;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: ChoiceChip(
                        label: Text(masjid.name),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: _teal,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected ? _teal : Colors.black12,
                        ),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : _teal,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        onSelected: (_) async {
                          setState(() => _selectedId = masjid.id);
                          if (masjid.id != null) {
                            await MasjidRecents.markOpened(masjid.id!);
                          }
                        },
                      ),
                    );
                  },
                ),
        ),

        // Selected masjid header with edit / remove
        if (selected != null)
          _card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              children: [
                _badge(_mosqueIcon, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selected.address,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3A3A3A),
                          fontFamily: 'Inter',
                        ),
                      ),
                      if (selected.mapsUrl != null) ...[
                        const SizedBox(height: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _openMap(selected.mapsUrl!),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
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
                                    decoration: TextDecoration.underline,
                                    decorationColor: _teal,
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
                IconButton(
                  icon: _iconWidget(_editIcon, size: 24, color: _teal),
                  tooltip: 'Edit masjid',
                  onPressed: () => _openForm(masjid: selected),
                ),
                IconButton(
                  icon: _iconWidget(_deleteIcon, size: 24, color: _red),
                  tooltip: 'Remove masjid',
                  onPressed: () => _confirmDelete(selected),
                ),
              ],
            ),
          ),

        // Jamaat times
        if (selected != null)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                if (selected.isEstimated) _buildEstimatedNotice(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(6, 0, 6, 10),
                  child: Text(
                    'Tap a time to change it.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7A7A7A),
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                for (var i = 0; i < 5; i++) _buildPrayerCard(selected, i),
                const SizedBox(height: 8),
                _buildJumuahCard(selected),
              ],
            ),
          ),
      ],
    );
  }

  /// Opens the masjid in Google Maps (app if installed, else the browser).
  Future<void> _openMap(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open Google Maps")),
      );
    }
  }

  /// Shown above the times while they are estimates, not the masjid's own.
  Widget _buildEstimatedNotice() {
    return _card(
      color: const Color(0xFFFFF6E5),
      border: Border.all(color: const Color(0xFFE8C77E)),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconWidget(_infoIcon, size: 20, color: _brown),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Times marked Estimated are not the masjid\'s own: daily '
              'times are set a few minutes after today\'s calculated prayer '
              'times, and Jumu\'ah uses a common Dhaka time. Please confirm '
              'with the masjid, then tap a time to set the real one.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5A4A2A),
                height: 1.4,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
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

    await MasjidQueries.updateMasjid(m.withUserTime(slot, Masjid.encode(picked)));
    if (!mounted) return;
    final label = picked.format(context);
    await _loadData(selectId: m.id); // also reschedules the alarms
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name jamaat set to $label')),
    );
  }

  /// Small amber "Estimated" tag for times the user hasn't confirmed.
  Widget _estimatedTag() {
    return Container(
      margin: const EdgeInsets.only(top: 3),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0CC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Estimated',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF8A6A1F),
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  /// The teal "Jamaat: 5:30 AM" pill with a pencil, or "Add time".
  Widget _timePill(String? time24) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        color: _teal.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (time24 != null) ...[
            const Text(
              'Jamaat: ',
              style: TextStyle(
                fontSize: 14,
                color: _teal,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
            Text(Masjid.decode(time24).format(context), style: _timeStyle),
          ] else
            const Text(
              'Add time',
              style: TextStyle(
                fontSize: 14,
                color: _teal,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
              ),
            ),
          const SizedBox(width: 6),
          _iconWidget(_editIcon, size: 16, color: _teal),
        ],
      ),
    );
  }

  Widget _buildPrayerCard(Masjid m, int slot) {
    final prayerName = Masjid.slots[slot];
    final estimated = m.isSlotEstimated(slot);

    return Semantics(
      button: true,
      label: 'Change $prayerName jamaat time',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _editTime(m, slot),
        child: _card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prayerName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                      fontFamily: 'Inter',
                    ),
                  ),
                  if (estimated) _estimatedTag(),
                ],
              ),
              _timePill(m.timeForSlot(slot)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJumuahCard(Masjid m) {
    final estimated = m.jumuah != null && m.isSlotEstimated(5);

    return Semantics(
      button: true,
      label: m.jumuah == null ? "Add Jumu'ah time" : "Change Jumu'ah time",
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _editTime(m, 5),
        child: _card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _iconWidget(_jumuahIcon, size: 26, color: _brown),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Jumu'ah",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const Text(
                        'Friday only',
                        style: TextStyle(
                          fontSize: 12,
                          color: _teal,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                      if (estimated) _estimatedTag(),
                    ],
                  ),
                ],
              ),
              _timePill(m.jumuah),
            ],
          ),
        ),
      ),
    );
  }
}