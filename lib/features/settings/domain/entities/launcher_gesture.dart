import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/app_strings.dart';

/// Actions that can be bound to Home screen touch gestures.
enum LauncherGestureAction {
  none(
    storageValue: AppConstants.gestureNone,
    label: AppStrings.gestureNoneLabel,
  ),
  openAppDrawer(
    storageValue: AppConstants.gestureOpenAppDrawer,
    label: AppStrings.gestureOpenAppDrawerLabel,
  ),
  openSettings(
    storageValue: AppConstants.gestureOpenSettings,
    label: AppStrings.gestureOpenSettingsLabel,
  ),
  openThemeGallery(
    storageValue: AppConstants.gestureOpenThemeGallery,
    label: AppStrings.gestureOpenThemeGalleryLabel,
  );

  const LauncherGestureAction({
    required this.storageValue,
    required this.label,
  });

  final String storageValue;
  final String label;

  /// Parses a persisted gesture identifier, falling back to [fallback] when
  /// missing or unrecognized.
  static LauncherGestureAction fromStorage(
    String? raw, {
    LauncherGestureAction fallback = LauncherGestureAction.none,
  }) {
    for (final action in LauncherGestureAction.values) {
      if (action.storageValue == raw) {
        return action;
      }
    }
    return fallback;
  }
}

/// Immutable Home screen gesture bindings.
final class GestureSettings {
  const GestureSettings({
    this.swipeUp = LauncherGestureAction.openAppDrawer,
    this.swipeDown = LauncherGestureAction.none,
    this.doubleTap = LauncherGestureAction.none,
  });

  final LauncherGestureAction swipeUp;
  final LauncherGestureAction swipeDown;
  final LauncherGestureAction doubleTap;

  static const GestureSettings defaults = GestureSettings();

  GestureSettings copyWith({
    LauncherGestureAction? swipeUp,
    LauncherGestureAction? swipeDown,
    LauncherGestureAction? doubleTap,
  }) {
    return GestureSettings(
      swipeUp: swipeUp ?? this.swipeUp,
      swipeDown: swipeDown ?? this.swipeDown,
      doubleTap: doubleTap ?? this.doubleTap,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GestureSettings &&
        other.swipeUp == swipeUp &&
        other.swipeDown == swipeDown &&
        other.doubleTap == doubleTap;
  }

  @override
  int get hashCode => Object.hash(swipeUp, swipeDown, doubleTap);
}
