import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BrutalistColors {
  BrutalistColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color concrete = Color(0xFFEFEFEF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color red = Color(0xFFE60000);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF333333);
}

class BrutalistFormatters {
  BrutalistFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _orderTime = DateFormat('yyyy-MM-dd HH:mm');

  static String price(double amount) => _currency.format(amount);

  static String orderDate(DateTime date) => _orderTime.format(date);
}

class BrutalistTheme {
  BrutalistTheme._();

  static const double borderWidth = 1.5;
  static const String monoFont = 'monospace';

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: BrutalistColors.black,
      onPrimary: BrutalistColors.background,
      secondary: BrutalistColors.concrete,
      onSecondary: BrutalistColors.black,
      error: BrutalistColors.red,
      onError: BrutalistColors.background,
      surface: BrutalistColors.surface,
      onSurface: BrutalistColors.textPrimary,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: BrutalistColors.background,
      dividerTheme: const DividerThemeData(
        color: BrutalistColors.black,
        thickness: borderWidth,
        space: borderWidth,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BrutalistColors.background,
        foregroundColor: BrutalistColors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: BrutalistColors.black, width: borderWidth),
        ),
        titleTextStyle: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.black,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
          height: 1.15,
        ),
        headlineSmall: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
        titleLarge: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
        titleMedium: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
        bodyLarge: TextStyle(
          color: BrutalistColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          color: BrutalistColors.textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: BrutalistColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: BrutalistColors.black,
            width: borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: BrutalistColors.black, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(
            color: BrutalistColors.red,
            width: borderWidth,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: BrutalistColors.red, width: 2.0),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: BrutalistColors.black,
        contentTextStyle: TextStyle(
          fontFamily: monoFont,
          color: BrutalistColors.background,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
        behavior: SnackBarBehavior.fixed,
        elevation: 0,
        shape: RoundedRectangleBorder(),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(),
        side: const BorderSide(
          color: BrutalistColors.black,
          width: borderWidth,
        ),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BrutalistColors.black;
          }
          return BrutalistColors.surface;
        }),
        checkColor: WidgetStateProperty.all(BrutalistColors.background),
      ),
    );
  }
}
