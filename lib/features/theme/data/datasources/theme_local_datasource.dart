import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/features/theme/data/models/launcher_theme_model.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads built-in theme JSON from bundled assets and persists active/custom themes.
final class ThemeLocalDataSource {
  const ThemeLocalDataSource({
    required this.sharedPreferences,
    AssetBundle? bundle,
  }) : _bundle = bundle;

  final SharedPreferences sharedPreferences;
  final AssetBundle? _bundle;

  Future<LauncherThemeData> loadThemeById(String themeId) async {
    final customThemes = getCustomThemes();
    for (final custom in customThemes) {
      if (custom.id == themeId) return custom;
    }

    final assetPath =
        ThemeKeys.builtInThemeAssets[themeId] ?? ThemeKeys.synthwaveThemeAsset;
    try {
      final raw = await (_bundle ?? rootBundle).loadString(assetPath);
      return LauncherThemeModel.fromJsonString(raw);
    } catch (_) {
      return LauncherThemeData.defaultSynthwave;
    }
  }

  Future<List<LauncherThemeData>> loadAllBuiltInThemes() async {
    final themes = <LauncherThemeData>[];
    for (final themeId in ThemeKeys.builtInThemeAssets.keys) {
      final assetPath = ThemeKeys.builtInThemeAssets[themeId]!;
      try {
        final raw = await (_bundle ?? rootBundle).loadString(assetPath);
        themes.add(LauncherThemeModel.fromJsonString(raw));
      } catch (_) {
        themes.add(LauncherThemeData.defaultSynthwave);
      }
    }
    return themes;
  }

  List<LauncherThemeData> getCustomThemes() {
    final raw = sharedPreferences.getString(StorageKeys.customThemesJson);
    if (raw == null || raw.trim().isEmpty) return const <LauncherThemeData>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <LauncherThemeData>[];
      final themes = <LauncherThemeData>[];
      for (final entry in decoded) {
        if (entry is Map) {
          final map = entry.map((k, v) => MapEntry(k.toString(), v));
          themes.add(LauncherThemeModel.fromJsonMap(map));
        }
      }
      return themes;
    } catch (_) {
      return const <LauncherThemeData>[];
    }
  }

  Future<void> saveCustomTheme(LauncherThemeData theme) async {
    final current = List<LauncherThemeData>.from(getCustomThemes());
    final existingIndex = current.indexWhere((t) => t.id == theme.id);
    if (existingIndex >= 0) {
      current[existingIndex] = theme;
    } else {
      current.add(theme);
    }
    final encoded = jsonEncode(
      current.map((t) => LauncherThemeModel(t).toJsonMap()).toList(),
    );
    await sharedPreferences.setString(StorageKeys.customThemesJson, encoded);
  }

  Future<void> deleteCustomTheme(String themeId) async {
    final remaining = getCustomThemes()
        .where((t) => t.id != themeId)
        .map((t) => LauncherThemeModel(t).toJsonMap())
        .toList();
    await sharedPreferences.setString(
      StorageKeys.customThemesJson,
      jsonEncode(remaining),
    );
  }

  String getActiveThemeId() {
    final stored = sharedPreferences.getString(StorageKeys.activeThemeId);
    if (stored == null || stored.trim().isEmpty) {
      return AppConstants.defaultThemeId;
    }
    return stored.trim();
  }

  Future<void> setActiveThemeId(String themeId) {
    return sharedPreferences.setString(StorageKeys.activeThemeId, themeId);
  }
}
