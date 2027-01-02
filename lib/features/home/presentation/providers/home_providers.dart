import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/home/data/datasources/home_local_datasource.dart';
import 'package:nan_retro/features/home/data/repositories/home_repository_impl.dart';
import 'package:nan_retro/features/home/domain/entities/home_layout.dart';
import 'package:nan_retro/features/home/domain/repositories/home_repository.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/app_preferences_providers.dart';

/// Formats a [DateTime] into uppercase retro date format, e.g. `WED · 30 DEC`.
String formatRetroDate(DateTime date) {
  final weekday = AppConstants.weekdayShortNames[date.weekday - 1];
  final day = date.day.toString().padLeft(2, '0');
  final month = AppConstants.monthShortNames[date.month - 1];
  return '$weekday${AppConstants.dateSeparator}$day $month';
}

/// Formats a [DateTime] into 24-hour clock format, e.g. `18:14`.
String formatRetroTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Provides the local data source for Home layout preferences.
final homeLocalDataSourceProvider = Provider<HomeLocalDataSource>((ref) {
  return HomeLocalDataSource(ref.watch(sharedPreferencesProvider));
});

/// Provides the Home repository.
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(ref.watch(homeLocalDataSourceProvider));
});

/// Provides the persisted Home layout state.
final homeLayoutProvider = NotifierProvider<HomeLayoutNotifier, HomeLayout>(
  HomeLayoutNotifier.new,
);

class HomeLayoutNotifier extends Notifier<HomeLayout> {
  @override
  HomeLayout build() {
    return ref.watch(homeRepositoryProvider).getLayout();
  }

  Future<void> setFavorites(List<String> appKeys) async {
    await ref.read(homeRepositoryProvider).saveFavorites(appKeys);
    state = HomeLayout(
      favoriteKeys: List<String>.unmodifiable(appKeys),
      dockKeys: state.dockKeys,
      favoritesColumns: state.favoritesColumns,
      favoritesRows: state.favoritesRows,
      dockSlots: state.dockSlots,
    );
  }

  Future<void> setDockApps(List<String> appKeys) async {
    await ref.read(homeRepositoryProvider).saveDockApps(appKeys);
    state = state.copyWith(dockKeys: List<String>.unmodifiable(appKeys));
  }

  Future<void> setFavoritesColumns(int columns) async {
    final clamped = columns.clamp(
      AppConstants.minFavoritesColumns,
      AppConstants.maxFavoritesColumns,
    );
    if (state.favoritesColumns == clamped) return;
    await ref.read(homeRepositoryProvider).saveFavoritesColumns(clamped);
    state = state.copyWith(favoritesColumns: clamped);
  }

  Future<void> setFavoritesRows(int rows) async {
    final clamped = rows.clamp(
      AppConstants.minFavoritesRows,
      AppConstants.maxFavoritesRows,
    );
    if (state.favoritesRows == clamped) return;
    await ref.read(homeRepositoryProvider).saveFavoritesRows(clamped);
    state = state.copyWith(favoritesRows: clamped);
  }

  Future<void> setDockSlots(int slots) async {
    final clamped = slots.clamp(
      AppConstants.minDockSlots,
      AppConstants.maxDockSlots,
    );
    if (state.dockSlots == clamped) return;
    await ref.read(homeRepositoryProvider).saveDockSlots(clamped);
    state = state.copyWith(dockSlots: clamped);
  }

  /// Pins [appKey] to Home favorites, returning `false` when the grid is full.
  Future<bool> pinFavorite(
    String appKey, {
    required List<String> fallbackKeys,
  }) async {
    final current = state.favoriteKeys.isNotEmpty
        ? List<String>.from(state.favoriteKeys)
        : List<String>.from(fallbackKeys);
    if (current.contains(appKey)) return true;
    if (current.length >= state.maxFavorites) return false;
    current.add(appKey);
    await setFavorites(current);
    return true;
  }

  /// Removes [appKey] from Home favorites.
  Future<void> unpinFavorite(
    String appKey, {
    required List<String> fallbackKeys,
  }) async {
    final current = state.favoriteKeys.isNotEmpty
        ? List<String>.from(state.favoriteKeys)
        : List<String>.from(fallbackKeys);
    if (!current.remove(appKey)) return;
    await setFavorites(current);
  }

