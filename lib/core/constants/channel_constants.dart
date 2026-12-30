/// Platform channel names and method identifiers for the Android bridge.
abstract final class ChannelConstants {
  static const String appBridgeMethodChannel = 'com.nan_retro.launcher/apps';
  static const String appEventsChannel = 'com.nan_retro.launcher/app_events';

  // Method names
  static const String methodListInstalledApps = 'listInstalledApps';
  static const String methodGetAppIcon = 'getAppIcon';
  static const String methodLaunchApp = 'launchApp';
  static const String methodOpenAppInfo = 'openAppInfo';
  static const String methodUninstallApp = 'uninstallApp';
  static const String methodRequestDefaultLauncher = 'requestDefaultLauncher';
  static const String methodIsDefaultLauncher = 'isDefaultLauncher';
  static const String methodGetBatteryLevel = 'getBatteryLevel';

  // Argument keys
  static const String argPackageName = 'packageName';
  static const String argClassName = 'className';

  // Event payload keys
  static const String eventType = 'type';
  static const String eventPackageName = 'packageName';
  static const String eventAdded = 'added';
  static const String eventChanged = 'changed';
  static const String eventRemoved = 'removed';
}
