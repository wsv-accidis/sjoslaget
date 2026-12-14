import 'package:material_ui/material_ui.dart';

/// Design tokens and Material 3 light theme for Absolut Gotland.
///
/// Visual direction: bright light surfaces, soft green-tinted bento cards,
/// and darkish Absolut Gotland green reserved for headers, accents, and CTAs.
class GotlandTheme {
  GotlandTheme._();

  // Brand & surface palette
  static const Color brandSeed = Color(0xFF007A33);
  static const Color brandGreen = Color(0xFF006B2E);
  static const Color brandGreenDark = Color(0xFF004D21);
  static const Color brandGreenBright = Color(0xFF008A3A);

  static const Color pageBackground = Color(0xFFF7FAF7);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color softGreenSurface = Color(0xFFEAF4EC);
  static const Color softGreenBadge = Color(0xFFE3F2E7);
  static const Color softGreenBorder = Color(0xFFD5E5D8);
  static const Color softGreenBorderStrong = Color(0xFFC2DAC7);

  static const Color textPrimary = Color(0xFF0E2417);
  static const Color textSecondary = Color(0xFF3D5947);
  static const Color textMuted = Color(0xFF567361);

  static const Color sosSurface = Color(0xFFFFF7F7);
  static const Color sosBorder = Color(0xFFF5D0CE);
  static const Color sosAccent = Color(0xFFB42318);
  static const Color sosText = Color(0xFF7A271A);

  // Shared responsive layout constants
  static const double mobileBreakpoint = 720.0;
  static const double desktopBreakpoint = 1024.0;
  static const double maxContentWidth = 1120.0;
  static const double maxProseWidth = 820.0;
  static const double cardRadius = 18.0;
  static const double buttonRadius = 12.0;

  static ThemeData lightThemeData(BuildContext context) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: brandSeed,
      brightness: Brightness.light,
      dynamicSchemeVariant: DynamicSchemeVariant.content,
    );

    final colorScheme = baseScheme.copyWith(
      primary: brandGreen,
      onPrimary: Colors.white,
      primaryContainer: softGreenSurface,
      onPrimaryContainer: brandGreenDark,
      secondary: brandGreenDark,
      onSecondary: Colors.white,
      secondaryContainer: softGreenBadge,
      onSecondaryContainer: brandGreenDark,
      surface: cardSurface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      surfaceContainerLowest: cardSurface,
      surfaceContainerLow: pageBackground,
      surfaceContainer: softGreenSurface,
      outline: softGreenBorderStrong,
      outlineVariant: softGreenBorder,
      error: sosAccent,
      onError: Colors.white,
      errorContainer: sosSurface,
      onErrorContainer: sosText,
    );

    final baseTextTheme = ThemeData.light(useMaterial3: true).textTheme;
    final textTheme = baseTextTheme
        .copyWith(
          displaySmall: baseTextTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.15,
            color: brandGreenDark,
          ),
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            height: 1.2,
            color: brandGreenDark,
          ),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            height: 1.25,
            color: brandGreenDark,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: textPrimary,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: textPrimary,
          ),
          titleSmall: baseTextTheme.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.35,
            color: brandGreenDark,
          ),
          bodyLarge: baseTextTheme.bodyLarge?.copyWith(
            fontSize: 16,
            height: 1.55,
            color: textPrimary,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(
            fontSize: 14,
            height: 1.5,
            color: textSecondary,
          ),
          bodySmall: baseTextTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            height: 1.45,
            color: textMuted,
          ),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
          labelMedium: baseTextTheme.labelMedium?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(fontFamily: 'Roboto');

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBackground,
      fontFamily: 'Roboto',
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: cardSurface,
        foregroundColor: brandGreenDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: softGreenBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: cardSurface,
          foregroundColor: brandGreenDark,
          side: const BorderSide(color: softGreenBorderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandGreen,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: softGreenSurface,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? brandGreenDark : textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(color: isSelected ? brandGreen : textMuted, size: 22);
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: softGreenBadge,
        labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: brandGreenDark),
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      dividerTheme: const DividerThemeData(color: softGreenBorder, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pageBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: softGreenBorderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: softGreenBorderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: brandGreen, width: 1.5),
        ),
      ),
    );
  }
}
