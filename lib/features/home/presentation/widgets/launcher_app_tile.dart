import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/widgets/retro_app_tile.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/usecases/launch_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';

/// Connects an [InstalledApp] to [RetroAppTile] with lazily fetched icon bytes
/// and tap-to-launch behavior.
class LauncherAppTile extends ConsumerWidget {
  const LauncherAppTile({
    super.key,
    required this.app,
    required this.colorIndex,
    this.tileSize = AppDimensions.appTileSize,
    this.showLabel = true,
    this.onLaunched,
    this.onLongPress,
  });

  final InstalledApp app;
  final int colorIndex;
  final double tileSize;
  final bool showLabel;
  final VoidCallback? onLaunched;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconBytes = ref
        .watch(
          appIconProvider((
            packageName: app.packageName,
            className: app.className,
          )),
        )
        .value;

    return RetroAppTile(
      label: app.label,
      iconBytes: iconBytes,
      colorIndex: colorIndex,
      tileSize: tileSize,
      showLabel: showLabel,
      onLongPress: onLongPress,
      onTap: () async {
        await ref.read(launchAppUseCaseProvider).call(
              LaunchAppParams(
                packageName: app.packageName,
                className: app.className,
              ),
            );
        onLaunched?.call();
      },
    );
  }
}
