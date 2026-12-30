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
    final favoritesColumns = _clampPositive(
      _prefs.getInt(StorageKeys.favoritesColumns),
      AppConstants.defaultFavoritesColumns,
    );
    final favoritesRows = _clampPositive(
      _prefs.getInt(StorageKeys.favoritesRows),
      AppConstants.defaultFavoritesRows,
    );
    final dockSlots = _clampPositive(
      _prefs.getInt(StorageKeys.dockSlots),
      AppConstants.defaultDockSlots,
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

  int _clampPositive(int? value, int fallback) {
    if (value == null || value <= 0) return fallback;
    return value;
  }
}
