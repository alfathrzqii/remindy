import 'package:material_ui/material_ui.dart';

/// Official Material 3 Expressive 10-level shape corner radius scale.
/// Reference: https://m3.material.io/styles/shape/shape-scale-tokens
abstract final class ExpressiveRadius {
  static const double none = 0.0;
  static const double extraSmall = 4.0;
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double largeIncreased = 20.0; // New in M3 Expressive
  static const double extraLarge = 28.0;
  static const double extraLargeIncreased = 32.0; // New in M3 Expressive
  static const double extraExtraLarge = 48.0; // New in M3 Expressive
  static const double full = 9999.0;

  static const BorderRadius extraSmallAll = BorderRadius.all(
    Radius.circular(extraSmall),
  );
  static const BorderRadius smallAll = BorderRadius.all(
    Radius.circular(small),
  );
  static const BorderRadius mediumAll = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius largeAll = BorderRadius.all(
    Radius.circular(large),
  );
  static const BorderRadius largeIncreasedAll = BorderRadius.all(
    Radius.circular(largeIncreased),
  );
  static const BorderRadius extraLargeAll = BorderRadius.all(
    Radius.circular(extraLarge),
  );
  static const BorderRadius extraLargeIncreasedAll = BorderRadius.all(
    Radius.circular(extraLargeIncreased),
  );
  static const BorderRadius fullAll = BorderRadius.all(
    Radius.circular(full),
  );
}

/// Official Material 3 Expressive spacing tokens.
abstract final class ExpressiveSpacing {
  /// Standardized 2dp inner gap for Connected Button Groups and Grouped Lists.
  static const double groupedGap = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

/// Computes asymmetrical M3 Expressive Grouped List Card radii:
/// outer edges use 20dp (largeIncreased), inner stacked edges use 4dp (extraSmall).
abstract final class ExpressiveGroupedShape {
  static const Radius _outer = Radius.circular(ExpressiveRadius.largeIncreased);
  static const Radius _inner = Radius.circular(ExpressiveRadius.extraSmall);

  static BorderRadius borderRadiusFor(int index, int count) {
    if (count <= 1) {
      return const BorderRadius.all(_outer);
    }
    if (index == 0) {
      return const BorderRadius.vertical(top: _outer, bottom: _inner);
    }
    if (index == count - 1) {
      return const BorderRadius.vertical(top: _inner, bottom: _outer);
    }
    return const BorderRadius.all(_inner);
  }
}

/// Material 3 Expressive Emphasized Type Scale Extension.
/// Complements Flutter's 15 baseline TextTheme styles with the 15 official
/// M3 Expressive Emphasized styles (30 styles total).
@immutable
class ExpressiveTypography extends ThemeExtension<ExpressiveTypography> {
  const ExpressiveTypography({
    required this.displayLargeEmphasized,
    required this.displayMediumEmphasized,
    required this.displaySmallEmphasized,
    required this.headlineLargeEmphasized,
    required this.headlineMediumEmphasized,
    required this.headlineSmallEmphasized,
    required this.titleLargeEmphasized,
    required this.titleMediumEmphasized,
    required this.titleSmallEmphasized,
    required this.bodyLargeEmphasized,
    required this.bodyMediumEmphasized,
    required this.bodySmallEmphasized,
    required this.labelLargeEmphasized,
    required this.labelMediumEmphasized,
    required this.labelSmallEmphasized,
  });

