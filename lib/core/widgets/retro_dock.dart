import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Floating dock container with theme-driven glowing border and translucent surface.
class RetroDock extends StatelessWidget {
  const RetroDock({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimensions.spaceMd,
      vertical: AppDimensions.spaceMd,
    ),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final borderRadius = BorderRadius.circular(retro.dockRadius);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: retro.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: retro.borderGlow,
          width: retro.borderWidth,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: retro.neonGlow.withValues(alpha: 0.35),
            blurRadius: retro.glowBlurRadius,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: children
            .map((child) => Expanded(child: child))
            .toList(growable: false),
      ),
    );
  }
}
