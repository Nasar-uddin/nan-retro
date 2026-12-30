import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/channel_constants.dart';
import 'package:nan_retro/core/usecase/usecase.dart';
import 'package:nan_retro/features/launcher/data/datasources/launcher_platform_datasource.dart';
import 'package:nan_retro/features/launcher/data/models/app_change_event_model.dart';
import 'package:nan_retro/features/launcher/data/models/installed_app_model.dart';
import 'package:nan_retro/features/launcher/domain/entities/app_change_event.dart';
import 'package:nan_retro/features/launcher/domain/entities/installed_app.dart';
import 'package:nan_retro/features/launcher/domain/repositories/launcher_repository.dart';
import 'package:nan_retro/features/launcher/domain/usecases/get_installed_apps.dart';
import 'package:nan_retro/features/launcher/domain/usecases/launch_app.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';

final class _FakeLauncherRepository implements LauncherRepository {
  _FakeLauncherRepository(this.apps);

  List<InstalledApp> apps;
  final StreamController<AppChangeEvent> eventsController =
      StreamController<AppChangeEvent>.broadcast();
  String? lastLaunchedPackage;
  String? lastLaunchedClass;

  @override
  Future<List<InstalledApp>> getInstalledApps() async => apps;

  @override
  Future<Uint8List?> getAppIcon({
    required String packageName,
    String? className,
  }) async =>
      Uint8List.fromList([1, 2, 3]);

  @override
  Future<bool> launchApp({
    required String packageName,
    String? className,
  }) async {
    lastLaunchedPackage = packageName;
    lastLaunchedClass = className;
    return true;
  }

  @override
  Future<void> openAppInfo(String packageName) async {}

  @override
  Future<void> uninstallApp(String packageName) async {}

  @override
  Future<bool> isDefaultLauncher() async => true;

  @override
  Future<void> requestDefaultLauncher() async {}

  @override
  Future<int> getBatteryLevel() async => 72;

  @override
  Stream<AppChangeEvent> watchAppChanges() => eventsController.stream;

