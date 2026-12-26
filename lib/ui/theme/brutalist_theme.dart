import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BrutalistColors {
  BrutalistColors._();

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

class BrutalistFormatters {
  BrutalistFormatters._();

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

class BrutalistTheme {
  BrutalistTheme._();

  static const double borderWidth = 1.0;
  static const double cardRadius = 16.0;
  static const double imageRadius = 14.0;
  static const double controlRadius = 12.0;
  static const double pillRadius = 999.0;

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: BrutalistColors.espresso,
      onPrimary: BrutalistColors.surface,
      secondary: BrutalistColors.caramel,
      onSecondary: BrutalistColors.surface,
      error: BrutalistColors.danger,
      onError: BrutalistColors.surface,
      surface: BrutalistColors.surface,
      onSurface: BrutalistColors.espresso,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BrutalistColors.background,
      dividerTheme: const DividerThemeData(
        color: BrutalistColors.hairline,
        thickness: borderWidth,
        space: borderWidth,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BrutalistColors.background,
        foregroundColor: BrutalistColors.espresso,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(
          bottom: BorderSide(
            color: BrutalistColors.hairline,
            width: borderWidth,
          ),
        ),
        titleTextStyle: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 30,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          height: 1.15,
        ),
        headlineSmall: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: BrutalistColors.taupe,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          color: BrutalistColors.espresso,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BrutalistColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        hintStyle: const TextStyle(
          color: BrutalistColors.taupe,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: const TextStyle(
          color: BrutalistColors.taupe,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: BrutalistColors.hairline,
            width: borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: BrutalistColors.caramel,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: BrutalistColors.danger,
            width: borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: const BorderSide(
            color: BrutalistColors.danger,
            width: 1.5,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BrutalistColors.espresso,
        contentTextStyle: const TextStyle(
          color: BrutalistColors.surface,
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
        side: const BorderSide(color: BrutalistColors.taupe, width: 1.4),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BrutalistColors.caramel;
          }
          return BrutalistColors.surface;
        }),
        checkColor: WidgetStateProperty.all(BrutalistColors.surface),
      ),
    );
  }
}
