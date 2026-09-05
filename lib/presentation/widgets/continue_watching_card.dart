import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
import 'network_image_view.dart';
import '../../features/media/domain/artwork.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/media/di/media_providers.dart';
import '../../features/media/domain/models/continue_watching_entry.dart';
import '../../features/media/domain/media.dart';

/// A landscape card for a [ContinueWatchingEntry] acting as a continue watching item.
class ContinueWatchingCard extends ConsumerWidget {
  const ContinueWatchingCard({
    super.key,
    required this.item,
    this.onTap,
    this.width = FlurreDimensions.continueCardWidth,
  });

  final ContinueWatchingEntry item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Media displayMedia = item.media;
    final isPlaceholderTitle =
        displayMedia.title == displayMedia.id.split(':').last ||
        displayMedia.title == displayMedia.providerIds.firstOrNull?.id;

    if (displayMedia.artworks.isEmpty || isPlaceholderTitle) {
      final asyncMedia = ref.watch(mediaItemProvider(displayMedia.id));
      if (asyncMedia.hasValue && asyncMedia.value != null) {
        displayMedia = asyncMedia.value!;
      }
    }

    final thumbHeight = width / FlurreDimensions.continueCardAspectRatio;
    final backdropUrl =
        item.episode?.thumbnail?.source ?? _findBackdropUrl(displayMedia);

    // Duration remaining text
    String? timeLeftText;
    if (item.episode?.durationSeconds != null &&
        item.progress > 0 &&
        item.progress < 1.0) {
      final remainingSecs =
          (item.episode!.durationSeconds! * (1.0 - item.progress)).round();
      final mins = (remainingSecs / 60).round();
      timeLeftText = '${mins}m left';
    }

    return Semantics(
      label: '${displayMedia.title}. Resume.',
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Thumbnail + progress ──
              ClipRRect(
                borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
                child: SizedBox(
                  width: width,
                  height: thumbHeight,
                  child: ColoredBox(
                    color: FlurreColors.surfaceVariant,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (backdropUrl != null)
                          NetworkImageView(imageUrl: backdropUrl),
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
                        // Watched overlay
                        if (item.progress >= 1.0)
                          Container(
                            color: Colors.black.withValues(alpha: 0.5),
                            child: const Center(
                              child: Text(
                                'Watched',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          )
                        else
                          // Play icon
                          const Center(
                            child: Icon(
                              Icons.play_circle_rounded,
                              color: FlurreColors.playIconMedium,
                              size: 34,
                            ),
                          ),
                        // Time left badge
                        if (timeLeftText != null)
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              color: Colors.black.withValues(alpha: 0.7),
                              child: Text(
                                timeLeftText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        // Progress bar pinned to bottom edge
                        if (item.progress > 0)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: LinearProgressIndicator(
                              value: item.progress,
                              backgroundColor: FlurreColors.progressTrack,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                FlurreColors.primary,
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
                displayMedia.title.toUpperCase(),
                style: FlurreTextStyles.labelMedium.copyWith(
                  color: FlurreColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: FlurreDimensions.spaceXXS),
              Text(
                item.episode != null
                    ? 'E${item.episode!.episodeNumber} \u2022 ${item.episode!.title ?? "Episode ${item.episode!.episodeNumber}"}'
                    : displayMedia.title,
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

  String? _findBackdropUrl(Media m) {
    for (final artwork in m.artworks) {
      if (artwork.type == ArtworkType.backdrop) return artwork.source;
    }
    // Fall back to poster if no backdrop
    for (final artwork in item.media.artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    return m.artworks.isNotEmpty ? m.artworks.first.source : null;
  }
}