  void dispose() {
    eventsController.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InstalledAppModel', () {
    test('maps fields and trims whitespace', () {
      final model = InstalledAppModel.fromMap(<Object?, Object?>{
        'packageName': ' com.example.camera ',
        'className': ' com.example.camera.Main ',
        'label': ' Camera ',
      });

      final entity = model.toEntity();
      expect(entity.packageName, 'com.example.camera');
      expect(entity.className, 'com.example.camera.Main');
      expect(entity.label, 'Camera');
      expect(entity.componentKey, 'com.example.camera/com.example.camera.Main');
    });

    test('falls back to packageName when label is blank', () {
      final model = InstalledAppModel.fromMap(<Object?, Object?>{
        'packageName': 'com.example.notes',
        'className': 'com.example.notes.Main',
        'label': '   ',
      });

      expect(model.toEntity().label, 'com.example.notes');
    });
  });

  group('AppChangeEventModel', () {
    test('parses added, changed, and removed events', () {
      expect(
        AppChangeEventModel.tryFromMap(<Object?, Object?>{
          'type': 'added',
          'packageName': 'com.a',
        })?.toEntity(),
        const AppChangeEvent(type: AppChangeType.added, packageName: 'com.a'),
      );
      expect(
        AppChangeEventModel.tryFromMap(<Object?, Object?>{
          'type': 'changed',
          'packageName': 'com.b',
        })?.toEntity(),
        const AppChangeEvent(type: AppChangeType.changed, packageName: 'com.b'),
      );
      expect(
        AppChangeEventModel.tryFromMap(<Object?, Object?>{
          'type': 'removed',
          'packageName': 'com.c',
        })?.toEntity(),
        const AppChangeEvent(type: AppChangeType.removed, packageName: 'com.c'),
      );
    });

    test('returns null for malformed payloads', () {
      expect(AppChangeEventModel.tryFromMap(null), isNull);
      expect(AppChangeEventModel.tryFromMap('invalid'), isNull);
      expect(
        AppChangeEventModel.tryFromMap(<Object?, Object?>{
          'type': 'unknown',
          'packageName': 'com.a',
        }),
        isNull,
      );
      expect(
        AppChangeEventModel.tryFromMap(<Object?, Object?>{
          'type': 'added',
          'packageName': '',
        }),
        isNull,
      );
    });
  });

  group('LauncherPlatformDataSource', () {
    const channel = MethodChannel(ChannelConstants.appBridgeMethodChannel);
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        switch (call.method) {
          case ChannelConstants.methodListInstalledApps:
            return <Map<String, String>>[
              {
                'packageName': 'com.example.mail',
                'className': 'com.example.mail.Main',
                'label': 'Mail',
              },
              {
                'packageName': '',
                'className': 'bad',
                'label': 'Invalid',
              },
            ];
          case ChannelConstants.methodLaunchApp:
            return true;
          case ChannelConstants.methodGetBatteryLevel:
            return 84;
          default:
            return null;
        }
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('filters out entries without packageName', () async {
      final dataSource = LauncherPlatformDataSource();
      final apps = await dataSource.listInstalledApps();

      expect(apps.length, 1);
      expect(apps.first.packageName, 'com.example.mail');
      expect(apps.first.label, 'Mail');
    });

    test('passes packageName and className when launching app', () async {
      final dataSource = LauncherPlatformDataSource();
      final ok = await dataSource.launchApp(
        packageName: 'com.example.mail',
        className: 'com.example.mail.Main',
      );

      expect(ok, isTrue);
      expect(calls.single.method, ChannelConstants.methodLaunchApp);
      expect(calls.single.arguments, {
        ChannelConstants.argPackageName: 'com.example.mail',
        ChannelConstants.argClassName: 'com.example.mail.Main',
      });
    });

    test('returns battery level from channel', () async {
      final dataSource = LauncherPlatformDataSource();
      expect(await dataSource.getBatteryLevel(), 84);
    });
  });

  group('Launcher use cases and providers', () {
    test('GetInstalledApps and LaunchApp delegate to repository', () async {
      final repo = _FakeLauncherRepository(const [
        InstalledApp(
          packageName: 'com.example.maps',
          className: 'com.example.maps.Main',
          label: 'Maps',
        ),
      ]);
      addTearDown(repo.dispose);

      final apps = await GetInstalledApps(repo).call(const NoParams());
      expect(apps.single.label, 'Maps');

      final launched = await LaunchApp(repo).call(
        const LaunchAppParams(
          packageName: 'com.example.maps',
          className: 'com.example.maps.Main',
        ),
      );
      expect(launched, isTrue);
      expect(repo.lastLaunchedPackage, 'com.example.maps');
      expect(repo.lastLaunchedClass, 'com.example.maps.Main');
    });

    test('installedAppsProvider refreshes when app change event arrives', () async {
      final repo = _FakeLauncherRepository(const [
        InstalledApp(
          packageName: 'com.example.a',
          className: 'com.example.a.Main',
          label: 'Alpha',
        ),
      ]);
      addTearDown(repo.dispose);

      final container = ProviderContainer(
        overrides: [
          launcherRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final updatedCompleter = Completer<List<InstalledApp>>();
      final sub = container.listen<AsyncValue<List<InstalledApp>>>(
        installedAppsProvider,
        (prev, next) {
          final apps = next.value;
          if (apps != null && apps.length == 2 && !updatedCompleter.isCompleted) {
            updatedCompleter.complete(apps);
          }
        },
      );
      addTearDown(sub.close);

      final initial = await container.read(installedAppsProvider.future);
      expect(initial.map((a) => a.label), ['Alpha']);

      repo.apps = const [
        InstalledApp(
          packageName: 'com.example.a',
          className: 'com.example.a.Main',
          label: 'Alpha',
        ),
        InstalledApp(
          packageName: 'com.example.b',
          className: 'com.example.b.Main',
          label: 'Beta',
        ),
      ];
      repo.eventsController.add(
        const AppChangeEvent(
          type: AppChangeType.added,
          packageName: 'com.example.b',
        ),
      );

      final updated = await updatedCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      expect(updated.map((a) => a.label), ['Alpha', 'Beta']);
    });
  });
}
