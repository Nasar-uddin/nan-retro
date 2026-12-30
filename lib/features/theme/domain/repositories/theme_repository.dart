import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';

/// Contract for loading and persisting launcher themes offline.
abstract interface class ThemeRepository {
  /// Loads the theme matching [themeId], falling back to Synthwave on error.
  Future<LauncherThemeData> loadThemeById(String themeId);

  /// Loads all built-in launcher themes in display order.
  Future<List<LauncherThemeData>> loadAllBuiltInThemes();

  /// Returns the persisted active theme ID, or the default Synthwave ID.
  String getActiveThemeId();

  /// Persists [themeId] as the active theme.
  Future<void> setActiveThemeId(String themeId);

  /// Returns all user-saved custom themes.
  List<LauncherThemeData> getCustomThemes();

  /// Saves or updates a user-created custom theme offline.
  Future<void> saveCustomTheme(LauncherThemeData theme);

  /// Deletes a saved custom theme by [themeId].
  Future<void> deleteCustomTheme(String themeId);
}
