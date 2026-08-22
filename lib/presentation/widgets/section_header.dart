import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';

/// A standard row with a section [title] and an optional tappable [actionLabel].
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceSM,
        FlurreDimensions.spaceXS,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: FlurreTextStyles.headlineLarge),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: FlurreColors.primary,
                minimumSize: const Size(
                  FlurreDimensions.minTouchTarget,
                  FlurreDimensions.minTouchTarget,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: FlurreDimensions.spaceSM,
                ),
              ),
              child: Text(
                actionLabel!,
                style: FlurreTextStyles.labelLarge
                    .copyWith(color: FlurreColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}
