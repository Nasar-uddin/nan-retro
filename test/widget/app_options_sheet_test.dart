import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/presentation/providers/app_preferences_providers.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:nan_retro/features/launcher/presentation/widgets/app_options_sheet.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleApp = InstalledApp(
    packageName: 'com.example.notes',
    className: 'MainActivity',
    label: 'Notes',
  );

  Future<_Harness> pumpSheet(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = _FakeLauncherRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          launcherRepositoryProvider.overrideWithValue(fakeRepo),
          installedAppsProvider.overrideWith(
            () => _FakeInstalledAppsNotifier(const [sampleApp]),
          ),
        ],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showAppOptionsSheet(context, sampleApp),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ElevatedButton)),
    );
    return _Harness(container: container, repo: fakeRepo);
  }

  testWidgets('AppOptionsSheet shows all 5 actions and invokes info/uninstall', (
    tester,
  ) async {
    final harness = await pumpSheet(tester);

    expect(find.text(AppStrings.actionPin), findsOneWidget);
    expect(find.text(AppStrings.actionRename), findsOneWidget);
    expect(find.text(AppStrings.actionHide), findsOneWidget);
    expect(find.text(AppStrings.actionAppInfo), findsOneWidget);
    expect(find.text(AppStrings.actionUninstall), findsOneWidget);

    await tester.tap(find.text(AppStrings.actionAppInfo));
    await tester.pumpAndSettle();
    expect(harness.repo.lastAppInfoPackage, sampleApp.packageName);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.actionUninstall));
    await tester.pumpAndSettle();
    expect(harness.repo.lastUninstallPackage, sampleApp.packageName);
  });

  testWidgets('AppOptionsSheet renames and hides an app', (tester) async {
    final harness = await pumpSheet(tester);

    await tester.tap(find.text(AppStrings.actionRename));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Retro Notes');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(
      harness.container.read(renamedAppsProvider)[sampleApp.componentKey],
      'Retro Notes',
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.actionHide));
    await tester.pumpAndSettle();

    expect(
      harness.container.read(hiddenAppKeysProvider),
      contains(sampleApp.componentKey),
    );
  });
}

final class _Harness {
  _Harness({required this.container, required this.repo});
  final ProviderContainer container;
  final _FakeLauncherRepository repo;
}

final class _FakeInstalledAppsNotifier extends InstalledAppsNotifier {
  _FakeInstalledAppsNotifier(this._apps);
  final List<InstalledApp> _apps;

  @override
  Future<List<InstalledApp>> build() async => _apps;
}

final class _FakeLauncherRepository implements LauncherRepository {
  String? lastAppInfoPackage;
  String? lastUninstallPackage;

  @override
  Future<int> getBatteryLevel() async => 80;

  @override
  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  }) async =>
      null;

  @override
  Future<List<InstalledApp>> getInstalledApps() async => const [];

  @override
  Future<bool> isDefaultLauncher() async => false;

  @override
  Future<bool> launchApp({
    required String packageName,
    String? className,
  }) async =>
      true;

  @override
  Future<void> openAppInfo(String packageName) async {
    lastAppInfoPackage = packageName;
  }

  @override
  Future<void> requestDefaultLauncher() async {}

  @override
  Future<void> uninstallApp(String packageName) async {
    lastUninstallPackage = packageName;
  }

  @override
  Stream<AppChangeEvent> watchAppChanges() => const Stream.empty();
}
