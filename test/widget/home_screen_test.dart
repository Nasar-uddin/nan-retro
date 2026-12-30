import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/core/widgets/retro_dock.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/home/presentation/screens/home_screen.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLauncherRepository implements LauncherRepository {
  _FakeLauncherRepository(this.apps);

  final List<InstalledApp> apps;
  String? lastLaunchedPackage;

  @override
  Future<List<InstalledApp>> getInstalledApps() async => apps;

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
  }) async {
    lastLaunchedPackage = packageName;
    return true;
  }

  @override
  Future<bool> openAppInfo(String packageName) async => true;

  @override
  Future<bool> uninstallApp(String packageName) async => true;

  @override
  Future<bool> isDefaultLauncher() async => false;

  @override
  Future<bool> requestDefaultLauncher() async => true;

  @override
  Future<int> getBatteryLevel() async => 82;

  @override
  Stream<AppChangeEvent> watchAppChanges() => const Stream.empty();
}

void main() {
  final sampleApps = [
    const InstalledApp(
      label: 'Files',
      packageName: 'com.test.files',
      className: 'MainActivity',
    ),
    const InstalledApp(
      label: 'Camera',
      packageName: 'com.test.camera',
      className: 'MainActivity',
    ),
    const InstalledApp(
      label: 'Chrome',
      packageName: 'com.android.chrome',
      className: 'MainActivity',
    ),
    const InstalledApp(
      label: 'Messages',
      packageName: 'com.test.messages',
      className: 'MainActivity',
    ),
    const InstalledApp(
      label: 'Phone',
      packageName: 'com.test.dialer',
      className: 'MainActivity',
    ),
    for (var i = 1; i <= 7; i++)
      InstalledApp(
        label: 'App $i',
        packageName: 'com.test.app$i',
        className: 'MainActivity',
      ),
  ];

  testWidgets('HomeScreen shows clock, date, battery, icon-only dock, and labeled favorites',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository(sampleApps);
    final fixedTime = DateTime(2026, 12, 30, 18, 14);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
          currentTimeProvider.overrideWith((ref) => Stream.value(fixedTime)),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WED · 30 DEC'), findsOneWidget);
    expect(find.text('18:14'), findsOneWidget);
    expect(find.text(AppStrings.batteryLabel), findsOneWidget);
    expect(find.text('82%'), findsOneWidget);

    // Primary dock apps (Call, Message, Browser, Camera) hide visible labels.
    expect(find.text('Phone'), findsNothing);
    expect(find.text('Messages'), findsNothing);
    expect(find.text('Chrome'), findsNothing);
    expect(find.text('Camera'), findsNothing);

    // Dock tiles remain accessible and launch on tap.
    await tester.tap(find.bySemanticsLabel('Phone'));
    await tester.pump();
    expect(fakeRepo.lastLaunchedPackage, 'com.test.dialer');

    // Favorites show labels for remaining apps.
    expect(find.text('Files'), findsOneWidget);
    expect(find.text('App 1'), findsOneWidget);
    expect(find.text('App 7'), findsOneWidget);

    // Primary dock sits pinned at bottom of the viewport.
    final dockBottom = tester.getBottomLeft(find.byType(RetroDock)).dy;
    expect(dockBottom, closeTo(915 - AppDimensions.spaceSm, 0.5));
  });

  testWidgets('Swiping up on HomeScreen navigates to App Drawer route',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository(sampleApps);
    var drawerOpened = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
          currentTimeProvider
              .overrideWith((ref) => Stream.value(DateTime(2026, 12, 30, 18, 14))),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const HomeScreen(),
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.appDrawer) {
              drawerOpened = true;
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const Scaffold(body: Text('Drawer')),
              );
            }
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.byType(HomeScreen), const Offset(0, -300), 1000);
    await tester.pumpAndSettle();

    expect(drawerOpened, isTrue);
  });

  testWidgets('Back stays on Home and returns to Home from AppDrawer',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository(sampleApps);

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

    // Back on Home stays on Home.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    // Swipe up to open real AppDrawerScreen, then Back returns to Home.
    await tester.fling(find.byType(HomeScreen), const Offset(0, -300), 1000);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.allAppsTitle), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(AppStrings.allAppsTitle), findsNothing);
  });
}
