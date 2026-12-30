import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';

/// Parameters for launching an installed app.
final class LaunchAppParams {
  const LaunchAppParams({
    required this.packageName,
    this.className,
  });

  final String packageName;
  final String? className;
}

/// Launches an installed application by package and optional class name.
final class LaunchApp implements UseCase<bool, LaunchAppParams> {
  const LaunchApp(this._repository);

  final LauncherRepository _repository;

  @override
  Future<bool> call(LaunchAppParams params) {
    return _repository.launchApp(
      packageName: params.packageName,
      className: params.className,
    );
  }
}
