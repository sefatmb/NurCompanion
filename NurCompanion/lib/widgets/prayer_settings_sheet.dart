import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../notifications/alert_scheduler.dart';
import '../services/prayer_settings.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: _textDark,
  fontFamily: 'Inter',
);

/// Goes up by one every time the calculation settings are applied.
/// Screens listen to it so they can recalculate their prayer times.
final ValueNotifier<int> prayerSettingsChanged = ValueNotifier<int>(0);

/// The calculation method + Asr choice sheet. Used by the Prayer Times
/// screen and the Settings screen so both always behave the same.
/// Returns true if the user pressed Apply.
Future<bool> showPrayerSettingsSheet(BuildContext context) async {
  final current = await PrayerSettings.load();
  if (!context.mounted) return false;

  var applied = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      var temp = current;
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          colorScheme: base.colorScheme.copyWith(
            primary: _teal,
            onPrimary: Colors.white,
          ),
          textTheme: base.textTheme.apply(fontFamily: 'Inter'),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (ctx, setSheet) {
                // One option row for the Asr choice, with our own text style
                Widget asrOption(String label, bool value) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () =>
                        setSheet(() => temp = temp.copyWith(hanafi: value)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Radio<bool>(
                            value: value,
                            activeColor: _teal,
                          ),
                          const SizedBox(width: 4),
                          Expanded(child: Text(label, style: _titleStyle)),
                        ],
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Calculation method',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _teal,
                          fontFamily: 'Inter',
                        ),
                      ),
                      DropdownButton<String>(
                        isExpanded: true,
                        style: _titleStyle,
                        dropdownColor: Colors.white,
                        icon: SvgPicture.asset(
                          'assets/icons/down.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            _teal,
                            BlendMode.srcIn,
                          ),
                        ),
                        value: temp.method,
                        items: PrayerSettings.methods.entries
                            .map((e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Text(
                                    e.value,
                                    overflow: TextOverflow.ellipsis,
                                    style: _titleStyle,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setSheet(() => temp = temp.copyWith(method: v)),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Asr calculation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _teal,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 4),
                      RadioGroup<bool>(
                        groupValue: temp.hanafi,
                        onChanged: (v) =>
                            setSheet(() => temp = temp.copyWith(hanafi: v)),
                        child: Column(
                          children: [
                            asrOption('Hanafi (later Asr)', true),
                            asrOption(
                                'Shafi / Maliki / Hanbali (standard)', false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                            ),
                          ),
                          onPressed: () async {
                            await temp.save();
                            applied = true;
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
    },
  );

  if (applied) {
    // Alerts depend on the calculation method, so rebuild them too
    AlertScheduler.rescheduleAll();
    prayerSettingsChanged.value++;
  }
  return applied;
}