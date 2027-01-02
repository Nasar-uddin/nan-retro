import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/app_drawer/data/datasources/app_drawer_local_datasource.dart';
import 'package:nan_retro/features/app_drawer/presentation/providers/app_drawer_providers.dart';
import 'package:nan_retro/features/home/data/datasources/home_local_datasource.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/presentation/providers/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LauncherGestureAction', () {
    test('fromStorage parses known values and falls back on unknown', () {
      expect(
        LauncherGestureAction.fromStorage(AppConstants.gestureOpenAppDrawer),
        LauncherGestureAction.openAppDrawer,
      );
      expect(
        LauncherGestureAction.fromStorage(AppConstants.gestureOpenSettings),
        LauncherGestureAction.openSettings,
      );
      expect(
        LauncherGestureAction.fromStorage(AppConstants.gestureOpenThemeGallery),
        LauncherGestureAction.openThemeGallery,
      );
      expect(
        LauncherGestureAction.fromStorage(
          'corrupted_value',
          fallback: LauncherGestureAction.openAppDrawer,
        ),
        LauncherGestureAction.openAppDrawer,
      );
      expect(
        LauncherGestureAction.fromStorage(null),
        LauncherGestureAction.none,
      );
    });
  });

  group('SettingsLocalDataSource', () {
    test('returns defaults when empty or corrupted', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.swipeUpAction: 'invalid',
        StorageKeys.swipeDownAction: 'unknown',
      });
      final prefs = await SharedPreferences.getInstance();
      final ds = SettingsLocalDataSource(prefs);

      expect(ds.loadGestureSettings(), GestureSettings.defaults);
    });

    test('persists and restores gesture actions', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ds = SettingsLocalDataSource(prefs);

      await ds.saveSwipeUpAction(LauncherGestureAction.openSettings);
      await ds.saveSwipeDownAction(LauncherGestureAction.openThemeGallery);
      await ds.saveDoubleTapAction(LauncherGestureAction.openAppDrawer);

      final loaded = ds.loadGestureSettings();
      expect(loaded.swipeUp, LauncherGestureAction.openSettings);
      expect(loaded.swipeDown, LauncherGestureAction.openThemeGallery);
      expect(loaded.doubleTap, LauncherGestureAction.openAppDrawer);
    });
  });

  group('Layout persistence bounds', () {
    test('HomeLocalDataSource clamps loaded and saved layout counts', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.favoritesColumns: 99,
        StorageKeys.favoritesRows: 0,
        StorageKeys.dockSlots: 1,
      });
      final prefs = await SharedPreferences.getInstance();
      final ds = HomeLocalDataSource(prefs);

      final loaded = ds.loadLayout();
      expect(loaded.favoritesColumns, AppConstants.maxFavoritesColumns);
      expect(loaded.favoritesRows, AppConstants.defaultFavoritesRows);
      expect(loaded.dockSlots, AppConstants.minDockSlots);

      await ds.saveFavoritesColumns(1);
      await ds.saveFavoritesRows(10);
      await ds.saveDockSlots(12);

      final updated = ds.loadLayout();
      expect(updated.favoritesColumns, AppConstants.minFavoritesColumns);
      expect(updated.favoritesRows, AppConstants.maxFavoritesRows);
      expect(updated.dockSlots, AppConstants.maxDockSlots);
    });

    test('AppDrawerLocalDataSource clamps loaded and saved columns', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.drawerColumns: 100,
      });
      final prefs = await SharedPreferences.getInstance();
      final ds = AppDrawerLocalDataSource(prefs);

      expect(ds.loadDrawerColumns(), AppConstants.maxDrawerColumns);

      await ds.saveDrawerColumns(1);
      expect(ds.loadDrawerColumns(), AppConstants.minDrawerColumns);
    });
  });

  group('Settings & Layout providers', () {
    test('notifiers update state and persist to SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container
          .read(gestureSettingsProvider.notifier)
          .setSwipeDown(LauncherGestureAction.openSettings);
      await container
          .read(gestureSettingsProvider.notifier)
          .setDoubleTap(LauncherGestureAction.openThemeGallery);
      await container.read(homeLayoutProvider.notifier).setFavoritesColumns(5);
      await container.read(homeLayoutProvider.notifier).setFavoritesRows(3);
      await container.read(homeLayoutProvider.notifier).setDockSlots(5);
      await container.read(drawerColumnsProvider.notifier).setColumns(5);

      expect(
        container.read(gestureSettingsProvider).swipeDown,
        LauncherGestureAction.openSettings,
      );
      expect(
        container.read(gestureSettingsProvider).doubleTap,
        LauncherGestureAction.openThemeGallery,
      );
      expect(container.read(homeLayoutProvider).favoritesColumns, 5);
      expect(container.read(homeLayoutProvider).favoritesRows, 3);
      expect(container.read(homeLayoutProvider).dockSlots, 5);
      expect(container.read(drawerColumnsProvider), 5);

      expect(
        prefs.getString(StorageKeys.swipeDownAction),
        AppConstants.gestureOpenSettings,
      );
      expect(
        prefs.getString(StorageKeys.doubleTapAction),
        AppConstants.gestureOpenThemeGallery,
      );
      expect(prefs.getInt(StorageKeys.favoritesColumns), 5);
      expect(prefs.getInt(StorageKeys.favoritesRows), 3);
      expect(prefs.getInt(StorageKeys.dockSlots), 5);
      expect(prefs.getInt(StorageKeys.drawerColumns), 5);
    });
  });
}
