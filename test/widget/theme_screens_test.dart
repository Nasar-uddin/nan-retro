import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/core/di/core_providers.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
import 'package:nan_retro/features/theme/presentation/providers/theme_providers.dart';
import 'package:nan_retro/features/theme/presentation/screens/theme_editor_screen.dart';
import 'package:nan_retro/features/theme/presentation/screens/theme_gallery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> createPrefs() async {
    SharedPreferences.setMockInitialValues({});
    return SharedPreferences.getInstance();
  }

  testWidgets('ThemeGalleryScreen lists built-in themes and applies on tap', (
    tester,
  ) async {
    final prefs = await createPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const ThemeGalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Synthwave'), findsOneWidget);
    expect(find.text('8-bit Arcade'), findsOneWidget);
    expect(find.text('CRT'), findsOneWidget);
    expect(find.text('Handheld LCD'), findsOneWidget);
    expect(find.text('Desktop 90s'), findsOneWidget);
    expect(find.text(AppStrings.activeBadge), findsOneWidget);

    await tester.tap(find.text('CRT'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ThemeGalleryScreen)),
    );
    expect(container.read(activeLauncherThemeProvider).id, ThemeKeys.idCrt);
  });

  testWidgets('ThemeEditorScreen warns on low contrast and saves custom theme', (
    tester,
  ) async {
    final prefs = await createPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
          home: const ThemeEditorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('low_contrast_warning_banner')), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ThemeEditorScreen)),
    );
    container.read(themeEditorProvider.notifier).updateColors(
          backgroundTop: Colors.black,
          backgroundBottom: Colors.black,
          primaryText: const Color(0xFF1A1A1A),
        );
    await tester.pump();

    expect(
      find.byKey(const Key('low_contrast_warning_banner')),
      findsOneWidget,
    );

    final saveButton = find.text(AppStrings.saveAsMyTheme);
    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Night Terminal');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    final customThemes = container.read(customThemesProvider);
    expect(customThemes.length, 1);
    expect(customThemes.first.name, 'Night Terminal');
    expect(
      container.read(activeLauncherThemeProvider).id,
      customThemes.first.id,
    );
  });
}
