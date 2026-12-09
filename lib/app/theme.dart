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

final kinfitTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: KinfitColors.canvas,
  colorScheme: ColorScheme.fromSeed(seedColor: KinfitColors.green, primary: KinfitColors.green,
    surface: Colors.white, error: const Color(0xFFB84237)),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(fontSize: 30, height: 1.1, fontWeight: FontWeight.w700, color: KinfitColors.ink, letterSpacing: -1),
    headlineSmall: TextStyle(fontSize: 23, height: 1.2, fontWeight: FontWeight.w700, color: KinfitColors.ink, letterSpacing: -.5),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KinfitColors.ink),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: KinfitColors.ink),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: KinfitColors.ink),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: KinfitColors.muted),
  ),
  appBarTheme: const AppBarTheme(backgroundColor: KinfitColors.canvas, foregroundColor: KinfitColors.ink,
    elevation: 0, centerTitle: false, titleTextStyle: TextStyle(color: KinfitColors.ink, fontSize: 19, fontWeight: FontWeight.w700)),
  inputDecorationTheme: InputDecorationTheme(
    filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: KinfitColors.line)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: KinfitColors.line)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: KinfitColors.green, width: 1.5)),
  ),
);
