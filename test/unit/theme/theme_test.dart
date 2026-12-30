import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:nan_retro/features/theme/data/models/launcher_theme_model.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';
import 'package:nan_retro/features/theme/presentation/app_theme_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LauncherThemeModel JSON parsing', () {
    test('round-trips a valid theme JSON payload', () {
      const original = LauncherThemeData.defaultSynthwave;
      final jsonString = const LauncherThemeModel(original).toJsonString();
      final parsed = LauncherThemeModel.fromJsonString(jsonString);

      expect(parsed.id, original.id);
      expect(parsed.name, original.name);
      expect(parsed.backgroundTop, original.backgroundTop);
      expect(parsed.backgroundBottom, original.backgroundBottom);
      expect(parsed.neonGlow, original.neonGlow);
      expect(parsed.displayFont, ThemeKeys.fontDisplayMonoton);
      expect(parsed.bodyFont, ThemeKeys.fontBodySpaceMono);
      expect(parsed.tileAccents.length, 4);
      expect(parsed.sunsetColors.length, 6);
      expect(parsed.tileRadius, original.tileRadius);
      expect(parsed.dockRadius, original.dockRadius);
      expect(parsed.showSunset, isTrue);
      expect(parsed.showGrid, isTrue);
    });

    test('falls back to Synthwave on malformed JSON', () {
      final parsed = LauncherThemeModel.fromJsonString('{ not valid json');
      expect(parsed.id, LauncherThemeData.defaultSynthwave.id);
      expect(parsed.neonGlow, LauncherThemeData.defaultSynthwave.neonGlow);
    });

    test('falls back field-by-field for invalid colors and missing sections', () {
      final partial = jsonEncode(<String, Object?>{
        ThemeKeys.id: 'custom',
        ThemeKeys.name: 'Custom Retro',
        ThemeKeys.colors: <String, Object?>{
          ThemeKeys.backgroundTop: 'not-a-hex-color',
          ThemeKeys.neonGlow: '#00FF88',
        },
      });

      final parsed = LauncherThemeModel.fromJsonString(partial);
      expect(parsed.id, 'custom');
      expect(parsed.name, 'Custom Retro');
      expect(
        parsed.backgroundTop,
        LauncherThemeData.defaultSynthwave.backgroundTop,
      );
      expect(parsed.neonGlow, const Color(0xFF00FF88));
      expect(parsed.displayFont, ThemeKeys.fontDisplayMonoton);
    });
  });

  group('RetroThemeExtension and AppThemeBuilder', () {
    test('cycles tile accent colors across indices', () {
      final ext = RetroThemeExtension.fromLauncherTheme(
        LauncherThemeData.defaultSynthwave,
      );
      expect(ext.tileAccentAt(0), ext.tileAccentAt(4));
      expect(ext.tileAccentAt(1), isNot(equals(ext.tileAccentAt(0))));
    });

    test('AppThemeBuilder attaches RetroThemeExtension and fonts', () {
      final theme = AppThemeBuilder.build(LauncherThemeData.defaultSynthwave);
      final ext = theme.extension<RetroThemeExtension>();

      expect(ext, isNotNull);
      expect(ext!.displayFont, ThemeKeys.fontDisplayMonoton);
      expect(ext.bodyFont, ThemeKeys.fontBodySpaceMono);
      expect(theme.textTheme.displayLarge?.fontFamily, ThemeKeys.fontDisplayMonoton);
      expect(theme.textTheme.bodyMedium?.fontFamily, ThemeKeys.fontBodySpaceMono);
    });
  });

  group('ThemeLocalDataSource', () {
    test('loads synthwave.json asset and persists active theme ID', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = ThemeLocalDataSource(sharedPreferences: prefs);

      expect(dataSource.getActiveThemeId(), ThemeKeys.idSynthwave);

      final loaded = await dataSource.loadThemeById(ThemeKeys.idSynthwave);
      expect(loaded.id, ThemeKeys.idSynthwave);
      expect(loaded.name, 'Synthwave');

      await dataSource.setActiveThemeId(ThemeKeys.idCrt);
      expect(dataSource.getActiveThemeId(), ThemeKeys.idCrt);
    });

    test('loads all five built-in themes with distinct IDs and styles', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = ThemeLocalDataSource(sharedPreferences: prefs);

      final themes = await dataSource.loadAllBuiltInThemes();
      expect(themes.length, 5);
      expect(
        themes.map((t) => t.id).toList(),
        <String>[
          ThemeKeys.idSynthwave,
          ThemeKeys.idArcade8Bit,
          ThemeKeys.idCrt,
          ThemeKeys.idHandheldLcd,
          ThemeKeys.idDesktop90s,
        ],
      );
      expect(
        themes.map((t) => t.name).toList(),
        <String>[
          'Synthwave',
          '8-bit Arcade',
          'CRT',
          'Handheld LCD',
          'Desktop 90s',
        ],
      );
      expect(themes.map((t) => t.backgroundTop).toSet().length, 5);
      expect(themes[1].showSunset, isFalse);
      expect(themes[1].showGrid, isTrue);
      expect(themes[2].neonGlow, const Color(0xFF39FF14));
      expect(themes[3].glowBlurRadius, 0.0);
      expect(themes[3].showGrid, isFalse);
      expect(themes[4].tileRadius, 2.0);
      expect(themes[4].showSunset, isFalse);
    });

    test('falls back to Synthwave for unknown theme ID', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = ThemeLocalDataSource(sharedPreferences: prefs);

      final loaded = await dataSource.loadThemeById('non_existent_theme');
      expect(loaded.id, ThemeKeys.idSynthwave);
    });
  });
}
