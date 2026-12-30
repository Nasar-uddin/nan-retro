import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/app/router/app_routes.dart';

/// Root widget for NaN Launcher.
class NaNLauncherApp extends ConsumerWidget {
  const NaNLauncherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
