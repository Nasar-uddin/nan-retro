import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Opens the Android system App Info page for a package.
final class OpenAppInfo implements UseCase<void, String> {
  const OpenAppInfo(this._repository);

  final LauncherRepository _repository;

  @override
  Future<void> call(String packageName) {
    return _repository.openAppInfo(packageName);
  }
}
