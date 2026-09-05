import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../presentation/widgets/network_image_view.dart';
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
    this.providerBadges = const {},
    this.onTap,
  });

  final Media media;
  final Set<String> providerBadges;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveBadges = providerBadges.isNotEmpty
        ? providerBadges
        : media.providerIds.map((p) => p.provider).toSet();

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
                          _MetadataChip(label: media.releaseYear.toString()),
                        if (media.status != null)
                          _MetadataChip(label: _formatStatus(media.status!)),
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

                    // Provider provenance badges
                    if (effectiveBadges.isNotEmpty) ...[
                      const SizedBox(height: FlurreDimensions.spaceXS),
                      Wrap(
                        spacing: FlurreDimensions.spaceXXS,
                        runSpacing: FlurreDimensions.spaceXXS,
                        children: effectiveBadges
                            .map(
                              (p) => _ProviderBadge(label: _providerLabel(p)),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _providerLabel(String provider) {
    switch (provider.toLowerCase()) {
      case 'mal':
        return 'MAL';
      case 'anilist':
        return 'AniList';
      case 'tenrai':
        return 'Tenrai';
      case 'crunchyroll':
        return 'CR';
      default:
        return provider.toUpperCase();
    }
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
      child: NetworkImageView(imageUrl: posterUrl),
    );
  }

  String? _findPosterUrl() {
    for (final artwork in artworks) {
      if (artwork.type == ArtworkType.poster) return artwork.source;
    }
    // Fall back to any available artwork.
    return artworks.isNotEmpty ? artworks.first.source : null;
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

// ── Provider badge ────────────────────────────────────────────────────────────

class _ProviderBadge extends StatelessWidget {
  const _ProviderBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FlurreDimensions.spaceXS,
        vertical: 1.5,
      ),
      decoration: BoxDecoration(
        color: FlurreColors.surfaceElevated,
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusSM),
        border: Border.all(color: FlurreColors.border, width: 0.8),
      ),
      child: Text(
        label,
        style: FlurreTextStyles.labelSmall.copyWith(
          color: FlurreColors.textPrimary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

