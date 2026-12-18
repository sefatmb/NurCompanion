import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';
import 'collection_guide_screen.dart' show collectionsGuidelineFooter;

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _textDark = Color(0xFF1F1F1F);
const Color _textSoft = Color(0xFF3A3A3A);

const TextStyle _cardTitleStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _rowSubtitleStyle = TextStyle(
  fontSize: 13.5,
  fontWeight: FontWeight.w600,
  color: Color(0xFF6B6B6B),
  height: 1.35,
  fontFamily: 'Inter',
);

const TextStyle _groupHeadingStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _bodyStyle = TextStyle(
  fontSize: 15.5,
  fontWeight: FontWeight.w600,
  color: _textDark,
  height: 1.5,
  fontFamily: 'Inter',
);

const TextStyle _subStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: _textSoft,
  height: 1.45,
  fontFamily: 'Inter',
);

const TextStyle _bulletTitleStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: _textDark,
  height: 1.4,
  fontFamily: 'Inter',
);

// ===================================================================
// ICONS
// To use your own svg, add  svg: 'assets/icons/your_file.svg'  to the line.
// Without it, the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _fontIcon = _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _arrowIcon =
    _AppIcon(Icons.arrow_forward, svg: 'assets/icons/front.svg');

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

/// Teal app bar shared by both screens.
PreferredSizeWidget _appBar(BuildContext context, String title) {
  return AppBar(
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
            icon: _iconWidget(_fontIcon, size: 24, color: Colors.white),
            tooltip: 'Arabic font',
            onPressed: () => showArabicFontPicker(context),
          ),
     ],
  );
}

BoxDecoration _cardDecoration(double radius) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.08),
        blurRadius: 15,
        offset: const Offset(0, 5),
      ),
    ],
  );
}

class HajjGuideTopic {
  final String title;
  final String subtitle; // one line under the title on the list screen
  final String imageUrl;
  final IconData fallbackIcon;
  final List<Color> bannerGradient;
  final String? introText;
  final List<HajjGuideSection> sections;

  const HajjGuideTopic({
    required this.title,
    this.subtitle = '',
    required this.imageUrl,
    required this.fallbackIcon,
    required this.bannerGradient,
    this.introText,
    required this.sections,
  });
}

class HajjGuideSection {
  final String? headerTitle;
  final String? bodyText;
  final List<HajjBulletItem> bullets;

  const HajjGuideSection({
    this.headerTitle,
    this.bodyText,
    this.bullets = const [],
  });
}

class HajjBulletItem {
  final String title;
  final String? description;
  final String? arabicText;
  final String? translationText;

  const HajjBulletItem({
    required this.title,
    this.description,
    this.arabicText,
    this.translationText,
  });
}

class HajjUmrahScreen extends StatelessWidget {
  const HajjUmrahScreen({super.key});

