import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
import '../../features/media/di/media_providers.dart';
import 'network_image_view.dart';
import '../../features/media/domain/artwork.dart';
import '../../features/media/domain/media.dart';

/// A portrait-oriented card representing a single [Media].
class MediaCard extends ConsumerWidget {
  const MediaCard({
    super.key,
    required this.item,
    this.onTap,
    this.width = FlurreDimensions.mediaCardWidth,
  });

  final Media item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If the item doesn't have an artwork, it might be a placeholder.
    // We lazily watch the network provider so it fetches in the background.
    Media displayItem = item;
    if (displayItem.artworks.isEmpty) {
      final asyncMedia = ref.watch(mediaItemProvider(item.id));
      if (asyncMedia.hasValue && asyncMedia.value != null) {
        displayItem = asyncMedia.value!;
      }
    }

    final thumbHeight = width / FlurreDimensions.mediaCardAspectRatio;
    final posterUrl = _findPosterUrl(displayItem);
    final firstGenre = displayItem.genres.isNotEmpty
        ? displayItem.genres.first
        : '';

    return Semantics(
      label: displayItem.title,
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _CardThumbnail(
                imageUrl: posterUrl,
                width: width,
                height: thumbHeight,
              ),
              const SizedBox(height: FlurreDimensions.spaceXS),
              Text(
                displayItem.title,
                style: FlurreTextStyles.labelLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (firstGenre.isNotEmpty)
                Text(
                  firstGenre,
                  style: FlurreTextStyles.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _findPosterUrl(Media m) {
    for (final artwork in m.artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    return m.artworks.isNotEmpty ? m.artworks.first.source : null;
  }
}

class _CardThumbnail extends StatelessWidget {
  const _CardThumbnail({
    this.imageUrl,
    required this.width,
    required this.height,
  });

  final String? imageUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
      child: SizedBox(
        width: width,
        height: height,
        child: ColoredBox(
          color: FlurreColors.surfaceVariant,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl != null) NetworkImageView(imageUrl: imageUrl),
              // Subtle top-left sheen for depth
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [FlurreColors.thumbnailSheen, Colors.transparent],
                  ),
                ),
              ),
              const Center(
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  color: FlurreColors.playIconSubtle,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
