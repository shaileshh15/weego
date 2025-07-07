import 'package:flutter/material.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  AppColorsExtension({
    required this.backgroundGradient,
  });

  final LinearGradient backgroundGradient;

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    LinearGradient? backgroundGradient,
  }) {
    return AppColorsExtension(
        backgroundGradient: backgroundGradient ?? this.backgroundGradient,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }

    return AppColorsExtension(
      backgroundGradient: LinearGradient.lerp(
          backgroundGradient, other.backgroundGradient, t)!,
    );
  }
}
