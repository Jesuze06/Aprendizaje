import 'package:flutter/material.dart';

/// Paleta de colores de la app
class AppColors {
  // Colores principales
  static const Color primary = Color(0xFF8B4789); // Púrpura elegante
  static const Color primaryLight = Color(0xFFA85BA0);
  static const Color primaryDark = Color(0xFF5A2D5F);

  // Colores secundarios
  static const Color accent = Color(0xFFF4A460); // Naranja suave (perfume)
  static const Color accentLight = Color(0xFFFFC080);

  // Neutrales
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1A1A1A);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey700 = Color(0xFF616161);

  // Estados
  static const Color success = Color(0xFF4CAF50); // Verde
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFFC107); // Amarillo
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color error = Color(0xFFF44336); // Rojo
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF2196F3); // Azul
  static const Color infoLight = Color(0xFFE3F2FD);

  // Especiales
  static const Color paid = Color(0xFF4CAF50); // Verde (pagado)
  static const Color pending = Color(0xFFFFC107); // Amarillo (pendiente)
  static const Color cancelled = Color(0xFF9E9E9E); // Gris (cancelado)
}

/// Sistema de tipografía mejorado
class AppTypography {
  static const String fontFamily = 'Poppins';

  // Headings - Mayor jerarquía visual
  static const TextStyle h1 = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static const TextStyle h3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
    letterSpacing: 0,
  );

  static const TextStyle h4 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  // Body - Mejor legibilidad
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.6,
    letterSpacing: 0.15,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.4,
  );

  // Labels - Más distintivos
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
  );
}

/// Tema de la app
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.grey100,

      // Color scheme
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.white,
        error: AppColors.error,
        background: AppColors.grey100,
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColors.white,
        ),
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey500,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),

      // Cards
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTypography.labelLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: AppTypography.labelLarge,
        ),
      ),

      // Input decorations
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.grey100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.grey300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        labelStyle: AppTypography.bodyMedium,
      ),

      // Text theme
      textTheme: TextTheme(
        displayLarge: AppTypography.h1.copyWith(color: AppColors.black),
        displayMedium: AppTypography.h2.copyWith(color: AppColors.black),
        displaySmall: AppTypography.h3.copyWith(color: AppColors.black),
        bodyLarge: AppTypography.bodyLarge.copyWith(color: AppColors.black),
        bodyMedium: AppTypography.bodyMedium.copyWith(color: AppColors.grey700),
        bodySmall: AppTypography.bodySmall.copyWith(color: AppColors.grey500),
        labelLarge: AppTypography.labelLarge.copyWith(color: AppColors.primary),
      ),
    );
  }
}
