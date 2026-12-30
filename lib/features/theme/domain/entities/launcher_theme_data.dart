import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';

/// Immutable domain representation of a retro launcher theme.
final class LauncherThemeData {
  const LauncherThemeData({
    required this.id,
    required this.name,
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

  /// Built-in Synthwave fallback used when stored/asset JSON is missing or invalid.
  static const LauncherThemeData defaultSynthwave = LauncherThemeData(
    id: ThemeKeys.idSynthwave,
    name: 'Synthwave',
    backgroundTop: Color(0xFF170926),
    backgroundBottom: Color(0xFF250E44),
    surface: Color(0xD91B0A2E),
    primaryText: Color(0xFFFFF5FF),
    secondaryText: Color(0xFFE2D4F0),
    iconGlyph: Color(0xFF1B0A2A),
    neonGlow: Color(0xFFE879F9),
    borderGlow: Color(0xFFD946EF),
    horizonLine: Color(0xFFE879F9),
    gridLine: Color(0xFFC026D3),
    sunsetColors: <Color>[
      Color(0xFFFFE066),
      Color(0xFFFFB347),
      Color(0xFFFF8A4C),
      Color(0xFFFF6188),
      Color(0xFFFF4FA3),
      Color(0xFFEC409A),
    ],
    tileAccents: <Color>[
      Color(0xFFFF63B8),
      Color(0xFFFFB84D),
      Color(0xFF5AE4EA),
      Color(0xFFB18CFF),
    ],
    displayFont: ThemeKeys.fontDisplayMonoton,
    bodyFont: ThemeKeys.fontBodySpaceMono,
    tileRadius: 16,
    dockRadius: 28,
    searchBarRadius: 999,
    batteryRadius: 999,
    borderWidth: 1.5,
    glowBlurRadius: 14,
    showSunset: true,
    showGrid: true,
    gridOpacity: 0.72,
    iconStyle: 'monochrome',
  );

  final String id;
  final String name;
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

  /// Returns the accent color cycling smoothly across [index].
  Color tileAccentAt(int index) {
    if (tileAccents.isEmpty) return neonGlow;
    return tileAccents[index.abs() % tileAccents.length];
  }

  /// Returns a copy of this theme with the provided fields replaced.
  LauncherThemeData copyWith({
    String? id,
    String? name,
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
    return LauncherThemeData(
      id: id ?? this.id,
      name: name ?? this.name,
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
}
