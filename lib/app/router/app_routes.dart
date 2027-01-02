import 'package:flutter/material.dart';

import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/features/app_drawer/presentation/screens/app_drawer_screen.dart';
import 'package:nan_retro/features/home/presentation/screens/home_screen.dart';
import 'package:nan_retro/features/settings/presentation/screens/settings_screen.dart';
import 'package:nan_retro/features/theme/presentation/screens/theme_editor_screen.dart';
import 'package:nan_retro/features/theme/presentation/screens/theme_gallery_screen.dart';

/// Centralized route name constants and route generation.
abstract final class AppRoutes {
  static const String home = '/';
  static const String appDrawer = '/app-drawer';
  static const String settings = '/settings';
  static const String themeGallery = '/theme-gallery';
  static const String themeEditor = '/theme-editor';
  static const String onboarding = '/onboarding';

  /// Generates routes for the application.
  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const HomeScreen(),
        );
      case appDrawer:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const AppDrawerScreen(),
        );
      case settings:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const SettingsScreen(),
        );
      case themeGallery:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const ThemeGalleryScreen(),
        );
      case themeEditor:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const ThemeEditorScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: routeSettings,
          builder: (_) => const Scaffold(
            body: Center(
              child: Text(AppStrings.routeNotFound),
            ),
          ),
        );
    }
  }
}
