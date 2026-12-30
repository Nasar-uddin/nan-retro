import 'package:flutter/material.dart';

/// Static color and filter constants for low-stimulation monochrome icons.
abstract final class AppColors {
  /// Matte black-charcoal fill behind monochrome app icons.
  static const Color monochromeTileFill = Color(0xFF141414);

  /// Subtle hairline border for monochrome app tiles.
  static const Color monochromeTileBorder = Color(0xFF5A5A5A);

  /// Soft white glyph color used when no app icon bytes are available.
  static const Color monochromeGlyph = Color(0xFFC8C8C8);

  /// Muted label opacity to reduce visual urgency on app names.
  static const double monochromeLabelOpacity = 0.78;

  /// Icon opacity applied over grayscale icons for a calm, flat look.
  static const double monochromeIconOpacity = 0.80;

  /// Border width for monochrome app tiles.
  static const double monochromeBorderWidth = 1.0;

  /// Scale factor for icon artwork inside the tile box.
  static const double monochromeIconScale = 0.56;

  /// Rec. 709 grayscale color matrix with slight contrast dampening.
  static const List<double> grayscaleMatrix = <double>[
    0.2126 * 0.90, 0.7152 * 0.90, 0.0722 * 0.90, 0, 8,
    0.2126 * 0.90, 0.7152 * 0.90, 0.0722 * 0.90, 0, 8,
    0.2126 * 0.90, 0.7152 * 0.90, 0.0722 * 0.90, 0, 8,
    0, 0, 0, 1, 0,
  ];
}
