import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local [SharedPreferences] data source for App Drawer settings.
class AppDrawerLocalDataSource {
  const AppDrawerLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  DrawerViewMode loadViewMode() {
    return DrawerViewMode.fromStorage(
      _prefs.getString(StorageKeys.drawerViewMode),
    );
  }

  Future<void> saveViewMode(DrawerViewMode mode) async {
    await _prefs.setString(StorageKeys.drawerViewMode, mode.storageValue);
  }

  int loadDrawerColumns() {
    final value = _prefs.getInt(StorageKeys.drawerColumns);
    if (value == null || value <= 0) return AppConstants.defaultDrawerColumns;
    return value.clamp(
      AppConstants.minDrawerColumns,
      AppConstants.maxDrawerColumns,
    );
  }

  Future<void> saveDrawerColumns(int columns) async {
    await _prefs.setInt(
      StorageKeys.drawerColumns,
      columns.clamp(
        AppConstants.minDrawerColumns,
        AppConstants.maxDrawerColumns,
      ),
    );
  }
}
