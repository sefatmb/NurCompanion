import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';

import 'package:flutter_svg/flutter_svg.dart';

import 'duas_screen.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _headingStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: Color(0xFF1E2A29),
  fontFamily: 'Inter',
);

const TextStyle _titleStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: _textDark,
  height: 1.3,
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
const _AppIcon _arrowIcon = _AppIcon(
  Icons.chevron_right,
  svg: 'assets/icons/front.svg',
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

// ===================================================================
// THE LIST
// id = the dua's number in duas_screen.dart. The section order below is
// the order the headings show up on screen.
// ===================================================================
class _DuaItem {
  const _DuaItem(this.id, this.name, this.category);

  final String id;
  final String name;
  final String category;
}

const List<String> _sections = duaSections;

const List<_DuaItem> _duaItems = [
  _DuaItem('1', 'Dua during thunder', 'Weather & Travel'),
  _DuaItem('2', 'Dua for travelling', 'Weather & Travel'),
  _DuaItem('3', 'Dua before eating food', 'Food & Drink'),
  _DuaItem('4', 'Dua after eating food', 'Food & Drink'),
  _DuaItem('5', 'When visiting the sick', 'Health & Protection'),
  _DuaItem('6', 'When entering the toilet', 'Daily Routine'),
  _DuaItem('7', 'When exiting the toilet', 'Daily Routine'),
  _DuaItem('8', 'Dua after sneezing', 'Daily Routine'),
  _DuaItem('9', 'Dua upon seeing someone in trial', 'Health & Protection'),
  _DuaItem('10', 'Dua for entering the house', 'Daily Routine'),
  _DuaItem('11', 'Dua for leaving the house', 'Daily Routine'),
  _DuaItem('12', 'Dua during the call to prayer (Adhan)', 'Masjid & Worship'),
  _DuaItem('13', 'Dua for doubts in faith', 'Masjid & Worship'),
  _DuaItem('14', 'Dua for difficult matters', 'Health & Protection'),
  _DuaItem('15', 'Dua after hearing bad news', 'Health & Protection'),
  _DuaItem('16', 'Dua when waking up', 'Daily Routine'),
  _DuaItem('17', 'Dua before sleeping', 'Daily Routine'),
  _DuaItem('18', 'Dua when entering the Masjid', 'Masjid & Worship'),
  _DuaItem('19', 'Dua when leaving the Masjid', 'Masjid & Worship'),
  _DuaItem('20', 'Dua for seeking knowledge', 'Masjid & Worship'),
  _DuaItem('21', 'Dua for parents', 'Health & Protection'),
  _DuaItem('22', 'Dua when it rains', 'Weather & Travel'),
  _DuaItem('23', 'Dua when looking in the mirror', 'Daily Routine'),
  _DuaItem('24', 'Dua when wearing clothes', 'Daily Routine'),
  _DuaItem('25', 'Dua when breaking fast (Iftar)', 'Food & Drink'),
  _DuaItem('26', 'Dua for anxiety and sorrow', 'Health & Protection'),
  _DuaItem('27', 'Dua for protection from illness', 'Health & Protection'),
  _DuaItem('28', 'Dua during a windstorm', 'Weather & Travel'),
  _DuaItem('29', 'Dua for someone who does good to you', 'Daily Routine'),
  _DuaItem(
    '30',
    'Dua for goodness in this world & Hereafter',
    'Masjid & Worship',
  ),
  _DuaItem('31', 'Dua after making wudu', 'Masjid & Worship'),
  _DuaItem(
    '32',
    'The best way to ask forgiveness (Sayyid al-Istighfar)',
    'Forgiveness & Remembrance',
  ),
  _DuaItem(
    '33',
    'Asking Allah to forgive and accept repentance',
    'Forgiveness & Remembrance',
  ),
  _DuaItem(
    '34',
    'Asking Allah for pardon (Laylatul Qadr)',
    'Forgiveness & Remembrance',
  ),
  _DuaItem('35', 'Dua when angry', 'Forgiveness & Remembrance'),
  _DuaItem('36', 'When something pleases you', 'Forgiveness & Remembrance'),
  _DuaItem('37', 'Dua for a firm heart in faith', 'Masjid & Worship'),
  _DuaItem('38', 'Dua upon seeing the new moon', 'Weather & Travel'),
  _DuaItem(
    '39',
    'For protection from all harm (say 3 times)',
    'Health & Protection',
  ),
  _DuaItem('40', 'When feeling pain in the body', 'Health & Protection'),
  _DuaItem(
    '41',
    'Asking for wellbeing in this life and the next',
    'Health & Protection',
  ),
  _DuaItem('42', 'When afraid or under pressure', 'Health & Protection'),
  _DuaItem('43', 'Dua for relief from debt', 'Health & Protection'),
  _DuaItem('44', 'Dua for patience and steadfastness', 'Health & Protection'),
  _DuaItem('45', 'Dua for spouse and children', 'Family & Others'),
  _DuaItem('46', 'Congratulating a newly married person', 'Family & Others'),
  _DuaItem('47', 'When visiting the graves', 'Family & Others'),
  _DuaItem('48', 'Dua for someone who has died', 'Family & Others'),
  _DuaItem(
    '50',
    'Upon hearing good news or blessings',
    'Forgiveness & Remembrance',
  ),
];

class DuasListScreen extends StatelessWidget {
  const DuasListScreen({super.key});

  void _openDua(BuildContext context, _DuaItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DuaScreen(initialDuaId: item.id)),
    );
  }

  /// One small row: number badge, dua name, arrow.
  Widget _duaRow(BuildContext context, _DuaItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDua(context, item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(child: Text(item.name, style: _titleStyle)),
                const SizedBox(width: 8),
                _iconWidget(_arrowIcon, size: 22, color: _teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Duas'),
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
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              for (final section in _sections) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                  child: Text(section, style: _headingStyle),
                ),
                for (final item in _duaItems.where(
                  (d) => d.category == section,
                ))
                  _duaRow(context, item),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