  /// Removes [appKey] from both Home favorites and dock lists (e.g. on hide).
  Future<void> removeAppKey(String appKey) async {
    if (state.favoriteKeys.contains(appKey)) {
      await setFavorites(
        state.favoriteKeys.where((key) => key != appKey).toList(),
      );
    }
    if (state.dockKeys.contains(appKey)) {
      await setDockApps(
        state.dockKeys.where((key) => key != appKey).toList(),
      );
    }
  }
}

/// Emits the current local time immediately and ticks periodically.
final currentTimeProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  controller.add(DateTime.now());
  final timer = Timer.periodic(AppConstants.clockTickInterval, (_) {
    if (!controller.isClosed) {
      controller.add(DateTime.now());
    }
  });
  ref.onDispose(() {
    timer.cancel();
    unawaited(controller.close());
  });
  return controller.stream;
});

/// Resolves the ordered list of apps shown in the Home favorites grid.
///
/// Falls back to the first installed apps (skipping dock apps) when no
/// favorites have been explicitly saved yet.
final homeFavoritesProvider = Provider<List<InstalledApp>>((ref) {
  final layout = ref.watch(homeLayoutProvider);
  final apps = ref.watch(visibleInstalledAppsProvider);
  if (apps.isEmpty) return const <InstalledApp>[];

  final byKey = <String, InstalledApp>{
    for (final app in apps) app.componentKey: app,
  };

  if (layout.favoriteKeys.isNotEmpty) {
    final resolved = <InstalledApp>[];
    for (final key in layout.favoriteKeys) {
      final app = byKey[key];
      if (app != null) resolved.add(app);
      if (resolved.length >= layout.maxFavorites) break;
    }
    return resolved;
  }

  final dockKeys = _resolveDockApps(layout, apps).map((a) => a.componentKey).toSet();
  return apps
      .where((app) => !dockKeys.contains(app.componentKey))
      .take(layout.maxFavorites)
      .toList(growable: false);
});

/// Resolves the ordered list of apps shown in the Home dock.
///
/// When no dock apps are saved yet, picks Call, Message, Browser, and Camera
/// (matching installed app label/package keywords) and fills any remaining
/// slots from the remaining installed apps.
final homeDockAppsProvider = Provider<List<InstalledApp>>((ref) {
  final layout = ref.watch(homeLayoutProvider);
  final apps = ref.watch(visibleInstalledAppsProvider);
  if (apps.isEmpty) return const <InstalledApp>[];
  return _resolveDockApps(layout, apps);
});

List<InstalledApp> _resolveDockApps(
  HomeLayout layout,
  List<InstalledApp> apps,
) {
  final byKey = <String, InstalledApp>{
    for (final app in apps) app.componentKey: app,
  };

  if (layout.dockKeys.isNotEmpty) {
    final resolved = <InstalledApp>[];
    for (final key in layout.dockKeys) {
      final app = byKey[key];
      if (app != null) resolved.add(app);
      if (resolved.length >= layout.dockSlots) break;
    }
    return resolved;
  }

  final selected = <InstalledApp>[];
  final usedKeys = <String>{};

  for (final keywords in AppConstants.defaultDockKeywordGroups) {
    if (selected.length >= layout.dockSlots) break;
    final match = _findFirstMatchingApp(apps, keywords, usedKeys);
    if (match != null) {
      selected.add(match);
      usedKeys.add(match.componentKey);
    }
  }

  for (final app in apps) {
    if (selected.length >= layout.dockSlots) break;
    if (usedKeys.add(app.componentKey)) {
      selected.add(app);
    }
  }

  return selected;
}

InstalledApp? _findFirstMatchingApp(
  List<InstalledApp> apps,
  List<String> keywords,
  Set<String> usedKeys,
) {
  for (final keyword in keywords) {
    for (final app in apps) {
      if (usedKeys.contains(app.componentKey)) continue;
      final label = app.label.toLowerCase();
      final pkg = app.packageName.toLowerCase();
      if (label.contains(keyword) || pkg.contains(keyword)) {
        return app;
      }
    }
  }
  return null;
}