  static const List<HajjGuideTopic> _topics = [
    // ---------------------------------------------------------
    // 1. INTRODUCTION TO HAJJ & UMRAH
    // ---------------------------------------------------------
    HajjGuideTopic(
      title: 'Introduction',
      subtitle: 'Meaning, types and differences',
      imageUrl: 'assets/images/hajj_01.jpg',
      fallbackIcon: Icons.mosque,
      bannerGradient: [Color(0xFF1D2B3A), Color(0xFF0F171E)],
      sections: [
        HajjGuideSection(
          headerTitle: 'Meaning of Hajj',
          bodyText:
          "Hajj is the annual pilgrimage to Makkah that Muslims are expected to make at least once in their lifetime (unless they are prevented from doing so by ill health or financial hardship) as it is the fifth pillar of Islam. The word Hajj is an Arabic word, meaning 'to intend a journey'.\nThe act of Hajj includes visiting the Kaabah during the month of Dhul Hijjah and doing all the mandatory rites for Hajj.",
        ),
        HajjGuideSection(
          headerTitle: 'Meaning of Umrah',
          bodyText:
          "Umrah is an Islamic pilgrimage to Makkah performed by Muslims that can be undertaken at any time of the year.\nIn Arabic, Umrah means 'to visit a populated place'. Umrah can be performed together along with Hajj and on other days as well.",
        ),
        HajjGuideSection(
          headerTitle: 'Types of Hajj',
          bullets: [
            HajjBulletItem(
              title: 'Hajj Ifrad',
              description:
              'Hajj Ifrad means isolated Hajj and this means that a person just performs Hajj but does not perform Umrah. The person who performs Hajj Ifrad is known as Mufrid. This is for the people who are living inside the boundaries of Masjid al Haram. The person will wear Ihram with the intention of performing Hajj only. This person can not perform Umrah, if he performs Umrah then he is no longer performing Hajj Ifrad.',
            ),
            HajjBulletItem(
              title: 'Hajj Qiran',
              description:
              'Hajj Qiran is also known as accompanied Hajj. It is for the people who do not live near Masjid al Haram. The person who performs this type of Hajj should wear Ihram with the intention of Umrah and Hajj, and both have to be performed in the same Ihram. One wears Ihram and then leaves Ihram after Hajj and Umrah is completed. The person can not leave Ihram until both Hajj and Umrah are completed.',
            ),
            HajjBulletItem(
              title: 'Hajj Tamattu',
              description:
              'When you perform Hajj together with Umrah it becomes Hajj Tamattu. It is also known as Mutamatti meaning enjoyable Hajj. People who come from abroad to perform Hajj usually do Hajj Tamattu because it includes Umrah as well. To be noted that Umrah has to be done before Hajj days. One has to perform Hajj Tamattu in two different Ihrams, one for Umrah and one for Hajj.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: 'Types of Umrah',
          bullets: [
            HajjBulletItem(
              title: 'Umrah Mufradah',
              description:
              'Umrah Mufradah refers to Umrah that is performed independently to Hajj and can be carried out at any point during the year, except during the days of Hajj.',
            ),
            HajjBulletItem(
              title: 'Umrah Tamattu',
              description:
              'When performed alongside the Hajj, Umrah is deemed as Umrah Tamattu and is part of a fuller enjoyable Hajj (Hajj Tamattu). More precisely, the rituals of the Umrah are performed first, and then the Hajj rituals are performed.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: 'The Differences between Hajj and Umrah',
          bullets: [
            HajjBulletItem(
              title:
              'Hajj is the fifth pillar of Islam, and it is mandatory for everyone who is physically and financially able to perform it once in a lifetime. Umrah is not a pillar of Islam and it is only recommended and not obligatory.',
            ),
            HajjBulletItem(
              title:
              'Hajj must be performed in the prescribed time period, namely the months of Hajj, and even more specifically, the major rites are done in the first two weeks of Dhul Hijjah. Umrah, however, can be done any time of the year.',
            ),
            HajjBulletItem(
              title:
              "Umrah involves only the rites of Tawaf and Sa'i with Ihram; whereas Hajj involves staying in Mina, performing the rite of Wuquf at Arafat, staying in Muzdalifa, and pelting the stone pillars, as well as sacrifice in some cases. Umrah, however, does not involve any of these.",
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------
    // 2. BASIC UMRAH GUIDE
    // ---------------------------------------------------------
    HajjGuideTopic(
      title: 'Basic Umrah Guide',
      subtitle: "4 steps, from Ihram to Tawaf and Sa'i",
      imageUrl: 'assets/images/hajj_02.jpg',
      fallbackIcon: Icons.explore,
      bannerGradient: [Color(0xFF2C3E50), Color(0xFF1A252F)],
      sections: [
        HajjGuideSection(
          headerTitle: '1 - Ihram',
          bullets: [
            HajjBulletItem(
              title: 'Take a bath (Ghusl)',
              description:
              'which showcases an act of washing away all impurities with the intention for Ihram.',
            ),
            HajjBulletItem(
              title: 'Change into Ihram sheets',
              description:
              'Men should change into the two fabrics known as Ridaa and Izaar, whereas women can wear any form of clothing which covers the body and head.',
            ),
            HajjBulletItem(
              title:
              'Perform the obligatory prayers or offer two rakaat of Sunnah prayer.',
            ),
            HajjBulletItem(
              title:
              'Face the direction of the Qibla and officially enter Ihram',
              description:
              'You must enter Ihram before you leave for the Meeqat in Makkah.',
            ),
            HajjBulletItem(
              title:
              'At the Meeqat, make the Niyyah (intention) to perform the Umrah.',
            ),
            HajjBulletItem(
              title:
              'Recite the Talbiyah and it is advised to keep reciting it from the moment Ihram is entered until the performance of the Tawaaf.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '2 - Tawaf',
          bullets: [
            HajjBulletItem(
              title:
              'Upon arriving at the Kaabah, stop reciting the Talbiyyah and you must be in Wudu (ablution).',
            ),
            HajjBulletItem(
              title:
              'Touch the Black Stone (Hajr e Aswad) and start the Tawaaf',
              description:
              'Ideally, touch it with your right hand and then kiss it. If, however, you are unable to kiss it directly, you can touch it with your hand then kiss your hand. If you are not able to touch the stone with your hand, face your hand in the direction of the stone and say "Allahu Akbar".',
            ),
            HajjBulletItem(
              title:
              'Make rounds around the Kaabah with the Kaabah being on your left.',
              description:
              "Men must keep the right shoulder uncovered during the Tawaaf, which is known as Idtibaa. This is done by placing the Ridaa beneath the right armpit and taking it up on the left shoulder. Men must also practice 'Raml' in the first three rounds of Tawaaf, which is essentially walking fast while taking small steps and walk normally during the other four rounds.",
            ),
            HajjBulletItem(
              title:
              'Upon finishing the seven rounds of Tawaaf, go to the station of Ibrahim (Maqaam e Ibraheem) and recite :',
              arabicText: 'وَاتَّخِذُوا مِن مَّقَامِ إِبْرَاهِيمَ مُصَلًّى',
              translationText:
              '(And take you (people) the Maqaam (place) of Ibraheem as a place of Prayer. [Quran; 2:125])',
            ),
            HajjBulletItem(
              title:
              'Perform two rakaat of prayer behind Maqaam e Ibraheem. If that is difficult, you can offer the prayers in any spot of the mosque.',
            ),
            HajjBulletItem(
              title:
              'Upon offering the prayer, head back to the Black Stone and touch it if possible.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: "3 - Sa'i between Safa and Marwa",
          bullets: [
            HajjBulletItem(
              title:
              "Head for the place of Sa'i and when you near the hill of Safa, the following should be recited :",
              arabicText:
              'إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ فَمَنْ حَجَّ الْبَيْتَ أَوِ اعْتَمَرَ فَلَا جُنَاحَ عَلَيْهِ أَن يَطَّوَّفَ بِهِمَا وَمَن تَطَوَّعَ خَيْرًا فَإِنَّ اللَّهَ شَاكِرٌ عَلِيمٌ',
              translationText:
              "(Verily, As-Safaa and Al-Marwah are from the symbols of Allah. So it is not a sin on him who performs Hajj or 'Umrah of the house (ka 'bah) to perform the going (tawaaf) between them. And whoever does good voluntarily, then verily, Allah is the All-Recognizer, All-Knower. [Quran; 2:158])",
            ),
            HajjBulletItem(
              title:
              'Ascend upon Mount Safaa, face the Qiblah, raise your hands and recite 3 times :',
              arabicText: 'الله أكبر، الله أكبر، الله أكبر',
              translationText:
              '(Allah is the Greatest, Allah is the Greatest, Allah is the Greatest.)',
            ),
            HajjBulletItem(
              title: 'Then recite :',
              arabicText:
              'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَ لَهُ الْحَمْدُ يُحْيِي وَ يُمِيتُ وَ هُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ؛ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، أَنْجَزَ وَعْدَهُ وَ نَصَرَ عَبْدَهُ وَ هَزَمَ الأَحْزَابَ وَ حْدَهُ',
              translationText:
              '(There is nothing worthy of worship except Allah, Alone. He has no partner, To Him belongs the kingdom, & all praise belongs to Him, & He has power above all things, There is nothing worthy of worship except Allah, He fulfilled His promise, Granted victory to His servant, And alone He defeated the allied army.)',
            ),
            HajjBulletItem(
              title:
              'Descend down to Marwah and the men are to run between the green lights',
              description:
              'The distance is marked by two green markers – the men should run till the second marker and then walk up normally to the hill of Marwah and climb up.',
            ),
            HajjBulletItem(
              title:
              'Face the Qibla and recite what you have said at Safa.',
            ),
            HajjBulletItem(
              title: 'Descend again and head towards Safa',
              description:
              'Upon reaching Safa, repeat what you did the first time and repeat the same when you go back to Marwah for seven circuits (One circuit is from Safa to Marwah).',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '4 - Shaving The Head / Cutting of Hair',
          bullets: [
            HajjBulletItem(
              title:
              "Upon the completion of the seven circuits, men should get their head completely shaved, or get their hair clipped. While women are forbidden to shave their heads and only allowed to have a lock or strand of their hair clipped. The act of cutting the hair symbolizes one's detachment from physical appearances and complete subjection to Allah.",
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------
    // 3. BASIC HAJJ GUIDE
    // ---------------------------------------------------------
    HajjGuideTopic(
      title: 'Basic Hajj Guide',
      subtitle: '11 steps, from Ihram to the farewell Tawaf',
      imageUrl: 'assets/images/hajj_03.jpg',
      fallbackIcon: Icons.account_balance,
      bannerGradient: [Color(0xFF1B3B2B), Color(0xFF0D1F16)],
      sections: [
        HajjGuideSection(
          headerTitle: '1 - Ihram',
          bullets: [
            HajjBulletItem(
              title: 'Take a bath (Ghusl)',
              description:
              'which showcases an act of washing away all impurities with the intention for Ihram.',
            ),
            HajjBulletItem(
              title: 'Change into Ihram sheets',
              description:
              'Men should change into the two fabrics known as Ridaa and Izaar, whereas women can wear any form of clothing which covers the body and head.',
            ),
            HajjBulletItem(
              title:
              'Perform the obligatory prayers or offer two rakaat of Sunnah prayer.',
            ),
            HajjBulletItem(
              title:
              'Face the direction of the Qibla and officially enter Ihram',
              description:
              'You must enter Ihram before you leave for the Meeqat in Makkah.',
            ),
            HajjBulletItem(
              title:
              'At the Meeqat, make the Niyyah (intention) to perform the Hajj.',
            ),
            HajjBulletItem(
              title:
              'Recite the Talbiyah and it is advised to keep reciting it from the moment Ihram is entered until the performance of the Tawaaf.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '2 - Tawaaf Al Qudum (Recommended)',
          bullets: [
            HajjBulletItem(
              title:
              'Upon arriving at the Kaabah, stop reciting the Talbiyyah and you must be in Wudu (ablution).',
            ),
            HajjBulletItem(
              title:
              'Touch the Black Stone (Hajr e Aswad) and start the Tawaaf.',
              description:
              'Ideally, touch it with your right hand and then kiss it. If, however, you are unable to kiss it directly, you can touch it with your hand then kiss your hand. If you are not able to touch the stone with your hand, face your hand in the direction of the stone and say "Allahu Akbar".',
            ),
            HajjBulletItem(
              title:
              'Make rounds around the Kaabah with the Kaabah being on your left.',
              description:
              "Men must keep the right shoulder uncovered during the Tawaaf, which is known as Idtibaa. This is done by placing the Ridaa beneath the right armpit and taking it up on the left shoulder. Men must also practice 'Raml' in the first three rounds of Tawaaf, which is essentially walking fast while taking small steps and walk normally during the other four rounds.",
            ),
            HajjBulletItem(
              title:
              'Upon finishing the seven rounds of Tawaaf, go to the station of Ibrahim (Maqaam e Ibraheem) and recite :',
              arabicText: 'وَاتَّخِذُوا مِن مَّقَامِ إِبْرَاهِيمَ مُصَلًّى',
              translationText:
              '(And take you (people) the Maqaam (place) of Ibraheem as a place of Prayer. [Quran; 2:125])',
            ),
            HajjBulletItem(
              title:
              'Perform two rakaat of prayer behind Maqaam e Ibraheem',
              description:
              'If that is difficult, you can offer the prayers in any spot of the mosque.',
            ),
            HajjBulletItem(
              title:
              'Upon offering the prayer, head back to the Black Stone and touch it if possible.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: "3 - Sa'i",
          bullets: [
            HajjBulletItem(
              title:
              "Head for the place of Sa'i and when you near the hill of Safa, the following should be recited :",
              arabicText:
              'إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ فَمَنْ حَجَّ الْبَيْتَ أَوِ اعْتَمَرَ فَلَا جُنَاحَ عَلَيْهِ أَن يَطَّوَّفَ بِهِمَا وَمَن تَطَوَّعَ خَيْرًا فَإِنَّ اللَّهَ شَاكِرٌ عَلِيمٌ',
              translationText:
              "(Verily, As-Safaa and Al-Marwah are from the symbols of Allah. So it is not a sin on him who performs Hajj or 'Umrah of the house (ka 'bah) to perform the going (tawaaf) between them. And whoever does good voluntarily, then verily, Allah is the All-Recognizer, All-Knower. [Quran; 2:158])",
            ),
            HajjBulletItem(
              title:
              'Ascend upon Mount Safaa, face the Qiblah, raise your hands and recite 3 times :',
              arabicText: 'الله أكبر، الله أكبر، الله أكبر',
              translationText:
              '(Allah is the Greatest, Allah is the Greatest, Allah is the Greatest.)',
            ),
            HajjBulletItem(
              title: 'Then recite :',
              arabicText:
              'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَ لَهُ الْحَمْدُ يُحْيِي وَ يُمِيتُ وَ هُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ؛ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ، أَنْجَزَ وَعْدَهُ وَ نَصَرَ عَبْدَهُ وَ هَزَمَ الأَحْزَابَ وَ حْدَهُ',
              translationText:
              '(There is nothing worthy of worship except Allah, Alone. He has no partner, To Him belongs the kingdom, & all praise belongs to Him, & He has power above all things, There is nothing worthy of worship except Allah, He fulfilled His promise, Granted victory to His servant, And alone He defeated the allied army.)',
            ),
            HajjBulletItem(
              title:
              'Descend down to Marwah and the men are to run between the green lights. The distance is marked by two green markers',
              description:
              'the men should run till the second marker and then walk up normally to the hill of Marwah and climb up.',
            ),
            HajjBulletItem(
              title:
              'Face the Qibla and recite what you have said at Safa.',
            ),
            HajjBulletItem(
              title: 'Descend again and head towards Safa',
              description:
              'Upon reaching Safa, repeat what you did the first time and repeat the same when you go back to Marwah for seven circuits (One circuit is from Safa to Marwah).',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '4 - Spend the night in Mina',
          bullets: [
            HajjBulletItem(
              title:
              'Set out from Makkah to the sprawling tent-city of Mina after the Fajr prayer on the 8th of Dhul Hijjah whether by foot along pilgrim paths or by buses and cars. It is an 8 km journey.',
            ),
            HajjBulletItem(
              title:
              'Spend the entire day in Mina up till Fajr of next day',
              description:
              'Most of the time in Mina is to be spent in prayer and remembering Allah.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '5 - Wuquf at Arafat',
          bullets: [
            HajjBulletItem(
              title:
              'On the 9th of Dhul Hijjah, travel to Arafat from Mina after Fajr reciting Istighfar and making supplications.',
            ),
            HajjBulletItem(
              title:
              'Upon reaching Mount Arafat, observe Duhr and Asr combined with Qasar prayers near the Jabal al-Rahmah from noon to sunset',
              description:
              'This act is known as Wuquf (standing before Allah), the most solemn rite of the Hajj.',
            ),
            HajjBulletItem(
              title:
              'After sunset, head to Muzdalifa to observe the evening prayers.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '6 - Spend the night in Muzdalifa',
          bullets: [
            HajjBulletItem(
              title:
              'Combine Maghrib and Isha prayers and spend the night in the open sky.',
            ),
            HajjBulletItem(
              title: 'Collect the pebbles you will need for the Stoning.',
            ),
            HajjBulletItem(
              title:
              'At dawn, perform Fajr prayers and before the sun has risen, set off for Mina again.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '7 - Stoning the Jamraat',
          bullets: [
            HajjBulletItem(
              title:
              'Throw seven pebbles at the Jamraat al Aqaba and after stoning of the pillars of temptation (signifying the temptations of Satan), a sacrifice is required if you are performing Hajj Qiran or Hajj Tamattu\'',
              description:
              'A sacrifice is recommended, although not required, for Hajj al-Ifrad.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '8 - Tawaaf Al Ifadah',
          bullets: [
            HajjBulletItem(
              title:
              'Return to Masjid al Haram in Makkah to perform Tawaaf al Ifadah before returning to Mina',
              description:
              'Repeat steps of Tawaaf (refer to Tawaaf al Qudum).',
            ),
            HajjBulletItem(
              title:
              "It is called 'Tawaaf al Ifadah' because the pilgrims pour forth ('Ifadah' means 'pouring forth') into Makkah from Mina. It is also called 'Tawaaf al Hajj' because by consensus of all the schools it is rukn of the Hajj.",
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle:
          '9 - Repeat Stoning on the 11th, 12th and 13th of Dhul Hijjah',
          bullets: [
            HajjBulletItem(
              title:
              'Spend time in Mina and throw seven pebbles at all three Jamraat on each day.',
            ),
            HajjBulletItem(
              title:
              'You will stone the three pillars in a set order, performing Jamraatul as Sughra, Jamraatul al Wusta and Jamraatul al Qubra.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: '10 - Shaving the head / Cutting of hair',
          bullets: [
            HajjBulletItem(
              title:
              'Men should get their head completely shaved, or get their hair clipped',
              description:
              "While women are forbidden to shave their heads and only allowed to have a lock or strand of their hair clipped. The act of cutting the hair symbolizes one's detachment from physical appearances and complete subjection to Allah.",
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: "11 - Tawaaf Al Wada'",
          bullets: [
            HajjBulletItem(
              title:
              'This Tawaaf (the farewell Tawaaf) marks the end of your Hajj',
              description:
              'Repeat steps of Tawaaf (refer to Tawaaf al Qudum).',
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------
    // 4. HOW TO WEAR IHRAM
    // ---------------------------------------------------------
    HajjGuideTopic(
      title: 'How to Wear Ihram',
      subtitle: 'For men and women',
      imageUrl: 'assets/images/hajj_04.jpg',
      fallbackIcon: Icons.checkroom,
      bannerGradient: [Color(0xFF34495E), Color(0xFF1C2833)],
      sections: [
        HajjGuideSection(
          headerTitle: 'Ihram for Men',
          bullets: [
            HajjBulletItem(
              title:
              'Prepare two pieces of plain white cloths which are without any hems, seams or buttons.',
              description:
              "The wraparound is called the Izar and the robe is called Rida'.",
            ),
            HajjBulletItem(
              title:
              'Wrap the Izar around the waist covering the area between the navel and feet.',
            ),
            HajjBulletItem(
              title:
              'Fasten the belt or clips around the Izar to avoid it slipping off.',
            ),
            HajjBulletItem(
              title:
              "Hold the Rida' horizontally behind your back like wearing a cape and bring the left top end over your shoulder towards your right armpit.",
            ),
            HajjBulletItem(
              title:
              'Bring the other end from below your right armpit towards over your left shoulder',
              description:
              'Your entire left shoulder area should be completely covered, with your right shoulder bare.',
            ),
            HajjBulletItem(
              title:
              'Tie or clip the ends behind your back to secure it. The Rida would be big and wide enough to go across your back.',
            ),
            HajjBulletItem(
              title:
              'Opt for footwear that reveals the ankles and toes.',
            ),
          ],
        ),
        HajjGuideSection(
          headerTitle: 'Ihram for Women',
          bullets: [
            HajjBulletItem(
              title:
              'Wear loose fitting clothing/robe that covers the whole body except for the hands and face that should remain exposed.',
            ),
            HajjBulletItem(
              title:
              'The clothing/robe can have seams and buttons but should be free of adornments and recommended to be in white or black.',
            ),
          ],
        ),
      ],
    ),

    // ---------------------------------------------------------
    // 5. RECOMMENDED ITEMS FOR HAJJ & UMRAH
    // ---------------------------------------------------------
    HajjGuideTopic(
      title: 'Recommended Items',
      subtitle: '10 things to pack for the journey',
      imageUrl: 'assets/images/hajj_05.jpg',
      fallbackIcon: Icons.backpack,
      bannerGradient: [Color(0xFF3E2723), Color(0xFF1B0F0D)],
      introText:
      'Top 10 Items You Should Get For Hajj & Umrah\nAs a traveller going for Hajj or Umrah, it is important to ensure that you are well prepared for the journey so you will be able to fully focus on the important things during your pilgrimage.\nHajj and Umrah journeys can be challenging and require a lot of vigilance and patience, especially for first time travellers as thousands of people from all over the world come together in the same place.\nHere is a list of 10 recommended items that may ease your pilgrimage and help you make the best of your spiritual journey in shaa Allah.',
      sections: [
        HajjGuideSection(
          bullets: [
            HajjBulletItem(
              title: 'Backpack',
              description:
              'A backpack will come in very handy when you are traveling between Arafat, Muzdalifah, Mina and Makkah. Make sure it is not too bulky or hard to handle. It will also be good to have a backpack that has many compartments to store all your necessities.',
            ),
            HajjBulletItem(
              title: 'Ihram Towel',
              description:
              'Ihram consists of two pieces of plain unsewn cloth for men – one for the upper body and one for the lower body. Pack around 2-3 extra sets of Ihram towels as they will be necessary especially during the Hajj journey.',
            ),
            HajjBulletItem(
              title: 'Travel Praying Mat',
              description:
              'It is always convenient to have your own set of travel prayer mat. It will ensure that you are always prepared to perform Salah anywhere at any time and keep you comfortable as the marble floors can be hard and very hot during the day too.',
            ),
            HajjBulletItem(
              title: 'Ihram Belt',
              description:
              'An Ihram belt will help to keep the Ihram garment in place. It usually comes with a pouch to keep your money & personal belongings safe. This item will be very convenient to carry around when you perform pilgrimage.',
            ),
            HajjBulletItem(
              title: 'First Aid Travel Pack',
              description:
              'A first aid kit is always necessary to be kept close to you. You should include the typical medicines or any medicine that is prescribed to you if you have any conditions.',
            ),
            HajjBulletItem(
              title: 'Journal',
              description:
              'A journal is perfect for writing down notes and reflections during pilgrimage. You can jot down your duas, experiences and thoughts of gratitude. It will also be handy to record names and contact information for your group, hotel or tours.',
            ),
            HajjBulletItem(
              title: 'Travel Pillow',
              description:
              'During your journey, you will spend many hours on coaches, airplanes and possibly trains and it is important to take care of your neck as strain may adversely affect your Hajj or Umrah. It is advisable to purchase a neck pillow for times when you wish to relax or sleep during the journey.',
            ),
            HajjBulletItem(
              title: 'Umbrella',
              description:
              'The usefulness of a good quality umbrella to deflect the sun "away", cannot be overemphasised for pilgrims especially men whom are prohibited from directly covering their heads (with a hat or scarf, for example), thereby increasing the risk of heat exposure.',
            ),
            HajjBulletItem(
              title: 'Miswak',
              description:
              'Miswak is a teeth cleaning twig made from the Salvadora persica tree and reputed to have been used over 7000 years ago. You should take a Miswak with you during pilgrimage so that you can use it before taking Wudhu.',
            ),
            HajjBulletItem(
              title: 'Wet Wipes',
              description:
              'Wet wipes are essential to be carried around during pilgrimage to keep you cool and clean at all times. Look out for unscented ones especially in the state of Ihram where the use of scent is prohibited. You should also opt for flushable ones which immediately starts to dissolve when flushed.',
            ),
          ],
        ),
      ],
    ),
  ];

  void _openTopic(BuildContext context, HajjGuideTopic topic) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HajjUmrahDetailScreen(topic: topic)),
    );
  }

  /// The topic photo, or its gradient + icon if the image can't load.
  /// [cacheWidth] decodes the photo at the size it is shown (faster, less memory).
  Widget _topicImage(HajjGuideTopic topic, {int? cacheWidth, double iconSize = 40}) {
    return Image.asset(
      topic.imageUrl,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      errorBuilder: (_, _, _) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: topic.bannerGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(topic.fallbackIcon, size: iconSize, color: Colors.white24),
        ),
      ),
    );
  }

  /// Big card at the top: photo with the title written over it.
  Widget _featuredCard(BuildContext context, HajjGuideTopic topic) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Container(
      decoration: _cardDecoration(24),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openTopic(context, topic),
          child: SizedBox(
            height: 180,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _topicImage(topic, cacheWidth: (700 * dpr).round(), iconSize: 64),
                // dark fade at the bottom so the white text is readable
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.35, 1.0],
                      colors: [Colors.transparent, Color(0xCC000000)],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              topic.title,
                              style: _cardTitleStyle.copyWith(
                                color: Colors.white,
                                fontSize: 22,
                              ),
                            ),
                            if (topic.subtitle.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                topic.subtitle,
                                style: _rowSubtitleStyle.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _iconWidget(_arrowIcon, size: 24, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Compact row: square thumbnail, title and one-line description, arrow.
  Widget _topicRow(BuildContext context, HajjGuideTopic topic) {
    const double thumb = 84;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _cardDecoration(20),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openTopic(context, topic),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: thumb,
                    height: thumb,
                    child: _topicImage(topic, cacheWidth: (thumb * 2 * dpr).round()),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(topic.title, style: _cardTitleStyle.copyWith(fontSize: 17)),
                      if (topic.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(topic.subtitle, style: _rowSubtitleStyle),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _iconWidget(_arrowIcon, size: 22, color: _teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _groupHeading(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 24, 8, 12),
      child: Text(text, style: _groupHeadingStyle),
    );
  }

  @override
  Widget build(BuildContext context) {
    // _topics order: introduction, umrah, hajj, ihram, items
    return Scaffold(
      backgroundColor: _cream,
      appBar: _appBar(context, 'Hajj and Umrah'),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              _featuredCard(context, _topics[0]),
              _groupHeading('Step-by-step guides'),
              _topicRow(context, _topics[1]),
              _topicRow(context, _topics[2]),
              _groupHeading('Getting ready'),
              _topicRow(context, _topics[3]),
              _topicRow(context, _topics[4]),
              const SizedBox(height: 12),
              collectionsGuidelineFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class HajjUmrahDetailScreen extends StatelessWidget {
  final HajjGuideTopic topic;

  const HajjUmrahDetailScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: _appBar(context, topic.title),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top rounded banner image
                Container(
                  decoration: _cardDecoration(24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      height: 190,
                      child: Image.asset(
                        topic.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: topic.bannerGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              topic.fallbackIcon,
                              size: 70,
                              color: Colors.white24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Main article heading
                Text(
                  topic.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 20),

                // optional intro paragraph
                if (topic.introText != null) ...[
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: _teal,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(topic.introText!, style: _bodyStyle),
                  const SizedBox(height: 20),
                ],

                // sections
                for (final section in topic.sections) ...[
                  if (section.headerTitle != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _teal,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        section.headerTitle!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (section.bodyText != null) ...[
                    Text(section.bodyText!, style: _bodyStyle),
                    const SizedBox(height: 22),
                  ],

                  for (final bullet in section.bullets) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // bullet title
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 8, right: 10),
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: _teal,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  bullet.title,
                                  style: _bulletTitleStyle,
                                ),
                              ),
                            ],
                          ),

                          // optional sub-description
                          if (bullet.description != null) ...[
                            const SizedBox(height: 6),
                            Text(bullet.description!, style: _subStyle),
                          ],

                          // optional Arabic verse / dua
                          if (bullet.arabicText != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ArabicText(
                                bullet.arabicText!,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                          ],

                          // optional verse / dua translation
                          if (bullet.translationText != null) ...[
                            const SizedBox(height: 8),
                            Text(bullet.translationText!, style: _subStyle),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 16),
                collectionsGuidelineFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}