import 'package:flutter/material.dart';

class C {
  static const navy = Color(0xFF0F1B2D);
  static const teal = Color(0xFF00B8A9);
  static const btn = Color(0xFF0B7F73);
  static const bg = Color(0xFFF0F4F8);
  static const mint = Color(0xFF5EEAD4);
  static const line = Color(0xFFDDE4EC);
  static const muted = Color(0xFF64748B);
}

OutlineInputBorder _b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c),
    );

ThemeData buildTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.btn).copyWith(primary: C.btn),
    scaffoldBackgroundColor: C.bg,
    appBarTheme: const AppBarTheme(
        backgroundColor: C.bg, elevation: 0, scrolledUnderElevation: 0, centerTitle: false),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: _b(C.line),
      enabledBorder: _b(C.line),
      focusedBorder: _b(C.btn),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.btn,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: C.navy,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: C.line),
        shape: shape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
  );
}
