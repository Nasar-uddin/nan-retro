import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/widgets/monochrome_app_icon.dart';
import 'package:nan_retro/core/widgets/retro_app_tile.dart';
import 'package:nan_retro/core/widgets/retro_dock.dart';
import 'package:nan_retro/core/widgets/retro_search_bar.dart';
import 'package:nan_retro/core/widgets/retro_sunset_background.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppThemeBuilder.build(LauncherThemeData.defaultSynthwave),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('RetroAppTile renders label, icon, and handles tap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        RetroAppTile(
          label: 'Camera',
          icon: Icons.camera_alt_outlined,
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.text('Camera'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);

    await tester.tap(find.text('Camera'));
    await tester.pump();
    expect(tapped, isTrue);
    expect(find.byType(MonochromeAppIcon), findsOneWidget);
  });

  testWidgets('MonochromeAppIcon applies grayscale filter to icon bytes', (tester) async {
    // 1x1 transparent PNG.
    final pngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );

    await tester.pumpWidget(
      _wrap(
        RetroAppTile(
          label: 'Browser',
          iconBytes: pngBytes,
        ),
      ),
    );

    expect(find.byType(ColorFiltered), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('RetroDock renders all child tiles', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const RetroDock(
          children: [
            RetroAppTile(label: 'Phone', icon: Icons.phone_outlined),
            RetroAppTile(label: 'Messages', icon: Icons.message_outlined),
          ],
        ),
      ),
    );

    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
  });

  testWidgets('RetroSearchBar filters input and opens overflow menu', (tester) async {
    String? latestQuery;
    String? selectedMenu;

    await tester.pumpWidget(
      _wrap(
        RetroSearchBar(
          onChanged: (value) => latestQuery = value,
          onMenuSelected: (value) => selectedMenu = value,
          menuItems: const [
            PopupMenuItem<String>(
              value: 'grid',
              child: Text(AppStrings.viewModeGrid),
            ),
            PopupMenuItem<String>(
              value: 'list',
              child: Text(AppStrings.viewModeList),
            ),
          ],
        ),
      ),
    );

    expect(find.text(AppStrings.searchAppsHint), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'maps');
    expect(latestQuery, 'maps');

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.viewModeList));
    await tester.pumpAndSettle();

    expect(selectedMenu, 'list');
  });

  testWidgets('RetroSunsetBackground renders child content', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const RetroSunsetBackground(
          child: Center(child: Text('Retro Sky')),
        ),
      ),
    );

    expect(find.text('Retro Sky'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
