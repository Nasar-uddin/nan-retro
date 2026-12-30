import 'package:nan_retro/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/repositories/theme_repository.dart';

/// Concrete [ThemeRepository] backed by [ThemeLocalDataSource].
final class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._dataSource);

  final ThemeLocalDataSource _dataSource;

  @override
  Future<LauncherThemeData> loadThemeById(String themeId) {
    return _dataSource.loadThemeById(themeId);
  }

  @override
  Future<List<LauncherThemeData>> loadAllBuiltInThemes() {
    return _dataSource.loadAllBuiltInThemes();
  }

  @override
  String getActiveThemeId() {
    return _dataSource.getActiveThemeId();
  }

  @override
  Future<void> setActiveThemeId(String themeId) {
    return _dataSource.setActiveThemeId(themeId);
  }
}
