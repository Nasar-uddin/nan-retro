import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/data/datasources/launcher_platform_datasource.dart';
import 'package:nan_retro/features/launcher/data/repositories/launcher_repository_impl.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/domain/usecases/get_installed_apps.dart';
import 'package:nan_retro/features/launcher/domain/usecases/launch_app.dart';
import 'package:nan_retro/features/launcher/domain/usecases/open_app_info.dart';
import 'package:nan_retro/features/launcher/domain/usecases/uninstall_app.dart';
import 'package:nan_retro/features/launcher/domain/usecases/watch_app_changes.dart';

/// Platform data source provider for the Android launcher bridge.
final launcherDataSourceProvider = Provider<LauncherPlatformDataSource>((ref) {
  return LauncherPlatformDataSource();
});

/// Repository provider for launcher platform operations.
final launcherRepositoryProvider = Provider<LauncherRepository>((ref) {
  return LauncherRepositoryImpl(ref.watch(launcherDataSourceProvider));
});

/// Use case providers.
final getInstalledAppsUseCaseProvider = Provider<GetInstalledApps>((ref) {
  return GetInstalledApps(ref.watch(launcherRepositoryProvider));
});

final launchAppUseCaseProvider = Provider<LaunchApp>((ref) {
  return LaunchApp(ref.watch(launcherRepositoryProvider));
});

final openAppInfoUseCaseProvider = Provider<OpenAppInfo>((ref) {
  return OpenAppInfo(ref.watch(launcherRepositoryProvider));
});

final uninstallAppUseCaseProvider = Provider<UninstallApp>((ref) {
  return UninstallApp(ref.watch(launcherRepositoryProvider));
});

final watchAppChangesUseCaseProvider = Provider<WatchAppChanges>((ref) {
  return WatchAppChanges(ref.watch(launcherRepositoryProvider));
});

/// Live stream of package install/update/uninstall events.
final appChangesProvider = StreamProvider<AppChangeEvent>((ref) {
  return ref.watch(watchAppChangesUseCaseProvider).call();
});

/// Loads and keeps the installed apps list synchronized with package events.
final installedAppsProvider =
    AsyncNotifierProvider<InstalledAppsNotifier, List<InstalledApp>>(
      InstalledAppsNotifier.new,
    );

class InstalledAppsNotifier extends AsyncNotifier<List<InstalledApp>> {
  @override
  Future<List<InstalledApp>> build() async {
    ref.listen<AsyncValue<AppChangeEvent>>(appChangesProvider, (_, next) {
      if (next.hasValue) {
        unawaited(refresh());
      }
    });

    return ref.watch(getInstalledAppsUseCaseProvider).call(const NoParams());
  }

  Future<void> refresh() async {
    final apps = await ref
        .read(getInstalledAppsUseCaseProvider)
        .call(const NoParams());
    state = AsyncData(apps);
  }
}

/// Fetches and caches an app icon by component key (`packageName/className`).
final appIconProvider = FutureProvider.family<Uint8List?, ({String packageName, String? className})>(
  (ref, args) {
    return ref.watch(launcherRepositoryProvider).getAppIcon(
          packageName: args.packageName,
          className: args.className,
        );
  },
);

/// Current device battery level percentage (0–100), or `-1` if unavailable.
final batteryLevelProvider = FutureProvider<int>((ref) {
  return ref.watch(launcherRepositoryProvider).getBatteryLevel();
});
