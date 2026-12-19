import 'package:flutter/material.dart';

import 'app_colors.dart';

const heading = TextStyle(
  fontSize: 25,
  fontWeight: FontWeight.w800,
  letterSpacing: -.8,
  height: 1.25,
);
const subtitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
const secondary = TextStyle(
  fontSize: 13,
  color: Color(0xff686873),
  height: 1.5,
);
const strong = TextStyle(fontWeight: FontWeight.w700);
const pad = EdgeInsets.symmetric(horizontal: 20);
const shadow = BoxShadow(
  color: Color(0x0c362160),
  blurRadius: 20,
  offset: Offset(0, 5),
);
BoxDecoration panel({Color color = Colors.white, double radius = 22}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [shadow],
    );

ThemeData appTheme() {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: BorderSide(color: color),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Plus Jakarta Sans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.purple,
      primary: AppColors.purple,
      surface: Colors.white,
      onSurface: AppColors.ink,
      error: AppColors.red,
      secondaryContainer: AppColors.light,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        letterSpacing: -.6,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.purple),
      hintStyle: secondary.copyWith(fontSize: 14),
      prefixIconColor: AppColors.muted,
      errorMaxLines: 2,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      side: const BorderSide(width: 1.4, color: Color(0xffc7c7d5)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
