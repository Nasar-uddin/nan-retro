import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';
import 'package:nan_retro/features/theme/presentation/providers/theme_providers.dart';

/// Displays built-in and user-saved retro themes with instant apply and edit.
class ThemeGalleryScreen extends ConsumerWidget {
  const ThemeGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retro = RetroThemeExtension.of(context);
    final activeTheme = ref.watch(activeLauncherThemeProvider);
    final builtInAsync = ref.watch(builtInThemesProvider);
    final customThemes = ref.watch(customThemesProvider);

    return Scaffold(
      backgroundColor: retro.backgroundTop,
      appBar: AppBar(
        backgroundColor: retro.backgroundTop,
        foregroundColor: retro.primaryText,
        title: Text(
          AppStrings.themeGalleryTitle,
          style: TextStyle(
            fontFamily: retro.bodyFont,
            color: retro.primaryText,
          ),
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.themeEditorTitle,
            icon: Icon(Icons.tune_rounded, color: retro.primaryText),
            onPressed: () {
              ref.read(themeEditorProvider.notifier).loadDraft(activeTheme);
              Navigator.of(context).pushNamed(AppRoutes.themeEditor);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        children: [
          Text(
            AppStrings.builtInThemesSection,
            style: TextStyle(
              fontFamily: retro.bodyFont,
              color: retro.secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          builtInAsync.when(
            data: (themes) => Column(
              children: [
                for (final theme in themes) ...[
                  _ThemeGalleryCard(
                    theme: theme,
                    isActive: theme.id == activeTheme.id,
                    onTap: () => ref
                        .read(activeLauncherThemeProvider.notifier)
                        .setTheme(theme.id),
                    onEdit: () {
                      ref.read(themeEditorProvider.notifier).loadDraft(theme);
                      Navigator.of(context).pushNamed(AppRoutes.themeEditor);
                    },
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                ],
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Text(
              AppStrings.unexpectedError,
              style: TextStyle(color: retro.primaryText),
            ),
          ),
          if (customThemes.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceLg),
            Text(
              AppStrings.myThemesSection,
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMd),
            for (final theme in customThemes) ...[
              _ThemeGalleryCard(
                theme: theme,
                isActive: theme.id == activeTheme.id,
                onTap: () => ref
                    .read(activeLauncherThemeProvider.notifier)
                    .setTheme(theme.id),
                onEdit: () {
                  ref.read(themeEditorProvider.notifier).loadDraft(theme);
                  Navigator.of(context).pushNamed(AppRoutes.themeEditor);
                },
                onDelete: () => ref
                    .read(customThemesProvider.notifier)
                    .deleteCustomTheme(theme.id),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
            ],
          ],
        ],
      ),
    );
  }
}

class _ThemeGalleryCard extends StatelessWidget {
  const _ThemeGalleryCard({
    required this.theme,
    required this.isActive,
    required this.onTap,
    required this.onEdit,
    this.onDelete,
  });

  final LauncherThemeData theme;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(theme.tileRadius.clamp(2, 20));
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: AppDimensions.themeCardPreviewHeight,
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [theme.backgroundTop, theme.backgroundBottom],
            ),
            border: Border.all(
              color: isActive ? theme.neonGlow : theme.borderGlow,
              width: isActive ? theme.borderWidth + 1 : theme.borderWidth,
            ),
            boxShadow: theme.glowBlurRadius > 0 && isActive
                ? [
                    BoxShadow(
                      color: theme.neonGlow.withValues(alpha: 0.35),
                      blurRadius: theme.glowBlurRadius,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Mini accent swatches
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      _MiniSwatch(color: theme.tileAccentAt(0), radius: 3),
                      const SizedBox(width: AppDimensions.spaceXs),
                      _MiniSwatch(color: theme.tileAccentAt(1), radius: 3),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Row(
                    children: [
                      _MiniSwatch(color: theme.tileAccentAt(2), radius: 3),
                      const SizedBox(width: AppDimensions.spaceXs),
                      _MiniSwatch(color: theme.tileAccentAt(3), radius: 3),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: AppDimensions.spaceMd),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      theme.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: theme.displayFont,
                        color: theme.primaryText,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceXs),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spaceSm,
                          vertical: AppDimensions.spaceXxs,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusPill,
                          ),
                          border: Border.all(color: theme.neonGlow),
                        ),
                        child: Text(
                          AppStrings.activeBadge,
                          style: TextStyle(
                            fontFamily: theme.bodyFont,
                            color: theme.primaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppStrings.editTheme,
                icon: Icon(Icons.edit_outlined, color: theme.primaryText),
                onPressed: onEdit,
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: AppStrings.deleteTheme,
                  icon: Icon(Icons.delete_outline, color: theme.primaryText),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSwatch extends StatelessWidget {
  const _MiniSwatch({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
