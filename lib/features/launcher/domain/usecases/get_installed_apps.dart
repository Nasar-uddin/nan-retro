import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Fetches all launchable applications installed on the device.
final class GetInstalledApps implements UseCase<List<InstalledApp>, NoParams> {
  const GetInstalledApps(this._repository);

  final LauncherRepository _repository;

  @override
  Future<List<InstalledApp>> call(NoParams params) {
    return _repository.getInstalledApps();
  }
}
