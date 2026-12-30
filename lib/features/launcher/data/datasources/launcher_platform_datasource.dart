import 'package:flutter/services.dart';
import 'package:nan_retro/core/constants/channel_constants.dart';
import 'package:nan_retro/features/launcher/data/models/app_change_event_model.dart';
import 'package:nan_retro/features/launcher/data/models/installed_app_model.dart';

/// Data source communicating with the Android launcher bridge via channels.
final class LauncherPlatformDataSource {
  LauncherPlatformDataSource({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel = methodChannel ??
           const MethodChannel(ChannelConstants.appBridgeMethodChannel),
       _eventChannel = eventChannel ??
           const EventChannel(ChannelConstants.appEventsChannel);

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  Future<List<InstalledAppModel>> listInstalledApps() async {
    final result = await _methodChannel.invokeListMethod<Object?>(
      ChannelConstants.methodListInstalledApps,
    );
    if (result == null) return const [];

    return result
        .whereType<Map<Object?, Object?>>()
        .map(InstalledAppModel.fromMap)
        .where((app) => app.packageName.isNotEmpty)
        .toList(growable: false);
  }

  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  }) {
    return _methodChannel.invokeMethod<Uint8List>(
      ChannelConstants.methodGetAppIcon,
      <String, Object?>{
        ChannelConstants.argPackageName: packageName,
        if (className != null) ChannelConstants.argClassName: className,
      },
    );
  }

  Future<bool> launchApp({
    required String packageName,
    String? className,
  }) async {
    final launched = await _methodChannel.invokeMethod<bool>(
      ChannelConstants.methodLaunchApp,
      <String, Object?>{
        ChannelConstants.argPackageName: packageName,
        if (className != null) ChannelConstants.argClassName: className,
      },
    );
    return launched ?? false;
  }

  Future<void> openAppInfo(String packageName) {
    return _methodChannel.invokeMethod<void>(
      ChannelConstants.methodOpenAppInfo,
      <String, Object?>{
        ChannelConstants.argPackageName: packageName,
      },
    );
  }

  Future<void> uninstallApp(String packageName) {
    return _methodChannel.invokeMethod<void>(
      ChannelConstants.methodUninstallApp,
      <String, Object?>{
        ChannelConstants.argPackageName: packageName,
      },
    );
  }

  Future<bool> isDefaultLauncher() async {
    final isDefault = await _methodChannel.invokeMethod<bool>(
      ChannelConstants.methodIsDefaultLauncher,
    );
    return isDefault ?? false;
  }

  Future<void> requestDefaultLauncher() {
    return _methodChannel.invokeMethod<void>(
      ChannelConstants.methodRequestDefaultLauncher,
    );
  }

  Future<int> getBatteryLevel() async {
    final level = await _methodChannel.invokeMethod<int>(
      ChannelConstants.methodGetBatteryLevel,
    );
    return level ?? -1;
  }

  Stream<AppChangeEventModel> watchAppChanges() {
    return _eventChannel
        .receiveBroadcastStream()
        .map(AppChangeEventModel.tryFromMap)
        .where((event) => event != null)
        .cast<AppChangeEventModel>();
  }
}
