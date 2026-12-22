import 'dart:async';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/tasbeeh_queries.dart';
import '../models/tasbeeh_counter.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _green = Color(0xFF3E8E5B);
const Color _textDark = Color(0xFF1E2A29);

// ===================================================================
// ICONS
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _resetIcon =
    _AppIcon(Icons.refresh, svg: 'assets/icons/refresh.svg');
const _AppIcon _deleteIcon =
    _AppIcon(Icons.delete_outline, svg: 'assets/icons/trash.svg');
const _AppIcon _addIcon = _AppIcon(Icons.add, svg: 'assets/icons/add.svg');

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

/// Counters created the first time the screen is opened.
const List<(String, int)> _defaultCounters = [
  ('SubhanAllah', 33),
  ('Alhamdulillah', 33),
  ('Allahu Akbar', 34),
  ('Astaghfirullah', 100),
  ('La ilaha illallah', 100),
];

const String _seededKey = 'tasbeeh_defaults_added';

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key});

  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  final TasbeehQueries _queries = TasbeehQueries();

  List<TasbeehCounter> _counters = [];
  int _selected = 0;
  bool _loading = true;
  Timer? _saveTimer;
  TasbeehCounter? _unsaved; // latest count waiting to be written

  TasbeehCounter? get _current =>
      _counters.isEmpty ? null : _counters[_selected];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _flushSave();
    super.dispose();
  }

  Future<void> _load() async {
    var all = await _queries.getAll();
    if (all.isEmpty && !await _TasbeehPrefs.seeded()) {
      for (final (name, target) in _defaultCounters) {
        await _queries.insert(TasbeehCounter(name: name, target: target));
      }
      await _TasbeehPrefs.markSeeded();
      all = await _queries.getAll();
    }
    all.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0)); // oldest first
    if (!mounted) return;
    setState(() {
      _counters = all;
      _selected = _selected.clamp(0, all.isEmpty ? 0 : all.length - 1);
      _loading = false;
    });
  }

  // ---------- Counting ----------

  void _increment() {
    final c = _current;
    if (c == null) return;
    final updated = c.copyWith(count: c.count + 1);
    final finishedRound = updated.count % updated.target == 0;
    if (finishedRound) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() => _counters[_selected] = updated);
    _scheduleSave(updated);
  }

  void _scheduleSave(TasbeehCounter c) {
    _unsaved = c;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), _flushSave);
  }

  void _flushSave() {
    _saveTimer?.cancel();
    final c = _unsaved;
    _unsaved = null;
    if (c != null && c.id != null) _queries.update(c);
  }

  // ---------- Actions ----------

  Future<bool> _confirm(String title, String message, String yes) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title,
            style: const TextStyle(
                color: _teal, fontWeight: FontWeight.bold, fontFamily: 'Inter')),
        content: Text(message,
            style: const TextStyle(
                color: Color(0xFF3D4A49),
                fontWeight: FontWeight.w600,
                height: 1.4,
                fontFamily: 'Inter')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(
                    color: _teal, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _reset() async {
    final c = _current;
    if (c == null || c.count == 0) return;
    if (!await _confirm('Reset counter?', '${c.name} will go back to 0.', 'Reset')) {
      return;
    }
    final updated = c.copyWith(count: 0);
    setState(() => _counters[_selected] = updated);
    _scheduleSave(updated);
    _flushSave();
  }

  Future<void> _delete() async {
    final c = _current;
    if (c == null || c.id == null) return;
    if (!await _confirm('Delete counter?',
        '${c.name} and its count will be removed.', 'Delete')) {
      return;
    }
    _flushSave();
    await _queries.delete(c.id!);
    _selected = (_selected - 1).clamp(0, 1 << 30);
    await _load();
  }

  Future<void> _add() async {
    // Not disposed by hand: the dialog still uses them while it animates
    // closed. They are small and get garbage collected.
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    String? nameError;
    String? targetError;
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text('New counter',
                style: TextStyle(
                    color: _teal, fontWeight: FontWeight.bold, fontFamily: 'Inter')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  cursorColor: _teal,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g. SubhanAllahi wa bihamdihi',
                    errorText: nameError,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  cursorColor: _teal,
                  decoration: InputDecoration(
                    labelText: 'Target per round',
                    errorText: targetError,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel',
                    style: TextStyle(
                        color: _teal, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  shape:
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final target = int.tryParse(targetCtrl.text.trim()) ?? 0;
                  setDialogState(() {
                    nameError = name.isEmpty ? 'Give the counter a name' : null;
                    targetError = (target < 1 || target > 100000)
                        ? 'Enter a number from 1 to 100000'
                        : null;
                  });
                  if (nameError != null || targetError != null) return;
                  Navigator.pop(ctx, (name, target));
                },
                child: const Text('Add'),
              ),
            ],
          ),
        );
      },
    );
    if (result == null) return;
    _flushSave();
    await _queries.insert(TasbeehCounter(name: result.$1, target: result.$2));
    await _load();
    if (mounted) setState(() => _selected = _counters.length - 1);
  }

  // ---------- UI ----------

  Widget _counterChips() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (var i = 0; i < _counters.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_counters[i].name),
                selected: i == _selected,
                showCheckmark: false,
                onSelected: (_) {
                  _flushSave();
                  setState(() => _selected = i);
                },
                selectedColor: _teal,
                backgroundColor: Colors.white,
                side: BorderSide(color: _teal.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                labelStyle: TextStyle(
                  color: i == _selected ? Colors.white : _teal,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ActionChip(
            avatar: _iconWidget(_addIcon, size: 18, color: _teal),
            label: const Text('New'),
            onPressed: _add,
            backgroundColor: Colors.white,
            side: BorderSide(color: _teal.withValues(alpha: 0.3)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            labelStyle: const TextStyle(
              color: _teal,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  Widget _counterBody(TasbeehCounter c) {
    final inRound = c.count % c.target;
    final rounds = c.count ~/ c.target;
    // Right after finishing a round, show the full ring in green.
    final justFinished = c.count > 0 && inRound == 0;
    final progress = justFinished ? 1.0 : inRound / c.target;
    final shown = justFinished ? c.target : inRound;

    return LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth * 0.72).clamp(200.0, 300.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              c.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _textDark,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              rounds == 0
                  ? 'Target: ${c.target}'
                  : '$rounds ${rounds == 1 ? "round" : "rounds"} done  ·  Total ${c.count}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _brown,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 28),
            // The big button: tap anywhere on it to count
            Semantics(
              button: true,
              label: 'Count ${c.name}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _increment,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: size,
                        height: size,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          backgroundColor: _teal.withValues(alpha: 0.12),
                          color: justFinished ? _green : _teal,
                        ),
                      ),
                      Container(
                        width: size - 36,
                        height: size - 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: justFinished ? _green : null,
                          gradient: justFinished ? null : kHeaderGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.3),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$shown',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 56,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Inter',
                              ),
                            ),
                            Text(
                              justFinished ? 'Round complete' : 'of ${c.target}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Tap the circle to count',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7E8C8A),
                fontFamily: 'Inter',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _current;
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Tasbeeh'),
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
          if (c != null) ...[
            IconButton(
              icon: _iconWidget(_resetIcon, size: 24, color: AppColors.textDark),
              tooltip: 'Reset counter',
              onPressed: _reset,
            ),
            IconButton(
              icon: _iconWidget(_deleteIcon, size: 24, color: AppColors.textDark),
              tooltip: 'Delete counter',
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _counterChips(),
                    Expanded(
                      child: c == null
                          ? Center(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _add,
                                icon: const Icon(Icons.add),
                                label: const Text('Add a counter'),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: _counterBody(c),
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Remembers that the default counters were added once, so deleting all of
/// them doesn't bring them back.
class _TasbeehPrefs {
  static Future<bool> seeded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seededKey) ?? false;
  }

  static Future<void> markSeeded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seededKey, true);
  }
}
