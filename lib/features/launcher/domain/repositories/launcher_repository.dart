import 'dart:typed_data';

import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';

/// Contract for interacting with the host Android launcher bridge.
abstract interface class LauncherRepository {
  /// Returns all launchable installed applications sorted alphabetically.
  Future<List<InstalledApp>> getInstalledApps();

  /// Returns PNG bytes for the requested app icon, or `null` if unavailable.
  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  });

  /// Launches the specified application. Returns `true` if launched.
  Future<bool> launchApp({
    required String packageName,
    String? className,
  });

  /// Opens the Android system App Info screen for [packageName].
  Future<void> openAppInfo(String packageName);

  /// Launches the Android uninstall confirmation flow for [packageName].
  Future<void> uninstallApp(String packageName);

  /// Returns `true` if NaN Launcher is currently the default home app.
  Future<bool> isDefaultLauncher();

  /// Requests Android to set NaN Launcher as the default home app.
  Future<void> requestDefaultLauncher();

  /// Returns battery level percentage (0–100), or `-1` if unavailable.
  Future<int> getBatteryLevel();

  /// Emits live install, update, and uninstall events from Android.
  Stream<AppChangeEvent> watchAppChanges();
}
