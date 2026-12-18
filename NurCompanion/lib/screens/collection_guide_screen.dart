import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _textDark = Color(0xFF1F1F1F);
const Color _textSoft = Color(0xFF3A3A3A);

const TextStyle _headingStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _itemTitleStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: _textDark,
  height: 1.3,
  fontFamily: 'Inter',
);

const TextStyle _bodyStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: _textSoft,
  height: 1.5,
  fontFamily: 'Inter',
);

/// One line shown wherever collection content appears.
const String collectionsGuidelineNote =
    'All content in Collections is prepared in line with the guidance of the '
    'Quran (quran.com) and authentic hadith (sunnah.com).';

// ===================================================================
// DATA MODEL
// ===================================================================

/// A Quran verse or hadith that backs up an item. Tapping opens [url].
class GuideReference {
  const GuideReference(this.label, this.url);

  final String label; // e.g. 'Quran 2:31' or 'Sahih al-Bukhari 8'
  final String url;
}

/// One card: a step, a pillar, a prophet, a month...
class GuideItem {
  const GuideItem({
    required this.title,
    this.subtitle,
    this.arabic,
    this.body,
    this.bullets = const [],
    this.references = const [],
  });

  final String title;
  final String? subtitle; // small teal line under the title
  final String? arabic;
  final String? body;
  final List<String> bullets;
  final List<GuideReference> references;
}

class GuideSection {
  const GuideSection({this.heading, this.intro, required this.items});

  final String? heading;
  final String? intro;
  final List<GuideItem> items;
}

class CollectionGuide {
  const CollectionGuide({
    required this.title,
    required this.subtitle,
    required this.fallbackIcon,
    this.svgIcon,
    required this.intro,
    required this.sections,
    this.numbered = true,
  });

  final String title;
  final String subtitle; // one line on the Collections list
  final IconData fallbackIcon;
  final String? svgIcon;
  final String intro;
  final List<GuideSection> sections;
  final bool numbered; // show 1, 2, 3... badges on the cards
}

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
const _AppIcon _fontIcon =
    _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');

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

/// Opens a reference in the browser; shows a short message if it can't.
Future<void> openGuideLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't open the link")),
    );
  }
}

/// Small teal "pill" for a reference, tappable.
Widget guideReferenceChip(BuildContext context, GuideReference ref) {
  return InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () => openGuideLink(context, ref.url),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.open_in_new, size: 14, color: _teal),
          const SizedBox(width: 5),
          Text(
            ref.label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _teal,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    ),
  );
}

/// The guidelines note, styled as a soft footer.
Widget collectionsGuidelineFooter([String text = collectionsGuidelineNote]) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.verified_outlined, size: 18, color: _teal.withValues(alpha: 0.8)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B6B6B),
              height: 1.4,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    ),
  );
}

// ===================================================================
// SCREEN
// ===================================================================
class CollectionGuideScreen extends StatelessWidget {
  const CollectionGuideScreen({super.key, required this.guide});

  final CollectionGuide guide;

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      );

  bool get _hasArabic =>
      guide.sections.any((s) => s.items.any((i) => i.arabic != null));

  Widget _introCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _teal,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: _iconWidget(
              _AppIcon(guide.fallbackIcon, svg: guide.svgIcon),
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              guide.intro,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.5,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(BuildContext context, GuideItem item, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (guide.numbered) ...[
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: _cream,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: _brown,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: guide.numbered ? 5 : 0),
                      child: Text(item.title, style: _itemTitleStyle),
                    ),
                    if (item.subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _teal,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.arabic != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ArabicText(
                item.arabic!,
                fontSize: 24,
                height: 1.7,
                fontWeight: FontWeight.w600,
                color: _textDark,
              ),
            ),
          ],
          if (item.body != null) ...[
            const SizedBox(height: 10),
            Text(item.body!, style: _bodyStyle),
          ],
          for (final b in item.bullets)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8, right: 10, left: 2),
                    child: CircleAvatar(radius: 3, backgroundColor: _brown),
                  ),
                  Expanded(child: Text(b, style: _bodyStyle)),
                ],
              ),
            ),
          if (item.references.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in item.references) guideReferenceChip(context, r),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[_introCard()];
    for (final section in guide.sections) {
      if (section.heading != null) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(8, 24, 8, 4),
          child: Text(section.heading!, style: _headingStyle),
        ));
      } else {
        children.add(const SizedBox(height: 16));
      }
      if (section.intro != null) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Text(section.intro!, style: _bodyStyle),
        ));
      }
      children.add(const SizedBox(height: 8));
      var n = 1;
      for (final item in section.items) {
        children.add(_itemCard(context, item, n++));
      }
    }
    children.add(const SizedBox(height: 8));
    children.add(collectionsGuidelineFooter());

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: Text(guide.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
          if (_hasArabic)
            IconButton(
              icon: _iconWidget(_fontIcon, size: 24, color: Colors.white),
              tooltip: 'Arabic font',
              onPressed: () => showArabicFontPicker(context),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            children: children,
          ),
        ),
      ),
    );
  }
}
