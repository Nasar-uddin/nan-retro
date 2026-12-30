/// Centralized keys, asset paths, and font identifiers for launcher themes.
abstract final class ThemeKeys {
  // Asset paths
  static const String synthwaveThemeAsset = 'assets/themes/synthwave.json';
  static const String arcade8BitThemeAsset = 'assets/themes/arcade_8bit.json';
  static const String crtThemeAsset = 'assets/themes/crt.json';
  static const String handheldLcdThemeAsset = 'assets/themes/handheld_lcd.json';
  static const String desktop90sThemeAsset = 'assets/themes/desktop_90s.json';

  // Built-in theme IDs
  static const String idSynthwave = 'synthwave';
  static const String idArcade8Bit = 'arcade_8bit';
  static const String idCrt = 'crt';
  static const String idHandheldLcd = 'handheld_lcd';
  static const String idDesktop90s = 'desktop_90s';

  /// Ordered mapping of built-in theme IDs to bundled JSON asset paths.
  static const Map<String, String> builtInThemeAssets = <String, String>{
    idSynthwave: synthwaveThemeAsset,
    idArcade8Bit: arcade8BitThemeAsset,
    idCrt: crtThemeAsset,
    idHandheldLcd: handheldLcdThemeAsset,
    idDesktop90s: desktop90sThemeAsset,
  };

  // Font family names (matching pubspec.yaml)
  static const String fontDisplayMonoton = 'Monoton';
  static const String fontBodySpaceMono = 'SpaceMono';

  /// Bundled fonts available in the Theme Editor.
  static const List<String> supportedFonts = <String>[
    fontDisplayMonoton,
    fontBodySpaceMono,
  ];

  // Icon styles
  static const String iconStyleMonochrome = 'monochrome';
  static const String iconStyleOriginal = 'original';

  static const List<String> supportedIconStyles = <String>[
    iconStyleMonochrome,
    iconStyleOriginal,
  ];

  // Custom themes & contrast
  static const String customThemeIdPrefix = 'custom_';
  static const double minContrastRatio = 4.5;

  /// Curated offline color swatches for the Theme Editor.
  static const List<int> editorColorSwatches = <int>[
    0xFF000000,
    0xFF09061A,
    0xFF170926,
    0xFF250E44,
    0xFF050D06,
    0xFF0B1A0D,
    0xFF008080,
    0xFF000080,
    0xFF9BBC0F,
    0xFF8BAC0F,
    0xFF0F380F,
    0xFF306230,
    0xFFC0C0C0,
    0xFFFFF5FF,
    0xFFD8FFD0,
    0xFFE879F9,
    0xFFD946EF,
    0xFF39FF14,
    0xFF00E5FF,
    0xFFFFCC00,
    0xFFFF3B30,
    0xFFFF63B8,
  ];

  // JSON keys
  static const String id = 'id';
  static const String name = 'name';
  static const String colors = 'colors';
  static const String typography = 'typography';
  static const String shapes = 'shapes';
  static const String effects = 'effects';

  // Color keys
  static const String backgroundTop = 'backgroundTop';
  static const String backgroundBottom = 'backgroundBottom';
  static const String surface = 'surface';
  static const String primaryText = 'primaryText';
  static const String secondaryText = 'secondaryText';
  static const String iconGlyph = 'iconGlyph';
  static const String neonGlow = 'neonGlow';
  static const String borderGlow = 'borderGlow';
  static const String horizonLine = 'horizonLine';
  static const String gridLine = 'gridLine';
  static const String sunsetColors = 'sunsetColors';
  static const String tileAccents = 'tileAccents';

  // Typography keys
  static const String displayFont = 'displayFont';
  static const String bodyFont = 'bodyFont';

  // Shape keys
  static const String tileRadius = 'tileRadius';
  static const String dockRadius = 'dockRadius';
  static const String searchBarRadius = 'searchBarRadius';
  static const String batteryRadius = 'batteryRadius';
  static const String borderWidth = 'borderWidth';

  // Effect keys
  static const String glowBlurRadius = 'glowBlurRadius';
  static const String showSunset = 'showSunset';
  static const String showGrid = 'showGrid';
  static const String gridOpacity = 'gridOpacity';
  static const String iconStyle = 'iconStyle';
}
