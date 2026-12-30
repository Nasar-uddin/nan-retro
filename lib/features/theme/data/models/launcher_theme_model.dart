import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';

/// JSON serializer/deserializer for [LauncherThemeData] with safe defaults.
final class LauncherThemeModel {
  const LauncherThemeModel(this.data);

  final LauncherThemeData data;

  /// Parses a theme JSON string, falling back to Synthwave on corruption.
  static LauncherThemeData fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return LauncherThemeData.defaultSynthwave;
      }
      return fromJsonMap(decoded);
    } catch (_) {
      return LauncherThemeData.defaultSynthwave;
    }
  }

  /// Parses a theme JSON map, falling back field-by-field to Synthwave defaults.
  static LauncherThemeData fromJsonMap(Map<String, Object?> map) {
    const fallback = LauncherThemeData.defaultSynthwave;
    final colors = _asMap(map[ThemeKeys.colors]);
    final typography = _asMap(map[ThemeKeys.typography]);
    final shapes = _asMap(map[ThemeKeys.shapes]);
    final effects = _asMap(map[ThemeKeys.effects]);

    return LauncherThemeData(
      id: _asString(map[ThemeKeys.id], fallback.id),
      name: _asString(map[ThemeKeys.name], fallback.name),
      backgroundTop:
          _parseColor(colors[ThemeKeys.backgroundTop], fallback.backgroundTop),
      backgroundBottom: _parseColor(
        colors[ThemeKeys.backgroundBottom],
        fallback.backgroundBottom,
      ),
      surface: _parseColor(colors[ThemeKeys.surface], fallback.surface),
      primaryText:
          _parseColor(colors[ThemeKeys.primaryText], fallback.primaryText),
      secondaryText:
          _parseColor(colors[ThemeKeys.secondaryText], fallback.secondaryText),
      iconGlyph: _parseColor(colors[ThemeKeys.iconGlyph], fallback.iconGlyph),
      neonGlow: _parseColor(colors[ThemeKeys.neonGlow], fallback.neonGlow),
      borderGlow:
          _parseColor(colors[ThemeKeys.borderGlow], fallback.borderGlow),
      horizonLine:
          _parseColor(colors[ThemeKeys.horizonLine], fallback.horizonLine),
      gridLine: _parseColor(colors[ThemeKeys.gridLine], fallback.gridLine),
      sunsetColors:
          _parseColorList(colors[ThemeKeys.sunsetColors], fallback.sunsetColors),
      tileAccents:
          _parseColorList(colors[ThemeKeys.tileAccents], fallback.tileAccents),
      displayFont:
          _asString(typography[ThemeKeys.displayFont], fallback.displayFont),
      bodyFont: _asString(typography[ThemeKeys.bodyFont], fallback.bodyFont),
      tileRadius: _asDouble(shapes[ThemeKeys.tileRadius], fallback.tileRadius),
      dockRadius: _asDouble(shapes[ThemeKeys.dockRadius], fallback.dockRadius),
      searchBarRadius: _asDouble(
        shapes[ThemeKeys.searchBarRadius],
        fallback.searchBarRadius,
      ),
      batteryRadius:
          _asDouble(shapes[ThemeKeys.batteryRadius], fallback.batteryRadius),
      borderWidth:
          _asDouble(shapes[ThemeKeys.borderWidth], fallback.borderWidth),
      glowBlurRadius: _asDouble(
        effects[ThemeKeys.glowBlurRadius],
        fallback.glowBlurRadius,
      ),
      showSunset: _asBool(effects[ThemeKeys.showSunset], fallback.showSunset),
      showGrid: _asBool(effects[ThemeKeys.showGrid], fallback.showGrid),
      gridOpacity:
          _asDouble(effects[ThemeKeys.gridOpacity], fallback.gridOpacity),
      iconStyle: _asString(effects[ThemeKeys.iconStyle], fallback.iconStyle),
    );
  }

  /// Serializes this theme to a JSON-compatible map.
  Map<String, Object?> toJsonMap() {
    return <String, Object?>{
      ThemeKeys.id: data.id,
      ThemeKeys.name: data.name,
      ThemeKeys.colors: <String, Object?>{
        ThemeKeys.backgroundTop: _colorToHex(data.backgroundTop),
        ThemeKeys.backgroundBottom: _colorToHex(data.backgroundBottom),
        ThemeKeys.surface: _colorToHex(data.surface),
        ThemeKeys.primaryText: _colorToHex(data.primaryText),
        ThemeKeys.secondaryText: _colorToHex(data.secondaryText),
        ThemeKeys.iconGlyph: _colorToHex(data.iconGlyph),
        ThemeKeys.neonGlow: _colorToHex(data.neonGlow),
        ThemeKeys.borderGlow: _colorToHex(data.borderGlow),
        ThemeKeys.horizonLine: _colorToHex(data.horizonLine),
        ThemeKeys.gridLine: _colorToHex(data.gridLine),
        ThemeKeys.sunsetColors:
            data.sunsetColors.map(_colorToHex).toList(growable: false),
        ThemeKeys.tileAccents:
            data.tileAccents.map(_colorToHex).toList(growable: false),
      },
      ThemeKeys.typography: <String, Object?>{
        ThemeKeys.displayFont: data.displayFont,
        ThemeKeys.bodyFont: data.bodyFont,
      },
      ThemeKeys.shapes: <String, Object?>{
        ThemeKeys.tileRadius: data.tileRadius,
        ThemeKeys.dockRadius: data.dockRadius,
        ThemeKeys.searchBarRadius: data.searchBarRadius,
        ThemeKeys.batteryRadius: data.batteryRadius,
        ThemeKeys.borderWidth: data.borderWidth,
      },
      ThemeKeys.effects: <String, Object?>{
        ThemeKeys.glowBlurRadius: data.glowBlurRadius,
        ThemeKeys.showSunset: data.showSunset,
        ThemeKeys.showGrid: data.showGrid,
        ThemeKeys.gridOpacity: data.gridOpacity,
        ThemeKeys.iconStyle: data.iconStyle,
      },
    };
  }

  String toJsonString() => jsonEncode(toJsonMap());

  static Map<String, Object?> _asMap(Object? value) {
    if (value is Map<String, Object?>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, Object?>{};
  }

  static String _asString(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static double _asDouble(Object? value, double fallback) {
    if (value is num && value.isFinite) return value.toDouble();
    return fallback;
  }

  static bool _asBool(Object? value, bool fallback) {
    if (value is bool) return value;
    return fallback;
  }

  static Color _parseColor(Object? value, Color fallback) {
    if (value is! String) return fallback;
    var hex = value.trim().replaceFirst('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    if (hex.length != 8) return fallback;
    final parsed = int.tryParse(hex, radix: 16);
    return parsed != null ? Color(parsed) : fallback;
  }

  static List<Color> _parseColorList(Object? value, List<Color> fallback) {
    if (value is! List || value.isEmpty) return fallback;
    final parsed = <Color>[];
    for (final entry in value) {
      final color = _parseColor(entry, const Color(0x00000000));
      if (color.toARGB32() != 0x00000000) {
        parsed.add(color);
      }
    }
    return parsed.isEmpty ? fallback : List<Color>.unmodifiable(parsed);
  }

  static String _colorToHex(Color color) {
    final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#$argb';
  }
}
