import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/widgets/monochrome_app_icon.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/app_preferences_providers.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Opens the retro App Options bottom sheet for [app].
Future<void> showAppOptionsSheet(BuildContext context, InstalledApp app) {
  final container = ProviderScope.containerOf(context, listen: false);
  final favorites = container.read(homeFavoritesProvider);
  final isPinned = favorites.any((a) => a.componentKey == app.componentKey);
  final fallbackFavoriteKeys =
      favorites.map((a) => a.componentKey).toList(growable: false);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AppOptionsSheet(
      app: app,
      isPinned: isPinned,
      fallbackFavoriteKeys: fallbackFavoriteKeys,
    ),
  );
}

/// Bottom sheet offering Pin/Unpin, Rename, Hide, App Info, and Uninstall.
class AppOptionsSheet extends ConsumerWidget {
  const AppOptionsSheet({
    super.key,
    required this.app,
    required this.isPinned,
    required this.fallbackFavoriteKeys,
  });

  final InstalledApp app;
  final bool isPinned;
  final List<String> fallbackFavoriteKeys;

  Future<void> _showRenameDialog(BuildContext context, WidgetRef ref) async {
    final renamedNotifier = ref.read(renamedAppsProvider.notifier);
    final navigator = Navigator.of(context);
    navigator.pop();

    final result = await showDialog<_RenameResult>(
      context: navigator.context,
      builder: (_) => _RenameAppDialog(initialLabel: app.label),
    );
    if (result == null) return;

    if (result.reset) {
      await renamedNotifier.resetName(app.componentKey);
    } else {
      await renamedNotifier.renameApp(app.componentKey, result.value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retro = RetroThemeExtension.of(context);
    final iconBytes = ref
        .watch(
          appIconProvider((
            packageName: app.packageName,
            className: app.className,
          )),
        )
        .value;

    final topRadius = Radius.circular(retro.dockRadius.clamp(8, 28));

    return Container(
      decoration: BoxDecoration(
        color: retro.backgroundBottom,
        borderRadius: BorderRadius.vertical(top: topRadius),
        border: Border(
          top: BorderSide(color: retro.borderGlow, width: retro.borderWidth),
          left: BorderSide(color: retro.borderGlow, width: retro.borderWidth),
          right: BorderSide(color: retro.borderGlow, width: retro.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceLg,
                AppDimensions.spaceLg,
                AppDimensions.spaceLg,
                AppDimensions.spaceSm,
              ),
              child: Row(
                children: [
                  MonochromeAppIcon(
                    size: AppDimensions.drawerListIconSize,
                    borderRadius: BorderRadius.circular(retro.tileRadius * 0.7),
                    iconBytes: iconBytes,
                  ),
                  const SizedBox(width: AppDimensions.spaceMd),
                  Expanded(
                    child: Text(
                      app.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: retro.bodyFont,
                        color: retro.primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: retro.borderGlow.withValues(alpha: 0.35), height: 1),
            _SheetActionTile(
              icon: isPinned ? Icons.push_pin_outlined : Icons.push_pin,
              label: isPinned ? AppStrings.actionUnpin : AppStrings.actionPin,
              color: retro.primaryText,
              fontFamily: retro.bodyFont,
              onTap: () async {
                final homeNotifier = ref.read(homeLayoutProvider.notifier);
                final messenger = ScaffoldMessenger.maybeOf(context);
                Navigator.of(context).pop();
                if (isPinned) {
                  await homeNotifier.unpinFavorite(
                    app.componentKey,
                    fallbackKeys: fallbackFavoriteKeys,
                  );
                  messenger?.showSnackBar(
                    const SnackBar(content: Text(AppStrings.appUnpinnedMessage)),
                  );
                } else {
                  final pinned = await homeNotifier.pinFavorite(
                    app.componentKey,
                    fallbackKeys: fallbackFavoriteKeys,
                  );
                  messenger?.showSnackBar(
                    SnackBar(
                      content: Text(
                        pinned
                            ? AppStrings.appPinnedMessage
                            : AppStrings.pinLimitReachedMessage,
                      ),
                    ),
                  );
                }
              },
            ),
            _SheetActionTile(
              icon: Icons.edit_outlined,
              label: AppStrings.actionRename,
              color: retro.primaryText,
              fontFamily: retro.bodyFont,
              onTap: () => _showRenameDialog(context, ref),
            ),
            _SheetActionTile(
              icon: Icons.visibility_off_outlined,
              label: AppStrings.actionHide,
              color: retro.primaryText,
              fontFamily: retro.bodyFont,
              onTap: () async {
                final hiddenNotifier = ref.read(hiddenAppKeysProvider.notifier);
                final homeNotifier = ref.read(homeLayoutProvider.notifier);
                final messenger = ScaffoldMessenger.maybeOf(context);
                Navigator.of(context).pop();
                await hiddenNotifier.hideApp(app.componentKey);
                await homeNotifier.removeAppKey(app.componentKey);
                messenger?.showSnackBar(
                  const SnackBar(content: Text(AppStrings.appHiddenMessage)),
                );
              },
            ),
            _SheetActionTile(
              icon: Icons.info_outline,
              label: AppStrings.actionAppInfo,
              color: retro.primaryText,
              fontFamily: retro.bodyFont,
              onTap: () async {
                final openAppInfo = ref.read(openAppInfoUseCaseProvider);
                Navigator.of(context).pop();
                await openAppInfo.call(app.packageName);
              },
            ),
            _SheetActionTile(
              icon: Icons.delete_outline,
              label: AppStrings.actionUninstall,
              color: retro.neonGlow,
              fontFamily: retro.bodyFont,
              onTap: () async {
                final uninstallApp = ref.read(uninstallAppUseCaseProvider);
                Navigator.of(context).pop();
                await uninstallApp.call(app.packageName);
              },
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  const _SheetActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.fontFamily,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String fontFamily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: fontFamily,
          color: color,
          fontSize: 15,
        ),
      ),
      onTap: onTap,
    );
  }
}

final class _RenameResult {
  const _RenameResult.save(this.value) : reset = false;
  const _RenameResult.reset()
      : value = '',
        reset = true;

  final String value;
  final bool reset;
}

class _RenameAppDialog extends StatefulWidget {
  const _RenameAppDialog({required this.initialLabel});

  final String initialLabel;

  @override
  State<_RenameAppDialog> createState() => _RenameAppDialogState();
}

class _RenameAppDialogState extends State<_RenameAppDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialLabel);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.renameAppTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(hintText: AppStrings.renameAppHint),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(const _RenameResult.reset()),
          child: const Text(AppStrings.resetName),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final trimmed = _controller.text.trim();
            Navigator.of(context).pop(
              trimmed.isEmpty
                  ? const _RenameResult.reset()
                  : _RenameResult.save(trimmed),
            );
          },
          child: const Text(AppStrings.save),
        ),
      ],
    );
  }
}
