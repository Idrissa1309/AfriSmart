import 'package:flutter/material.dart';

import 'tokens.dart';

ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.light(
    primary: AfColors.brandPrimary,
    onPrimary: Colors.white,
    secondary: AfColors.brandPrimaryDark,
    onSecondary: Colors.white,
    surface: AfColors.surface,
    onSurface: AfColors.textPrimary,
    error: AfColors.error,
    onError: Colors.white,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AfColors.page,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AfColors.textPrimary,
      displayColor: AfColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AfColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AfColors.textPrimary,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AfColors.brandPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AfColors.brandPrimary,
        minimumSize: const Size(64, 52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AfColors.brandPrimary),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AfColors.brandPrimary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      fillColor: AfColors.surface,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: AfColors.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AfRadii.field),
        borderSide: const BorderSide(color: AfColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AfRadii.field),
        borderSide: const BorderSide(color: AfColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AfRadii.field),
        borderSide: const BorderSide(color: AfColors.brandPrimary, width: 1.5),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AfColors.brandPrimary
            : Colors.transparent,
      ),
      side: const BorderSide(color: AfColors.textSecondary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AfColors.surface,
      indicatorColor: AfColors.brandPrimarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AfColors.brandPrimary
              : AfColors.textSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AfColors.brandPrimary
              : AfColors.textSecondary,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AfColors.brandPrimaryDark,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: AfColors.border),
  );
}
