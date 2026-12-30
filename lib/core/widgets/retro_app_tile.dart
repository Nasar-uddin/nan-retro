import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Theme-aware rounded-square retro app tile with accent fill, drop shadow,
/// monochrome glyph (or real app icon bytes), and centered label below.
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
  });

  final String label;
  final IconData? icon;
  final Uint8List? iconBytes;
  final int colorIndex;
  final Color? accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;
    final resolvedAccent = accentColor ?? retro.tileAccentAt(colorIndex);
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
              Container(
                width: tileSize,
                height: tileSize,
                decoration: BoxDecoration(
                  color: resolvedAccent,
                  borderRadius: borderRadius,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.42),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: _buildIcon(retro),
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: retro.primaryText,
                  fontFamily: retro.bodyFont,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(RetroThemeExtension retro) {
    if (iconBytes != null && iconBytes!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(retro.tileRadius * 0.65),
        child: Image.memory(
          iconBytes!,
          width: tileSize * 0.62,
          height: tileSize * 0.62,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      );
    }

    return Icon(
      icon ?? Icons.apps_rounded,
      size: tileSize * 0.5,
      color: retro.iconGlyph,
    );
  }
}
