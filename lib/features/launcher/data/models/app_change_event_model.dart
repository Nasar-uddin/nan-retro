import 'package:nan_retro/core/constants/channel_constants.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';

/// Data model mapping Android broadcast events to [AppChangeEvent].
final class AppChangeEventModel {
  const AppChangeEventModel({
    required this.type,
    required this.packageName,
  });

  static AppChangeEventModel? tryFromMap(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final packageName =
        (raw[ChannelConstants.eventPackageName] as String?)?.trim();
    final rawType = (raw[ChannelConstants.eventType] as String?)?.trim();
    if (packageName == null || packageName.isEmpty || rawType == null) {
      return null;
    }

    final type = switch (rawType) {
      ChannelConstants.eventAdded => AppChangeType.added,
      ChannelConstants.eventChanged => AppChangeType.changed,
      ChannelConstants.eventRemoved => AppChangeType.removed,
      _ => null,
    };
    if (type == null) return null;

    return AppChangeEventModel(
      type: type,
      packageName: packageName,
    );
  }

  final AppChangeType type;
  final String packageName;

  AppChangeEvent toEntity() {
    return AppChangeEvent(
      type: type,
      packageName: packageName,
    );
  }
}
