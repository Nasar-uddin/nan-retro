import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/app_drawer/data/datasources/app_drawer_local_datasource.dart';
import 'package:nan_retro/features/app_drawer/data/repositories/app_drawer_repository_impl.dart';
import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';
import 'package:nan_retro/features/app_drawer/domain/repositories/app_drawer_repository.dart';
import 'package:nan_retro/features/app_drawer/domain/usecases/filter_apps.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';

/// Provides the App Drawer local data source.
final appDrawerLocalDataSourceProvider = Provider<AppDrawerLocalDataSource>((ref) {
  return AppDrawerLocalDataSource(ref.watch(sharedPreferencesProvider));
});

/// Provides the App Drawer repository.
final appDrawerRepositoryProvider = Provider<AppDrawerRepository>((ref) {
  return AppDrawerRepositoryImpl(ref.watch(appDrawerLocalDataSourceProvider));
});

/// Persisted App Drawer view mode (Grid or A–Z List).
final drawerViewModeProvider =
    NotifierProvider<DrawerViewModeNotifier, DrawerViewMode>(
  DrawerViewModeNotifier.new,
);

class DrawerViewModeNotifier extends Notifier<DrawerViewMode> {
  @override
  DrawerViewMode build() {
    return ref.watch(appDrawerRepositoryProvider).getViewMode();
  }

  Future<void> setViewMode(DrawerViewMode mode) async {
    if (state == mode) return;
    await ref.read(appDrawerRepositoryProvider).saveViewMode(mode);
    state = mode;
  }
}

/// Configured column count for the App Drawer grid.
final drawerColumnsProvider = Provider<int>((ref) {
  return ref.watch(appDrawerRepositoryProvider).getDrawerColumns();
});

/// Installed apps sorted alphabetically (case-insensitive) by display label.
final sortedInstalledAppsProvider = Provider<List<InstalledApp>>((ref) {
  final apps = ref.watch(installedAppsProvider).value ?? const <InstalledApp>[];
  final sorted = List<InstalledApp>.from(apps)
    ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
  return sorted;
});

/// Use case provider for filtering installed apps by search query.
final filterAppsUseCaseProvider = Provider<FilterApps>((ref) {
  return const FilterApps();
});

/// Active search query in the App Drawer.
final drawerSearchQueryProvider =
    NotifierProvider<DrawerSearchQueryNotifier, String>(
  DrawerSearchQueryNotifier.new,
);

class DrawerSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

/// Filtered list of installed apps matching [drawerSearchQueryProvider].
final filteredDrawerAppsProvider = Provider<List<InstalledApp>>((ref) {
  final apps = ref.watch(sortedInstalledAppsProvider);
  final query = ref.watch(drawerSearchQueryProvider);
  return ref
      .watch(filterAppsUseCaseProvider)
      .call(FilterAppsParams(apps: apps, query: query));
});
