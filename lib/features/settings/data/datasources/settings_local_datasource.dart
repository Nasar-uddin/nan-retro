import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local [SharedPreferences] data source for launcher gesture settings.
class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  GestureSettings loadGestureSettings() {
    return GestureSettings(
      swipeUp: LauncherGestureAction.fromStorage(
        _prefs.getString(StorageKeys.swipeUpAction),
        fallback: GestureSettings.defaults.swipeUp,
      ),
      swipeDown: LauncherGestureAction.fromStorage(
        _prefs.getString(StorageKeys.swipeDownAction),
        fallback: GestureSettings.defaults.swipeDown,
      ),
      doubleTap: LauncherGestureAction.fromStorage(
        _prefs.getString(StorageKeys.doubleTapAction),
        fallback: GestureSettings.defaults.doubleTap,
      ),
    );
  }

  Future<void> saveSwipeUpAction(LauncherGestureAction action) async {
    await _prefs.setString(StorageKeys.swipeUpAction, action.storageValue);
  }

  Future<void> saveSwipeDownAction(LauncherGestureAction action) async {
    await _prefs.setString(StorageKeys.swipeDownAction, action.storageValue);
  }

  Future<void> saveDoubleTapAction(LauncherGestureAction action) async {
    await _prefs.setString(StorageKeys.doubleTapAction, action.storageValue);
  }
}
