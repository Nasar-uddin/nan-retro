import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/features/home/domain/entities/home_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local [SharedPreferences] data source for Home screen layout.
class HomeLocalDataSource {
  const HomeLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  HomeLayout loadLayout() {
    final favoriteKeys =
        _prefs.getStringList(StorageKeys.favoritesList) ?? const <String>[];
    final dockKeys =
        _prefs.getStringList(StorageKeys.dockAppsList) ?? const <String>[];
    final favoritesColumns = _clampRange(
      _prefs.getInt(StorageKeys.favoritesColumns),
      fallback: AppConstants.defaultFavoritesColumns,
      min: AppConstants.minFavoritesColumns,
      max: AppConstants.maxFavoritesColumns,
    );
    final favoritesRows = _clampRange(
      _prefs.getInt(StorageKeys.favoritesRows),
      fallback: AppConstants.defaultFavoritesRows,
      min: AppConstants.minFavoritesRows,
      max: AppConstants.maxFavoritesRows,
    );
    final dockSlots = _clampRange(
      _prefs.getInt(StorageKeys.dockSlots),
      fallback: AppConstants.defaultDockSlots,
      min: AppConstants.minDockSlots,
      max: AppConstants.maxDockSlots,
    );

    return HomeLayout(
      favoriteKeys: List<String>.unmodifiable(favoriteKeys),
      dockKeys: List<String>.unmodifiable(dockKeys),
      favoritesColumns: favoritesColumns,
      favoritesRows: favoritesRows,
      dockSlots: dockSlots,
    );
  }

  Future<void> saveFavorites(List<String> appKeys) async {
    await _prefs.setStringList(StorageKeys.favoritesList, appKeys);
  }

  Future<void> saveDockApps(List<String> appKeys) async {
    await _prefs.setStringList(StorageKeys.dockAppsList, appKeys);
  }

  Future<void> saveFavoritesColumns(int columns) async {
    await _prefs.setInt(
      StorageKeys.favoritesColumns,
      columns.clamp(
        AppConstants.minFavoritesColumns,
        AppConstants.maxFavoritesColumns,
      ),
    );
  }

  Future<void> saveFavoritesRows(int rows) async {
    await _prefs.setInt(
      StorageKeys.favoritesRows,
      rows.clamp(
        AppConstants.minFavoritesRows,
        AppConstants.maxFavoritesRows,
      ),
    );
  }

  Future<void> saveDockSlots(int slots) async {
    await _prefs.setInt(
      StorageKeys.dockSlots,
      slots.clamp(
        AppConstants.minDockSlots,
        AppConstants.maxDockSlots,
      ),
    );
  }

  int _clampRange(
    int? value, {
    required int fallback,
    required int min,
    required int max,
  }) {
    if (value == null || value <= 0) return fallback;
    return value.clamp(min, max);
  }
}
