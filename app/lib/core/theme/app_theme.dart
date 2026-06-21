import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// ─────────────────────────────────────────────────────────────────────────
/// QuickServe Design System
///
/// Ported from the "QuickServe App" Claude Design project (pine + saffron on
/// warm neutrals). Single source of truth for colour, type, spacing, radius
/// and elevation — screens reference these tokens, never raw colours.
///
/// Brand        : pine green  (#137E5E)  → logo, splash, nav, links, verified
/// Primary CTA  : saffron     (#F4A21F)  → main action buttons (ink text)
/// Surfaces     : warm-white / sand / stone borders, ink + slate text
/// Type         : Plus Jakarta Sans (display) · Inter (body) · JetBrains Mono
/// ─────────────────────────────────────────────────────────────────────────

class AppColors {
  AppColors._();

  // ── Pine (brand green) ──
  static const Color pine50 = Color(0xFFEAF7F1);
  static const Color pine100 = Color(0xFFC8EBDD);
  static const Color pine200 = Color(0xFF93D6BB);
  static const Color pine300 = Color(0xFF5BBE97);
  static const Color pine400 = Color(0xFF2CA079);
  static const Color pine500 = Color(0xFF137E5E);
  static const Color pine600 = Color(0xFF0E6750);
  static const Color pine700 = Color(0xFF0B5240);
  static const Color pine800 = Color(0xFF083E31);
  static const Color pine900 = Color(0xFF052B22);

  // ── Saffron (action / CTA) ──
  static const Color saffron50 = Color(0xFFFFF6E6);
  static const Color saffron100 = Color(0xFFFCE6BD);
  static const Color saffron500 = Color(0xFFF4A21F);
  static const Color saffron600 = Color(0xFFD8850A);
  static const Color saffron700 = Color(0xFFAE6907);
  static const Color saffron900 = Color(0xFF5A3503);

  // ── Neutrals ──
  static const Color warmWhite = Color(0xFFFBFAF7); // screen surface
  static const Color sand = Color(0xFFF1EFE9); // inputs / subtle fills
  static const Color stone = Color(0xFFD9D6CD); // borders
  static const Color slate = Color(0xFF6B6E68); // muted text
  static const Color ink = Color(0xFF1A211F); // primary text
  static const Color pageBg = Color(0xFFECEAE3); // app background

  // ── Status ──
  static const Color success = Color(0xFF1E7D4F);
  static const Color warning = Color(0xFFE0930B);
  static const Color error = Color(0xFFC53B33);
  static const Color info = Color(0xFF2C72B8);
  static const Color errorSoft = Color(0xFFFBEAE9);

  // ── Semantic aliases (used across screens) ──
  static const Color primary = pine500; // brand
  static const Color primaryDark = pine600;
  static const Color primarySoft = pine50;
  static const Color onPrimary = warmWhite;

  static const Color cta = saffron500; // primary action button
  static const Color ctaDark = saffron600;
  static const Color onCta = ink; // text on saffron
  static const Color ctaSoft = saffron50;

  static const Color star = saffron500;
  static const Color rate = saffron700;

  static const Color surface = warmWhite;
  static const Color background = warmWhite;
  static const Color border = stone;

  static const Color danger = error;
  static const Color dangerSoft = errorSoft;

  // Legacy ink-scale aliases (mapped onto the QuickServe neutral ramp).
  static const Color ink900 = ink;
  static const Color ink700 = ink;
  static const Color ink500 = slate;
  static const Color ink300 = slate;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

class AppRadius {
  AppRadius._();
  static const double sm = 10;
  static const double md = 14; // inputs / small cards
  static const double lg = 16; // cards
  static const double xl = 26; // sheets / hero
  static const double pill = 100;
}

class AppShadows {
  AppShadows._();

  /// Soft warm card lift.
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF14281F).withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get raised => [
        BoxShadow(
          color: const Color(0xFF0D100F).withValues(alpha: 0.14),
          blurRadius: 40,
          offset: const Offset(0, -16),
        ),
      ];
}

/// Text styles. Plus Jakarta Sans for display/headings, Inter for body,
/// JetBrains Mono for figures (prices, ratings, ETAs).
///
/// These are runtime [GoogleFonts] styles, so they are `final` (not `const`).
class AppText {
  AppText._();

  static TextStyle _display(double size, FontWeight w,
          {Color color = AppColors.ink, double spacing = -0.02, double? height}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: w,
        color: color,
        letterSpacing: size * spacing,
        height: height,
      );

  static TextStyle _body(double size, FontWeight w,
          {Color color = AppColors.ink, double? height}) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: color,
        height: height,
      );

  static final TextStyle display =
      _display(34, FontWeight.w800, height: 1.05);
  static final TextStyle h1 = _display(24, FontWeight.w800, height: 1.1);
  static final TextStyle h2 = _display(18, FontWeight.w700, height: 1.2);
  static final TextStyle title = _display(15, FontWeight.w700, height: 1.3);

  static final TextStyle body =
      _body(14, FontWeight.w400, color: AppColors.ink, height: 1.45);
  static final TextStyle bodyMuted =
      _body(14, FontWeight.w400, color: AppColors.slate, height: 1.45);
  static final TextStyle caption =
      _body(12, FontWeight.w500, color: AppColors.slate, height: 1.35);
  static final TextStyle eyebrow = _body(11, FontWeight.w700,
          color: AppColors.pine600, height: 1.2)
      .copyWith(letterSpacing: 0.7);

  static final TextStyle button =
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600);

  /// Monospace figures — prices, ratings, ETAs.
  static TextStyle mono(double size,
          {FontWeight w = FontWeight.w600, Color color = AppColors.ink}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: w, color: color);
}

/// Builds the global [ThemeData] from the tokens above.
ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.warmWhite,
    textTheme: GoogleFonts.interTextTheme(),
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.pine500,
      primary: AppColors.pine500,
      onPrimary: Colors.white,
      secondary: AppColors.saffron500,
      onSecondary: AppColors.ink,
      surface: AppColors.warmWhite,
      onSurface: AppColors.ink,
      error: AppColors.error,
    ),
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.warmWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      iconTheme: const IconThemeData(color: AppColors.ink),
      titleTextStyle: AppText.h2,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
      displaySmall: AppText.display,
      headlineSmall: AppText.h1,
      titleLarge: AppText.h2,
      titleMedium: AppText.title,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
    ),
    // Primary CTA → saffron with ink text, pill shape.
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.saffron500,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.saffron500.withValues(alpha: 0.5),
        disabledForegroundColor: AppColors.ink.withValues(alpha: 0.4),
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        textStyle: AppText.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    // Tertiary → warm-white with pine outline.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.warmWhite,
        foregroundColor: AppColors.pine600,
        side: const BorderSide(color: AppColors.pine300, width: 1.5),
        minimumSize: const Size.fromHeight(52),
        textStyle: AppText.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.pine600,
        textStyle: AppText.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.sand,
      hintStyle: AppText.bodyMuted,
      labelStyle: AppText.bodyMuted,
      floatingLabelStyle: AppText.caption.copyWith(color: AppColors.pine600),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.stone, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.pine400, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error, width: 1.6),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.warmWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.stone),
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.pine500
              : AppColors.slate),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.warmWhite),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? AppColors.pine500
              : AppColors.stone),
      trackOutlineColor:
          WidgetStateProperty.all(Colors.transparent),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.stone,
      thickness: 1,
      space: 1,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.pine50,
      labelStyle: AppText.caption.copyWith(color: AppColors.pine700),
      side: const BorderSide(color: AppColors.pine200, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.warmWhite,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: AppText.body.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    ),
  );
}
