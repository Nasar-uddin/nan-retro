/// Static application-wide configuration defaults and numeric constants.
abstract final class AppConstants {
  static const String appName = 'NaN Launcher';

  /// Default home screen favorites grid dimensions and bounds.
  static const int defaultFavoritesColumns = 4;
  static const int minFavoritesColumns = 2;
  static const int maxFavoritesColumns = 6;
  static const int defaultFavoritesRows = 2;
  static const int minFavoritesRows = 1;
  static const int maxFavoritesRows = 4;

  /// Default dock slot count and bounds.
  static const int defaultDockSlots = 4;
  static const int minDockSlots = 2;
  static const int maxDockSlots = 6;

  /// Default app drawer grid column count and bounds.
  static const int defaultDrawerColumns = 4;
  static const int minDrawerColumns = 3;
  static const int maxDrawerColumns = 6;

  /// Gesture action storage identifiers.
  static const String gestureNone = 'none';
  static const String gestureOpenAppDrawer = 'open_app_drawer';
  static const String gestureOpenSettings = 'open_settings';
  static const String gestureOpenThemeGallery = 'open_theme_gallery';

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

  /// Minimum upward swipe velocity (logical px/s) to trigger swipe-up gesture.
  static const double swipeUpVelocityThreshold = 250;

  /// Minimum upward drag distance (logical px) to trigger swipe-up gesture.
  static const double swipeUpDistanceThreshold = 60;

  /// Minimum downward swipe velocity (logical px/s) to trigger swipe-down gesture.
  static const double swipeDownVelocityThreshold = 250;

  /// Minimum downward drag distance (logical px) to trigger swipe-down gesture.
  static const double swipeDownDistanceThreshold = 60;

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
