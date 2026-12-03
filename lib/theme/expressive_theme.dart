import 'package:material_ui/material_ui.dart';

import 'expressive_tokens.dart';

/// Strict Material 3 Expressive theme builder for Remindy.
///
/// Uses [DynamicSchemeVariant.expressive] derived from Remindy's bell-inspired
/// crimson-rose seed (`#DC2655`), producing harmonious Cobalt Primary,
/// Terracotta Secondary, and Botanical Sage Tertiary tonal palettes across
/// both Light and Dark themes.
abstract final class RemindyTheme {
  /// Seed sampled from Remindy's iconic bell brand identity.
  static const Color brandSeed = Color(0xFFDC2655);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brandSeed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.expressive,
    );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
    );

    // Resolve full M3 geometry (font sizes, heights, inherit: false) so
    // ExpressiveTypography matches Theme.of(context).textTheme identically
    // and supports smooth TextStyle.lerp transitions without inherit mismatches.
    final resolvedTextTheme = baseTheme.typography.englishLike.merge(
      baseTheme.textTheme,
    );

    final expressiveType = ExpressiveTypography.fromTextTheme(
      resolvedTextTheme,
    );

    return baseTheme.copyWith(
      scaffoldBackgroundColor: colorScheme.surface,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),

      // M3 Expressive native component opt-ins
      iconButtonTheme: const IconButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: expressiveType.titleLargeEmphasized.copyWith(
          color: colorScheme.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.largeIncreasedAll,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: expressiveType.labelLargeEmphasized,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: colorScheme.outlineVariant),
          textStyle: expressiveType.labelLargeEmphasized,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: expressiveType.labelLargeEmphasized,
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: 2,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.largeIncreasedAll,
        ),
        extendedTextStyle: expressiveType.labelLargeEmphasized,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        labelStyle: resolvedTextTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: expressiveType.labelMediumEmphasized.copyWith(
          color: colorScheme.primary,
        ),
        border: const OutlineInputBorder(
          borderRadius: ExpressiveRadius.largeAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: ExpressiveRadius.largeAll,
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: ExpressiveRadius.largeAll,
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: ExpressiveRadius.largeAll,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: ExpressiveRadius.largeAll,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: 2.0,
          ),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(
              Icons.check_rounded,
              size: 16,
              color: colorScheme.onPrimaryContainer,
            );
          }
          return Icon(
            Icons.close_rounded,
            size: 16,
            color: colorScheme.surfaceContainerHighest,
          );
        }),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.extraLargeAll,
        ),
        titleTextStyle: expressiveType.headlineSmallEmphasized.copyWith(
          color: colorScheme.onSurface,
        ),
        contentTextStyle: resolvedTextTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: resolvedTextTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.largeAll,
        ),
      ),

      datePickerTheme: DatePickerThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.extraLargeAll,
        ),
      ),

      timePickerTheme: TimePickerThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          borderRadius: ExpressiveRadius.extraLargeAll,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 1,
      ),

      extensions: <ThemeExtension<dynamic>>[expressiveType],
    );
  }
}
