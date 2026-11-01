import 'package:flutter/material.dart';

const forest = Color(0xFF414833);
const forestLight = Color(0xFFA4AC86);
const canvas = Color(0xFFFFFFFF);
const gold = Color(0xFFA68A64);
const ink = Color(0xFF333D29);
const muted = Color(0xFF656D4A);
const graphite = Color(0xFFC2C5AA);
const surfaceLift = Color(0xFFFFFFFF);
const irisGlow = Color(0xFF7F4F24);
const copper = Color(0xFF936639);
const statusGreen = Color(0xFF414833);
const statusRed = Color(0xFFB85F59);
const aqua = Color(0xFFB6AD90);
const coffee = Color(0xFF582F0E);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      primary: forest,
      secondary: copper,
      tertiary: aqua,
      brightness: Brightness.light,
      surface: canvas,
      onSurface: ink,
      onPrimary: surfaceLift,
      onSecondary: ink,
      onTertiary: ink,
      outline: graphite,
    ),
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surfaceLift,
      indicatorColor: forestLight,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: muted, fontSize: 10),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: surfaceLift,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(color: muted, fontSize: 14),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFAFAF7),
      labelStyle: const TextStyle(color: muted),
      hintStyle: const TextStyle(color: muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: graphite),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: graphite),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: irisGlow),
      ),
    ),
  );
}

