import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand Colors ──────────────────────────────────────────────────
  static const Color primary      = Color(0xFF6C63FF); // purple
  static const Color secondary    = Color(0xFFFF6584); // pink
  static const Color accent       = Color(0xFF43E97B); // green
  static const Color warning      = Color(0xFFFFD93D); // yellow
  static const Color danger       = Color(0xFFFF6B6B); // red

  // Level Colors
  static const Color level1Color  = Color(0xFFFF9A9E); // toddler pink
  static const Color level2Color  = Color(0xFF4FC3F7); // kids blue
  static const Color level3Color  = Color(0xFF81C784); // preteen green

  // Background Gradients per level
  static const LinearGradient level1Gradient = LinearGradient(
    colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient level2Gradient = LinearGradient(
    colors: [Color(0xFF4FC3F7), Color(0xFFB3E5FC)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient level3Gradient = LinearGradient(
    colors: [Color(0xFF81C784), Color(0xFFC8E6C9)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient parentGradient = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: primary),
    textTheme: GoogleFonts.nunitoTextTheme(),
    scaffoldBackgroundColor: const Color(0xFFF8F9FF),
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.nunito(
        fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        textStyle: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 8,
      shadowColor: primary.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

// ── App Strings (Bilingual: EN + UR) ───────────────────────────────────
class AppStrings {
  static const Map<String, Map<String, String>> strings = {
    'app_name':    {'en': 'KidGuard',         'ur': 'کڈ گارڈ'},
    'welcome':     {'en': 'Welcome!',          'ur': 'خوش آمدید!'},
    'parent_mode': {'en': 'Parent Mode',       'ur': 'والدین موڈ'},
    'child_mode':  {'en': 'Kids Mode',         'ur': 'بچوں کا موڈ'},
    'screen_time': {'en': 'Screen Time',       'ur': 'اسکرین ٹائم'},
    'gps_track':   {'en': 'GPS Tracker',       'ur': 'جی پی ایس ٹریکر'},
    'reports':     {'en': 'Reports',           'ur': 'رپورٹس'},
  };
}
