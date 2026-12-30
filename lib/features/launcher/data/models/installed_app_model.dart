import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';

/// Data model mapping platform channel payloads to [InstalledApp].
final class InstalledAppModel {
  const InstalledAppModel({
    required this.packageName,
    required this.className,
    required this.label,
  });

  factory InstalledAppModel.fromMap(Map<Object?, Object?> map) {
    final packageName = (map['packageName'] as String?)?.trim() ?? '';
    final className = (map['className'] as String?)?.trim() ?? '';
    final rawLabel = (map['label'] as String?)?.trim() ?? '';
    return InstalledAppModel(
      packageName: packageName,
      className: className,
      label: rawLabel.isNotEmpty ? rawLabel : packageName,
    );
  }

  final String packageName;
  final String className;
  final String label;

  InstalledApp toEntity() {
    return InstalledApp(
      packageName: packageName,
      className: className,
      label: label,
    );
  }
}
