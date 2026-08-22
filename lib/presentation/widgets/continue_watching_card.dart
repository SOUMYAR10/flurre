import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
// TODO: Replace with a domain model from lib/domain/ once the domain layer
//       is introduced in a later phase.
import '../../features/home/data/media_item.dart';

/// A landscape card for a [ContinueWatchingItem] with an inline progress bar.
class ContinueWatchingCard extends StatelessWidget {
  const ContinueWatchingCard({
    super.key,
    required this.item,
    this.onTap,
    this.width = FlurreDimensions.continueCardWidth,
  });

  final ContinueWatchingItem item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final thumbHeight = width / FlurreDimensions.continueCardAspectRatio;

    return Semantics(
      label:
          '${item.media.title}, ${item.episodeLabel}, ${item.episodeTitle}. Resume.',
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
                    color: item.media.thumbnailColor,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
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
                        // Episode label
                        Positioned(
                          bottom: FlurreDimensions.spaceSM + 3,
                          left: FlurreDimensions.spaceSM,
                          right: FlurreDimensions.spaceSM,
                          child: Text(
                            '${item.episodeLabel} · ${item.episodeTitle}',
                            style: FlurreTextStyles.bodySmall
                                .copyWith(color: FlurreColors.onDarkTextStrong),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Progress bar pinned to bottom edge
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(
                            value: item.progress,
                            backgroundColor: FlurreColors.progressTrack,
                            valueColor: const AlwaysStoppedAnimation<Color>(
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
                item.media.title,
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
}
