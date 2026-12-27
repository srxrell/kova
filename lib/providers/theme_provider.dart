import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  scaffoldBackgroundColor: const Color(0xFF111114),
  fontFamily: GoogleFonts.geologica().fontFamily,
  drawerTheme: const DrawerThemeData(
    backgroundColor: Color(0xFF1C1C21),
    endShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF7B61FF),
    brightness: Brightness.dark,
  ),
);
