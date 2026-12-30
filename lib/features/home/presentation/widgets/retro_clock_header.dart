import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_constants.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/features/home/presentation/providers/home_providers.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Displays the uppercase date, glowing Monoton clock, and battery pill.
class RetroClockHeader extends StatelessWidget {
  const RetroClockHeader({
    super.key,
    required this.currentTime,
    required this.batteryLevel,
  });

  final DateTime currentTime;
  final int? batteryLevel;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasBattery = batteryLevel != null && batteryLevel! >= 0;
    final clampedBattery = hasBattery ? batteryLevel!.clamp(0, 100) : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatRetroDate(currentTime),
          textAlign: TextAlign.center,
          style: textTheme.labelLarge?.copyWith(
            fontFamily: retro.bodyFont,
            color: retro.primaryText,
            letterSpacing: 2.2,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatRetroTime(currentTime),
            textAlign: TextAlign.center,
            style: textTheme.displayLarge?.copyWith(
              fontFamily: retro.displayFont,
              fontSize: AppDimensions.homeClockFontSize,
              color: retro.primaryText,
              height: 1.05,
              shadows: <Shadow>[
                Shadow(
                  color: retro.neonGlow.withValues(alpha: 0.75),
                  blurRadius: retro.glowBlurRadius,
                ),
                Shadow(
                  color: retro.neonGlow.withValues(alpha: 0.35),
                  blurRadius: retro.glowBlurRadius * 1.8,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        Semantics(
          label: hasBattery
              ? '${AppStrings.batteryLabel} $clampedBattery%'
              : '${AppStrings.batteryLabel} ${AppConstants.batteryUnavailable}',
          child: Container(
            height: AppDimensions.batteryPillHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMd,
            ),
            decoration: BoxDecoration(
              color: retro.surface.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(retro.batteryRadius),
              border: Border.all(
                color: retro.borderGlow.withValues(alpha: 0.7),
                width: retro.borderWidth * 0.85,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.batteryLabel,
                  style: textTheme.labelSmall?.copyWith(
                    fontFamily: retro.bodyFont,
                    color: retro.primaryText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                Container(
                  width: AppDimensions.batteryBarWidth,
                  height: AppDimensions.batteryBarHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(retro.batteryRadius),
                    border: Border.all(
                      color: retro.secondaryText.withValues(alpha: 0.65),
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: hasBattery ? clampedBattery / 100 : 0,
                    child: Container(color: retro.neonGlow),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                Text(
                  hasBattery
                      ? '$clampedBattery%'
                      : AppConstants.batteryUnavailable,
                  style: textTheme.labelSmall?.copyWith(
                    fontFamily: retro.bodyFont,
                    color: retro.primaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
