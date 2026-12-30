/// Static application-wide configuration defaults and numeric constants.
abstract final class AppConstants {
  static const String appName = 'NaN Launcher';

  /// Default home screen favorites grid dimensions.
  static const int defaultFavoritesColumns = 4;
  static const int defaultFavoritesRows = 2;

  /// Default dock slot count.
  static const int defaultDockSlots = 4;

  /// Default app drawer grid column count.
  static const int defaultDrawerColumns = 4;

  /// Default built-in theme identifier.
  static const String defaultThemeId = 'synthwave';

  /// Default app drawer view mode identifier.
  static const String defaultDrawerViewMode = 'grid';

  /// Minimum supported Android API level.
  static const int minAndroidApiLevel = 26;
}
