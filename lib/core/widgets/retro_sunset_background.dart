import 'package:flutter/material.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Theme-aware retro sunset sky, striped semicircle, horizon line,
/// and perspective neon grid floor.
class RetroSunsetBackground extends StatelessWidget {
  const RetroSunsetBackground({
    super.key,
    required this.child,
    this.showSunset,
    this.showGrid,
    this.horizonFraction = 0.53,
    this.gridHeightFraction = 0.10,
  });

  final Widget child;

  /// Optional override; defaults to the active theme's `showSunset`.
  final bool? showSunset;

  /// Optional override; defaults to the active theme's `showGrid`.
  final bool? showGrid;

  /// Vertical fraction (0–1) where the horizon line sits.
  final double horizonFraction;

  /// Height of the perspective neon grid as a fraction of total height.
  final double gridHeightFraction;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final renderSunset = showSunset ?? retro.showSunset;
    final renderGrid = showGrid ?? retro.showGrid;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            retro.backgroundTop,
            retro.backgroundBottom,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (renderSunset || renderGrid)
            IgnorePointer(
              child: CustomPaint(
                painter: _RetroHorizonPainter(
                  sunsetColors: retro.sunsetColors,
                  horizonColor: retro.horizonLine,
                  gridColor: retro.gridLine,
                  gridOpacity: retro.gridOpacity,
                  borderWidth: retro.borderWidth,
                  showSunset: renderSunset,
                  showGrid: renderGrid,
                  horizonFraction: horizonFraction,
                  gridHeightFraction: gridHeightFraction,
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

final class _RetroHorizonPainter extends CustomPainter {
  const _RetroHorizonPainter({
    required this.sunsetColors,
    required this.horizonColor,
    required this.gridColor,
    required this.gridOpacity,
    required this.borderWidth,
    required this.showSunset,
    required this.showGrid,
    required this.horizonFraction,
    required this.gridHeightFraction,
  });

  final List<Color> sunsetColors;
  final Color horizonColor;
  final Color gridColor;
  final double gridOpacity;
  final double borderWidth;
  final bool showSunset;
  final bool showGrid;
  final double horizonFraction;
  final double gridHeightFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * horizonFraction;
    final gridBottomY =
        (horizonY + size.height * gridHeightFraction).clamp(horizonY, size.height);

    if (showSunset && sunsetColors.isNotEmpty) {
      _paintSunset(canvas, size, horizonY);
    }

    if (showGrid) {
      _paintHorizonGrid(canvas, size, horizonY, gridBottomY);
    }
  }

  void _paintSunset(Canvas canvas, Size size, double horizonY) {
    final radius = size.width * 0.27;
    final center = Offset(size.width / 2, horizonY);
    final sunRect = Rect.fromCircle(center: center, radius: radius);

    canvas.save();
    final clipPath = Path()
      ..addArc(sunRect, 3.141592653589793, 3.141592653589793)
      ..close();
    canvas.clipPath(clipPath);

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: sunsetColors,
      ).createShader(
        Rect.fromLTRB(center.dx - radius, center.dy - radius, center.dx + radius, center.dy),
      );
    canvas.drawRect(
      Rect.fromLTRB(center.dx - radius, center.dy - radius, center.dx + radius, center.dy),
      gradientPaint,
    );

    // Cut retro horizontal stripes across the lower portion of the sun.
    final clearPaint = Paint()..blendMode = BlendMode.dstOut;
    canvas.saveLayer(
      Rect.fromLTRB(center.dx - radius, center.dy - radius, center.dx + radius, center.dy),
      Paint(),
    );
    canvas.drawRect(
      Rect.fromLTRB(center.dx - radius, center.dy - radius, center.dx + radius, center.dy),
      gradientPaint,
    );
    const stripeCount = 6;
    for (var i = 0; i < stripeCount; i++) {
      final t = (i + 1) / (stripeCount + 1);
      final stripeY = horizonY - (1 - t) * radius * 0.85;
      final stripeHeight = 1.5 + t * 5.0;
      canvas.drawRect(
        Rect.fromLTWH(
          center.dx - radius,
          stripeY,
          radius * 2,
          stripeHeight,
        ),
        clearPaint,
      );
    }
    canvas.restore();
    canvas.restore();
  }

  void _paintHorizonGrid(
    Canvas canvas,
    Size size,
    double horizonY,
    double gridBottomY,
  ) {
    final alpha = gridOpacity.clamp(0.0, 1.0);
    final linePaint = Paint()
      ..color = gridColor.withValues(alpha: alpha)
      ..strokeWidth = borderWidth * 0.8
      ..style = PaintingStyle.stroke;

    final horizonPaint = Paint()
      ..color = horizonColor.withValues(alpha: alpha)
      ..strokeWidth = borderWidth;

    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      horizonPaint,
    );

    final gridHeight = gridBottomY - horizonY;
    if (gridHeight <= 0) return;

    // Horizontal perspective lines.
    const horizontalLines = 5;
    for (var i = 1; i <= horizontalLines; i++) {
      final t = i / horizontalLines;
      final y = horizonY + gridHeight * (t * t);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Converging perspective rays.
    final centerX = size.width / 2;
    const verticalLines = 9;
    for (var i = -verticalLines ~/ 2; i <= verticalLines ~/ 2; i++) {
      final topX = centerX + i * (size.width * 0.085);
      final bottomX = centerX + i * (size.width * 0.19);
      canvas.drawLine(
        Offset(topX, horizonY),
        Offset(bottomX, gridBottomY),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RetroHorizonPainter oldDelegate) {
    return oldDelegate.sunsetColors != sunsetColors ||
        oldDelegate.horizonColor != horizonColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.gridOpacity != gridOpacity ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.showSunset != showSunset ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.horizonFraction != horizonFraction ||
        oldDelegate.gridHeightFraction != gridHeightFraction;
  }
}
