import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// QuickServe's look: what it costs, when it happens and how far along it is, in that order.
///
/// Full-width white panels on a cool floor, rows instead of cards, prices in one column on the
/// right. Petrol is for anything to press. Marigold means a job is under way and nothing else.
///
/// Screens use these tokens and never raw colours or text styles.
class AppColors {
  AppColors._();

  static const Color petrol = Color(0xFF00566B);

  /// The dock at the bottom of the ordering pages, and messages.
  static const Color deep = Color(0xFF063642);

  /// Something that can be chosen, such as a time or "Add".
  static const Color wash = Color(0xFFDCEBEC);
  static const Color onPetrolSoft = Color(0xFFD3E6E9);

  static const Color ink = Color(0xFF10242B);
  static const Color inkSoft = Color(0xFF4C626A);

  static const Color surface = Color(0xFFFFFFFF);

  /// The gaps between panels.
  static const Color floor = Color(0xFFE9EFEE);
  static const Color line = Color(0xFFCBD7D9);
  static const Color lineStrong = Color(0xFF718890);

  static const Color marigold = Color(0xFFF2A20C);
  static const Color marigoldSoft = Color(0xFFFFEBC4);

  static const Color success = Color(0xFF1C6A43);
  static const Color danger = Color(0xFFA92A1C);
  static const Color dangerSoft = Color(0xFFFBE4E0);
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

class AppLayout {
  AppLayout._();

  /// Rows stop growing here, so a price stays near the name it belongs to on a tablet.
  static const double contentWidth = 640;

  /// Large text needs rows that stack instead of sharing one line.
  static bool isLargeText(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) > 13;

  /// The same for a row [width] wide: a narrow phone runs out of room at a smaller text size.
  static bool isTight(BuildContext context, double width) => width * 10 / MediaQuery.textScalerOf(context).scale(10) < 300;
}

class AppRadius {
  AppRadius._();

  /// Things to press and fields. Panels have square corners.
  static const double control = 8;
  static const double sheet = 16;

  static BorderRadius get controls => BorderRadius.circular(control);
}

/// Anek Latin is a variable font, so weight and width are set as axes. Use these styles as they
/// are, or change only size and colour; for another weight add a style here.
class AppText {
  AppText._();

  static const String fontFamily = 'AnekLatin';

  static TextStyle _style(double size, int weight, {double width = 100, Color color = AppColors.ink, double height = 1.35}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    height: height,
    color: color,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble()), FontVariation('wdth', width)],
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final TextStyle display = _style(40, 700, width: 88, height: 1.1);
  static final TextStyle h1 = _style(26, 700, width: 94, height: 1.2);
  static final TextStyle h2 = _style(20, 700, height: 1.25);
  static final TextStyle title = _style(16.5, 600, height: 1.25);

  static final TextStyle body = _style(16, 400);
  static final TextStyle bodyMuted = _style(16, 400, color: AppColors.inkSoft);
  static final TextStyle caption = _style(14.5, 400, color: AppColors.inkSoft, height: 1.3);
  static final TextStyle label = _style(14.5, 600, height: 1.3);
  static final TextStyle button = _style(17, 700, height: 1.2);

