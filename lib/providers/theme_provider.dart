import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KovaColors {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color inputBg;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color accent;
  final Color accentSoft;
  final Color primaryBtnBg;
  final Color primaryBtnFg;

  const KovaColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.inputBg,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.primaryBtnBg,
    required this.primaryBtnFg,
  });

  static const light = KovaColors(
    isDark: false,
    bg: Colors.white,
    surface: Color(0xFFF5F5F7),
    inputBg: Color(0xFFF3F3F6),
    text: Colors.black,
    textSecondary: Color(0xFF3A3A3C),
    textMuted: Color(0xFF8E8E93),
    border: Color(0x10000000),
    accent: Color(0xFF7B61FF),
    accentSoft: Color(0xFFF4F1FF),
    primaryBtnBg: Colors.black,
    primaryBtnFg: Colors.white,
  );

  static const dark = KovaColors(
    isDark: true,
    bg: Color(0xFF0E0E11),
    surface: Color(0xFF1A1A20),
    inputBg: Color(0xFF22222A),
    text: Colors.white,
    textSecondary: Color(0xFFD4D4D8),
    textMuted: Color(0xFF8E8E98),
    border: Color(0x14FFFFFF),
    accent: Color(0xFF8A72FF),
    accentSoft: Color(0xFF231D3D),
    primaryBtnBg: Colors.white,
    primaryBtnFg: Colors.black,
  );

  static KovaColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

extension KovaThemeContext on BuildContext {
  KovaColors get kova => KovaColors.of(this);
}

ThemeData defaultUiTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  fontFamily: GoogleFonts.geologica().fontFamily,
  drawerTheme: const DrawerThemeData(
    backgroundColor: Colors.white,
    endShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF7B61FF),
    brightness: Brightness.light,
  ),
);

ThemeData darkUiTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF0E0E11),
  fontFamily: GoogleFonts.geologica().fontFamily,
  drawerTheme: const DrawerThemeData(
    backgroundColor: Color(0xFF1A1A20),
    endShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF8A72FF),
    brightness: Brightness.dark,
  ),
);
