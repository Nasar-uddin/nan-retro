import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';

/// Contract for persisting launcher gesture preferences.
abstract interface class SettingsRepository {
  GestureSettings getGestureSettings();
  Future<void> saveSwipeUpAction(LauncherGestureAction action);
  Future<void> saveSwipeDownAction(LauncherGestureAction action);
  Future<void> saveDoubleTapAction(LauncherGestureAction action);
}