  /// Prices, times, counts and codes. Slightly narrow, with figures of one width so columns line up.
  static TextStyle figures(double size, {Color color = AppColors.ink}) =>
      _style(size, 700, width: 88, color: color, height: 1.2).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.petrol,
    onPrimary: AppColors.surface,
    primaryContainer: AppColors.wash,
    onPrimaryContainer: AppColors.petrol,
    secondary: AppColors.petrol,
    onSecondary: AppColors.surface,
    secondaryContainer: AppColors.wash,
    onSecondaryContainer: AppColors.petrol,
    tertiary: AppColors.petrol,
    onTertiary: AppColors.surface,
    tertiaryContainer: AppColors.wash,
    onTertiaryContainer: AppColors.petrol,
    error: AppColors.danger,
    onError: AppColors.surface,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.danger,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkSoft,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.floor,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    inverseSurface: AppColors.deep,
    onInverseSurface: AppColors.surface,
    inversePrimary: AppColors.wash,
    surfaceTint: Colors.transparent,
  );

  final controlShape = RoundedRectangleBorder(borderRadius: AppRadius.controls);
  // A keyboard user has to see which button is focused, on white, on petrol and on the dock.
  final focusRing = WidgetStateProperty.resolveWith<BorderSide?>(
    (states) =>
        states.contains(WidgetState.focused) ? const BorderSide(color: AppColors.ink, width: 2, strokeAlign: BorderSide.strokeAlignOutside) : null,
  );
  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: AppRadius.controls,
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.fontFamily,
    scaffoldBackgroundColor: AppColors.floor,
    splashFactory: InkRipple.splashFactory,
    splashColor: AppColors.petrol.withValues(alpha: 0.10),
    highlightColor: AppColors.petrol.withValues(alpha: 0.05),
    focusColor: AppColors.petrol.withValues(alpha: 0.14),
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
      labelMedium: AppText.label,
      labelSmall: AppText.caption,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.petrol,
      foregroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.h2.copyWith(color: AppColors.surface),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    // `FilledButton` is the next step, `FilledButton.tonal` a choice, `TextButton` anything smaller.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        disabledBackgroundColor: AppColors.floor,
        disabledForegroundColor: AppColors.inkSoft,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
        textStyle: AppText.button,
        shape: controlShape,
      ).copyWith(side: focusRing),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.petrol,
        disabledForegroundColor: AppColors.inkSoft,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        textStyle: AppText.button.copyWith(fontSize: 16),
        shape: controlShape,
      ).copyWith(side: focusRing),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: AppText.bodyMuted,
      labelStyle: AppText.bodyMuted,
      floatingLabelStyle: AppText.caption,
      errorStyle: AppText.label.copyWith(color: AppColors.danger),
      errorMaxLines: 2,
      prefixIconColor: AppColors.inkSoft,
      suffixIconColor: AppColors.inkSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      border: inputBorder(AppColors.lineStrong),
      enabledBorder: inputBorder(AppColors.lineStrong),
      disabledBorder: inputBorder(AppColors.line),
      focusedBorder: inputBorder(AppColors.petrol, 2),
      errorBorder: inputBorder(AppColors.danger),
      focusedErrorBorder: inputBorder(AppColors.danger, 2),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.petrol, linearTrackColor: AppColors.wash),
    radioTheme: RadioThemeData(fillColor: _choiceColor()),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: AppColors.lineStrong, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.petrol,
      titleTextStyle: AppText.title,
      subtitleTextStyle: AppText.caption,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minVerticalPadding: AppSpacing.md,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: AppColors.petrol,
      collapsedIconColor: AppColors.petrol,
      textColor: AppColors.ink,
      shape: Border(),
      collapsedShape: Border(),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      textStyle: AppText.body,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.controls,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      titleTextStyle: AppText.h2,
      contentTextStyle: AppText.body,
      shape: controlShape,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.surface,
      headerBackgroundColor: AppColors.petrol,
      headerForegroundColor: AppColors.surface,
      subHeaderForegroundColor: AppColors.inkSoft,
      shape: controlShape,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColors.surface,
      shape: controlShape,
      dayPeriodColor: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.wash : AppColors.surface),
      dayPeriodTextColor: AppColors.ink,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      constraints: BoxConstraints(maxWidth: AppLayout.contentWidth),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.fixed,
      backgroundColor: AppColors.deep,
      actionTextColor: AppColors.wash,
      elevation: 0,
      contentTextStyle: AppText.body.copyWith(color: AppColors.surface),
    ),
  );
}

WidgetStateProperty<Color?> _choiceColor() => WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.disabled)
      ? AppColors.line
      : states.contains(WidgetState.selected)
      ? AppColors.petrol
      : AppColors.lineStrong,
);
