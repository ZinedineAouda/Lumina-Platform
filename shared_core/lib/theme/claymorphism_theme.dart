import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Autism Support System - Claymorphism Design Engine (BLUEPRINT EXACT SPEC)
///
/// Section 2.1 - Clinical Claymorphism Protocol (PRO MAX)
/// All values match the blueprint specification EXACTLY.
class ClaymorphismTheme {
  ClaymorphismTheme._();

  // ─── Color Palette (Section 2.1.2 Spectral Color Engineering) ──────────────

  /// "Needs Green" — clinically proven to reduce heart rate.
  static const Color needsGreen = Color(0xFF10B981);

  /// "Feelings Blue" — cold enough to calm, warm enough to express.
  static const Color feelingsBlue = Color(0xFF3B82F6);

  /// "Reward Amber" — high-energy dopamine trigger for task completion ONLY.
  static const Color rewardAmber = Color(0xFFF59E0B);

  /// "Alert Rose" — used ONLY for critical "No" or Danger signaling.
  static const Color alertRose = Color(0xFFF43F5E);

  /// "Calm Lavender" — neutral/rest/transition states.
  static const Color calmLavender = Color(0xFF8B5CF6);

  /// "Success Teal" — secondary positive reinforcement.
  static const Color successTeal = Color(0xFF14B8A6);

  /// Global background — warm parchment undertone, not pure white.
  /// Reduces harsh blue-light glare and visual distortion for Irlen Syndrome.
  static const Color backgroundWarm = Color(0xFFF8F7FF);

  /// Global Scotopic Sensitivity (Irlen) overlay color — applied at 5% opacity
  /// over the ENTIRE app via MaterialApp.builder to filter blue-light glare.
  /// #FFFBEB at 5% opacity: 5% of 255 ≈ 13 = 0x0D
  static const Color parchmentOverlay = Color(0x0DFFFBEB);

  /// Standard card surface.
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  /// Dark navy surface for parent dashboard.
  static const Color surfaceDark = Color(0xFF1E1B2E);

  /// Body text: deep navy — softer than pure black for dyslexia.
  static const Color textPrimary = Color(0xFF1A1340);

  /// Secondary/hint text.
  static const Color textSecondary = Color(0xFF6B7280);

  // ─── Shadow System (Section 2.1 — EXACT Blueprint Spec) ───────────────────
  //
  //  Outer Shadow (Depth):
  //    color: Colors.black.withOpacity(0.08)  → 8% of 255 = 20 = 0x14
  //    offset: Offset(8, 8)
  //    blurRadius: 16
  //
  //  Inner Shadow (Volume):
  //    color: Colors.white.withOpacity(0.4)   → 40% of 255 = 102 = 0x66
  //    offset: Offset(-4, -4)
  //    blurRadius: 12

  /// Outer depth shadow — exact per Section 2.1.
  static const List<BoxShadow> outerShadow = [
    BoxShadow(
      color: Color(0x14000000), // Colors.black.withOpacity(0.08) — 8%
      offset: Offset(8, 8),
      blurRadius: 16,
    ),
  ];

  /// Inner volume shadow (highlight) — exact per Section 2.1.
  static const List<BoxShadow> innerShadow = [
    BoxShadow(
      color: Color(0x66FFFFFF), // Colors.white.withOpacity(0.4) — 40%
      offset: Offset(-4, -4),
      blurRadius: 12,
    ),
  ];

  /// Dual-layer clay shadow: outer depth + inner volume combined.
  /// Use this on primary interactive tiles.
  static const List<BoxShadow> clayDualShadow = [
    BoxShadow(
      color: Color(0x14000000), // 8% black — outer depth
      offset: Offset(8, 8),
      blurRadius: 16,
    ),
    BoxShadow(
      color: Color(0x66FFFFFF), // 40% white — inner volume
      offset: Offset(-4, -4),
      blurRadius: 12,
    ),
  ];

  /// Pressed/squished state — flat shadow (depth collapses on contact).
  static const List<BoxShadow> pressedShadow = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      offset: Offset(3, 3),
      blurRadius: 6,
    ),
  ];

  // ─── Shape & Radius ────────────────────────────────────────────────────────

  /// Blueprint spec: strict BorderRadius.circular(32) "Squircle" rounding.
  /// Eliminates ALL sharp sensory points.
  static final BorderRadius clayRadius = BorderRadius.circular(32);

  static final BorderRadius chipRadius = BorderRadius.circular(16);

  // ─── Gradients ────────────────────────────────────────────────────────────

  static const LinearGradient needsGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF10B981)],
  );

  static const LinearGradient feelingsGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
  );

  static const LinearGradient rewardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
  );

  // ─── Clay Card Decoration ─────────────────────────────────────────────────

  static BoxDecoration clayCard({
    Color color = surfaceWhite,
    List<BoxShadow>? shadows,
    Gradient? gradient,
    BorderRadius? radius,
  }) {
    return BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      borderRadius: radius ?? clayRadius,
      boxShadow: shadows ?? outerShadow,
    );
  }

  // ─── ThemeData: Light (Child Kiosk) ───────────────────────────────────────

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: backgroundWarm,
      colorScheme: ColorScheme.fromSeed(
        seedColor: needsGreen,
        brightness: Brightness.light,
        primary: needsGreen,
        secondary: feelingsBlue,
        tertiary: calmLavender,
        error: alertRose,
        surface: surfaceWhite,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.outfitTextTheme(base.textTheme).copyWith(
        // Section 2.1.3: Minimum 32pt for card labels
        displayLarge: GoogleFonts.outfit(
          fontSize: 72,
          fontWeight: FontWeight.w800,
          color: textPrimary,
          letterSpacing: 1.5, // dyslexia tracking
        ),
        headlineLarge: GoogleFonts.outfit(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: 1.5,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 36,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 1.5,
        ),
        // Card labels: minimum 32pt per Section 2.1.3
        titleLarge: GoogleFonts.outfit(
          fontSize: 32, // Blueprint minimum
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: 1.5, // Blueprint dyslexia tracking
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          letterSpacing: 0.5,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: clayRadius),
        color: surfaceWhite,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: clayRadius),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          textStyle: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
    );
  }

  // ─── ThemeData: Dark (Parent Dashboard) ───────────────────────────────────

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: surfaceDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: needsGreen,
        brightness: Brightness.dark,
        primary: needsGreen,
        secondary: feelingsBlue,
        tertiary: calmLavender,
        error: alertRose,
        surface: surfaceDark,
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.outfitTextTheme(base.textTheme),
    );
  }
}
