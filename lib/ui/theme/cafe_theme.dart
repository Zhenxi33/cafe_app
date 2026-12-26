import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CafeColors {
  CafeColors._();

  static const Color background = Color(0xFFFAF7F2); // Soft warm alabaster
  static const Color surface = Color(0xFFFFFFFF); // Pure white
  static const Color softSurface = Color(0xFFF3ECE2); // Warm cream pill/chip
  static const Color espresso = Color(0xFF2C1E16); // Deep espresso brown
  static const Color caramel = Color(0xFFC47D3E); // Muted caramel accent
  static const Color taupe = Color(0xFF7A6F66); // Warm taupe secondary text
  static const Color hairline = Color(
    0xFFE8E0D5,
  ); // Subtle 1px warm beige border
  static const Color danger = Color(
    0xFFC04A3A,
  ); // Warm editorial terracotta red

  static const Color textPrimary = espresso;
  static const Color textSecondary = taupe;
}

class CafeFormatters {
  CafeFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _orderTime = DateFormat('h:mm a');
  static final DateFormat _orderDate = DateFormat('MMM d, h:mm a');

  static String price(double amount) => _currency.format(amount);

  static String orderTime(DateTime date) => _orderTime.format(date);

  static String orderDate(DateTime date) => _orderDate.format(date);
}

class CafeTheme {
  CafeTheme._();

  static const double borderWidth = 1.0;
  static const double cardRadius = 16.0;
  static const double imageRadius = 14.0;
  static const double controlRadius = 12.0;
  static const double pillRadius = 999.0;

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: CafeColors.espresso,
      onPrimary: CafeColors.surface,
      secondary: CafeColors.caramel,
      onSecondary: CafeColors.surface,
      error: CafeColors.danger,
      onError: CafeColors.surface,
      surface: CafeColors.surface,
      onSurface: CafeColors.espresso,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CafeColors.background,
      dividerTheme: const DividerThemeData(
        color: CafeColors.hairline,
        thickness: borderWidth,
        space: borderWidth,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CafeColors.background,
        foregroundColor: CafeColors.espresso,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(
          bottom: BorderSide(color: CafeColors.hairline, width: borderWidth),
        ),
        titleTextStyle: TextStyle(
          color: CafeColors.espresso,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: CafeColors.espresso,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        headlineSmall: TextStyle(
          color: CafeColors.espresso,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: CafeColors.espresso,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: CafeColors.espresso,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: CafeColors.espresso,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: CafeColors.taupe,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          color: CafeColors.espresso,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CafeColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        hintStyle: const TextStyle(
          color: CafeColors.taupe,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: const TextStyle(
          color: CafeColors.taupe,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: CafeColors.hairline,
            width: borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: CafeColors.caramel, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: CafeColors.danger,
            width: borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(color: CafeColors.danger, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CafeColors.espresso,
        contentTextStyle: const TextStyle(
          color: CafeColors.surface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: const BorderSide(color: CafeColors.taupe, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return CafeColors.caramel;
          }
          return CafeColors.surface;
        }),
        checkColor: WidgetStateProperty.all(CafeColors.surface),
      ),
    );
  }
}
