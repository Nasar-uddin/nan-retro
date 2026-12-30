import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';

/// Computes WCAG 2.1 contrast ratios between foreground and background colors.
abstract final class CalculateContrast {
  /// Returns the contrast ratio in the range [1.0, 21.0].
  static double ratio(Color foreground, Color background) {
    final l1 = foreground.computeLuminance();
    final l2 = background.computeLuminance();
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Returns `true` when [ratio] falls below [threshold] (default 4.5:1 AA).
  static bool isLowContrast(
    Color foreground,
    Color background, {
    double threshold = ThemeKeys.minContrastRatio,
  }) {
    return ratio(foreground, background) < threshold;
  }

  /// Returns the worst (lowest) contrast ratio of [foreground] against both
  /// [backgroundTop] and [backgroundBottom].
  static double minAgainstGradient(
    Color foreground,
    Color backgroundTop,
    Color backgroundBottom,
  ) {
    return math.min(
      ratio(foreground, backgroundTop),
      ratio(foreground, backgroundBottom),
    );
  }
}
