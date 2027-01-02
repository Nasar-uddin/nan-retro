import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_colors.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/widgets/monochrome_app_icon.dart';
import 'package:nan_retro/core/widgets/retro_search_bar.dart';
import 'package:nan_retro/core/widgets/retro_sunset_background.dart';
import 'package:nan_retro/features/app_drawer/domain/entities/drawer_view_mode.dart';
import 'package:nan_retro/features/app_drawer/presentation/providers/app_drawer_providers.dart';
import 'package:nan_retro/features/home/presentation/widgets/launcher_app_tile.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/usecases/launch_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/launcher/presentation/widgets/app_options_sheet.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// App Drawer screen showing all installed apps in a switchable
/// Grid or A–Z List view with a bottom floating search bar.
class AppDrawerScreen extends ConsumerStatefulWidget {
  const AppDrawerScreen({super.key});

  @override
  ConsumerState<AppDrawerScreen> createState() => _AppDrawerScreenState();
}

class _AppDrawerScreenState extends ConsumerState<AppDrawerScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(drawerSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchTopResult(List<InstalledApp> apps) async {
    if (apps.isEmpty) return;
    final top = apps.first;
    await ref.read(launchAppUseCaseProvider).call(
          LaunchAppParams(
            packageName: top.packageName,
            className: top.className,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;
    final viewMode = ref.watch(drawerViewModeProvider);
    final columns = ref.watch(drawerColumnsProvider);
    final apps = ref.watch(filteredDrawerAppsProvider);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ref.read(drawerSearchQueryProvider.notifier).clear();
        }
      },
      child: Scaffold(
        body: RetroSunsetBackground(
          showSunset: false,
          horizonFraction: AppDimensions.drawerHorizonFraction,
          gridHeightFraction: AppDimensions.drawerGridHeightFraction,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.spaceLg,
                    AppDimensions.spaceLg,
                    AppDimensions.spaceLg,
                    AppDimensions.spaceMd,
                  ),
                  child: Text(
                    AppStrings.allAppsTitle,
                    style: textTheme.headlineMedium?.copyWith(
                      fontFamily: retro.displayFont,
                      color: retro.primaryText,
                      shadows: <Shadow>[
                        Shadow(
                          color: retro.neonGlow.withValues(alpha: 0.7),
                          blurRadius: retro.glowBlurRadius,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: apps.isEmpty
                      ? Center(
                          child: Text(
                            AppStrings.noAppsFound,
                            style: textTheme.bodyMedium?.copyWith(
                              color: retro.secondaryText,
                            ),
                          ),
                        )
                      : viewMode == DrawerViewMode.grid
                          ? _AppGridView(apps: apps, columns: columns)
                          : _AppAlphabeticalListView(apps: apps),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.spaceLg,
                    AppDimensions.spaceSm,
                    AppDimensions.spaceLg,
                    AppDimensions.spaceMd,
                  ),
                  child: RetroSearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      ref.read(drawerSearchQueryProvider.notifier).setQuery(value);
                    },
                    onSubmitted: (_) => _launchTopResult(apps),
                    menuItems: [
                      PopupMenuItem<String>(
                        value: DrawerViewMode.grid.storageValue,
                        child: Text(
                          AppStrings.viewModeGrid,
                          style: TextStyle(
                            fontFamily: retro.bodyFont,
                            color: viewMode == DrawerViewMode.grid
                                ? retro.neonGlow
                                : retro.primaryText,
                          ),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: DrawerViewMode.list.storageValue,
                        child: Text(
                          AppStrings.viewModeList,
                          style: TextStyle(
                            fontFamily: retro.bodyFont,
                            color: viewMode == DrawerViewMode.list
                                ? retro.neonGlow
                                : retro.primaryText,
                          ),
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem<String>(
                        value: AppStrings.settingsMenuValue,
                        child: Text(
                          AppStrings.settingsTitle,
                          style: TextStyle(
                            fontFamily: retro.bodyFont,
                            color: retro.primaryText,
                          ),
                        ),
                      ),
                    ],
                    onMenuSelected: (value) {
                      if (value == AppStrings.settingsMenuValue) {
                        Navigator.of(context).pushNamed(AppRoutes.settings);
                        return;
                      }
                      ref
                          .read(drawerViewModeProvider.notifier)
                          .setViewMode(DrawerViewMode.fromStorage(value));
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppGridView extends StatelessWidget {
  const _AppGridView({
    required this.apps,
    required this.columns,
  });

  final List<InstalledApp> apps;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLg,
        vertical: AppDimensions.spaceSm,
      ),
      itemCount: apps.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: AppDimensions.spaceLg,
        crossAxisSpacing: AppDimensions.spaceSm,
        mainAxisExtent: AppDimensions.dockHeight,
      ),
      itemBuilder: (context, index) {
        final app = apps[index];
        return LauncherAppTile(
          app: app,
          colorIndex: index,
          onLongPress: () => showAppOptionsSheet(context, app),
        );
      },
    );
  }
}

class _AppAlphabeticalListView extends ConsumerWidget {
  const _AppAlphabeticalListView({required this.apps});

  final List<InstalledApp> apps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;

    final entries = <_ListEntry>[];
    String? lastLetter;
    for (var i = 0; i < apps.length; i++) {
      final app = apps[i];
      final letter = app.label.isNotEmpty ? app.label[0].toUpperCase() : '#';
      if (letter != lastLetter) {
        lastLetter = letter;
        entries.add(_ListEntry.header(letter));
      }
      entries.add(_ListEntry.app(app, i));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLg,
        vertical: AppDimensions.spaceSm,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        if (entry.header != null) {
          return Padding(
            padding: const EdgeInsets.only(
              top: AppDimensions.spaceMd,
              bottom: AppDimensions.spaceXs,
            ),
            child: Text(
              entry.header!,
              style: textTheme.labelLarge?.copyWith(
                fontFamily: retro.displayFont,
                color: retro.neonGlow,
              ),
            ),
          );
        }

        final app = entry.app!;
        final iconBytes = ref
            .watch(
              appIconProvider((
                packageName: app.packageName,
                className: app.className,
              )),
            )
            .value;

        return InkWell(
          borderRadius: BorderRadius.circular(retro.tileRadius),
          onLongPress: () => showAppOptionsSheet(context, app),
          onTap: () async {
            await ref.read(launchAppUseCaseProvider).call(
                  LaunchAppParams(
                    packageName: app.packageName,
                    className: app.className,
                  ),
                );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceXs),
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
                    style: textTheme.bodyLarge?.copyWith(
                      fontFamily: retro.bodyFont,
                      color: retro.primaryText.withValues(
                        alpha: AppColors.monochromeLabelOpacity,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _ListEntry {
  const _ListEntry.header(this.header)
      : app = null,
        colorIndex = null;

  const _ListEntry.app(this.app, this.colorIndex) : header = null;

  final String? header;
  final InstalledApp? app;
  final int? colorIndex;
}
