import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/app_drawer/presentation/screens/app_drawer_screen.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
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
  Future<int> getBatteryLevel() async => 90;

  @override
  Stream<AppChangeEvent> watchAppChanges() => const Stream.empty();
}

void main() {
  const sampleApps = [
    InstalledApp(
      label: 'Camera',
      packageName: 'com.test.camera',
      className: 'MainActivity',
    ),
    InstalledApp(
      label: 'Browser',
      packageName: 'com.test.browser',
      className: 'MainActivity',
    ),
    InstalledApp(
      label: 'Alarm',
      packageName: 'com.test.alarm',
      className: 'MainActivity',
    ),
  ];

  testWidgets('AppDrawerScreen switches between Grid and A-Z List and saves mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository(sampleApps);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const AppDrawerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.allAppsTitle), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Alarm'), findsOneWidget);
    expect(find.text('Browser'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);

    // Switch to A-Z List view via 3-dot overflow menu.
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.viewModeList));
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(prefs.getString(StorageKeys.drawerViewMode), 'list');

    // Launch app from list view.
    await tester.tap(find.text('Browser'));
    await tester.pump();
    expect(fakeRepo.lastLaunchedPackage, 'com.test.browser');
  });

  testWidgets('AppDrawerScreen filters live, opens top result on Enter, and shows empty state',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository(sampleApps);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const AppDrawerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'cam');
    await tester.pumpAndSettle();

    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Alarm'), findsNothing);
    expect(find.text('Browser'), findsNothing);

    // Pressing Enter launches top matching app.
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(fakeRepo.lastLaunchedPackage, 'com.test.camera');

    // Empty state when no apps match.
    await tester.enterText(searchField, 'nonexistent');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noAppsFound), findsOneWidget);
  });
}
