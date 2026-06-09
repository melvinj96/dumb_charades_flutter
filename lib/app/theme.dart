import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color comicOrange = Color(0xFFFF6B35);
  static const Color comicPink = Color(0xFFFF4D8D);
  static const Color comicPurple = Color(0xFF7B2CBF);
  static const Color comicBlue = Color(0xFF3A86FF);
  static const Color comicGreen = Color(0xFF06D6A0);
  static const Color comicYellow = Color(0xFFFFEB3B);
  static const Color comicRed = Color(0xFFFF3333);
  static const Color comicBlack = Color(0xFF1A1A2E);
  static const Color homeSettingsPurple = Color(0xFF9D4EDD);
  static const Color cardWhite = Color(0xFFF8F9FA);

  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: comicPurple,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: comicYellow,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: comicBlack,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: comicBlack,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: comicBlack, width: 3),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  static BoxDecoration gradientBackground() {
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [comicPurple, comicPink, comicOrange],
        stops: [0.0, 0.42, 1.0],
      ),
    );
  }

  static BoxDecoration comicCard({
    Color fill = cardWhite,
    double borderRadius = 16,
    Offset shadowOffset = const Offset(4, 4),
  }) {
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: comicBlack, width: 3),
      boxShadow: [
        BoxShadow(
          color: comicBlack,
          offset: shadowOffset,
          blurRadius: 0,
        ),
      ],
    );
  }
}
