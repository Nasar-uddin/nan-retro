import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:nan_retro/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/domain/repositories/settings_repository.dart';

/// Provides the Settings local data source.
final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>((ref) {
  return SettingsLocalDataSource(ref.watch(sharedPreferencesProvider));
});

/// Provides the Settings repository.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider));
});

/// Persisted Home screen gesture bindings.
final gestureSettingsProvider =
    NotifierProvider<GestureSettingsNotifier, GestureSettings>(
  GestureSettingsNotifier.new,
);

class GestureSettingsNotifier extends Notifier<GestureSettings> {
  @override
  GestureSettings build() {
    return ref.watch(settingsRepositoryProvider).getGestureSettings();
  }

  Future<void> setSwipeUp(LauncherGestureAction action) async {
    if (state.swipeUp == action) return;
    await ref.read(settingsRepositoryProvider).saveSwipeUpAction(action);
    state = state.copyWith(swipeUp: action);
  }

  Future<void> setSwipeDown(LauncherGestureAction action) async {
    if (state.swipeDown == action) return;
    await ref.read(settingsRepositoryProvider).saveSwipeDownAction(action);
    state = state.copyWith(swipeDown: action);
  }

  Future<void> setDoubleTap(LauncherGestureAction action) async {
    if (state.doubleTap == action) return;
    await ref.read(settingsRepositoryProvider).saveDoubleTapAction(action);
    state = state.copyWith(doubleTap: action);
  }
}
