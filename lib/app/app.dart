import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/app/router/app_routes.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/features/theme/presentation/providers/theme_providers.dart';

/// Root widget for NaN Launcher.
class NaNLauncherApp extends ConsumerWidget {
  const NaNLauncherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(flutterThemeDataProvider);

    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: theme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
