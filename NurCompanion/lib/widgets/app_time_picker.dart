import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _red = Color(0xFFC0392B);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _helpStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _captionStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w600,
  color: Color(0xFF3D4A49),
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

// Shown while on the dial: tap it to type the time instead
const _AppIcon _keyboardIcon =
    _AppIcon(Icons.keyboard_outlined, svg: 'assets/icons/keyboard.svg');
// Shown while typing: tap it to go back to the dial
const _AppIcon _clockIcon =
    _AppIcon(Icons.access_time, svg: 'assets/icons/clock.svg');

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

/// The app's own time picker. Same idea as Flutter's showTimePicker:
/// pick the hour on a dial, then the minute, or switch to typing.
/// Follows the device's 12 / 24 hour setting. Returns null if cancelled.
Future<TimeOfDay?> showAppTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String helpText = 'Select time',
}) {
  return showDialog<TimeOfDay>(
    context: context,
    builder: (_) => _AppTimePickerDialog(
      initialTime: initialTime,
      helpText: helpText,
    ),
  );
}

class _AppTimePickerDialog extends StatefulWidget {
  const _AppTimePickerDialog({
    required this.initialTime,
    required this.helpText,
  });

  final TimeOfDay initialTime;
  final String helpText;

  @override
  State<_AppTimePickerDialog> createState() => _AppTimePickerDialogState();
}

class _AppTimePickerDialogState extends State<_AppTimePickerDialog> {
  late int _hour; // always 0-23
  late int _minute;
  late bool _pm;
  bool _selectingHour = true;
  bool _inputMode = false;
  String? _error;

  final TextEditingController _hourCtrl = TextEditingController();
  final TextEditingController _minuteCtrl = TextEditingController();

