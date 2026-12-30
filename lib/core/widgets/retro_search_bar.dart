import 'package:flutter/material.dart';
import 'package:nan_retro/core/constants/app_dimensions.dart';
import 'package:nan_retro/core/constants/app_strings.dart';
import 'package:nan_retro/features/theme/domain/entities/retro_theme_extension.dart';

/// Floating pill-shaped search bar with leading search icon and trailing 3-dot menu.
class RetroSearchBar extends StatelessWidget {
  const RetroSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = AppStrings.searchAppsHint,
    this.onChanged,
    this.onSubmitted,
    this.onMenuSelected,
    this.menuItems,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onMenuSelected;
  final List<PopupMenuEntry<String>>? menuItems;

  @override
  Widget build(BuildContext context) {
    final retro = RetroThemeExtension.of(context);
    final borderRadius = BorderRadius.circular(retro.searchBarRadius);

    return Container(
      height: AppDimensions.searchBarHeight,
      padding: const EdgeInsets.only(
        left: AppDimensions.spaceLg,
        right: AppDimensions.spaceXs,
      ),
      decoration: BoxDecoration(
        color: retro.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: retro.borderGlow,
          width: retro.borderWidth,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: retro.neonGlow.withValues(alpha: 0.3),
            blurRadius: retro.glowBlurRadius,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: retro.primaryText,
            size: AppDimensions.iconSizeMd,
          ),
          const SizedBox(width: AppDimensions.spaceMd),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontFamily: retro.bodyFont,
                color: retro.primaryText,
                fontSize: 15,
              ),
              cursorColor: retro.neonGlow,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: retro.bodyFont,
                  color: retro.secondaryText.withValues(alpha: 0.8),
                  fontSize: 15,
                ),
              ),
            ),
          ),
          if (menuItems != null && menuItems!.isNotEmpty)
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: retro.primaryText,
                size: AppDimensions.iconSizeMd,
              ),
              color: retro.backgroundBottom,
              onSelected: onMenuSelected,
              itemBuilder: (_) => menuItems!,
            )
          else
            IconButton(
              icon: Icon(
                Icons.more_vert_rounded,
                color: retro.primaryText,
                size: AppDimensions.iconSizeMd,
              ),
              onPressed: null,
              tooltip: AppStrings.settingsTitle,
            ),
        ],
      ),
    );
  }
}
