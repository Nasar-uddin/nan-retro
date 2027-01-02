/// Represents a launchable application installed on the device.
final class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.className,
    required this.label,
  });

  final String packageName;
  final String className;
  final String label;

  /// Unique identifier combining package and activity class name.
  String get componentKey => '$packageName/$className';

  /// Returns a copy of this app with the given fields replaced.
  InstalledApp copyWith({
    String? packageName,
    String? className,
    String? label,
  }) {
    return InstalledApp(
      packageName: packageName ?? this.packageName,
      className: className ?? this.className,
      label: label ?? this.label,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InstalledApp &&
        other.packageName == packageName &&
        other.className == className &&
        other.label == label;
  }

  @override
  int get hashCode => Object.hash(packageName, className, label);

  @override
  String toString() =>
      'InstalledApp(packageName: $packageName, className: $className, label: $label)';
}
