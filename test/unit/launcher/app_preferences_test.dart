import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/launcher/data/datasources/app_preferences_local_datasource.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/app_preferences_providers.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const appA = InstalledApp(
    packageName: 'com.example.a',
    className: 'MainA',
    label: 'Alpha',
  );
  const appB = InstalledApp(
    packageName: 'com.example.b',
    className: 'MainB',
    label: 'Beta',
  );

  group('AppPreferencesLocalDataSource', () {
    test('returns empty defaults when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ds = AppPreferencesLocalDataSource(prefs);

      expect(ds.loadHiddenAppKeys(), isEmpty);
      expect(ds.loadRenamedApps(), isEmpty);
    });

    test('persists hidden keys and renamed apps', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ds = AppPreferencesLocalDataSource(prefs);

      await ds.saveHiddenAppKeys({appA.componentKey});
      await ds.saveRenamedApps({appB.componentKey: 'Better Beta'});

      expect(ds.loadHiddenAppKeys(), {appA.componentKey});
      expect(ds.loadRenamedApps(), {appB.componentKey: 'Better Beta'});
    });

    test('falls back to empty map when renamed JSON is corrupted', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.renamedAppsMap: '{not valid json',
      });
      final prefs = await SharedPreferences.getInstance();
      final ds = AppPreferencesLocalDataSource(prefs);

      expect(ds.loadRenamedApps(), isEmpty);
    });
  });

  group('visibleInstalledAppsProvider & HomeLayoutNotifier', () {
    test('hides apps and applies custom labels', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          installedAppsProvider.overrideWith(
            () => _FakeInstalledAppsNotifier(const [appA, appB]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(installedAppsProvider.future);
      expect(container.read(visibleInstalledAppsProvider), [appA, appB]);

      await container
          .read(renamedAppsProvider.notifier)
          .renameApp(appB.componentKey, 'Bravo');
      expect(
        container.read(visibleInstalledAppsProvider).map((a) => a.label),
        ['Alpha', 'Bravo'],
      );

      await container
          .read(hiddenAppKeysProvider.notifier)
          .hideApp(appA.componentKey);
      expect(
        container.read(visibleInstalledAppsProvider).map((a) => a.label),
        ['Bravo'],
      );
    });

    test('pinFavorite, unpinFavorite, and removeAppKey update layout', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(homeLayoutProvider.notifier);
      final pinned = await notifier.pinFavorite(
        appA.componentKey,
        fallbackKeys: const [],
      );
      expect(pinned, isTrue);
      expect(
        container.read(homeLayoutProvider).favoriteKeys,
        [appA.componentKey],
      );

      await notifier.unpinFavorite(
        appA.componentKey,
        fallbackKeys: const [],
      );
      expect(container.read(homeLayoutProvider).favoriteKeys, isEmpty);

      await notifier.setFavorites([appA.componentKey, appB.componentKey]);
      await notifier.setDockApps([appB.componentKey]);
      await notifier.removeAppKey(appB.componentKey);

      expect(
        container.read(homeLayoutProvider).favoriteKeys,
        [appA.componentKey],
      );
      expect(container.read(homeLayoutProvider).dockKeys, isEmpty);
    });
  });
}

final class _FakeInstalledAppsNotifier extends InstalledAppsNotifier {
  _FakeInstalledAppsNotifier(this._apps);
  final List<InstalledApp> _apps;

  @override
  Future<List<InstalledApp>> build() async => _apps;
}
