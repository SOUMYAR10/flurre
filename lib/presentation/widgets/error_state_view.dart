import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
    this.showBackButton = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FlurreDimensions.spaceXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: FlurreColors.error,
            ),
            const SizedBox(height: FlurreDimensions.spaceMD),
            Text(
              message,
              style: FlurreTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FlurreDimensions.spaceLG),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
            if (showBackButton) ...[
              const SizedBox(height: FlurreDimensions.spaceSM),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Go Back'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
