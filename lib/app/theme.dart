import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_settings.dart';

abstract final class KinfitColors {
  static bool get isDark => appSettings.oledDarkMode;
  static Color get ink =>
      isDark ? const Color(0xFFF5F5F5) : const Color(0xFF202020);
  static Color get muted =>
      isDark ? const Color(0xFFACACAC) : const Color(0xFF525252);
  static Color get canvas =>
      isDark ? const Color(0xFF000000) : const Color(0xFFF8F8F8);
  static const primary = Color(0xFFBA0020);
  static const brandInk = Color(0xFF202020);
  static const onPrimary = Colors.white;
  static const brandTint = Color(0xFFFFEBEF);
  static const header = Color(0xFF820017);
  static const trackingLine = Color(0xFFFFD96D);
  static const trackingReady = Color(0xFFAEDFFF);
  static Color get accent => isDark ? const Color(0xFFFF8197) : primary;
  static const headerHighlight = Color(0xFFFFD96D);
  static Color get line =>
      isDark ? const Color(0xFF282828) : const Color(0xFFEADDE0);
  static Color get surface => isDark ? const Color(0xFF101010) : Colors.white;
  static Color get raisedSurface =>
      isDark ? const Color(0xFF202020) : Colors.white;
  static Color get softSurface => isDark ? const Color(0xFF2A181C) : brandTint;
  static Color get errorSurface =>
      isDark ? const Color(0xFF301820) : const Color(0xFFFDECEF);
  static Color get alertSurface =>
      isDark ? const Color(0xFF2B2115) : const Color(0xFFFFF5E9);
  static const trackingWaiting = Color(0xFFFFD96D);
}

final _isIOS = defaultTargetPlatform == TargetPlatform.iOS;

ThemeData get kinfitTheme => ThemeData(
  useMaterial3: true,
  brightness: KinfitColors.isDark ? Brightness.dark : Brightness.light,
  fontFamily: _isIOS ? 'CupertinoSystemText' : null,
  // Keep Flutter's platform-aware defaults (including iOS route transitions,
  // text selection handles, switches, and scroll physics) enabled.
  platform: defaultTargetPlatform,
  cupertinoOverrideTheme: CupertinoThemeData(
    brightness: KinfitColors.isDark ? Brightness.dark : Brightness.light,
    primaryColor: KinfitColors.primary,
    scaffoldBackgroundColor: KinfitColors.canvas,
    textTheme: CupertinoTextThemeData(
      primaryColor: KinfitColors.primary,
      textStyle: TextStyle(
        fontFamily: 'CupertinoSystemText',
        fontSize: 17,
        letterSpacing: -.41,
        color: KinfitColors.ink,
      ),
      navTitleTextStyle: TextStyle(
        fontFamily: 'CupertinoSystemText',
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -.41,
        color: KinfitColors.ink,
      ),
      navLargeTitleTextStyle: TextStyle(
        fontFamily: 'CupertinoSystemDisplay',
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: .38,
        color: KinfitColors.ink,
      ),
    ),
  ),
  scaffoldBackgroundColor: KinfitColors.canvas,
  colorScheme: ColorScheme.fromSeed(
    seedColor: KinfitColors.primary,
    primary: KinfitColors.primary,
    brightness: KinfitColors.isDark ? Brightness.dark : Brightness.light,
    surface: KinfitColors.surface,
    onSurface: KinfitColors.ink,
    error: KinfitColors.isDark
        ? const Color(0xFFFFABB5)
        : const Color(0xFF8B1734),
  ),
  textTheme: TextTheme(
    headlineMedium: TextStyle(
      fontSize: 30,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: KinfitColors.ink,
      letterSpacing: -1,
      fontFamily: _isIOS ? 'CupertinoSystemDisplay' : null,
    ),
    headlineSmall: TextStyle(
      fontSize: 23,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: KinfitColors.ink,
      letterSpacing: -.5,
      fontFamily: _isIOS ? 'CupertinoSystemDisplay' : null,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: KinfitColors.ink,
      fontFamily: _isIOS ? 'CupertinoSystemDisplay' : null,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: KinfitColors.ink,
      fontFamily: _isIOS ? 'CupertinoSystemText' : null,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.5,
      color: KinfitColors.ink,
      fontFamily: _isIOS ? 'CupertinoSystemText' : null,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      color: KinfitColors.muted,
      fontFamily: _isIOS ? 'CupertinoSystemText' : null,
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: KinfitColors.surface,
    foregroundColor: KinfitColors.ink,
    toolbarHeight: 60,
    titleSpacing: 20,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: defaultTargetPlatform == TargetPlatform.iOS,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: TextStyle(
      color: KinfitColors.ink,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      fontFamily: _isIOS ? 'CupertinoSystemDisplay' : null,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 72,
    backgroundColor: KinfitColors.surface,
    indicatorColor: KinfitColors.primary.withValues(alpha: .13),
    indicatorShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
    ),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        fontSize: 11,
        fontFamily: _isIOS ? 'CupertinoSystemText' : null,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
        color: states.contains(WidgetState.selected)
            ? KinfitColors.accent
            : KinfitColors.muted,
      ),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: KinfitColors.primary,
      foregroundColor: KinfitColors.onPrimary,
      minimumSize: const Size(44, 52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          defaultTargetPlatform == TargetPlatform.iOS ? 15 : 17,
        ),
      ),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: KinfitColors.accent),
  ),
  dividerTheme: DividerThemeData(
    color: KinfitColors.line,
    thickness: .7,
    space: 1,
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: KinfitColors.ink,
    contentTextStyle: TextStyle(color: KinfitColors.surface),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? Colors.white : null,
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? KinfitColors.primary : null,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: KinfitColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(_isIOS ? 12 : 14),
      borderSide: _isIOS
          ? BorderSide.none
          : BorderSide(color: KinfitColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(_isIOS ? 12 : 14),
      borderSide: _isIOS
          ? BorderSide.none
          : BorderSide(color: KinfitColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(
        defaultTargetPlatform == TargetPlatform.iOS ? 12 : 14,
      ),
      borderSide: const BorderSide(color: KinfitColors.primary, width: 1.5),
    ),
  ),
);
