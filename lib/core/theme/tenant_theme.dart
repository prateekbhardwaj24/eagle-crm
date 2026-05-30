import 'package:flutter/material.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant_settings.dart';

class TenantTheme {
  static ThemeData createTheme(TenantSettings? settings) {
    // Default to a professional blue if no settings are provided
    final primaryColor = settings != null 
        ? Color(int.parse(settings.primaryColor.replaceAll('#', '0xff')))
        : Colors.blue;

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }
}
