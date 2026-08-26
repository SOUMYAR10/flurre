import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
import '../../features/media/domain/artwork.dart';
import '../../features/media/domain/media.dart';

/// A portrait-oriented card representing a single [Media].
class MediaCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final thumbHeight = width / FlurreDimensions.mediaCardAspectRatio;
    final posterUrl = _findPosterUrl();
    final firstGenre = item.genres.isNotEmpty ? item.genres.first : '';

    return Semantics(
      label: item.title,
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
                item.title,
                style: FlurreTextStyles.labelLarge,
                maxLines: 1,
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

  String? _findPosterUrl() {
    for (final artwork in item.artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    return item.artworks.isNotEmpty ? item.artworks.first.source : null;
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
              if (imageUrl != null)
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(),
                ),
              // Subtle top-left sheen for depth
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      FlurreColors.thumbnailSheen,
                      Colors.transparent,
                    ],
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
