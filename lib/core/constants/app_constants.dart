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

  /// Weekday abbreviations for the retro home screen date header.
  static const List<String> weekdayShortNames = <String>[
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  /// Month abbreviations for the retro home screen date header.
  static const List<String> monthShortNames = <String>[
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  /// Minimum upward swipe velocity (logical px/s) to open the App Drawer.
  static const double swipeUpVelocityThreshold = 250;

  /// Minimum upward drag distance (logical px) to open the App Drawer.
  static const double swipeUpDistanceThreshold = 60;

  /// Duration between clock tick checks on the Home screen.
  static const Duration clockTickInterval = Duration(seconds: 1);

  /// Fallback battery indicator text when the level is unavailable.
  static const String batteryUnavailable = '--%';

  /// Date separator displayed between weekday and day/month.
  static const String dateSeparator = ' · ';

  /// Keyword match groups (in slot order) for default primary dock apps:
  /// Call, Message, Browser, Camera.
  static const List<List<String>> defaultDockKeywordGroups = <List<String>>[
    <String>['phone', 'call', 'dialer'],
    <String>['message', 'messages', 'sms', 'mms'],
    <String>['browser', 'chrome', 'firefox', 'edge', 'brave', 'opera', 'internet'],
    <String>['camera', 'cam'],
  ];
}
