import 'package:flutter/material.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Builds a Flutter [ThemeData] strictly from a [LauncherThemeData] instance.
abstract final class AppThemeBuilder {
  static ThemeData build(LauncherThemeData data) {
    final extension = RetroThemeExtension.fromLauncherTheme(data);

    final baseTextTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: data.displayFont,
        color: data.primaryText,
        shadows: <Shadow>[
          Shadow(
            color: data.neonGlow,
            blurRadius: data.glowBlurRadius,
          ),
        ],
      ),
      headlineMedium: TextStyle(
        fontFamily: data.displayFont,
        color: data.primaryText,
        shadows: <Shadow>[
          Shadow(
            color: data.neonGlow,
            blurRadius: data.glowBlurRadius * 0.75,
          ),
        ],
      ),
      titleMedium: TextStyle(
        fontFamily: data.bodyFont,
        color: data.primaryText,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(
        fontFamily: data.bodyFont,
        color: data.primaryText,
      ),
      bodyMedium: TextStyle(
        fontFamily: data.bodyFont,
        color: data.secondaryText,
      ),
      labelMedium: TextStyle(
        fontFamily: data.bodyFont,
        color: data.primaryText,
        fontSize: 12,
      ),
      labelSmall: TextStyle(
        fontFamily: data.bodyFont,
        color: data.secondaryText,
        fontSize: 11,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: data.bodyFont,
      scaffoldBackgroundColor: data.backgroundTop,
      colorScheme: ColorScheme.dark(
        primary: data.neonGlow,
        secondary: data.borderGlow,
        surface: data.surface,
        onPrimary: data.iconGlyph,
        onSecondary: data.primaryText,
        onSurface: data.primaryText,
      ),
      textTheme: baseTextTheme,
      extensions: <ThemeExtension<dynamic>>[extension],
    );
  }
}
