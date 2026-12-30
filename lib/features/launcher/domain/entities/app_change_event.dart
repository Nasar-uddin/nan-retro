/// Type of package lifecycle event emitted by Android.
enum AppChangeType {
  added,
  changed,
  removed,
}

/// Event emitted when an application is installed, updated, or uninstalled.
final class AppChangeEvent {
  const AppChangeEvent({
    required this.type,
    required this.packageName,
  });

  final AppChangeType type;
  final String packageName;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppChangeEvent &&
        other.type == type &&
        other.packageName == packageName;
  }

  @override
  int get hashCode => Object.hash(type, packageName);

  @override
  String toString() => 'AppChangeEvent(type: $type, packageName: $packageName)';
}
