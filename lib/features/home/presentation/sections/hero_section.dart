import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../data/media_item.dart';

/// Full-width hero banner highlighting the first item in [items].
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.items});

  final List<MediaItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final item = items.first;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FlurreDimensions.spaceMD,
        vertical: FlurreDimensions.spaceSM,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bannerHeight = (constraints.maxWidth * 0.56).clamp(
            FlurreDimensions.heroBannerMinHeight,
            FlurreDimensions.heroBannerMaxHeight,
          );

          return ClipRRect(
            borderRadius: BorderRadius.circular(FlurreDimensions.radiusLG),
            child: SizedBox(
              height: bannerHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background colour placeholder
                  ColoredBox(color: item.thumbnailColor),

                  // Gradient overlay (top → transparent, bottom → near-black)
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.45, 1.0],
                        colors: [
                          Colors.transparent,
                          FlurreColors.overlayDarkMid,
                          FlurreColors.overlayDarkMax,
                        ],
                      ),
                    ),
                  ),

                  // Content: metadata + title + description + actions
                  Positioned(
                    bottom: FlurreDimensions.spaceLG,
                    left: FlurreDimensions.spaceLG,
                    right: FlurreDimensions.spaceLG,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Rating badge + genre
                        Row(
                          children: [
                            if (item.contentRating.isNotEmpty)
                              _RatingBadge(item.contentRating),
                            if (item.contentRating.isNotEmpty &&
                                item.genre.isNotEmpty)
                              const SizedBox(width: FlurreDimensions.spaceSM),
                            if (item.genre.isNotEmpty)
                              Flexible(
                                child: Text(
                                  item.genre,
                                  style: FlurreTextStyles.bodySmall.copyWith(
                                    color: FlurreColors.onDarkTextMedium,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: FlurreDimensions.spaceSM),

                        // Title
                        Text(
                          item.title,
                          style: FlurreTextStyles.displayLarge
                              .copyWith(color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: FlurreDimensions.spaceSM),

                        // Description
                        Text(
                          item.subtitle,
                          style: FlurreTextStyles.bodyMedium.copyWith(
                            color: FlurreColors.onDarkTextMedium,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: FlurreDimensions.spaceMD),

                        // Action buttons
                        Wrap(
                          spacing: FlurreDimensions.spaceSM,
                          runSpacing: FlurreDimensions.spaceSM,
                          children: [
                            _HeroPrimaryButton(
                              label: 'Watch Now',
                              onPressed: () {},
                            ),
                            _HeroSecondaryButton(
                              label: 'Add to List',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Private widgets ─────────────────────────────────────────────────────────

class _RatingBadge extends StatelessWidget {
  const _RatingBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: FlurreColors.onDarkBorder),
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusSM),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FlurreDimensions.spaceSM,
          vertical: FlurreDimensions.spaceXXS,
        ),
        child: Text(
          label,
          style: FlurreTextStyles.labelSmall
              .copyWith(color: FlurreColors.onDarkTextMedium),
        ),
      ),
    );
  }
}

class _HeroPrimaryButton extends StatelessWidget {
  const _HeroPrimaryButton({
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.play_arrow_rounded, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: FlurreColors.primary,
        foregroundColor: Colors.white,
        minimumSize:
            const Size(0, FlurreDimensions.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: FlurreDimensions.spaceMD,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
        ),
      ),
    );
  }
}

class _HeroSecondaryButton extends StatelessWidget {
  const _HeroSecondaryButton({
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: FlurreColors.onDarkBorder),
        minimumSize:
            const Size(0, FlurreDimensions.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: FlurreDimensions.spaceMD,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
        ),
      ),
    );
  }
}
