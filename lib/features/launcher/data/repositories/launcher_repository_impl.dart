import 'dart:typed_data';

import 'package:nan_retro/features/launcher/data/datasources/launcher_platform_datasource.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Concrete [LauncherRepository] backed by [LauncherPlatformDataSource].
final class LauncherRepositoryImpl implements LauncherRepository {
  const LauncherRepositoryImpl(this._dataSource);

  final LauncherPlatformDataSource _dataSource;

  @override
  Future<List<InstalledApp>> getInstalledApps() async {
    final models = await _dataSource.listInstalledApps();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  }) {
    return _dataSource.getAppIcon(
      packageName: packageName,
      className: className,
    );
  }

  @override
  Future<bool> launchApp({
    required String packageName,
    String? className,
  }) {
    return _dataSource.launchApp(
      packageName: packageName,
      className: className,
    );
  }

  @override
  Future<void> openAppInfo(String packageName) {
    return _dataSource.openAppInfo(packageName);
  }

  @override
  Future<void> uninstallApp(String packageName) {
    return _dataSource.uninstallApp(packageName);
  }

  @override
  Future<bool> isDefaultLauncher() {
    return _dataSource.isDefaultLauncher();
  }

  @override
  Future<void> requestDefaultLauncher() {
    return _dataSource.requestDefaultLauncher();
  }

  @override
  Future<int> getBatteryLevel() {
    return _dataSource.getBatteryLevel();
  }

  @override
  Stream<AppChangeEvent> watchAppChanges() {
    return _dataSource.watchAppChanges().map((model) => model.toEntity());
  }
}
