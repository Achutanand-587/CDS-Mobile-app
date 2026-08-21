import 'package:flutter/material.dart';

class ZenithTheme {
  // Brand & Accent Colors
  static const Color primaryPurple = Color(0xFF5D38D4);
  static const Color primaryPurpleDark = Color(0xFF4A29B0);
  static const Color primaryPurpleLight = Color(0xFF7A58E6);

  // SOS Emergency Red Colors
  static const Color emergencyRed = Color(0xFFD92D20);
  static const Color emergencyRedDark = Color(0xFFB42318);
  static const Color emergencyRedLight = Color(0xFFFEE4E2);

  // Soft Pink Telemetry Pill Backgrounds
  static const Color telemetryPillBg = Color(0xFFFFDEE5);
  static const Color telemetryPillBgHover = Color(0xFFFFD1DC);
  static const Color telemetryPillBorder = Color(0xFFFFC5D3);
  static const Color telemetryIconColor = Color(0xFF2A2A2A);

  // Neutral Colors (Light Backgrounds & Crisp Cards)
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFEBECEF);
  static const Color dividerColor = Color(0xFFE2E4E9);

  // Typography Colors
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF475467);
  static const Color textTertiary = Color(0xFF98A2B3);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status & Resource Badge Colors
  static const Color badgeBluetooth = Color(0xFF0F62FE);
  static const Color badgeBluetoothBg = Color(0xFFEDF5FF);
  static const Color badgeMembers = Color(0xFF1D2939);
  static const Color badgeMembersBg = Color(0xFFF2F4F7);
  static const Color badgeMedical = Color(0xFFE04F16);
  static const Color badgeMedicalBg = Color(0xFFFFF1EB);
  static const Color badgePass = Color(0xFF175CD3);
  static const Color badgePassBg = Color(0xFFEFF8FF);
  static const Color badgeAdd = Color(0xFF0E7090);
  static const Color badgeAddBg = Color(0xFFECFEFF);
  static const Color badgeSub = Color(0xFF087443);
  static const Color badgeSubBg = Color(0xFFEDFDF5);

  // Shadows
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF101828).withOpacity(0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: const Color(0xFF101828).withOpacity(0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get cardShadowSubtle => [
        BoxShadow(
          color: const Color(0xFF101828).withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get sosGlowPurple => [
        BoxShadow(
          color: primaryPurple.withOpacity(0.35),
          blurRadius: 24,
          spreadRadius: 2,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get sosGlowRed => [
        BoxShadow(
          color: emergencyRed.withOpacity(0.45),
          blurRadius: 28,
          spreadRadius: 4,
          offset: const Offset(0, 8),
        ),
      ];

  // Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      primaryColor: primaryPurple,
      colorScheme: const ColorScheme.light(
        primary: primaryPurple,
        secondary: telemetryPillBg,
        surface: surface,
        error: emergencyRed,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 2.0,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderLight, width: 1),
        ),
      ),
    );
  }
}
