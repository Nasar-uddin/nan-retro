import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_colors.dart';

/// Shared monochrome, low-stimulation black-and-white app icon container.
///
/// Strips color from real app icons using a luminance grayscale filter and
/// frames them in a flat matte container to discourage compulsive tapping.
class MonochromeAppIcon extends StatelessWidget {
  const MonochromeAppIcon({
    super.key,
    required this.size,
    required this.borderRadius,
    this.iconBytes,
    this.fallbackIcon,
  });

  final double size;
  final BorderRadius borderRadius;
  final Uint8List? iconBytes;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final innerRadius = borderRadius * 0.65;
    final artworkSize = size * AppColors.monochromeIconScale;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.monochromeTileFill,
        borderRadius: borderRadius,
        border: Border.all(
          color: AppColors.monochromeTileBorder,
          width: AppColors.monochromeBorderWidth,
        ),
      ),
      alignment: Alignment.center,
      child: Opacity(
        opacity: AppColors.monochromeIconOpacity,
        child: iconBytes != null && iconBytes!.isNotEmpty
            ? ColorFiltered(
                colorFilter: const ColorFilter.matrix(
                  AppColors.grayscaleMatrix,
                ),
                child: ClipRRect(
                  borderRadius: innerRadius,
                  child: Image.memory(
                    iconBytes!,
                    width: artworkSize,
                    height: artworkSize,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                ),
              )
            : Icon(
                fallbackIcon ?? Icons.apps_rounded,
                size: artworkSize,
                color: AppColors.monochromeGlyph,
              ),
      ),
    );
  }
}
