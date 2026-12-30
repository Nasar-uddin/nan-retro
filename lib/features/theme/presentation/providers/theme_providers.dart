import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:nan_retro/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/repositories/theme_repository.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';

/// Local theme data source provider.
final themeLocalDataSourceProvider = Provider<ThemeLocalDataSource>((ref) {
  return ThemeLocalDataSource(
    sharedPreferences: ref.watch(sharedPreferencesProvider),
  );
});

/// Theme repository provider.
final themeRepositoryProvider = Provider<ThemeRepository>((ref) {
  return ThemeRepositoryImpl(ref.watch(themeLocalDataSourceProvider));
});

/// Holds the active [LauncherThemeData], starting immediately with Synthwave
/// so first-frame rendering stays fast, then loading the persisted JSON theme.
final activeLauncherThemeProvider =
    NotifierProvider<ActiveThemeNotifier, LauncherThemeData>(
      ActiveThemeNotifier.new,
    );

class ActiveThemeNotifier extends Notifier<LauncherThemeData> {
  @override
  LauncherThemeData build() {
    final repo = ref.watch(themeRepositoryProvider);
    final activeId = repo.getActiveThemeId();
    Future<void>.microtask(() => loadTheme(activeId));
    return LauncherThemeData.defaultSynthwave;
  }

  Future<void> loadTheme(String themeId) async {
    final repo = ref.read(themeRepositoryProvider);
    final loaded = await repo.loadThemeById(themeId);
    state = loaded;
  }

  Future<void> setTheme(String themeId) async {
    final repo = ref.read(themeRepositoryProvider);
    await repo.setActiveThemeId(themeId);
    state = await repo.loadThemeById(themeId);
  }
}

/// Active Flutter [ThemeData] derived from [activeLauncherThemeProvider].
final flutterThemeDataProvider = Provider<ThemeData>((ref) {
  final launcherTheme = ref.watch(activeLauncherThemeProvider);
  return AppThemeBuilder.build(launcherTheme);
});

/// Loads all built-in launcher themes once for the Theme Gallery.
final builtInThemesProvider = FutureProvider<List<LauncherThemeData>>((ref) {
  return ref.watch(themeRepositoryProvider).loadAllBuiltInThemes();
});

/// Persisted user-saved custom themes.
final customThemesProvider =
    NotifierProvider<CustomThemesNotifier, List<LauncherThemeData>>(
      CustomThemesNotifier.new,
    );

class CustomThemesNotifier extends Notifier<List<LauncherThemeData>> {
  @override
  List<LauncherThemeData> build() {
    return ref.watch(themeRepositoryProvider).getCustomThemes();
  }

  Future<void> saveCustomTheme(LauncherThemeData theme) async {
    final repo = ref.read(themeRepositoryProvider);
    await repo.saveCustomTheme(theme);
    state = repo.getCustomThemes();
  }

  Future<void> deleteCustomTheme(String themeId) async {
    final repo = ref.read(themeRepositoryProvider);
    await repo.deleteCustomTheme(themeId);
    state = repo.getCustomThemes();
  }
}

/// Draft theme state for the Theme Editor.
final themeEditorProvider =
    NotifierProvider<ThemeEditorNotifier, LauncherThemeData>(
      ThemeEditorNotifier.new,
    );

class ThemeEditorNotifier extends Notifier<LauncherThemeData> {
  @override
  LauncherThemeData build() {
    return ref.read(activeLauncherThemeProvider);
  }

  void loadDraft(LauncherThemeData theme) {
    state = theme;
  }

  void updateColors({
    Color? backgroundTop,
    Color? backgroundBottom,
    Color? surface,
    Color? primaryText,
    Color? secondaryText,
    Color? neonGlow,
    Color? borderGlow,
  }) {
    state = state.copyWith(
      backgroundTop: backgroundTop,
      backgroundBottom: backgroundBottom,
      surface: surface,
      primaryText: primaryText,
      secondaryText: secondaryText,
      neonGlow: neonGlow,
      borderGlow: borderGlow,
    );
  }

  void updateDisplayFont(String font) {
    state = state.copyWith(displayFont: font);
  }

  void updateBodyFont(String font) {
    state = state.copyWith(bodyFont: font);
  }

  void updateIconStyle(String iconStyle) {
    state = state.copyWith(iconStyle: iconStyle);
  }

  void updateEffects({
    bool? showSunset,
    bool? showGrid,
    double? glowBlurRadius,
    double? gridOpacity,
    double? tileRadius,
  }) {
    state = state.copyWith(
      showSunset: showSunset,
      showGrid: showGrid,
      glowBlurRadius: glowBlurRadius,
      gridOpacity: gridOpacity,
      tileRadius: tileRadius,
    );
  }
}
