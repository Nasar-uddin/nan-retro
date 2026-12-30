import 'package:flutter/services.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/features/theme/data/models/launcher_theme_model.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads built-in theme JSON from bundled assets and persists active theme ID.
final class ThemeLocalDataSource {
  const ThemeLocalDataSource({
    required this.sharedPreferences,
    AssetBundle? bundle,
  }) : _bundle = bundle;

  final SharedPreferences sharedPreferences;
  final AssetBundle? _bundle;

  static const Map<String, String> _builtInAssetPaths = <String, String>{
    ThemeKeys.idSynthwave: ThemeKeys.synthwaveThemeAsset,
  };

  Future<LauncherThemeData> loadThemeById(String themeId) async {
    final assetPath =
        _builtInAssetPaths[themeId] ?? ThemeKeys.synthwaveThemeAsset;
    try {
      final raw = await (_bundle ?? rootBundle).loadString(assetPath);
      return LauncherThemeModel.fromJsonString(raw);
    } catch (_) {
      return LauncherThemeData.defaultSynthwave;
    }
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
