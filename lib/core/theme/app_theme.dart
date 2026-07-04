import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Color Palette ────────────────────────────────────────
  static const Color bgPrimary   = Color(0xFF080b14);
  static const Color bgSecondary = Color(0xFF0d1123);
  static const Color bgTertiary  = Color(0xFF111828);

  static const Color surface       = Color(0x0AFFFFFF);
  static const Color surfaceHover  = Color(0x14FFFFFF);
  static const Color border        = Color(0x14FFFFFF);
  static const Color borderHover   = Color(0x726C63FF);

  static const Color violet = Color(0xFF6C63FF);
  static const Color cyan   = Color(0xFF00D4FF);
  static const Color coral  = Color(0xFFFF6584);
  static const Color green  = Color(0xFF00E676);
  static const Color amber  = Color(0xFFFFD740);
  static const Color orange = Color(0xFFFF9100);

  static const Color textPrimary   = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0x99FFFFFF);
  static const Color textMuted     = Color(0x4DFFFFFF);

  // ─── Gradients ────────────────────────────────────────────
  static const LinearGradient gradViolet = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9D79FF)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradCyan = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF0090FF)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradCoral = LinearGradient(
    colors: [Color(0xFFFF6584), Color(0xFFFF8FA3)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradGreen = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00C853)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradAmber = LinearGradient(
    colors: [Color(0xFFFFD740), Color(0xFFFFAB00)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient gradMulti = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF00D4FF), Color(0xFF00E676)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  // ─── Shadows / Glows ──────────────────────────────────────
  static List<BoxShadow> glowViolet = [
    BoxShadow(color: violet.withOpacity(0.25), blurRadius: 30, spreadRadius: 0),
  ];
  static List<BoxShadow> glowCyan = [
    BoxShadow(color: cyan.withOpacity(0.25), blurRadius: 30, spreadRadius: 0),
  ];
  static List<BoxShadow> shadowMd = [
    BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 32, offset: const Offset(0, 8)),
  ];

  // ─── Border Radius ────────────────────────────────────────
  static const BorderRadius radiusCard    = BorderRadius.all(Radius.circular(22));
  static const BorderRadius radiusElement = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusPill    = BorderRadius.all(Radius.circular(100));

  // ─── Full Theme ───────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgPrimary,
    colorScheme: const ColorScheme.dark(
      primary: violet,
      secondary: cyan,
      tertiary: coral,
      surface: bgSecondary,
      error: coral,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge:  GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.w900, color: textPrimary),
      displayMedium: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: textPrimary),
      displaySmall:  GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: textPrimary),
      headlineMedium:GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: textPrimary),
      headlineSmall: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary),
      titleLarge:    GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
      titleMedium:   GoogleFonts.inter(fontSize: 14,  fontWeight: FontWeight.w500, color: textPrimary),
      bodyLarge:     GoogleFonts.inter(fontSize: 14,  fontWeight: FontWeight.w400, color: textSecondary),
      bodyMedium:    GoogleFonts.inter(fontSize: 13,  fontWeight: FontWeight.w400, color: textSecondary),
      bodySmall:     GoogleFonts.inter(fontSize: 11,  fontWeight: FontWeight.w400, color: textMuted),
      labelLarge:    GoogleFonts.inter(fontSize: 12,  fontWeight: FontWeight.w600, color: textSecondary),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bgSecondary,
      indicatorColor: violet.withOpacity(0.15),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: radiusCard,
        side: const BorderSide(color: border, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(borderRadius: radiusElement, borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: radiusElement, borderSide: const BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: radiusElement, borderSide: BorderSide(color: violet.withOpacity(0.6), width: 1.5)),
      hintStyle: GoogleFonts.inter(color: textMuted, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: radiusPill),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    dividerTheme: const DividerThemeData(color: border, thickness: 1, space: 0),
    splashColor: Colors.transparent,
    highlightColor: Color(0x0AFFFFFF),
  );

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF7F8FC),
    colorScheme: const ColorScheme.light(
      primary: violet,
      secondary: cyan,
      tertiary: coral,
      surface: Colors.white,
      error: coral,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge:  GoogleFonts.outfit(fontSize: 48, fontWeight: FontWeight.w900, color: const Color(0xFF111828)),
      displayMedium: GoogleFonts.outfit(fontSize: 36, fontWeight: FontWeight.w800, color: const Color(0xFF111828)),
      displaySmall:  GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: const Color(0xFF111828)),
      headlineMedium:GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFF111828)),
      headlineSmall: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF111828)),
      titleLarge:    GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF111828)),
      titleMedium:   GoogleFonts.inter(fontSize: 14,  fontWeight: FontWeight.w500, color: const Color(0xFF111828)),
      bodyLarge:     GoogleFonts.inter(fontSize: 14,  fontWeight: FontWeight.w400, color: const Color(0xFF333333)),
      bodyMedium:    GoogleFonts.inter(fontSize: 13,  fontWeight: FontWeight.w400, color: const Color(0xFF333333)),
      bodySmall:     GoogleFonts.inter(fontSize: 11,  fontWeight: FontWeight.w400, color: const Color(0xFF666666)),
      labelLarge:    GoogleFonts.inter(fontSize: 12,  fontWeight: FontWeight.w600, color: const Color(0xFF333333)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: violet.withOpacity(0.15),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: radiusCard,
        side: BorderSide(color: Colors.black.withOpacity(0.05), width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF0F2F8),
      border: OutlineInputBorder(borderRadius: radiusElement, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: radiusElement, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: radiusElement, borderSide: BorderSide(color: violet.withOpacity(0.6), width: 1.5)),
      hintStyle: GoogleFonts.inter(color: const Color(0xFF666666), fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: violet,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: radiusPill),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    dividerTheme: DividerThemeData(color: Colors.black.withOpacity(0.05), thickness: 1, space: 0),
    splashColor: Colors.transparent,
    highlightColor: Colors.black.withOpacity(0.03),
  );
}
