import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/widgets/retro_sunset_background.dart';
import 'package:nan_retro/features/app_drawer/presentation/providers/app_drawer_providers.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/presentation/providers/settings_providers.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';
import 'package:nan_retro/features/theme/presentation/providers/theme_providers.dart';

/// Main Settings screen providing access to Themes, Layout, Gestures,
/// and default launcher setup.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;
    final homeLayout = ref.watch(homeLayoutProvider);
    final drawerColumns = ref.watch(drawerColumnsProvider);
    final gestures = ref.watch(gestureSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: retro.backgroundTop,
        foregroundColor: retro.primaryText,
        title: Text(
          AppStrings.settingsTitle,
          style: textTheme.titleLarge?.copyWith(
            fontFamily: retro.displayFont,
            color: retro.primaryText,
          ),
        ),
      ),
      body: RetroSunsetBackground(
        showSunset: false,
        horizonFraction: AppDimensions.drawerHorizonFraction,
        gridHeightFraction: AppDimensions.drawerGridHeightFraction,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.spaceLg),
          children: [
            const _SectionHeader(title: AppStrings.themesSection),
            _SettingsNavTile(
              key: const Key('settings_theme_gallery_tile'),
              icon: Icons.palette_outlined,
              title: AppStrings.themeGalleryTitle,
              subtitle: AppStrings.themeGallerySubtitle,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.themeGallery),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _SettingsNavTile(
              key: const Key('settings_theme_editor_tile'),
              icon: Icons.tune_rounded,
              title: AppStrings.themeEditorTitle,
              subtitle: AppStrings.themeEditorSubtitle,
              onTap: () {
                final activeTheme = ref.read(activeLauncherThemeProvider);
                ref.read(themeEditorProvider.notifier).loadDraft(activeTheme);
                Navigator.of(context).pushNamed(AppRoutes.themeEditor);
              },
            ),
            const SizedBox(height: AppDimensions.spaceXl),
            const _SectionHeader(title: AppStrings.layoutSection),
            _LayoutStepperTile(
              label: AppStrings.favoritesColumnsLabel,
              value: homeLayout.favoritesColumns,
              min: AppConstants.minFavoritesColumns,
              max: AppConstants.maxFavoritesColumns,
              decrementKey: const Key('favorites_columns_decrement'),
              incrementKey: const Key('favorites_columns_increment'),
              valueKey: const Key('favorites_columns_value'),
              onChanged: (next) =>
                  ref.read(homeLayoutProvider.notifier).setFavoritesColumns(next),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _LayoutStepperTile(
              label: AppStrings.favoritesRowsLabel,
              value: homeLayout.favoritesRows,
              min: AppConstants.minFavoritesRows,
              max: AppConstants.maxFavoritesRows,
              decrementKey: const Key('favorites_rows_decrement'),
              incrementKey: const Key('favorites_rows_increment'),
              valueKey: const Key('favorites_rows_value'),
              onChanged: (next) =>
                  ref.read(homeLayoutProvider.notifier).setFavoritesRows(next),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _LayoutStepperTile(
              label: AppStrings.dockSlotsLabel,
              value: homeLayout.dockSlots,
              min: AppConstants.minDockSlots,
              max: AppConstants.maxDockSlots,
              decrementKey: const Key('dock_slots_decrement'),
              incrementKey: const Key('dock_slots_increment'),
              valueKey: const Key('dock_slots_value'),
              onChanged: (next) =>
                  ref.read(homeLayoutProvider.notifier).setDockSlots(next),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _LayoutStepperTile(
              label: AppStrings.drawerColumnsLabel,
              value: drawerColumns,
              min: AppConstants.minDrawerColumns,
              max: AppConstants.maxDrawerColumns,
              decrementKey: const Key('drawer_columns_decrement'),
              incrementKey: const Key('drawer_columns_increment'),
              valueKey: const Key('drawer_columns_value'),
              onChanged: (next) =>
                  ref.read(drawerColumnsProvider.notifier).setColumns(next),
            ),
            const SizedBox(height: AppDimensions.spaceXl),
            const _SectionHeader(title: AppStrings.gesturesSection),
            _GesturePickerTile(
              label: AppStrings.swipeUpLabel,
              dropdownKey: const Key('gesture_swipe_up_dropdown'),
              value: gestures.swipeUp,
              onChanged: (action) =>
                  ref.read(gestureSettingsProvider.notifier).setSwipeUp(action),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _GesturePickerTile(
              label: AppStrings.swipeDownLabel,
              dropdownKey: const Key('gesture_swipe_down_dropdown'),
              value: gestures.swipeDown,
              onChanged: (action) =>
                  ref.read(gestureSettingsProvider.notifier).setSwipeDown(action),
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            _GesturePickerTile(
              label: AppStrings.doubleTapLabel,
              dropdownKey: const Key('gesture_double_tap_dropdown'),
              value: gestures.doubleTap,
              onChanged: (action) =>
                  ref.read(gestureSettingsProvider.notifier).setDoubleTap(action),
            ),
            const SizedBox(height: AppDimensions.spaceXl),
            const _SectionHeader(title: AppStrings.launcherSection),
            _SettingsNavTile(
              key: const Key('settings_default_launcher_tile'),
              icon: Icons.home_outlined,
              title: AppStrings.setAsDefaultLauncher,
              onTap: () => ref.read(launcherRepositoryProvider).requestDefaultLauncher(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontFamily: retro.displayFont,
          color: retro.neonGlow,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    return Container(
      decoration: BoxDecoration(
        color: retro.surface,
        borderRadius: BorderRadius.circular(retro.tileRadius),
        border: Border.all(
          color: retro.borderGlow.withValues(alpha: 0.7),
          width: retro.borderWidth,
        ),
      ),
      child: child,
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    return _SettingsCard(
      child: ListTile(
        leading: Icon(icon, color: retro.primaryText),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: retro.bodyFont,
            color: retro.primaryText,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                style: TextStyle(
                  fontFamily: retro.bodyFont,
                  color: retro.secondaryText,
                ),
              ),
        trailing: Icon(Icons.chevron_right_rounded, color: retro.secondaryText),
        onTap: onTap,
      ),
    );
  }
}

class _LayoutStepperTile extends StatelessWidget {
  const _LayoutStepperTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.decrementKey,
    required this.incrementKey,
    required this.valueKey,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final Key decrementKey;
  final Key incrementKey;
  final Key valueKey;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final canDecrement = value > min;
    final canIncrement = value < max;

    return _SettingsCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceLg,
          vertical: AppDimensions.spaceXs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: retro.bodyFont,
                  color: retro.primaryText,
                ),
              ),
            ),
            IconButton(
              key: decrementKey,
              tooltip: AppStrings.decreaseValue,
              icon: const Icon(Icons.remove_rounded),
              color: retro.primaryText,
              onPressed: canDecrement ? () => onChanged(value - 1) : null,
            ),
            SizedBox(
              width: AppDimensions.iconSizeLg,
              child: Text(
                '$value',
                key: valueKey,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: retro.displayFont,
                  color: retro.neonGlow,
                ),
              ),
            ),
            IconButton(
              key: incrementKey,
              tooltip: AppStrings.increaseValue,
              icon: const Icon(Icons.add_rounded),
              color: retro.primaryText,
              onPressed: canIncrement ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _GesturePickerTile extends StatelessWidget {
  const _GesturePickerTile({
    required this.label,
    required this.dropdownKey,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Key dropdownKey;
  final LauncherGestureAction value;
  final ValueChanged<LauncherGestureAction> onChanged;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    return _SettingsCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceLg,
          vertical: AppDimensions.spaceXs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: retro.bodyFont,
                  color: retro.primaryText,
                ),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<LauncherGestureAction>(
                key: dropdownKey,
                value: value,
                dropdownColor: retro.backgroundBottom,
                style: TextStyle(
                  fontFamily: retro.bodyFont,
                  color: retro.primaryText,
                ),
                iconEnabledColor: retro.neonGlow,
                items: [
                  for (final action in LauncherGestureAction.values)
                    DropdownMenuItem<LauncherGestureAction>(
                      value: action,
                      child: Text(action.label),
                    ),
                ],
                onChanged: (selected) {
                  if (selected != null) onChanged(selected);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
