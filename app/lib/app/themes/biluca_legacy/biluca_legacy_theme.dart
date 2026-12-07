import 'package:biluca_financas/app/themes/app_colors.dart';
import 'package:biluca_financas/app/themes/app_theme.dart';
import 'package:flutter/material.dart';

class BilucaLegacyDark extends AppTheme {
  @override
  String get name => "Biluca Legacy Dark";

  @override
  ThemeData build() {
    return ThemeData(
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF14161D),
        secondary: Color(0xFF2C2C2C),
        tertiary: Color(0xFF191919),
        outline: Color(0xFF232428),
        inversePrimary: Colors.white,
        error: Colors.redAccent,
      ),
      typography: Typography.material2021(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE8E6E3),
          secondary: Color(0xFF737373),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        selectionColor: Color(0xFF988F81),
        cursorColor: Color(0xFF988F81),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: Color(0xFFE8E6E3),
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: Color(0xFFE8E6E3),
          fontSize: 28,
        ),
        displaySmall: TextStyle(
          color: Color(0xFF988F81),
          fontSize: 16,
        ),
        titleMedium: TextStyle(
          color: Color(0xFF988F81),
        ),
        headlineSmall: TextStyle(
          color: Color(0xFF988F81),
        ),
        bodySmall: TextStyle(
          color: Color(0xFF988F81),
        ),
        labelLarge: TextStyle(
          color: Color(0xFF988F81),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          iconColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFFFFFFFF);
            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }

            if (states.contains(WidgetState.disabled)) {
              return const Color(0xFF988F81);
            }

            return color;
          }),
          animationDuration: const Duration(milliseconds: 100),
          alignment: Alignment.center,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFF0073B9);
            var disabledColor = const Color.fromARGB(255, 58, 62, 65);

            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }

            if (states.contains(WidgetState.disabled)) {
              return disabledColor;
            }

            return color;
          }),
          padding: WidgetStateProperty.resolveWith<EdgeInsetsGeometry?>((Set<WidgetState> states) {
            return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
          }),
          iconSize: WidgetStateProperty.resolveWith<double?>((Set<WidgetState> states) {
            return 32;
          }),
          shape: WidgetStateProperty.resolveWith<OutlinedBorder?>((Set<WidgetState> states) {
            return const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5)));
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFFFFFFFF);
            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }

            if (states.contains(WidgetState.disabled)) {
              return const Color(0xFF988F81);
            }

            return color;
          }),
          textStyle: WidgetStateProperty.resolveWith<TextStyle?>((Set<WidgetState> states) {
            var s = const TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
            return s;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        // secondary buttons
        style: ButtonStyle(
          iconColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFFFFFFFF);
            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }
            return color;
          }),
          animationDuration: const Duration(milliseconds: 100),
          alignment: Alignment.center,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFF202B2E);
            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }
            return color;
          }),
          padding: WidgetStateProperty.resolveWith<EdgeInsetsGeometry?>((Set<WidgetState> states) {
            return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
          }),
          iconSize: WidgetStateProperty.resolveWith<double?>((Set<WidgetState> states) {
            return 32;
          }),
          shape: WidgetStateProperty.resolveWith<OutlinedBorder?>((Set<WidgetState> states) {
            return const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(5)));
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
            var color = const Color(0xFFFFFFFF);
            if (states.contains(WidgetState.hovered)) {
              return color.withValues(alpha: 0.8);
            }
            return color;
          }),
          textStyle: WidgetStateProperty.resolveWith<TextStyle?>((Set<WidgetState> states) {
            var s = const TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
            return s;
          }),
        ),
      ),
      scaffoldBackgroundColor: const Color(0xFF000000),
      extensions: [colors, spacing],
    );
  }

  @override
  get colors => AppColors(
        positiveYield: Color(0xFF4EDEA3),
        positiveYieldBg: Color(0xFF173E3A),
        positiveYieldAlt: Color(0xFF8CD2FC),
        positiveYieldAltBg: Color(0xFF213F53),
        negativeYield: Color(0xFFFFBCBF),
        negativeYieldBg: Color(0xFF3E1629),
        neutralYield: Color(0xFFBDC8D1),
        neutralYieldBg: Color(0xFF31353F),
        tableHeaderBackground: Color(0xFF0A0E17),
        tableRowAltBackground: Color(0xFF0A0E17),
        tableRowAltFieldBackground: Color(0xFF1C1F29),
        sidebarHighlightBackground: Color(0xFF262A34),
        modalFieldBorder: Color(0xFF272D36),
        modalFocusedFieldBorder: Color(0xFF3A424C),
        chartNeutralBackground: Color(0xFF616161),
        chartGridLine: Color(0x1AFFFFFF),
        chartAxisLine: Color(0x33FFFFFF),
        investmentSeries: AppColors.defaultInvestmentSeries,
      );
}
