import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../media/domain/artwork.dart';
import '../../media/domain/media.dart';

/// Displays a single [Media] search result as a horizontal card.
///
/// Shows poster artwork, title, alternate title, year, status, rating,
/// and episode count when available. Only uses normalized domain data —
/// no provider-specific information is displayed.
class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.media,
    this.onTap,
  });

  final Media media;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: FlurreColors.surface,
          borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Poster ────────────────────────────────────────────────────
            _PosterImage(artworks: media.artworks),

            // ── Details ───────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(FlurreDimensions.spaceMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      media.title,
                      style: FlurreTextStyles.headlineMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Alternate title
                    if (media.alternateTitles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: FlurreDimensions.spaceXS,
                        ),
                        child: Text(
                          media.alternateTitles.first,
                          style: FlurreTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    const SizedBox(height: FlurreDimensions.spaceSM),

                    // Metadata chips row
                    Wrap(
                      spacing: FlurreDimensions.spaceSM,
                      runSpacing: FlurreDimensions.spaceXS,
                      children: [
                        if (media.releaseYear != null)
                          _MetadataChip(
                            label: media.releaseYear.toString(),
                          ),
                        if (media.status != null)
                          _MetadataChip(
                            label: _formatStatus(media.status!),
                          ),
                        if (media.rating?.normalized != null)
                          _MetadataChip(
                            label:
                                '★ ${media.rating!.normalized!.toStringAsFixed(1)}',
                          ),
                        if (media.totalEpisodeCount != null)
                          _MetadataChip(
                            label: '${media.totalEpisodeCount} eps',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatStatus(MediaStatus status) {
    return switch (status) {
      MediaStatus.ongoing => 'Airing',
      MediaStatus.completed => 'Completed',
      MediaStatus.hiatus => 'Hiatus',
      MediaStatus.cancelled => 'Cancelled',
      MediaStatus.upcoming => 'Upcoming',
      MediaStatus.unknown => 'Unknown',
    };
  }
}

// ── Poster image ──────────────────────────────────────────────────────────────

class _PosterImage extends StatelessWidget {
  const _PosterImage({required this.artworks});

  final List<Artwork> artworks;

  @override
  Widget build(BuildContext context) {
    final posterUrl = _findPosterUrl();

    return SizedBox(
      width: 100,
      height: 150,
      child: posterUrl != null
          ? Image.network(
              posterUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  String? _findPosterUrl() {
    for (final artwork in artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    // Fall back to any available artwork.
    return artworks.isNotEmpty ? artworks.first.source : null;
  }

  Widget _placeholder() {
    return Container(
      color: FlurreColors.surfaceVariant,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          color: FlurreColors.textDisabled,
          size: 32,
        ),
      ),
    );
  }
}

// ── Metadata chip ─────────────────────────────────────────────────────────────

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FlurreDimensions.spaceSM,
        vertical: FlurreDimensions.spaceXXS,
      ),
      decoration: BoxDecoration(
        color: FlurreColors.surfaceVariant,
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusSM),
      ),
      child: Text(
        label,
        style: FlurreTextStyles.labelSmall.copyWith(
          color: FlurreColors.textSecondary,
        ),
      ),
    );
  }
}
