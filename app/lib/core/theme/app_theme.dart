import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// QuickServe's look: work gear. Hi-vis yellow and black on plain grey and white, square corners,
/// flat borders, and one sturdy typeface (Archivo) in a normal and a narrow width.
///
/// Screens use these tokens and never raw colours or text styles.
class AppColors {
  AppColors._();

  static const Color yellow = Color(0xFFFFC800);
  static const Color yellowSoft = Color(0xFFFFF1BF);

  static const Color ink = Color(0xFF17181A);
  static const Color inkSoft = Color(0xFF3A3D41);
  static const Color muted = Color(0xFF5A6067);
  static const Color onInkMuted = Color(0xFFB9BEC4);

  static const Color page = Color(0xFFEFF1F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color fill = Color(0xFFE3E6E8);
  static const Color line = Color(0xFFCDD2D6);
  static const Color lineStrong = Color(0xFF858C93);

  static const Color success = Color(0xFF1B6E39);
  static const Color successSoft = Color(0xFFDDF0E3);
  static const Color info = Color(0xFF1C5794);
  static const Color infoSoft = Color(0xFFDFEAF6);
  static const Color danger = Color(0xFFB3202C);
  static const Color dangerSoft = Color(0xFFFAE1E3);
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
  static const double sm = 3;
  static const double md = 4;
  static const double lg = 8; // sheets and dialogs

  static BorderRadius get card => BorderRadius.circular(md);
}

/// Archivo is a variable font, so weight and width are set as axes. Use these styles as they are,
/// or change only size and colour; for another weight add a style here.
class AppText {
  AppText._();

  static const String fontFamily = 'Archivo';

  static TextStyle _style(double size, int weight, {double width = 100, Color color = AppColors.ink, double height = 1.4}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    height: height,
    color: color,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble()), FontVariation('wdth', width)],
  );

  static final TextStyle display = _style(34, 800, width: 88, height: 1.08);
  static final TextStyle h1 = _style(26, 800, width: 88, height: 1.12);
  static final TextStyle h2 = _style(20, 700, width: 90, height: 1.2);
  static final TextStyle title = _style(15.5, 600, height: 1.3);

  static final TextStyle body = _style(15, 400, height: 1.45);
  static final TextStyle bodyMuted = _style(15, 400, color: AppColors.muted, height: 1.45);
  static final TextStyle caption = _style(13, 500, color: AppColors.muted, height: 1.35);
  static final TextStyle tag = _style(12.5, 700, width: 92, height: 1.2);
  static final TextStyle button = _style(16, 700, width: 94, height: 1.2);

  /// Prices, counts and codes. Figures share one width so columns line up.
  static TextStyle figures(double size, {Color color = AppColors.ink}) =>
      _style(size, 700, width: 90, color: color, height: 1.2).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.ink,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.yellow,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.yellow,
    onSecondary: AppColors.ink,
    secondaryContainer: AppColors.yellow,
    onSecondaryContainer: AppColors.ink,
    tertiary: AppColors.info,
    onTertiary: AppColors.surface,
    error: AppColors.danger,
    onError: AppColors.surface,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.danger,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.fill,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.yellow,
    surfaceTint: Colors.transparent,
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: AppRadius.card);
  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: AppRadius.card,
    borderSide: BorderSide(color: color, width: width),
  );
  final dialogShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.fontFamily,
    scaffoldBackgroundColor: AppColors.page,
    splashFactory: InkRipple.splashFactory,
    textTheme: TextTheme(
      displaySmall: AppText.display,
      headlineMedium: AppText.h1,
      headlineSmall: AppText.h1,
      titleLarge: AppText.h2,
      titleMedium: AppText.title,
      titleSmall: AppText.title,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
      labelLarge: AppText.button,
      labelMedium: AppText.caption,
      labelSmall: AppText.caption,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.h2.copyWith(color: AppColors.surface),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.fill,
        disabledForegroundColor: AppColors.muted,
        elevation: 0,
        minimumSize: const Size(64, 52),
        textStyle: AppText.button,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.ink, width: 1.5),
        minimumSize: const Size(64, 52),
        textStyle: AppText.button,
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size(48, 48),
        textStyle: AppText.button.copyWith(fontSize: 15, decoration: TextDecoration.underline),
        shape: buttonShape,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.yellow,
      foregroundColor: AppColors.ink,
      elevation: 0,
      highlightElevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      extendedTextStyle: AppText.button,
      shape: buttonShape,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: AppText.bodyMuted,
      labelStyle: AppText.bodyMuted,
      floatingLabelStyle: AppText.caption,
      errorStyle: AppText.caption.copyWith(color: AppColors.danger),
      errorMaxLines: 2,
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      enabledBorder: inputBorder(AppColors.lineStrong),
      disabledBorder: inputBorder(AppColors.line),
      focusedBorder: inputBorder(AppColors.ink, 2),
      errorBorder: inputBorder(AppColors.danger),
      focusedErrorBorder: inputBorder(AppColors.danger, 2),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.ink),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.line
            : states.contains(WidgetState.selected)
            ? AppColors.ink
            : AppColors.lineStrong,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.ink : AppColors.surface),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.yellow : AppColors.lineStrong),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.ink,
      titleTextStyle: AppText.title,
      subtitleTextStyle: AppText.caption,
      minVerticalPadding: AppSpacing.md,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: AppColors.ink,
      collapsedIconColor: AppColors.muted,
      textColor: AppColors.ink,
      shape: Border(),
      collapsedShape: Border(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.yellow,
      checkmarkColor: AppColors.ink,
      labelStyle: AppText.title.copyWith(fontSize: 14),
      side: const BorderSide(color: AppColors.lineStrong),
      shape: buttonShape,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      textStyle: AppText.body,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      titleTextStyle: AppText.h2,
      contentTextStyle: AppText.body,
      shape: dialogShape,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.surface,
      headerBackgroundColor: AppColors.ink,
      headerForegroundColor: AppColors.surface,
      shape: dialogShape,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColors.surface,
      shape: dialogShape,
      dayPeriodColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.yellow : AppColors.surface),
      dayPeriodTextColor: AppColors.ink,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      actionTextColor: AppColors.yellow,
      elevation: 0,
      contentTextStyle: AppText.body.copyWith(color: AppColors.surface),
      shape: buttonShape,
    ),
  );
}
