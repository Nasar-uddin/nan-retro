import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Subscribes to live package install/update/uninstall events.
final class WatchAppChanges {
  const WatchAppChanges(this._repository);

  final LauncherRepository _repository;

  Stream<AppChangeEvent> call() => _repository.watchAppChanges();
}
