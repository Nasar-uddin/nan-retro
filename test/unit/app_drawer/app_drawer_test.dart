import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/features/app_drawer/data/datasources/app_drawer_local_datasource.dart';
import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';
import 'package:nan_retro/features/app_drawer/domain/usecases/filter_apps.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DrawerViewMode', () {
    test('fromStorage parses valid values and falls back to grid', () {
      expect(DrawerViewMode.fromStorage('grid'), DrawerViewMode.grid);
      expect(DrawerViewMode.fromStorage('list'), DrawerViewMode.list);
      expect(DrawerViewMode.fromStorage('unknown'), DrawerViewMode.grid);
      expect(DrawerViewMode.fromStorage(null), DrawerViewMode.grid);
    });
  });

  group('AppDrawerLocalDataSource', () {
    test('returns defaults when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final source = AppDrawerLocalDataSource(prefs);

      expect(source.loadViewMode(), DrawerViewMode.grid);
      expect(source.loadDrawerColumns(), AppConstants.defaultDrawerColumns);
    });

    test('persists and reloads selected view mode', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final source = AppDrawerLocalDataSource(prefs);

      await source.saveViewMode(DrawerViewMode.list);
      expect(prefs.getString(StorageKeys.drawerViewMode), 'list');
      expect(source.loadViewMode(), DrawerViewMode.list);

      await source.saveViewMode(DrawerViewMode.grid);
      expect(source.loadViewMode(), DrawerViewMode.grid);
    });

    test('falls back to default columns on invalid stored value', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.drawerColumns: 0,
      });
      final prefs = await SharedPreferences.getInstance();
      final source = AppDrawerLocalDataSource(prefs);

      expect(source.loadDrawerColumns(), AppConstants.defaultDrawerColumns);
    });
  });

  group('FilterApps', () {
    const filterApps = FilterApps();
    const apps = [
      InstalledApp(
        label: 'My Camera',
        packageName: 'com.test.mycam',
        className: 'Main',
      ),
      InstalledApp(
        label: 'Calculator',
        packageName: 'com.test.calc',
        className: 'Main',
      ),
      InstalledApp(
        label: 'Camera',
        packageName: 'com.test.cam',
        className: 'Main',
      ),
      InstalledApp(
        label: 'Browser',
        packageName: 'com.test.browser',
        className: 'Main',
      ),
    ];

    test('returns all apps when query is blank', () {
      final result = filterApps.call(
        const FilterAppsParams(apps: apps, query: '   '),
      );
      expect(result.length, apps.length);
    });

    test('ranks prefix matches before substring matches alphabetically', () {
      final result = filterApps.call(
        const FilterAppsParams(apps: apps, query: 'cam'),
      );
      expect(result.map((a) => a.label).toList(), ['Camera', 'My Camera']);
    });

    test('returns empty list when no app matches', () {
      final result = filterApps.call(
        const FilterAppsParams(apps: apps, query: 'zzz'),
      );
      expect(result, isEmpty);
    });
  });
}
