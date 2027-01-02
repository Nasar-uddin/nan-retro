import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/app_drawer/presentation/providers/app_drawer_providers.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/home/presentation/screens/home_screen.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/settings/domain/entities/launcher_gesture.dart';
import 'package:nan_retro/features/settings/presentation/providers/settings_providers.dart';
import 'package:nan_retro/features/settings/presentation/screens/settings_screen.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLauncherRepository implements LauncherRepository {
  bool requestedDefaultLauncher = false;

  @override
  Future<List<InstalledApp>> getInstalledApps() async => const [];

  @override
  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  }) async =>
      null;

  @override
  Future<bool> launchApp({
    required String packageName,
    String? className,
  }) async =>
      true;

  @override
  Future<bool> openAppInfo(String packageName) async => true;

  @override
  Future<bool> uninstallApp(String packageName) async => true;

  @override
  Future<bool> isDefaultLauncher() async => false;

  @override
  Future<bool> requestDefaultLauncher() async {
    requestedDefaultLauncher = true;
    return true;
  }

  @override
  Future<int> getBatteryLevel() async => 75;

  @override
  Stream<AppChangeEvent> watchAppChanges() => const Stream.empty();
}

void main() {
  testWidgets('SettingsScreen updates layout, gestures, navigation, and default launcher',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository();
    final navigatedRoutes = <String>[];

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        launcherRepositoryProvider.overrideWithValue(fakeRepo),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const SettingsScreen(),
          onGenerateRoute: (settings) {
            navigatedRoutes.add(settings.name ?? '');
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => Scaffold(body: Text('Route: ${settings.name}')),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Theme Gallery and Theme Editor.
    await tester.tap(find.byKey(const Key('settings_theme_gallery_tile')));
    await tester.pumpAndSettle();
    expect(navigatedRoutes, contains(AppRoutes.themeGallery));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings_theme_editor_tile')));
    await tester.pumpAndSettle();
    expect(navigatedRoutes, contains(AppRoutes.themeEditor));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Increment layout steppers.
    await tester.tap(find.byKey(const Key('favorites_columns_increment')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('favorites_rows_increment')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dock_slots_decrement')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('drawer_columns_increment')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('drawer_columns_increment')));
    await tester.pumpAndSettle();

    expect(container.read(homeLayoutProvider).favoritesColumns, 5);
    expect(container.read(homeLayoutProvider).favoritesRows, 3);
    expect(container.read(homeLayoutProvider).dockSlots, 3);
    expect(container.read(drawerColumnsProvider), 5);

    // Update swipe-down gesture.
    await tester.scrollUntilVisible(
      find.byKey(const Key('gesture_swipe_down_dropdown')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('gesture_swipe_down_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.gestureOpenSettingsLabel).last);
    await tester.pumpAndSettle();

    expect(
      container.read(gestureSettingsProvider).swipeDown,
      LauncherGestureAction.openSettings,
    );

    // Trigger default launcher request.
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_default_launcher_tile')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('settings_default_launcher_tile')));
    await tester.pumpAndSettle();
    expect(fakeRepo.requestedDefaultLauncher, isTrue);
  });

  testWidgets('HomeScreen executes configured swipe down, double tap, and long press',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({
      StorageKeys.swipeDownAction: LauncherGestureAction.openThemeGallery.storageValue,
      StorageKeys.doubleTapAction: LauncherGestureAction.openSettings.storageValue,
    });
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository();
    final openedRoutes = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
          currentTimeProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 30, 18, 14)),
          ),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const HomeScreen(),
          onGenerateRoute: (settings) {
            openedRoutes.add(settings.name ?? '');
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => Scaffold(body: Text('Route: ${settings.name}')),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Swipe down opens Theme Gallery.
    await tester.fling(find.byType(HomeScreen), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(openedRoutes.last, AppRoutes.themeGallery);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Double tap opens Settings.
    final center = tester.getCenter(find.byType(HomeScreen));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(openedRoutes.last, AppRoutes.settings);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Long press on background opens Settings.
    openedRoutes.clear();
    await tester.longPressAt(center);
    await tester.pumpAndSettle();
    expect(openedRoutes, contains(AppRoutes.settings));
  });

  testWidgets('SettingsScreen opens from Home long-press and App Drawer menu via real routes',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
          currentTimeProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 30, 18, 14)),
          ),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          initialRoute: AppRoutes.home,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Long-press Home background opens real SettingsScreen.
    await tester.longPressAt(tester.getCenter(find.byType(HomeScreen)));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text(AppStrings.settingsTitle), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    // 2. Swipe up to App Drawer -> 3-dot menu -> Settings opens real SettingsScreen.
    await tester.fling(find.byType(HomeScreen), const Offset(0, -300), 1000);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.allAppsTitle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
