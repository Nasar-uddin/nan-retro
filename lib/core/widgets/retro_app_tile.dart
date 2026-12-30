import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_colors.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/widgets/monochrome_app_icon.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Monochrome, low-stimulation rounded-square app tile with black-and-white
/// icon artwork and muted label below.
class RetroAppTile extends StatelessWidget {
  const RetroAppTile({
    super.key,
    required this.label,
    this.icon,
    this.iconBytes,
    this.colorIndex = 0,
    this.accentColor,
    this.onTap,
    this.onLongPress,
    this.tileSize = AppDimensions.appTileSize,
    this.showLabel = true,
  });

  final String label;
  final IconData? icon;
  final Uint8List? iconBytes;
  final int colorIndex;
  final Color? accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double tileSize;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(retro.tileRadius);

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: borderRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceXxs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MonochromeAppIcon(
                size: tileSize,
                borderRadius: borderRadius,
                iconBytes: iconBytes,
                fallbackIcon: icon,
              ),
              if (showLabel) ...[
                const SizedBox(height: AppDimensions.spaceSm),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textTheme.labelMedium?.copyWith(
                    color: retro.primaryText.withValues(
                      alpha: AppColors.monochromeLabelOpacity,
                    ),
                    fontFamily: retro.bodyFont,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
