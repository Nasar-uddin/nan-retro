import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/launcher/data/datasources/app_preferences_local_datasource.dart';
import 'package:nan_retro/features/launcher/data/repositories/app_preferences_repository_impl.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/app_preferences_repository.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';

/// Provides the local data source for hidden and renamed apps.
final appPreferencesLocalDataSourceProvider =
    Provider<AppPreferencesLocalDataSource>((ref) {
  return AppPreferencesLocalDataSource(ref.watch(sharedPreferencesProvider));
});

/// Provides the repository for hidden and renamed apps.
final appPreferencesRepositoryProvider =
    Provider<AppPreferencesRepository>((ref) {
  return AppPreferencesRepositoryImpl(
    ref.watch(appPreferencesLocalDataSourceProvider),
  );
});

/// Persisted set of hidden app component keys.
final hiddenAppKeysProvider =
    NotifierProvider<HiddenAppsNotifier, Set<String>>(
  HiddenAppsNotifier.new,
);

class HiddenAppsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    return ref.watch(appPreferencesRepositoryProvider).getHiddenAppKeys();
  }

  Future<void> hideApp(String appKey) async {
    final updated = Set<String>.from(state)..add(appKey);
    await ref.read(appPreferencesRepositoryProvider).saveHiddenAppKeys(updated);
    state = Set<String>.unmodifiable(updated);
  }

  Future<void> unhideApp(String appKey) async {
    final updated = Set<String>.from(state)..remove(appKey);
    await ref.read(appPreferencesRepositoryProvider).saveHiddenAppKeys(updated);
    state = Set<String>.unmodifiable(updated);
  }
}

/// Persisted map of custom display labels keyed by app component key.
final renamedAppsProvider =
    NotifierProvider<RenamedAppsNotifier, Map<String, String>>(
  RenamedAppsNotifier.new,
);

class RenamedAppsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    return ref.watch(appPreferencesRepositoryProvider).getRenamedApps();
  }

  Future<void> renameApp(String appKey, String newLabel) async {
    final trimmed = newLabel.trim();
    final updated = Map<String, String>.from(state);
    if (trimmed.isEmpty) {
      updated.remove(appKey);
    } else {
      updated[appKey] = trimmed;
    }
    await ref.read(appPreferencesRepositoryProvider).saveRenamedApps(updated);
    state = Map<String, String>.unmodifiable(updated);
  }

  Future<void> resetName(String appKey) async {
    if (!state.containsKey(appKey)) return;
    final updated = Map<String, String>.from(state)..remove(appKey);
    await ref.read(appPreferencesRepositoryProvider).saveRenamedApps(updated);
    state = Map<String, String>.unmodifiable(updated);
  }
}

/// Installed apps filtered to exclude hidden apps and with custom labels applied.
final visibleInstalledAppsProvider = Provider<List<InstalledApp>>((ref) {
  final apps = ref.watch(installedAppsProvider).value ?? const <InstalledApp>[];
  final hiddenKeys = ref.watch(hiddenAppKeysProvider);
  final renamed = ref.watch(renamedAppsProvider);

  if (apps.isEmpty) return const <InstalledApp>[];

  final result = <InstalledApp>[];
  for (final app in apps) {
    if (hiddenKeys.contains(app.componentKey)) continue;
    final customLabel = renamed[app.componentKey];
    result.add(customLabel != null ? app.copyWith(label: customLabel) : app);
  }
  return result;
});
