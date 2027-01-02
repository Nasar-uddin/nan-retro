import 'package:nan_retro/features/launcher/data/datasources/app_preferences_local_datasource.dart';
import 'package:nan_retro/features/launcher/domain/repositories/app_preferences_repository.dart';

/// Concrete [AppPreferencesRepository] backed by [AppPreferencesLocalDataSource].
final class AppPreferencesRepositoryImpl implements AppPreferencesRepository {
  const AppPreferencesRepositoryImpl(this._dataSource);

  final AppPreferencesLocalDataSource _dataSource;

  @override
  Set<String> getHiddenAppKeys() => _dataSource.loadHiddenAppKeys();

  @override
  Future<void> saveHiddenAppKeys(Set<String> keys) {
    return _dataSource.saveHiddenAppKeys(keys);
  }

  @override
  Map<String, String> getRenamedApps() => _dataSource.loadRenamedApps();

  @override
  Future<void> saveRenamedApps(Map<String, String> renamed) {
    return _dataSource.saveRenamedApps(renamed);
  }
}
