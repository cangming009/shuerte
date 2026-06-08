import 'package:flutter/material.dart';

class AppAssets {
  const AppAssets._();

  static const String astronaut = 'assets/images/astronaut_child.png';
  static const String star = 'assets/images/star_mascot.png';
  static const String book = 'assets/images/book_icon.png';
}

class AppColors {
  const AppColors._();

  static const Color pageTop = Color(0xFFF7FAFF);
  static const Color pageBottom = Color(0xFFEFF5FF);
  static const Color primary = Color(0xFF4A6CFF);
  static const Color primarySoft = Color(0xFFE8EEFF);
  static const Color purple = Color(0xFF7568F6);
  static const Color green = Color(0xFF4AC47A);
  static const Color greenSoft = Color(0xFFE5F8EE);
  static const Color orange = Color(0xFFFF9445);
  static const Color orangeSoft = Color(0xFFFFF1D9);
  static const Color yellow = Color(0xFFFFC849);
  static const Color red = Color(0xFFFF6B6B);
  static const Color ink = Color(0xFF17214A);
  static const Color muted = Color(0xFF7380A0);
  static const Color border = Color(0xFFDDE7FF);
  static const Color card = Color(0xFFFFFFFF);

  static Color alpha(Color color, double opacity) {
    return color.withAlpha((opacity * 255).round().clamp(0, 255));
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.pageBottom,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.purple,
      surface: AppColors.card,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      bodyLarge: TextStyle(fontSize: 15, height: 1.45, color: AppColors.ink),
      bodyMedium: TextStyle(fontSize: 13, height: 1.45, color: AppColors.muted),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
    ),
  );
}

BoxDecoration softCardDecoration({
  Color color = AppColors.card,
  Color borderColor = AppColors.border,
  double radius = 24,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor),
    boxShadow: [
      BoxShadow(
        color: AppColors.alpha(AppColors.primary, 0.08),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

Color trainingAccent(TrainingVisualType type) {
  return switch (type) {
    TrainingVisualType.number => AppColors.primary,
    TrainingVisualType.letter => AppColors.green,
    TrainingVisualType.poem => AppColors.orange,
  };
}

enum TrainingVisualType {
  number,
  letter,
  poem,
}
