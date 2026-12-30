import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/core/constants/theme_keys.dart';
import 'package:nan_retro/features/theme/domain/entities/launcher_theme_data.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';
import 'package:nan_retro/features/theme/domain/usecases/calculate_contrast.dart';
import 'package:nan_retro/features/theme/presentation/providers/theme_providers.dart';

/// Interactive editor for colors, fonts, icon style, effects, contrast checks,
/// and saving a custom theme offline.
class ThemeEditorScreen extends ConsumerWidget {
  const ThemeEditorScreen({super.key});

  Future<void> _showSaveDialog(
    BuildContext context,
    WidgetRef ref,
    LauncherThemeData draft,
  ) async {
    final initialName = draft.id.startsWith(ThemeKeys.customThemeIdPrefix)
        ? draft.name
        : AppStrings.customThemeNameHint;

    final name = await showDialog<String>(
      context: context,
      builder: (_) => _SaveThemeNameDialog(initialName: initialName),
    );

    if (name == null || !context.mounted) return;

    final customId = draft.id.startsWith(ThemeKeys.customThemeIdPrefix)
        ? draft.id
        : '${ThemeKeys.customThemeIdPrefix}${DateTime.now().millisecondsSinceEpoch}';
    final saved = draft.copyWith(id: customId, name: name);

    await ref.read(customThemesProvider.notifier).saveCustomTheme(saved);
    await ref.read(activeLauncherThemeProvider.notifier).setTheme(saved.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppStrings.savedThemeMessage}: ${saved.name}')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retro = RetroThemeExtension.of(context);
    final draft = ref.watch(themeEditorProvider);
    final notifier = ref.read(themeEditorProvider.notifier);

    final minContrast = CalculateContrast.minAgainstGradient(
      draft.primaryText,
      draft.backgroundTop,
      draft.backgroundBottom,
    );
    final isLowContrast = minContrast < ThemeKeys.minContrastRatio;

    return Scaffold(
      backgroundColor: retro.backgroundTop,
      appBar: AppBar(
        backgroundColor: retro.backgroundTop,
        foregroundColor: retro.primaryText,
        title: Text(
          AppStrings.themeEditorTitle,
          style: TextStyle(
            fontFamily: retro.bodyFont,
            color: retro.primaryText,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        children: [
          _EditorPreviewBanner(theme: draft),
          if (isLowContrast) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            _LowContrastBanner(contrastRatio: minContrast),
          ],
          const SizedBox(height: AppDimensions.spaceLg),
          _SectionTitle(label: AppStrings.colorsSection, retro: retro),
          const SizedBox(height: AppDimensions.spaceSm),
          _ColorRow(
            label: AppStrings.backgroundTopLabel,
            selected: draft.backgroundTop,
            onSelected: (c) => notifier.updateColors(backgroundTop: c),
            retro: retro,
          ),
          _ColorRow(
            label: AppStrings.backgroundBottomLabel,
            selected: draft.backgroundBottom,
            onSelected: (c) => notifier.updateColors(backgroundBottom: c),
            retro: retro,
          ),
          _ColorRow(
            label: AppStrings.surfaceLabel,
            selected: draft.surface,
            onSelected: (c) => notifier.updateColors(surface: c),
            retro: retro,
          ),
          _ColorRow(
            label: AppStrings.primaryTextLabel,
            selected: draft.primaryText,
            onSelected: (c) => notifier.updateColors(primaryText: c),
            retro: retro,
          ),
          _ColorRow(
            label: AppStrings.neonGlowLabel,
            selected: draft.neonGlow,
            onSelected: (c) => notifier.updateColors(neonGlow: c),
            retro: retro,
          ),
          _ColorRow(
            label: AppStrings.borderGlowLabel,
            selected: draft.borderGlow,
            onSelected: (c) => notifier.updateColors(borderGlow: c),
            retro: retro,
          ),
          const SizedBox(height: AppDimensions.spaceLg),
          _SectionTitle(label: AppStrings.typographySection, retro: retro),
          const SizedBox(height: AppDimensions.spaceSm),
          _ChipSelectorRow(
            label: AppStrings.displayFontLabel,
            options: ThemeKeys.supportedFonts,
            selected: draft.displayFont,
            onSelected: notifier.updateDisplayFont,
            retro: retro,
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          _ChipSelectorRow(
            label: AppStrings.bodyFontLabel,
            options: ThemeKeys.supportedFonts,
            selected: draft.bodyFont,
            onSelected: notifier.updateBodyFont,
            retro: retro,
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          _ChipSelectorRow(
            label: AppStrings.iconStyleLabel,
            options: ThemeKeys.supportedIconStyles,
            labelBuilder: (value) => value == ThemeKeys.iconStyleMonochrome
                ? AppStrings.iconStyleMonochromeLabel
                : AppStrings.iconStyleOriginalLabel,
            selected: draft.iconStyle,
            onSelected: notifier.updateIconStyle,
            retro: retro,
          ),
          const SizedBox(height: AppDimensions.spaceLg),
          _SectionTitle(label: AppStrings.effectsSection, retro: retro),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              AppStrings.showSunsetLabel,
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.primaryText,
              ),
            ),
            value: draft.showSunset,
            onChanged: (value) => notifier.updateEffects(showSunset: value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              AppStrings.showGridLabel,
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.primaryText,
              ),
            ),
            value: draft.showGrid,
            onChanged: (value) => notifier.updateEffects(showGrid: value),
          ),
          _SliderRow(
            label: AppStrings.glowBlurLabel,
            value: draft.glowBlurRadius,
            min: 0,
            max: 24,
            onChanged: (v) => notifier.updateEffects(glowBlurRadius: v),
            retro: retro,
          ),
          _SliderRow(
            label: AppStrings.gridOpacityLabel,
            value: draft.gridOpacity,
            min: 0,
            max: 1,
            onChanged: (v) => notifier.updateEffects(gridOpacity: v),
            retro: retro,
          ),
          _SliderRow(
            label: AppStrings.tileRadiusLabel,
            value: draft.tileRadius,
            min: 0,
            max: 24,
            onChanged: (v) => notifier.updateEffects(tileRadius: v),
            retro: retro,
          ),
          const SizedBox(height: AppDimensions.spaceXl),
          SizedBox(
            height: AppDimensions.minTouchTarget,
            child: ElevatedButton.icon(
              onPressed: () => _showSaveDialog(context, ref, draft),
              icon: const Icon(Icons.save_outlined),
              label: const Text(AppStrings.saveAsMyTheme),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLg),
        ],
      ),
    );
  }
}

