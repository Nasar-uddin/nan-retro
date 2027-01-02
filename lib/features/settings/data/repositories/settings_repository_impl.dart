import 'package:nan_retro/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/domain/repositories/settings_repository.dart';

/// Implementation of [SettingsRepository] backed by [SettingsLocalDataSource].
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  GestureSettings getGestureSettings() => _localDataSource.loadGestureSettings();

  @override
  Future<void> saveSwipeUpAction(LauncherGestureAction action) {
    return _localDataSource.saveSwipeUpAction(action);
  }

  @override
  Future<void> saveSwipeDownAction(LauncherGestureAction action) {
    return _localDataSource.saveSwipeDownAction(action);
  }

  @override
  Future<void> saveDoubleTapAction(LauncherGestureAction action) {
    return _localDataSource.saveDoubleTapAction(action);
  }
}
