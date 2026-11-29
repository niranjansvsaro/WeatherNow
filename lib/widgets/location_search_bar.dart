import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Rounded pill search bar with search icon, clear button, and keyboard submit.
class LocationSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final ValueChanged<String>? onChanged;

  const LocationSearchBar({
    super.key,
    required this.controller,
    required this.onSubmitted,
    required this.onClear,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor =
        isDark ? AppColors.darkSurfaceContainer : AppColors.lightSurfaceLow;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor =
        isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final hintColor =
        isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;

    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: textColor),
      decoration: InputDecoration(
        hintText: 'Search city name...',
        hintStyle:
            Theme.of(context).textTheme.bodyLarge?.copyWith(color: hintColor),
        filled: true,
        fillColor: fillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: hintColor,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) {
              return IconButton(
                onPressed: () => onSubmitted(controller.text),
                tooltip: 'Search',
                icon: Icon(
                  Icons.arrow_forward_rounded,
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              );
            }
            return IconButton(
              onPressed: onClear,
              tooltip: 'Clear search',
              icon: Icon(Icons.close_rounded, color: hintColor),
            );
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(32),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkPrimary : AppColors.primary,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}
