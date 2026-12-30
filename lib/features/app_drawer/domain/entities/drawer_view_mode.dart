/// Supported presentation modes for the App Drawer.
enum DrawerViewMode {
  grid('grid'),
  list('list');

  const DrawerViewMode(this.storageValue);

  /// Stable string value persisted in local storage.
  final String storageValue;

  /// Parses a stored value, falling back to [DrawerViewMode.grid].
  static DrawerViewMode fromStorage(String? value) {
    for (final mode in values) {
      if (mode.storageValue == value) return mode;
    }
    return DrawerViewMode.grid;
  }
}
