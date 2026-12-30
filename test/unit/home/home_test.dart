import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/features/home/data/datasources/home_local_datasource.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Home formatting', () {
    test('formatRetroDate formats uppercase weekday, day, and month', () {
      final date = DateTime(2026, 12, 30, 18, 14);
      expect(formatRetroDate(date), 'WED · 30 DEC');
    });

    test('formatRetroTime pads hours and minutes to 2 digits', () {
      final morning = DateTime(2026, 1, 5, 7, 3);
      expect(formatRetroTime(morning), '07:03');
    });
  });

  group('HomeLocalDataSource', () {
    test('returns default dimensions when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final source = HomeLocalDataSource(prefs);

      final layout = source.loadLayout();
      expect(layout.favoriteKeys, isEmpty);
      expect(layout.dockKeys, isEmpty);
      expect(layout.favoritesColumns, AppConstants.defaultFavoritesColumns);
      expect(layout.favoritesRows, AppConstants.defaultFavoritesRows);
      expect(layout.dockSlots, AppConstants.defaultDockSlots);
    });

    test('persists and reloads favorites and dock apps', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.favoritesColumns: 3,
        StorageKeys.favoritesRows: 2,
        StorageKeys.dockSlots: 5,
      });
      final prefs = await SharedPreferences.getInstance();
      final source = HomeLocalDataSource(prefs);

      await source.saveFavorites(['com.a/Main', 'com.b/Main']);
      await source.saveDockApps(['com.c/Main']);

      final layout = source.loadLayout();
      expect(layout.favoriteKeys, ['com.a/Main', 'com.b/Main']);
      expect(layout.dockKeys, ['com.c/Main']);
      expect(layout.favoritesColumns, 3);
      expect(layout.maxFavorites, 6);
      expect(layout.dockSlots, 5);
    });

    test('falls back to defaults for non-positive grid values', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.favoritesColumns: 0,
        StorageKeys.favoritesRows: -1,
        StorageKeys.dockSlots: 0,
      });
      final prefs = await SharedPreferences.getInstance();
      final source = HomeLocalDataSource(prefs);

      final layout = source.loadLayout();
      expect(layout.favoritesColumns, AppConstants.defaultFavoritesColumns);
      expect(layout.favoritesRows, AppConstants.defaultFavoritesRows);
      expect(layout.dockSlots, AppConstants.defaultDockSlots);
    });
  });
}
