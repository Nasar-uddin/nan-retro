import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/widgets/retro_dock.dart';
import 'package:nan_retro/core/widgets/retro_sunset_background.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/home/presentation/widgets/launcher_app_tile.dart';
import 'package:nan_retro/features/home/presentation/widgets/retro_clock_header.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/launcher/presentation/widgets/app_options_sheet.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/presentation/providers/settings_providers.dart';

/// Main retro home screen with clock, date, battery, favorites grid,
/// icon-only dock, and configurable swipe/tap gestures.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  double _dragDistance = 0;
  bool _routeOpening = false;

  void _pushRoute(String routeName) {
    if (_routeOpening || !mounted) return;
    _routeOpening = true;
    Navigator.of(context)
        .pushNamed(routeName)
        .whenComplete(() {
          _routeOpening = false;
        });
  }

  void _executeGestureAction(LauncherGestureAction action) {
    switch (action) {
      case LauncherGestureAction.none:
        return;
      case LauncherGestureAction.openAppDrawer:
        _pushRoute(AppRoutes.appDrawer);
      case LauncherGestureAction.openSettings:
        _pushRoute(AppRoutes.settings);
      case LauncherGestureAction.openThemeGallery:
        _pushRoute(AppRoutes.themeGallery);
    }
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    _dragDistance = 0;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    _dragDistance += details.primaryDelta ?? 0;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final gestures = ref.read(gestureSettingsProvider);
    if (velocity < -AppConstants.swipeUpVelocityThreshold ||
        _dragDistance < -AppConstants.swipeUpDistanceThreshold) {
      _executeGestureAction(gestures.swipeUp);
    } else if (velocity > AppConstants.swipeDownVelocityThreshold ||
        _dragDistance > AppConstants.swipeDownDistanceThreshold) {
      _executeGestureAction(gestures.swipeDown);
    }
    _dragDistance = 0;
  }

  void _handleDoubleTap() {
    final gestures = ref.read(gestureSettingsProvider);
    _executeGestureAction(gestures.doubleTap);
  }

  void _handleBackgroundLongPress() {
    _pushRoute(AppRoutes.settings);
  }

  @override
  Widget build(BuildContext context) {
    final currentTime = ref.watch(currentTimeProvider).value ?? DateTime.now();
    final batteryLevel = ref.watch(batteryLevelProvider).value;
    final layout = ref.watch(homeLayoutProvider);
    final favorites = ref.watch(homeFavoritesProvider);
    final dockApps = ref.watch(homeDockAppsProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: _handleVerticalDragStart,
          onVerticalDragUpdate: _handleVerticalDragUpdate,
          onVerticalDragEnd: _handleVerticalDragEnd,
          child: RetroSunsetBackground(
            horizonFraction: AppDimensions.homeHorizonFraction,
            gridHeightFraction: AppDimensions.homeGridHeightFraction,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: _handleDoubleTap,
                    onLongPress: _handleBackgroundLongPress,
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.spaceLg,
                      AppDimensions.spaceMd,
                      AppDimensions.spaceLg,
                      AppDimensions.spaceSm,
                    ),
                    child: Column(
                      children: [
                        const Spacer(flex: 1),
                        RetroClockHeader(
                          currentTime: currentTime,
                          batteryLevel: batteryLevel,
                        ),
                        const Spacer(flex: 4),
                        if (favorites.isNotEmpty)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: favorites.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: layout.favoritesColumns,
                              mainAxisSpacing: AppDimensions.spaceLg,
                              crossAxisSpacing: AppDimensions.spaceSm,
                              mainAxisExtent: AppDimensions.dockHeight,
                            ),
                            itemBuilder: (context, index) {
                              final app = favorites[index];
                              return LauncherAppTile(
                                app: app,
                                colorIndex: index,
                                onLongPress: () =>
                                    showAppOptionsSheet(context, app),
                              );
                            },
                          ),
                        if (favorites.isNotEmpty && dockApps.isNotEmpty)
                          const SizedBox(height: AppDimensions.spaceLg),
                        if (dockApps.isNotEmpty)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: RetroDock(
                              children: [
                                for (var i = 0; i < dockApps.length; i++)
                                  LauncherAppTile(
                                    app: dockApps[i],
                                    colorIndex: i,
                                    showLabel: false,
                                    onLongPress: () => showAppOptionsSheet(
                                      context,
                                      dockApps[i],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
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