  bool get _is24 => MediaQuery.alwaysUse24HourFormatOf(context);

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
    _pm = _hour >= 12;
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minuteCtrl.dispose();
    super.dispose();
  }

  // ---------- Helpers ----------

  String _two(int n) => n.toString().padLeft(2, '0');

  int get _displayHour => _hour % 12 == 0 ? 12 : _hour % 12;

  String get _hourText => _is24 ? _two(_hour) : '$_displayHour';

  void _setPeriod(bool pm) {
    setState(() {
      _pm = pm;
      _hour = _hour % 12 + (pm ? 12 : 0);
    });
  }

  // ---------- Dial touches ----------

  void _handleDial(Offset p, double size) {
    final d = p - Offset(size / 2, size / 2);
    var angle = math.atan2(d.dx, -d.dy); // 0 = top, clockwise
    if (angle < 0) angle += 2 * math.pi;

    setState(() {
      if (_selectingHour) {
        final idx = (angle / (math.pi / 6)).round() % 12;
        if (_is24) {
          final inner = d.distance < size / 2 * 0.67;
          _hour = inner ? (idx == 0 ? 0 : idx + 12) : (idx == 0 ? 12 : idx);
        } else {
          _hour = idx + (_pm ? 12 : 0);
        }
      } else {
        _minute = (angle / (math.pi / 30)).round() % 60;
      }
      _pm = _hour >= 12;
    });
  }

  // After the hour is chosen, move on to the minute (like the default picker).
  void _finishDial() {
    if (_selectingHour) setState(() => _selectingHour = false);
  }

  // ---------- Keyboard input ----------

  void _syncControllers() {
    _hourCtrl.text = _hourText;
    _minuteCtrl.text = _two(_minute);
  }

  /// Reads the typed hour and minute. Returns false (and shows an error)
  /// if they are not a valid time.
  bool _applyInput() {
    final h = int.tryParse(_hourCtrl.text);
    final m = int.tryParse(_minuteCtrl.text);
    final validMinute = m != null && m >= 0 && m <= 59;
    final validHour = h != null && (_is24 ? (h >= 0 && h <= 23) : (h >= 1 && h <= 12));

    if (!validHour || !validMinute) {
      setState(() => _error = 'Enter a valid time');
      return false;
    }
    setState(() {
      _hour = _is24 ? h : h % 12 + (_pm ? 12 : 0);
      _minute = m;
      _error = null;
    });
    return true;
  }

  void _toggleMode() {
    if (_inputMode) {
      if (!_applyInput()) return;
      setState(() => _inputMode = false);
    } else {
      _syncControllers();
      setState(() {
        _inputMode = true;
        _error = null;
      });
    }
  }

  void _onOk() {
    if (_inputMode && !_applyInput()) return;
    Navigator.pop(context, TimeOfDay(hour: _hour, minute: _minute));
  }

  // ---------- Pieces ----------

  /// Big hour / minute box. A tappable label on the dial, a text field when typing.
  Widget _timeBox({
    required String text,
    required bool selected,
    required VoidCallback onTap,
    required TextEditingController controller,
    required String caption,
  }) {
    const boxStyle = TextStyle(
      fontSize: 44,
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    );

    Widget box;
    if (_inputMode) {
      OutlineInputBorder border(Color color) => OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: color, width: 2),
          );
      box = SizedBox(
        width: 88,
        height: 80,
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          cursorColor: _teal,
          style: boxStyle.copyWith(color: _textDark),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: _cream,
            contentPadding: EdgeInsets.zero,
            enabledBorder: border(Colors.transparent),
            focusedBorder: border(_teal),
            errorBorder: border(_red),
            focusedErrorBorder: border(_red),
            errorText: _error != null ? '' : null,
            errorStyle: const TextStyle(fontSize: 0, height: 0),
          ),
        ),
      );
    } else {
      box = GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 88,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _teal : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            style: boxStyle.copyWith(color: selected ? Colors.white : _teal),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        box,
        if (_inputMode) ...[
          const SizedBox(height: 4),
          Text(caption, style: _captionStyle),
        ],
      ],
    );
  }

  Widget _periodButton(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        height: 37,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _teal : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? _teal : Colors.black12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _teal,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _timeBox(
          text: _hourText,
          selected: _selectingHour,
          onTap: () => setState(() => _selectingHour = true),
          controller: _hourCtrl,
          caption: 'Hour',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(
            height: 80,
            child: Center(
              child: Text(
                ':',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w600,
                  color: _teal,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ),
        _timeBox(
          text: _two(_minute),
          selected: !_selectingHour,
          onTap: () => setState(() => _selectingHour = false),
          controller: _minuteCtrl,
          caption: 'Minute',
        ),
        if (!_is24) ...[
          const SizedBox(width: 12),
          Column(
            children: [
              _periodButton('AM', !_pm, () => _setPeriod(false)),
              const SizedBox(height: 6),
              _periodButton('PM', _pm, () => _setPeriod(true)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDial(double size) {
    return SizedBox(
      width: size,
      height: size,
      child: GestureDetector(
        onPanStart: (d) => _handleDial(d.localPosition, size),
        onPanUpdate: (d) => _handleDial(d.localPosition, size),
        onPanEnd: (_) => _finishDial(),
        onTapDown: (d) => _handleDial(d.localPosition, size),
        onTapUp: (_) => _finishDial(),
        child: CustomPaint(
          size: Size(size, size),
          painter: _DialPainter(
            selectingHour: _selectingHour,
            hour: _hour,
            minute: _minute,
            is24: _is24,
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        IconButton(
          icon: _iconWidget(
            _inputMode ? _clockIcon : _keyboardIcon,
            size: 24,
            color: _teal,
          ),
          tooltip: _inputMode ? 'Switch to dial' : 'Switch to keyboard',
          onPressed: _toggleMode,
        ),
        const Spacer(),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: _teal,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
        ),
        const SizedBox(width: 4),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _teal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          onPressed: _onOk,
          child: const Text('OK'),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        _error!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _red,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  // ---------- Dialog ----------

  @override
  Widget build(BuildContext context) {
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final sideBySide = landscape && !_inputMode;

    final Widget content;
    if (sideBySide) {
      // Landscape: header and buttons on the left, dial on the right
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.helpText, style: _helpStyle),
                const SizedBox(height: 16),
                _buildHeader(),
                const SizedBox(height: 16),
                _buildActions(),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _buildDial(220),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.helpText, style: _helpStyle),
          const SizedBox(height: 16),
          _buildHeader(),
          if (_error != null) _buildError(),
          if (!_inputMode) ...[
            const SizedBox(height: 20),
            Center(child: _buildDial(256)),
          ],
          const SizedBox(height: 12),
          _buildActions(),
        ],
      );
    }

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sideBySide ? 580 : 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: content,
        ),
      ),
    );
  }
}

/// Draws the round dial: numbers, the hand and the selected circle.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.selectingHour,
    required this.hour,
    required this.minute,
    required this.is24,
  });

  final bool selectingHour;
  final int hour; // 0-23
  final int minute;
  final bool is24;

  // Where the numbers sit, as a fraction of the dial radius
  static const double _outerR = 0.82;
  static const double _innerR = 0.52;

  String _two(int n) => n.toString().padLeft(2, '0');

  void _label(Canvas canvas, String text, Offset center, Color color,
      double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    canvas.drawCircle(c, r, Paint()..color = _cream);

    // Where the hand points
    final double angle;
    final double ringR;
    if (selectingHour) {
      angle = (hour % 12) * math.pi / 6;
      ringR = (is24 && (hour == 0 || hour > 12)) ? _innerR : _outerR;
    } else {
      angle = minute * math.pi / 30;
      ringR = _outerR;
    }
    final sel = c + Offset(math.sin(angle), -math.cos(angle)) * (r * ringR);

    // Hand, centre dot and the selected circle
    canvas.drawLine(
      c,
      sel,
      Paint()
        ..color = _teal
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, 4, Paint()..color = _teal);
    canvas.drawCircle(sel, 22, Paint()..color = _teal);

    // Numbers
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final dir = Offset(math.sin(a), -math.cos(a));

      if (selectingHour) {
        final outerValue = i == 0 ? 12 : i;
        final outerSelected =
            is24 ? hour == outerValue : displayHour == outerValue;
        _label(
          canvas,
          '$outerValue',
          c + dir * (r * _outerR),
          outerSelected ? Colors.white : _textDark,
          18,
        );

        if (is24) {
          final innerValue = i == 0 ? 0 : i + 12;
          _label(
            canvas,
            _two(innerValue),
            c + dir * (r * _innerR),
            hour == innerValue ? Colors.white : _textDark,
            15,
          );
        }
      } else {
        final value = i * 5;
        _label(
          canvas,
          _two(value),
          c + dir * (r * _outerR),
          minute == value ? Colors.white : _textDark,
          18,
        );
      }
    }

    // A minute that is not on a number gets a small white dot
    if (!selectingHour && minute % 5 != 0) {
      canvas.drawCircle(sel, 3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.selectingHour != selectingHour ||
      old.hour != hour ||
      old.minute != minute ||
      old.is24 != is24;
}