import 'package:nan_retro/features/app_drawer/data/datasources/app_drawer_local_datasource.dart';
import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';
import 'package:nan_retro/features/app_drawer/domain/repositories/app_drawer_repository.dart';

/// Implementation of [AppDrawerRepository] backed by [AppDrawerLocalDataSource].
class AppDrawerRepositoryImpl implements AppDrawerRepository {
  const AppDrawerRepositoryImpl(this._localDataSource);

  final AppDrawerLocalDataSource _localDataSource;

  @override
  DrawerViewMode getViewMode() => _localDataSource.loadViewMode();

  @override
  Future<void> saveViewMode(DrawerViewMode mode) {
    return _localDataSource.saveViewMode(mode);
  }

  @override
  int getDrawerColumns() => _localDataSource.loadDrawerColumns();

  @override
  Future<void> saveDrawerColumns(int columns) {
    return _localDataSource.saveDrawerColumns(columns);
  }
}
