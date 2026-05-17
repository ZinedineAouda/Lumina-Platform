import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GentleSanctuaryTheme {
  // --- Core Colors (Gentle Spectrum Specification) ---
  static const Color primary = Color(0xFF7EB6AD); // Calm Sage
  static const Color primaryContainer = Color(0xFFB4EEE4); // Sage Tint
  static const Color onPrimary = Color(0xFF054841);
  static const Color onPrimaryContainer = Color(0xFF215B53);

  static const Color secondary = Color(0xFF98C1D9); // Soft Sky
  static const Color secondaryContainer = Color(0xFFC2E8FF); // Sky Tint
  static const Color onSecondary = Color(0xFF184458);
  static const Color onSecondaryContainer = Color(0xFF2D566B);

  static const Color tertiary = Color(0xFFF2CC8F); // Muted Peach Accent
  static const Color tertiaryContainer = Color(0xFFFED799);
  static const Color onTertiary = Color(0xFF4F3707);
  static const Color onTertiaryContainer = Color(0xFF644A19);

  static const Color error = Color(0xFFA83836); // Brick Error
  static const Color errorContainer = Color(0xFFFA746F);
  static const Color onError = Color(0xFFFFF7F6);
  static const Color onErrorContainer = Color(0xFF6E0A12);

  static const Color success = Color(0xFF4CAF50); // Vibrant Green
  static const Color onSuccess = Color(0xFFFFFFFF);


  // --- Spacing Tokens ---
  static const double defaultPadding = 24.0;
  static const double cardPadding = 32.0;
  static const double cardBorderRadius = 24.0; // Reduced from 48
  static const double radiusDefault = 12.0;
  static const double radiusLarge = 18.0;
  static const double radiusExtraLarge = 24.0;
  static const double interactionScale = 0.98; // Interaction scale

  // --- Surfaces (The Sensory Sanctuary Tonal Depth) ---
  static const Color surface = Color(0xFFFDF8F3); // Muted Peach Base
  static const Color surfaceContainerLow = Color(0xFFFFF2E2); 
  static const Color surfaceContainer = Color(0xFFFFEBD0); 
  static const Color surfaceContainerHigh = Color(0xFFFFE4BE);
  static const Color surfaceContainerHighest = Color(0xFFFFDEAB); 
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF); // Interaction Cards

  static const Color onSurface = Color(0xFF2F3E46); // Charcoal Slate
  static const Color onSurfaceVariant = Color(0xFF4A5759); 
  static const Color outline = Color(0xFF7E8D85);
  static const Color outlineVariant = Color(0xFFD6E3DB);

  // --- Theme Variants ---
  static const Color childPrimary = primary;
  static const Color childSecondary = secondary;
  static const Color childSurface = surface;

  static final ThemeData highContrastTheme = lightTheme.copyWith(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: lightTheme.colorScheme.copyWith(
      primary: Colors.black,
      onPrimary: Colors.white,
      primaryContainer: Colors.black12,
      onPrimaryContainer: Colors.black,
      secondary: Colors.black87,
      onSecondary: Colors.white,
      secondaryContainer: Colors.black26,
      onSecondaryContainer: Colors.black,
      surface: Colors.white,
      onSurface: Colors.black,
      outline: Colors.black,
      outlineVariant: Colors.black45,
    ),
    textTheme: lightTheme.textTheme.apply(
      bodyColor: Colors.black,
      displayColor: Colors.black,
    ),
    dividerTheme: const DividerThemeData(color: Colors.black, thickness: 2),
    iconTheme: const IconThemeData(color: Colors.black, size: 24),
  );

  static final ThemeData playfulTheme = lightTheme.copyWith(
    scaffoldBackgroundColor: childSurface,
    colorScheme: lightTheme.colorScheme.copyWith(
      primary: childPrimary,
      secondary: childSecondary,
      surface: childSurface,
    ),
    appBarTheme: lightTheme.appBarTheme.copyWith(
      backgroundColor: childSurface.withValues(alpha: 0.9),
      iconTheme: const IconThemeData(color: childPrimary),
    ),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: surface,
    canvasColor: surface,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceContainerHighest,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
    ),

    // --- Typography: "Sensory Regulation" ---
    // High-impact, highly-legible rounded fonts
    textTheme: TextTheme(
      displayLarge: GoogleFonts.lexend(
          fontSize: 64, fontWeight: FontWeight.w900, color: onSurface, letterSpacing: -2.0, height: 0.9),
      displayMedium: GoogleFonts.lexend(
          fontSize: 56, fontWeight: FontWeight.w800, color: onSurface, letterSpacing: -1.5, height: 1.0),
      displaySmall: GoogleFonts.lexend(
          fontSize: 44, fontWeight: FontWeight.w800, color: onSurface, letterSpacing: -1.2),
      headlineLarge: GoogleFonts.lexend(
          fontSize: 36, fontWeight: FontWeight.w800, color: onSurface, letterSpacing: -1.0, height: 1.1),
      headlineMedium: GoogleFonts.lexend(
          fontSize: 32, fontWeight: FontWeight.w700, color: onSurface, letterSpacing: -0.5),
      headlineSmall: GoogleFonts.lexend(
          fontSize: 24, fontWeight: FontWeight.w600, color: onSurface),
      titleLarge: GoogleFonts.lexend(
          fontSize: 24, fontWeight: FontWeight.w600, color: onSurface),
      titleMedium: GoogleFonts.lexend(
          fontSize: 20, fontWeight: FontWeight.w600, color: onSurface), 
      titleSmall: GoogleFonts.lexend(
          fontSize: 18, fontWeight: FontWeight.w600, color: onSurfaceVariant),
      bodyLarge: GoogleFonts.lexend(
          fontSize: 18, fontWeight: FontWeight.w400, color: onSurface, height: 1.6),
      bodyMedium: GoogleFonts.lexend(
          fontSize: 16, fontWeight: FontWeight.w400, color: onSurface, height: 1.5),
      labelLarge: GoogleFonts.lexend(
          fontSize: 16, fontWeight: FontWeight.w600, color: onSurfaceVariant, letterSpacing: 0.5),
      labelMedium: GoogleFonts.lexend(
          fontSize: 14, fontWeight: FontWeight.w600, color: onSurfaceVariant),
    ),


    // --- Component Themes ---
    cardTheme: CardThemeData(
      color: surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardBorderRadius),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      surfaceTintColor: Colors.transparent,
    ),
    
    dialogTheme: DialogThemeData(
      backgroundColor: surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(48), // xl radius
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: onPrimary,
        backgroundColor: primary,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(48), // "full pill"
        ),
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: BorderSide.none, // "No-Line" Rule
        backgroundColor: secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(48),
        ),
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide.none, // "No-Line" Rule
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: const BorderSide(color: outlineVariant, width: 2), // Subtle focus boundary
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: const BorderSide(color: errorContainer, width: 2),
      ),
      labelStyle: GoogleFonts.plusJakartaSans(color: onSurfaceVariant, fontSize: 14, fontWeight: FontWeight.w500),
      hintStyle: GoogleFonts.plusJakartaSans(color: outline, fontSize: 14),
    ),
    
    appBarTheme: AppBarTheme(
      backgroundColor: surface.withValues(alpha: 0.9),
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 24, fontWeight: FontWeight.w800, color: onSurface),
      iconTheme: const IconThemeData(color: primary),
      scrolledUnderElevation: 0,
    ),
  );

  // --- Sanctuary Utilities ---
  
  // Ambient Shadows (Directly from Stitch Spec)
  static const List<BoxShadow> ambientShadow = [
    BoxShadow(
      color: Color(0x142D3335), // 8% opacity of #2D3335
      offset: Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  // Glassmorphism effect for bars
  static BoxDecoration glassDecoration({Color? color}) {
    return BoxDecoration(
      color: (color ?? surface).withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(48),
    );
  }

  // Bubbly Background Pattern (programmatic — no external asset needed)
  static BoxDecoration bubblyDecoration() {
    return const BoxDecoration(
      color: surface,
    );
  }
}

/// Custom Curves matching Stitch "spring-transition"
class SanctuaryCurves {
  /// Equivalent to cubic-bezier(0.175, 0.885, 0.32, 1.275)
  static const Curve spring = Cubic(0.175, 0.885, 0.32, 1.275);
}

class BubblyPainter extends CustomPainter {
  final Color? color;
  BubblyPainter({this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color ?? GentleSanctuaryTheme.primaryContainer.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    const double spacing = 40.0;
    const double radius = 3.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