  final TextStyle displayLargeEmphasized;
  final TextStyle displayMediumEmphasized;
  final TextStyle displaySmallEmphasized;
  final TextStyle headlineLargeEmphasized;
  final TextStyle headlineMediumEmphasized;
  final TextStyle headlineSmallEmphasized;
  final TextStyle titleLargeEmphasized;
  final TextStyle titleMediumEmphasized;
  final TextStyle titleSmallEmphasized;
  final TextStyle bodyLargeEmphasized;
  final TextStyle bodyMediumEmphasized;
  final TextStyle bodySmallEmphasized;
  final TextStyle labelLargeEmphasized;
  final TextStyle labelMediumEmphasized;
  final TextStyle labelSmallEmphasized;

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  factory ExpressiveTypography.fromTextTheme(TextTheme base) {
    TextStyle emphasize(
      TextStyle? style, {
      required FontWeight weight,
      double? letterSpacing,
      double? height,
      bool tabular = false,
    }) {
      return (style ?? const TextStyle()).copyWith(
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        fontFeatures: tabular ? tabularFigures : null,
      );
    }

    return ExpressiveTypography(
      displayLargeEmphasized: emphasize(
        base.displayLarge,
        weight: FontWeight.w600,
        letterSpacing: -0.5,
        height: 1.08,
        tabular: true,
      ),
      displayMediumEmphasized: emphasize(
        base.displayMedium,
        weight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.1,
        tabular: true,
      ),
      displaySmallEmphasized: emphasize(
        base.displaySmall,
        weight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.14,
        tabular: true,
      ),
      headlineLargeEmphasized: emphasize(
        base.headlineLarge,
        weight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.18,
      ),
      headlineMediumEmphasized: emphasize(
        base.headlineMedium,
        weight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.22,
      ),
      headlineSmallEmphasized: emphasize(
        base.headlineSmall,
        weight: FontWeight.w700,
        letterSpacing: 0.0,
        height: 1.25,
      ),
      titleLargeEmphasized: emphasize(
        base.titleLarge,
        weight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.24,
      ),
      titleMediumEmphasized: emphasize(
        base.titleMedium,
        weight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.35,
      ),
      titleSmallEmphasized: emphasize(
        base.titleSmall,
        weight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.35,
      ),
      bodyLargeEmphasized: emphasize(
        base.bodyLarge,
        weight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
      bodyMediumEmphasized: emphasize(
        base.bodyMedium,
        weight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      bodySmallEmphasized: emphasize(
        base.bodySmall,
        weight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      labelLargeEmphasized: emphasize(
        base.labelLarge,
        weight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMediumEmphasized: emphasize(
        base.labelMedium,
        weight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      labelSmallEmphasized: emphasize(
        base.labelSmall,
        weight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
    );
  }

  static ExpressiveTypography of(BuildContext context) {
    return Theme.of(context).extension<ExpressiveTypography>() ??
        ExpressiveTypography.fromTextTheme(Theme.of(context).textTheme);
  }

  @override
  ExpressiveTypography copyWith({
    TextStyle? displayLargeEmphasized,
    TextStyle? displayMediumEmphasized,
    TextStyle? displaySmallEmphasized,
    TextStyle? headlineLargeEmphasized,
    TextStyle? headlineMediumEmphasized,
    TextStyle? headlineSmallEmphasized,
    TextStyle? titleLargeEmphasized,
    TextStyle? titleMediumEmphasized,
    TextStyle? titleSmallEmphasized,
    TextStyle? bodyLargeEmphasized,
    TextStyle? bodyMediumEmphasized,
    TextStyle? bodySmallEmphasized,
    TextStyle? labelLargeEmphasized,
    TextStyle? labelMediumEmphasized,
    TextStyle? labelSmallEmphasized,
  }) {
    return ExpressiveTypography(
      displayLargeEmphasized:
          displayLargeEmphasized ?? this.displayLargeEmphasized,
      displayMediumEmphasized:
          displayMediumEmphasized ?? this.displayMediumEmphasized,
      displaySmallEmphasized:
          displaySmallEmphasized ?? this.displaySmallEmphasized,
      headlineLargeEmphasized:
          headlineLargeEmphasized ?? this.headlineLargeEmphasized,
      headlineMediumEmphasized:
          headlineMediumEmphasized ?? this.headlineMediumEmphasized,
      headlineSmallEmphasized:
          headlineSmallEmphasized ?? this.headlineSmallEmphasized,
      titleLargeEmphasized: titleLargeEmphasized ?? this.titleLargeEmphasized,
      titleMediumEmphasized:
          titleMediumEmphasized ?? this.titleMediumEmphasized,
      titleSmallEmphasized: titleSmallEmphasized ?? this.titleSmallEmphasized,
      bodyLargeEmphasized: bodyLargeEmphasized ?? this.bodyLargeEmphasized,
      bodyMediumEmphasized: bodyMediumEmphasized ?? this.bodyMediumEmphasized,
      bodySmallEmphasized: bodySmallEmphasized ?? this.bodySmallEmphasized,
      labelLargeEmphasized: labelLargeEmphasized ?? this.labelLargeEmphasized,
      labelMediumEmphasized:
          labelMediumEmphasized ?? this.labelMediumEmphasized,
      labelSmallEmphasized: labelSmallEmphasized ?? this.labelSmallEmphasized,
    );
  }

  @override
  ExpressiveTypography lerp(
    covariant ThemeExtension<ExpressiveTypography>? other,
    double t,
  ) {
    if (other is! ExpressiveTypography) return this;
    return ExpressiveTypography(
      displayLargeEmphasized: TextStyle.lerp(
        displayLargeEmphasized,
        other.displayLargeEmphasized,
        t,
      )!,
      displayMediumEmphasized: TextStyle.lerp(
        displayMediumEmphasized,
        other.displayMediumEmphasized,
        t,
      )!,
      displaySmallEmphasized: TextStyle.lerp(
        displaySmallEmphasized,
        other.displaySmallEmphasized,
        t,
      )!,
      headlineLargeEmphasized: TextStyle.lerp(
        headlineLargeEmphasized,
        other.headlineLargeEmphasized,
        t,
      )!,
      headlineMediumEmphasized: TextStyle.lerp(
        headlineMediumEmphasized,
        other.headlineMediumEmphasized,
        t,
      )!,
      headlineSmallEmphasized: TextStyle.lerp(
        headlineSmallEmphasized,
        other.headlineSmallEmphasized,
        t,
      )!,
      titleLargeEmphasized: TextStyle.lerp(
        titleLargeEmphasized,
        other.titleLargeEmphasized,
        t,
      )!,
      titleMediumEmphasized: TextStyle.lerp(
        titleMediumEmphasized,
        other.titleMediumEmphasized,
        t,
      )!,
      titleSmallEmphasized: TextStyle.lerp(
        titleSmallEmphasized,
        other.titleSmallEmphasized,
        t,
      )!,
      bodyLargeEmphasized: TextStyle.lerp(
        bodyLargeEmphasized,
        other.bodyLargeEmphasized,
        t,
      )!,
      bodyMediumEmphasized: TextStyle.lerp(
        bodyMediumEmphasized,
        other.bodyMediumEmphasized,
        t,
      )!,
      bodySmallEmphasized: TextStyle.lerp(
        bodySmallEmphasized,
        other.bodySmallEmphasized,
        t,
      )!,
      labelLargeEmphasized: TextStyle.lerp(
        labelLargeEmphasized,
        other.labelLargeEmphasized,
        t,
      )!,
      labelMediumEmphasized: TextStyle.lerp(
        labelMediumEmphasized,
        other.labelMediumEmphasized,
        t,
      )!,
      labelSmallEmphasized: TextStyle.lerp(
        labelSmallEmphasized,
        other.labelSmallEmphasized,
        t,
      )!,
    );
  }
}

/// Harmonized M3 Expressive semantic visual tokens for task categories.
@immutable
class CategoryVisual {
  const CategoryVisual({
    required this.accent,
    required this.container,
    required this.onContainer,
    required this.icon,
    required this.shape,
  });

  final Color accent;
  final Color container;
  final Color onContainer;
  final IconData icon;
  final RoundedPolygon shape;
}

/// Harmonized M3 Expressive semantic visual tokens for task priorities.
@immutable
class PriorityVisual {
  const PriorityVisual({
    required this.label,
    required this.accent,
    required this.container,
    required this.onContainer,
    required this.icon,
  });

  final String label;
  final Color accent;
  final Color container;
  final Color onContainer;
  final IconData icon;
}

/// Single source of truth for category & priority visuals derived strictly
/// from the active M3 Expressive [ColorScheme] (zero hardcoded colors).
abstract final class ExpressiveSemantics {
  static const List<String> categories = <String>[
    'Kuliah',
    'Pribadi',
    'Organisasi',
    'Lainnya',
  ];

  static CategoryVisual categoryOf(String category, ColorScheme scheme) {
    switch (category.toLowerCase()) {
      case 'kuliah':
        return CategoryVisual(
          accent: scheme.primary,
          container: scheme.primaryContainer,
          onContainer: scheme.onPrimaryContainer,
          icon: Icons.school_rounded,
          shape: MaterialShapes.cookie7Sided,
        );
      case 'pribadi':
        return CategoryVisual(
          accent: scheme.tertiary,
          container: scheme.tertiaryContainer,
          onContainer: scheme.onTertiaryContainer,
          icon: Icons.person_rounded,
          shape: MaterialShapes.clover4Leaf,
        );
      case 'organisasi':
        return CategoryVisual(
          accent: scheme.secondary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
          icon: Icons.groups_rounded,
          shape: MaterialShapes.sunny,
        );
      default:
        return CategoryVisual(
          accent: scheme.outline,
          container: scheme.surfaceContainerHighest,
          onContainer: scheme.onSurfaceVariant,
          icon: Icons.category_rounded,
          shape: MaterialShapes.gem,
        );
    }
  }

  static PriorityVisual priorityOf(int priority, ColorScheme scheme) {
    switch (priority) {
      case 3:
        return PriorityVisual(
          label: 'Tinggi',
          accent: scheme.error,
          container: scheme.errorContainer,
          onContainer: scheme.onErrorContainer,
          icon: Icons.keyboard_double_arrow_up_rounded,
        );
      case 1:
        return PriorityVisual(
          label: 'Rendah',
          accent: scheme.tertiary,
          container: scheme.tertiaryContainer,
          onContainer: scheme.onTertiaryContainer,
          icon: Icons.keyboard_arrow_down_rounded,
        );
      case 2:
      default:
        return PriorityVisual(
          label: 'Sedang',
          accent: scheme.secondary,
          container: scheme.secondaryContainer,
          onContainer: scheme.onSecondaryContainer,
          icon: Icons.drag_handle_rounded,
        );
    }
  }
}
