import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
import '../../features/media/domain/artwork.dart';
import '../../features/media/domain/media.dart';

/// A landscape card for a [Media] acting as a continue watching item.
class ContinueWatchingCard extends StatelessWidget {
  const ContinueWatchingCard({
    super.key,
    required this.item,
    this.onTap,
    this.width = FlurreDimensions.continueCardWidth,
  });

  final Media item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final thumbHeight = width / FlurreDimensions.continueCardAspectRatio;
    final backdropUrl = _findBackdropUrl();

    return Semantics(
      label: '${item.title}. Resume.',
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Thumbnail + progress ────────────────────────────────────
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(FlurreDimensions.radiusMD),
                child: SizedBox(
                  width: width,
                  height: thumbHeight,
                  child: ColoredBox(
                    color: FlurreColors.surfaceVariant,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (backdropUrl != null)
                          Image.network(
                            backdropUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox(),
                          ),
                        // Dark gradient towards bottom for text legibility
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                FlurreColors.overlayDarkHeavy,
                              ],
                            ),
                          ),
                        ),
                        // Play icon
                        const Center(
                          child: Icon(
                            Icons.play_circle_rounded,
                            color: FlurreColors.playIconMedium,
                            size: 34,
                          ),
                        ),
                        // Progress bar pinned to bottom edge
                        const Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(
                            value: 0.5, // Mocked for phase 8B since progress isn't easily returned from home repo
                            backgroundColor: FlurreColors.progressTrack,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              FlurreColors.progressFill,
                            ),
                            minHeight: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: FlurreDimensions.spaceXS),
              Text(
                item.title,
                style: FlurreTextStyles.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _findBackdropUrl() {
    for (final artwork in item.artworks) {
      if (artwork.type == ArtworkType.backdrop) return artwork.source;
    }
    // Fall back to poster if no backdrop
    for (final artwork in item.artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    return item.artworks.isNotEmpty ? item.artworks.first.source : null;
  }
}
