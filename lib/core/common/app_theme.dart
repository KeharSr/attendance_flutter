import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Flat palette taken from the GBN Store logo. Colour is reserved for actions
/// and status; everything else stays neutral.
abstract final class AppColors {
  static const background = Color(0xFFF6F7F9);
  static const surface = Colors.white;
  static const fill = Color(0xFFEFF2F5);
  static const border = Color(0xFFE4E8ED);
  static const fieldBorder = Color(0xFFCBD3DC);

  static const ink = Color(0xFF14202E);
  static const muted = Color(0xFF5B6876);
  static const hint = Color(0xFF85919E);

  static const accent = Color(0xFF0B72A0);
  static const accentLight = Color(0xFFE6F3F9);
  static const success = Color(0xFF157347);
  static const successLight = Color(0xFFE8F5EE);
  static const warning = Color(0xFF855600);
  static const warningLight = Color(0xFFFCF3DF);
  static const danger = Color(0xFFB3261E);
  static const dangerLight = Color(0xFFFCEDEC);
}

/// The only text styles the app uses.
abstract final class AppText {
  static const title = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.ink,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -.2,
  );
  static const heading = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.ink,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: 0,
  );
  static const label = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.ink,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0,
  );
  static const body = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.ink,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0,
  );
  static const caption = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.muted,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
  );
}

abstract final class AppRadius {
  static const control = BorderRadius.all(Radius.circular(8));
  static const card = BorderRadius.all(Radius.circular(12));
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          primary: AppColors.accent,
          onPrimary: Colors.white,
          surface: AppColors.surface,
          onSurface: AppColors.ink,
          error: AppColors.danger,
        ).copyWith(
          onSurfaceVariant: AppColors.muted,
          outline: AppColors.fieldBorder,
          outlineVariant: AppColors.border,
          surfaceTint: Colors.transparent,
          surfaceContainerLow: AppColors.surface,
          surfaceContainer: AppColors.surface,
          surfaceContainerHigh: AppColors.surface,
          surfaceContainerHighest: AppColors.fill,
        ),
    scaffoldBackgroundColor: AppColors.background,
  );
  final textTheme = base.textTheme
      .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
      .copyWith(
        titleLarge: AppText.title,
        titleMedium: AppText.heading,
        bodyLarge: AppText.body,
        bodyMedium: AppText.body,
        bodySmall: AppText.caption,
        labelLarge: AppText.label,
      );
  const controlShape = RoundedRectangleBorder(borderRadius: AppRadius.control);
  const cardShape = RoundedRectangleBorder(borderRadius: AppRadius.card);
  final buttonText = AppText.label.copyWith(fontWeight: FontWeight.w600);
  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: AppRadius.control,
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const Icon(LucideIcons.arrowLeft, size: 22),
      closeButtonIconBuilder: (context) => const Icon(LucideIcons.x, size: 22),
      drawerButtonIconBuilder: (context) => const Icon(LucideIcons.menu),
      endDrawerButtonIconBuilder: (context) => const Icon(LucideIcons.menu),
    ),
    textTheme: textTheme,
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      titleTextStyle: AppText.title,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: field(AppColors.fieldBorder),
      enabledBorder: field(AppColors.fieldBorder),
      disabledBorder: field(AppColors.border),
      focusedBorder: field(AppColors.accent, 1.5),
      errorBorder: field(AppColors.danger),
      focusedErrorBorder: field(AppColors.danger, 1.5),
      hintStyle: AppText.body.copyWith(color: AppColors.hint),
      suffixIconColor: AppColors.muted,
      prefixIconColor: AppColors.muted,
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        elevation: 0,
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        side: const BorderSide(color: AppColors.fieldBorder),
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        shape: controlShape,
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      elevation: 2,
      focusElevation: 2,
      hoverElevation: 2,
      highlightElevation: 2,
      shape: cardShape,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : AppColors.fieldBorder,
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: controlShape,
      labelTextStyle: WidgetStatePropertyAll(AppText.body),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.fieldBorder,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
      titleTextStyle: AppText.title.copyWith(fontSize: 18),
      contentTextStyle: AppText.body.copyWith(color: AppColors.muted),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
      headerBackgroundColor: AppColors.surface,
      headerForegroundColor: AppColors.ink,
      dividerColor: AppColors.border,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColors.surface,
      shape: cardShape,
      dialBackgroundColor: AppColors.fill,
      dayPeriodColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accentLight
            : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.muted,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accentLight
            : AppColors.fill,
      ),
      hourMinuteTextColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.ink,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      elevation: 0,
      shape: controlShape,
      contentTextStyle: TextStyle(
        fontFamily: 'Inter',
        color: Colors.white,
        fontSize: 14,
        height: 1.4,
      ),
    ),
  );
}
