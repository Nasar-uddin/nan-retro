import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Triggers the Android uninstall dialog for a package.
final class UninstallApp implements UseCase<void, String> {
  const UninstallApp(this._repository);

  final LauncherRepository _repository;

  @override
  Future<void> call(String packageName) {
    return _repository.uninstallApp(packageName);
  }
}
