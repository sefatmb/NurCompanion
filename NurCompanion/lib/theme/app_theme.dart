import 'package:flutter/material.dart';

/// The app's name, shown in the task switcher and on the splash screen.
/// (The name under the launcher icon is android:label in AndroidManifest.xml.)
const String kAppName = 'NurCompanion';

/// The colours used across the app. Screens keep their own copies of these
/// values; they all match this list.
class AppColors {
  AppColors._();

  static const Color teal = Color(0xFF336B79); // primary: app bars, buttons
  static const Color tealDark = Color(0xFF24505B); // snackbars, pressed states
  static const Color cream = Color(0xFFF7F4EB); // page background
  static const Color brown = Color(0xFFA57D5C); // icons in badges, accents
  static const Color green = Color(0xFF3E8E5B); // completed states
  static const Color red = Color(0xFFC0392B); // delete / errors
  static const Color textDark = Color(0xFF1F1F1F);
  static const Color textSoft = Color(0xFF3A3A3A);
  static const Color textMuted = Color(0xFF7A7A7A); // hints, inactive tabs
  static const Color divider = Color(0x14000000);
}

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
    secondary: AppColors.brown,
    onSecondary: Colors.white,
    error: AppColors.red,
    surface: Colors.white,
    onSurface: AppColors.textDark,
    surfaceTint: Colors.transparent, // no coloured tint on raised surfaces
  );

  const titleStyle = TextStyle(
    fontFamily: _font,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  final rounded16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: _font,
    scaffoldBackgroundColor: AppColors.cream,
    visualDensity: VisualDensity.standard,

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.teal,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: titleStyle,
      iconTheme: IconThemeData(color: Colors.white),
      actionsIconTheme: IconThemeData(color: Colors.white),
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
      actionTextColor: const Color(0xFFFFE2B8),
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
      linearTrackColor: Color(0x1F336B79),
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
      selectionColor: Color(0x40336B79),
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
      inactiveTrackColor: Color(0x33336B79),
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.brown,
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
