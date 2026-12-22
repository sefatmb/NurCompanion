import 'package:flutter/material.dart';

/// The app's name, shown in the task switcher and on the splash screen.
/// (The name under the launcher icon is android:label in AndroidManifest.xml.)
const String kAppName = 'NurCompanion';

/// The colours used across the app. Every screen uses these same values,
/// so the whole app reads as one design.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF16968A); // teal-green: headers, buttons, tiles
  static const Color primaryDark = Color(0xFF0E7268); // pressed states, snackbars
  static const Color primaryLight = Color(0xFFE2F3F1); // icon circles, soft highlights
  static const Color background = Color(0xFFF4F8F7); // page background
  static const Color surface = Colors.white; // cards, sheets, top bars
  static const Color green = Color(0xFF3E8E5B); // completed states
  static const Color red = Color(0xFFC0392B); // delete / errors
  static const Color textDark = Color(0xFF1E2A29);
  static const Color textSoft = Color(0xFF3D4A49);
  static const Color textMuted = Color(0xFF7E8C8A); // hints, inactive tabs
  static const Color divider = Color(0x14000000);

  // Older names, kept so nothing breaks.
  static const Color teal = primary;
  static const Color tealDark = primaryDark;
  static const Color cream = background;
  static const Color brown = primary;
}

/// Corner radius used by every card, so all pages line up.
const double kCardRadius = 20;

/// Space between the screen edge and the content on every page.
const double kPagePadding = 16;

const String _font = 'Inter';

/// One theme for the whole app, so everything a screen doesn't style itself
/// (dialogs, snackbars, pickers, switches, ripples, text selection...) looks
/// the same everywhere instead of Material's default purple.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.teal,
    onPrimary: Colors.white,
    secondary: AppColors.primary,
    onSecondary: Colors.white,
    error: AppColors.red,
    surface: Colors.white,
    onSurface: AppColors.textDark,
    surfaceTint: Colors.transparent, // no coloured tint on raised surfaces
  );

  const titleStyle = TextStyle(
    fontFamily: _font,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  final rounded16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: _font,
    scaffoldBackgroundColor: AppColors.background,
    visualDensity: VisualDensity.standard,

    // White top bar with a dark title, the same on every page.
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: titleStyle,
      iconTheme: IconThemeData(color: AppColors.textDark),
      actionsIconTheme: IconThemeData(color: AppColors.textDark),
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kCardRadius)),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.teal,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: AppColors.textSoft,
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: Color(0x33000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.tealDark,
      actionTextColor: const Color(0xFFA8EDE4),
      contentTextStyle: const TextStyle(
        fontFamily: _font,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.teal,
      linearTrackColor: AppColors.primaryLight,
      circularTrackColor: Colors.transparent,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: rounded16,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: _font,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: rounded16,
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.teal,
        side: const BorderSide(color: AppColors.teal, width: 1.5),
        shape: rounded16,
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.teal,
        textStyle: const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),

    // Only colours: the text fields style their own borders and fills.
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(
        fontFamily: _font,
        color: Colors.black38,
        fontWeight: FontWeight.w500,
      ),
      labelStyle: TextStyle(fontFamily: _font, color: AppColors.textMuted),
      floatingLabelStyle: TextStyle(fontFamily: _font, color: AppColors.teal),
    ),

    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.teal,
      selectionColor: Color(0x4016968A),
      selectionHandleColor: AppColors.teal,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.teal,
      side: const BorderSide(color: Color(0x1F000000)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.teal : null,
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.teal : null,
      ),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.teal : null,
      ),
    ),

    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.teal,
      thumbColor: AppColors.teal,
      inactiveTrackColor: Color(0x3316968A),
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.primary,
      titleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: _font,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      ),
    ),

    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.teal,
      unselectedItemColor: AppColors.textMuted,
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.tealDark,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(fontFamily: _font, color: Colors.white, fontSize: 12.5),
    ),
  );
}
