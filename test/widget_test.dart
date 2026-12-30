import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/app/app.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/home/presentation/screens/home_screen.dart';
import 'package:nan_retro/features/launcher/presentation/providers/launcher_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('NaNLauncherApp renders HomeScreen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          installedAppsProvider.overrideWith(() => _EmptyInstalledAppsNotifier()),
          batteryLevelProvider.overrideWith((ref) async => 75),
          currentTimeProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 30, 18, 14)),
          ),
        ],
        child: const NaNLauncherApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(AppStrings.batteryLabel), findsOneWidget);
  });

  testWidgets('AppRoutes renders fallback for unknown routes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          installedAppsProvider.overrideWith(() => _EmptyInstalledAppsNotifier()),
          batteryLevelProvider.overrideWith((ref) async => 75),
          currentTimeProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 12, 30, 18, 14)),
          ),
        ],
        child: const MaterialApp(
          initialRoute: '/unknown-route',
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pump();

    expect(find.text(AppStrings.routeNotFound), findsOneWidget);
  });
}

class _EmptyInstalledAppsNotifier extends InstalledAppsNotifier {
  @override
  Future<List<Never>> build() async => const [];
}