class _EditorPreviewBanner extends StatelessWidget {
  const _EditorPreviewBanner({required this.theme});

  final LauncherThemeData theme;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(theme.tileRadius.clamp(0, 24));
    return Container(
      height: AppDimensions.editorPreviewHeight,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.backgroundTop, theme.backgroundBottom],
        ),
        border: Border.all(
          color: theme.borderGlow,
          width: theme.borderWidth,
        ),
        boxShadow: theme.glowBlurRadius > 0
            ? [
                BoxShadow(
                  color: theme.neonGlow.withValues(alpha: 0.35),
                  blurRadius: theme.glowBlurRadius,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '21:40',
                style: TextStyle(
                  fontFamily: theme.displayFont,
                  color: theme.primaryText,
                  fontSize: 36,
                ),
              ),
              Text(
                theme.name,
                style: TextStyle(
                  fontFamily: theme.bodyFont,
                  color: theme.secondaryText,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Container(
            width: AppDimensions.appTileSize,
            height: AppDimensions.appTileSize,
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: BorderRadius.circular(theme.tileRadius.clamp(0, 24)),
              border: Border.all(
                color: theme.neonGlow,
                width: theme.borderWidth,
              ),
            ),
            child: Icon(
              Icons.apps_rounded,
              color: theme.primaryText,
              size: AppDimensions.iconSizeLg,
            ),
          ),
        ],
      ),
    );
  }
}

class _LowContrastBanner extends StatelessWidget {
  const _LowContrastBanner({required this.contrastRatio});

  final double contrastRatio;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('low_contrast_warning_banner'),
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: Colors.amber.shade900.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.amber.shade200),
          const SizedBox(width: AppDimensions.spaceSm),
          Expanded(
            child: Text(
              '${AppStrings.lowContrastWarning} '
              '(${AppStrings.contrastRatioLabel}: ${contrastRatio.toStringAsFixed(1)}:1)',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label, required this.retro});

  final String label;
  final RetroThemeExtension retro;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: retro.bodyFont,
        color: retro.secondaryText,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.label,
    required this.selected,
    required this.onSelected,
    required this.retro,
  });

  final String label;
  final Color selected;
  final ValueChanged<Color> onSelected;
  final RetroThemeExtension retro;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: retro.bodyFont,
              color: retro.primaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          SizedBox(
            height: AppDimensions.colorSwatchSize + AppDimensions.spaceXs,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ThemeKeys.editorColorSwatches.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppDimensions.spaceSm),
              itemBuilder: (context, index) {
                final color = Color(ThemeKeys.editorColorSwatches[index]);
                final isSelected =
                    color.toARGB32() == selected.toARGB32();
                return GestureDetector(
                  onTap: () => onSelected(color),
                  child: Container(
                    width: AppDimensions.colorSwatchSize,
                    height: AppDimensions.colorSwatchSize,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? retro.primaryText
                            : Colors.white.withValues(alpha: 0.25),
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipSelectorRow extends StatelessWidget {
  const _ChipSelectorRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.retro,
    this.labelBuilder,
  });

  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final RetroThemeExtension retro;
  final String Function(String)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: retro.bodyFont,
            color: retro.primaryText,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXs),
        Wrap(
          spacing: AppDimensions.spaceSm,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(labelBuilder?.call(option) ?? option),
                selected: option == selected,
                onSelected: (_) => onSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.retro,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final RetroThemeExtension retro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.primaryText,
                fontSize: 13,
              ),
            ),
            Text(
              value.toStringAsFixed(max <= 1 ? 2 : 0),
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _SaveThemeNameDialog extends StatefulWidget {
  const _SaveThemeNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_SaveThemeNameDialog> createState() => _SaveThemeNameDialogState();
}

class _SaveThemeNameDialogState extends State<_SaveThemeNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.saveAsMyTheme),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: AppStrings.customThemeNameHint,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final trimmed = _controller.text.trim();
            Navigator.of(context).pop(
              trimmed.isEmpty ? AppStrings.customThemeNameHint : trimmed,
            );
          },
          child: const Text(AppStrings.save),
        ),
      ],
    );
  }
}
