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

/// Main retro home screen with clock, date, battery, favorites grid,
/// labelled dock, and swipe-up gesture to open the App Drawer.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  double _dragDistance = 0;
  bool _drawerOpening = false;

  void _openAppDrawer() {
    if (_drawerOpening || !mounted) return;
    _drawerOpening = true;
    Navigator.of(context)
        .pushNamed(AppRoutes.appDrawer)
        .whenComplete(() {
          _drawerOpening = false;
        });
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    _dragDistance = 0;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    _dragDistance += details.primaryDelta ?? 0;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -AppConstants.swipeUpVelocityThreshold ||
        _dragDistance < -AppConstants.swipeUpDistanceThreshold) {
      _openAppDrawer();
    }
    _dragDistance = 0;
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
            child: SafeArea(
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
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: layout.favoritesColumns,
                          mainAxisSpacing: AppDimensions.spaceLg,
                          crossAxisSpacing: AppDimensions.spaceSm,
                          mainAxisExtent: AppDimensions.dockHeight,
                        ),
                        itemBuilder: (context, index) {
                          return LauncherAppTile(
                            app: favorites[index],
                            colorIndex: index,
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
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
