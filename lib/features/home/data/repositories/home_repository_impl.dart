import 'package:nan_retro/features/home/data/datasources/home_local_datasource.dart';
import 'package:nan_retro/features/home/domain/entities/home_layout.dart';
import 'package:nan_retro/features/home/domain/repositories/home_repository.dart';

/// Implementation of [HomeRepository] backed by [HomeLocalDataSource].
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(this._localDataSource);

  final HomeLocalDataSource _localDataSource;

  @override
  HomeLayout getLayout() => _localDataSource.loadLayout();

  @override
  Future<void> saveFavorites(List<String> appKeys) {
    return _localDataSource.saveFavorites(appKeys);
  }

  @override
  Future<void> saveDockApps(List<String> appKeys) {
    return _localDataSource.saveDockApps(appKeys);
  }

  @override
  Future<void> saveFavoritesColumns(int columns) {
    return _localDataSource.saveFavoritesColumns(columns);
  }

  @override
  Future<void> saveFavoritesRows(int rows) {
    return _localDataSource.saveFavoritesRows(rows);
  }

  @override
  Future<void> saveDockSlots(int slots) {
    return _localDataSource.saveDockSlots(slots);
  }
}
