import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class KinfitColors {
  static const ink = Color(0xFF172623);
  static const muted = Color(0xFF75827D);
  static const canvas = Color(0xFFF5F7F4);
  static const green = Color(0xFF1F745A);
  static const lime = Color(0xFFD7F36A);
  static const line = Color(0xFFE4EAE5);
  static const orange = Color(0xFFF4A261);
}

final _isIOS = defaultTargetPlatform == TargetPlatform.iOS;

final kinfitTheme = ThemeData(
  useMaterial3: true,
  fontFamily: _isIOS ? 'CupertinoSystemText' : null,
  // Keep Flutter's platform-aware defaults (including iOS route transitions,
  // text selection handles, switches, and scroll physics) enabled.
  platform: defaultTargetPlatform,
  cupertinoOverrideTheme: CupertinoThemeData(
    primaryColor: KinfitColors.green,
    scaffoldBackgroundColor: KinfitColors.canvas,
    textTheme: CupertinoTextThemeData(
      primaryColor: KinfitColors.green,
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
  scaffoldBackgroundColor: defaultTargetPlatform == TargetPlatform.iOS
      ? const Color(0xFFF2F2F7)
      : KinfitColors.canvas,
  colorScheme: ColorScheme.fromSeed(
    seedColor: KinfitColors.green,
    primary: KinfitColors.green,
    surface: Colors.white,
    error: const Color(0xFFB84237),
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
    backgroundColor: defaultTargetPlatform == TargetPlatform.iOS
        ? Colors.white
        : KinfitColors.canvas,
    foregroundColor: KinfitColors.ink,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: defaultTargetPlatform == TargetPlatform.iOS,
    titleTextStyle: TextStyle(
      color: KinfitColors.ink,
      fontSize: 19,
      fontWeight: FontWeight.w700,
      fontFamily: _isIOS ? 'CupertinoSystemDisplay' : null,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    height: 68,
    backgroundColor: Colors.white,
    indicatorColor: KinfitColors.green.withValues(alpha: .1),
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    elevation: 0,
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        fontSize: 11,
        fontFamily: _isIOS ? 'CupertinoSystemText' : null,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
        color: states.contains(WidgetState.selected)
            ? KinfitColors.green
            : KinfitColors.muted,
      ),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(44, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          defaultTargetPlatform == TargetPlatform.iOS ? 13 : 15,
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? Colors.white : null,
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ? KinfitColors.green : null,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(_isIOS ? 12 : 14),
      borderSide: _isIOS
          ? BorderSide.none
          : const BorderSide(color: KinfitColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(_isIOS ? 12 : 14),
      borderSide: _isIOS
          ? BorderSide.none
          : const BorderSide(color: KinfitColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(
        defaultTargetPlatform == TargetPlatform.iOS ? 12 : 14,
      ),
      borderSide: const BorderSide(color: KinfitColors.green, width: 1.5),
    ),
  ),
);
