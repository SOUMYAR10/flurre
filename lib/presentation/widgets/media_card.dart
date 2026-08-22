import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../app/theme/app_text_styles.dart';
// TODO: Replace with a domain model from lib/domain/ once the domain layer
//       is introduced in a later phase.
import '../../features/home/data/media_item.dart';

/// A portrait-oriented card representing a single [MediaItem].
///
/// Uses a solid colour as a placeholder thumbnail until real artwork
/// is available from a repository.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.item,
    this.onTap,
    this.width = FlurreDimensions.mediaCardWidth,
  });

  final MediaItem item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final thumbHeight = width / FlurreDimensions.mediaCardAspectRatio;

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
                color: item.thumbnailColor,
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
              if (item.genre.isNotEmpty)
                Text(
                  item.genre,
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
}

class _CardThumbnail extends StatelessWidget {
  const _CardThumbnail({
    required this.color,
    required this.width,
    required this.height,
  });

  final Color color;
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
          color: color,
          child: Stack(
            fit: StackFit.expand,
            children: [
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
