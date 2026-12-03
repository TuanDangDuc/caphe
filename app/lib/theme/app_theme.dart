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

/// Design tokens matching the mobile mockups.
const paper = Color(0xFFF7F6F1);
const hairline = Color(0xFFE6E2D6);
const sandTint = Color(0xFFF2EDE3);
const clay = Color(0xFF7A5230);
const clayDeep = Color(0xFF5B3A21);
const claySoft = Color(0xFFF4EADD);
const oliveTint = Color(0xFFE9EBDE);
const olive = Color(0xFF5D6B46);
const amber = Color(0xFFC08A4A);
const softGreen = Color(0xFFEFF2E6);

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      primary: clayDeep,
      secondary: clay,
      tertiary: gold,
      brightness: Brightness.light,
      surface: canvas,
      onSurface: ink,
      onPrimary: surfaceLift,
      onSecondary: surfaceLift,
      onTertiary: ink,
      outline: graphite,
    ),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
          bodyLarge: const TextStyle(fontSize: 15, color: ink, height: 1.4),
          bodyMedium: const TextStyle(fontSize: 14, color: ink, height: 1.45),
          bodySmall: const TextStyle(fontSize: 12.5, color: muted, height: 1.4),
          titleLarge: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: ink,
            letterSpacing: -0.4,
          ),
          titleMedium: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
          titleSmall: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
    dialogTheme: const DialogThemeData(
      backgroundColor: surfaceLift,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(color: muted, fontSize: 13.5, height: 1.45),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surfaceLift,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme:
        const DividerThemeData(color: hairline, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceLift,
      hintStyle: const TextStyle(color: graphite, fontSize: 14),
      labelStyle: const TextStyle(color: muted, fontSize: 13.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: clay, width: 1.4),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xEB333D29),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      contentTextStyle: TextStyle(
        color: surfaceLift,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: 44, vertical: 10),
    ),
  );
}
