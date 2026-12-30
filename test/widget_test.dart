import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/app/app.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('NaNLauncherApp renders placeholder HomeScreen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const NaNLauncherApp(),
      ),
    );

    expect(find.text(AppStrings.homePlaceholderTitle), findsOneWidget);
    expect(find.text(AppStrings.homePlaceholderSubtitle), findsOneWidget);
  });

  testWidgets('AppRoutes renders fallback for unknown routes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        initialRoute: '/unknown-route',
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text(AppStrings.routeNotFound), findsOneWidget);
  });
}
