import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';

/// Flutter [ThemeExtension] carrying all active retro launcher tokens.
final class RetroThemeExtension extends ThemeExtension<RetroThemeExtension> {
  const RetroThemeExtension({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.surface,
    required this.primaryText,
    required this.secondaryText,
    required this.iconGlyph,
    required this.neonGlow,
    required this.borderGlow,
    required this.horizonLine,
    required this.gridLine,
    required this.sunsetColors,
    required this.tileAccents,
    required this.displayFont,
    required this.bodyFont,
    required this.tileRadius,
    required this.dockRadius,
    required this.searchBarRadius,
    required this.batteryRadius,
    required this.borderWidth,
    required this.glowBlurRadius,
    required this.showSunset,
    required this.showGrid,
    required this.gridOpacity,
    required this.iconStyle,
  });

  factory RetroThemeExtension.fromLauncherTheme(LauncherThemeData theme) {
    return RetroThemeExtension(
      backgroundTop: theme.backgroundTop,
      backgroundBottom: theme.backgroundBottom,
      surface: theme.surface,
      primaryText: theme.primaryText,
      secondaryText: theme.secondaryText,
      iconGlyph: theme.iconGlyph,
      neonGlow: theme.neonGlow,
      borderGlow: theme.borderGlow,
      horizonLine: theme.horizonLine,
      gridLine: theme.gridLine,
      sunsetColors: theme.sunsetColors,
      tileAccents: theme.tileAccents,
      displayFont: theme.displayFont,
      bodyFont: theme.bodyFont,
      tileRadius: theme.tileRadius,
      dockRadius: theme.dockRadius,
      searchBarRadius: theme.searchBarRadius,
      batteryRadius: theme.batteryRadius,
      borderWidth: theme.borderWidth,
      glowBlurRadius: theme.glowBlurRadius,
      showSunset: theme.showSunset,
      showGrid: theme.showGrid,
      gridOpacity: theme.gridOpacity,
      iconStyle: theme.iconStyle,
    );
  }

  /// Convenience accessor with safe Synthwave fallback.
  static RetroThemeExtension of(BuildContext context) {
    return Theme.of(context).extension<RetroThemeExtension>() ??
        RetroThemeExtension.fromLauncherTheme(
          LauncherThemeData.defaultSynthwave,
        );
  }

  final Color backgroundTop;
  final Color backgroundBottom;
  final Color surface;
  final Color primaryText;
  final Color secondaryText;
  final Color iconGlyph;
  final Color neonGlow;
  final Color borderGlow;
  final Color horizonLine;
  final Color gridLine;
  final List<Color> sunsetColors;
  final List<Color> tileAccents;
  final String displayFont;
  final String bodyFont;
  final double tileRadius;
  final double dockRadius;
  final double searchBarRadius;
  final double batteryRadius;
  final double borderWidth;
  final double glowBlurRadius;
  final bool showSunset;
  final bool showGrid;
  final double gridOpacity;
  final String iconStyle;

  Color tileAccentAt(int index) {
    if (tileAccents.isEmpty) return neonGlow;
    return tileAccents[index.abs() % tileAccents.length];
  }

  @override
  RetroThemeExtension copyWith({
    Color? backgroundTop,
    Color? backgroundBottom,
    Color? surface,
    Color? primaryText,
    Color? secondaryText,
    Color? iconGlyph,
    Color? neonGlow,
    Color? borderGlow,
    Color? horizonLine,
    Color? gridLine,
    List<Color>? sunsetColors,
    List<Color>? tileAccents,
    String? displayFont,
    String? bodyFont,
    double? tileRadius,
    double? dockRadius,
    double? searchBarRadius,
    double? batteryRadius,
    double? borderWidth,
    double? glowBlurRadius,
    bool? showSunset,
    bool? showGrid,
    double? gridOpacity,
    String? iconStyle,
  }) {
    return RetroThemeExtension(
      backgroundTop: backgroundTop ?? this.backgroundTop,
      backgroundBottom: backgroundBottom ?? this.backgroundBottom,
      surface: surface ?? this.surface,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      iconGlyph: iconGlyph ?? this.iconGlyph,
      neonGlow: neonGlow ?? this.neonGlow,
      borderGlow: borderGlow ?? this.borderGlow,
      horizonLine: horizonLine ?? this.horizonLine,
      gridLine: gridLine ?? this.gridLine,
      sunsetColors: sunsetColors ?? this.sunsetColors,
      tileAccents: tileAccents ?? this.tileAccents,
      displayFont: displayFont ?? this.displayFont,
      bodyFont: bodyFont ?? this.bodyFont,
      tileRadius: tileRadius ?? this.tileRadius,
      dockRadius: dockRadius ?? this.dockRadius,
      searchBarRadius: searchBarRadius ?? this.searchBarRadius,
      batteryRadius: batteryRadius ?? this.batteryRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
      showSunset: showSunset ?? this.showSunset,
      showGrid: showGrid ?? this.showGrid,
      gridOpacity: gridOpacity ?? this.gridOpacity,
      iconStyle: iconStyle ?? this.iconStyle,
    );
  }

  @override
  RetroThemeExtension lerp(
    covariant ThemeExtension<RetroThemeExtension>? other,
    double t,
  ) {
    if (other is! RetroThemeExtension) return this;
    return RetroThemeExtension(
      backgroundTop:
          Color.lerp(backgroundTop, other.backgroundTop, t) ?? backgroundTop,
      backgroundBottom:
          Color.lerp(backgroundBottom, other.backgroundBottom, t) ??
              backgroundBottom,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      primaryText: Color.lerp(primaryText, other.primaryText, t) ?? primaryText,
      secondaryText:
          Color.lerp(secondaryText, other.secondaryText, t) ?? secondaryText,
      iconGlyph: Color.lerp(iconGlyph, other.iconGlyph, t) ?? iconGlyph,
      neonGlow: Color.lerp(neonGlow, other.neonGlow, t) ?? neonGlow,
      borderGlow: Color.lerp(borderGlow, other.borderGlow, t) ?? borderGlow,
      horizonLine: Color.lerp(horizonLine, other.horizonLine, t) ?? horizonLine,
      gridLine: Color.lerp(gridLine, other.gridLine, t) ?? gridLine,
      sunsetColors: t < 0.5 ? sunsetColors : other.sunsetColors,
      tileAccents: t < 0.5 ? tileAccents : other.tileAccents,
      displayFont: t < 0.5 ? displayFont : other.displayFont,
      bodyFont: t < 0.5 ? bodyFont : other.bodyFont,
      tileRadius: lerpDouble(tileRadius, other.tileRadius, t) ?? tileRadius,
      dockRadius: lerpDouble(dockRadius, other.dockRadius, t) ?? dockRadius,
      searchBarRadius:
          lerpDouble(searchBarRadius, other.searchBarRadius, t) ??
              searchBarRadius,
      batteryRadius:
          lerpDouble(batteryRadius, other.batteryRadius, t) ?? batteryRadius,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      glowBlurRadius:
          lerpDouble(glowBlurRadius, other.glowBlurRadius, t) ?? glowBlurRadius,
      showSunset: t < 0.5 ? showSunset : other.showSunset,
      showGrid: t < 0.5 ? showGrid : other.showGrid,
      gridOpacity: lerpDouble(gridOpacity, other.gridOpacity, t) ?? gridOpacity,
      iconStyle: t < 0.5 ? iconStyle : other.iconStyle,
    );
  }
}
