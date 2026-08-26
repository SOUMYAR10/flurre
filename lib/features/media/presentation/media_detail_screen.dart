import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../domain/artwork.dart';
import '../domain/media.dart';
import '../domain/season.dart';
import 'media_detail_notifier.dart';
import 'media_detail_state.dart';

/// Displays full metadata for a single media title.
///
/// Loads data through [MetadataRepository] via [MediaDetailNotifier].
/// Never calls AniList or any provider directly.
class MediaDetailScreen extends ConsumerWidget {
  const MediaDetailScreen({
    super.key,
    required this.providerId,
    required this.providerMediaId,
  });

  final String providerId;
  final String providerMediaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailState = ref.watch(
      mediaDetailNotifierProvider(
        (providerId: providerId, providerMediaId: providerMediaId),
      ),
    );

    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: switch (detailState) {
        MediaDetailLoading() => const Center(
            child: CircularProgressIndicator(color: FlurreColors.primary),
          ),
        MediaDetailError(:final message) => _ErrorView(
            message: message,
            onRetry: () => ref
                .read(mediaDetailNotifierProvider(
                  (providerId: providerId, providerMediaId: providerMediaId),
                ).notifier)
                .retry(),
          ),
        MediaDetailLoaded(:final media) => _DetailContent(media: media),
      },
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(FlurreDimensions.spaceXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: FlurreDimensions.spaceSM),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail content ────────────────────────────────────────────────────────────

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.media});

  final Media media;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Banner / header area
        SliverToBoxAdapter(
          child: _BannerSection(media: media),
        ),
        // Metadata section
        SliverToBoxAdapter(
          child: _MetadataSection(media: media),
        ),
        // Description
        if (media.description != null && media.description!.isNotEmpty)
          SliverToBoxAdapter(
            child: _DescriptionSection(description: media.description!),
          ),
        // Genres
        if (media.genres.isNotEmpty)
          SliverToBoxAdapter(
            child: _GenresSection(genres: media.genres),
          ),
        // Seasons / Episodes
        if (media.seasons.isNotEmpty)
          SliverToBoxAdapter(
            child: _SeasonsSection(seasons: media.seasons),
          ),
        // Bottom padding
        const SliverToBoxAdapter(
          child: SizedBox(height: FlurreDimensions.spaceXXL),
        ),
      ],
    );
  }
}

// ── Banner section ────────────────────────────────────────────────────────────

class _BannerSection extends StatelessWidget {
  const _BannerSection({required this.media});

  final Media media;

  @override
  Widget build(BuildContext context) {
    final bannerUrl = _findArtworkUrl(media.artworks, ArtworkType.banner) ??
        _findArtworkUrl(media.artworks, ArtworkType.backdrop);
    final posterUrl = _findArtworkUrl(media.artworks, ArtworkType.poster);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bannerHeight = (constraints.maxWidth * 0.56).clamp(
          FlurreDimensions.heroBannerMinHeight,
          FlurreDimensions.heroBannerMaxHeight,
        );

        return SizedBox(
          height: bannerHeight + 60, // Extra space for poster overlap
          child: Stack(
            children: [
              // Banner image
              SizedBox(
                height: bannerHeight,
                width: double.infinity,
                child: bannerUrl != null
                    ? CachedNetworkImage(
                        imageUrl: bannerUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) =>
                            const ColoredBox(color: FlurreColors.surfaceVariant),
                      )
                    : const ColoredBox(color: FlurreColors.surfaceVariant),
              ),

              // Gradient overlay
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: bannerHeight,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.5, 1.0],
                      colors: [
                        Colors.transparent,
                        FlurreColors.overlayDarkMid,
                        FlurreColors.overlayDarkMax,
                      ],
                    ),
                  ),
                ),
              ),

              // Back button
              Positioned(
                top: MediaQuery.of(context).padding.top + FlurreDimensions.spaceSM,
                left: FlurreDimensions.spaceSM,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: Colors.white,
                  style: IconButton.styleFrom(
                    backgroundColor: FlurreColors.overlayDarkMid,
                  ),
                ),
              ),

              // Title + poster at bottom of banner
              Positioned(
                bottom: 0,
                left: FlurreDimensions.spaceMD,
                right: FlurreDimensions.spaceMD,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Poster
                    if (posterUrl != null)
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(FlurreDimensions.radiusMD),
                        child: CachedNetworkImage(
                          imageUrl: posterUrl,
                          width: 100,
                          height: 150,
                          fit: BoxFit.cover,
                          errorWidget: (_, _, _) => Container(
                            width: 100,
                            height: 150,
                            color: FlurreColors.surfaceVariant,
                            child: const Icon(
                              Icons.image_outlined,
                              color: FlurreColors.textDisabled,
                            ),
                          ),
                        ),
                      ),
                    if (posterUrl != null)
                      const SizedBox(width: FlurreDimensions.spaceMD),

                    // Title info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            media.title,
                            style: FlurreTextStyles.displayLarge
                                .copyWith(color: Colors.white),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (media.alternateTitles.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: FlurreDimensions.spaceXS,
                              ),
                              child: Text(
                                media.alternateTitles.first,
                                style: FlurreTextStyles.bodySmall.copyWith(
                                  color: FlurreColors.onDarkTextMedium,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String? _findArtworkUrl(List<Artwork> artworks, ArtworkType type) {
    for (final artwork in artworks) {
      if (artwork.type == type) return artwork.source;
    }
    return null;
  }
}

// ── Metadata section ──────────────────────────────────────────────────────────

class _MetadataSection extends StatelessWidget {
  const _MetadataSection({required this.media});

  final Media media;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        0,
      ),
      child: Wrap(
        spacing: FlurreDimensions.spaceSM,
        runSpacing: FlurreDimensions.spaceXS,
        children: [
          if (media.rating?.normalized != null)
            _MetadataChip(
              icon: Icons.star_rounded,
              iconColor: const Color(0xFFFFD700),
              label: media.rating!.normalized!.toStringAsFixed(1),
            ),
          if (media.releaseYear != null)
            _MetadataChip(label: media.releaseYear.toString()),
          if (media.status != null)
            _MetadataChip(label: _formatStatus(media.status!)),
          if (media.totalEpisodeCount != null)
            _MetadataChip(label: '${media.totalEpisodeCount} episodes'),
        ],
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

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({
    required this.label,
    this.icon,
    this.iconColor,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FlurreDimensions.spaceSM,
        vertical: FlurreDimensions.spaceXS,
      ),
      decoration: BoxDecoration(
        color: FlurreColors.surfaceVariant,
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusSM),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor ?? FlurreColors.textSecondary),
            const SizedBox(width: FlurreDimensions.spaceXXS),
          ],
          Text(
            label,
            style: FlurreTextStyles.labelMedium.copyWith(
              color: FlurreColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Description section ───────────────────────────────────────────────────────

class _DescriptionSection extends StatelessWidget {
  const _DescriptionSection({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Synopsis', style: FlurreTextStyles.headlineMedium),
          const SizedBox(height: FlurreDimensions.spaceSM),
          Text(
            description,
            style: FlurreTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// ── Genres section ────────────────────────────────────────────────────────────

class _GenresSection extends StatelessWidget {
  const _GenresSection({required this.genres});

  final List<String> genres;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Genres', style: FlurreTextStyles.headlineMedium),
          const SizedBox(height: FlurreDimensions.spaceSM),
          Wrap(
            spacing: FlurreDimensions.spaceSM,
            runSpacing: FlurreDimensions.spaceXS,
            children: genres
                .map((genre) => Chip(
                      label: Text(
                        genre,
                        style: FlurreTextStyles.labelMedium.copyWith(
                          color: FlurreColors.textPrimary,
                        ),
                      ),
                      backgroundColor: FlurreColors.surfaceElevated,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: FlurreDimensions.spaceXS,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Seasons section ───────────────────────────────────────────────────────────

class _SeasonsSection extends StatelessWidget {
  const _SeasonsSection({required this.seasons});

  final List<Season> seasons;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        FlurreDimensions.spaceMD,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Seasons', style: FlurreTextStyles.headlineMedium),
          const SizedBox(height: FlurreDimensions.spaceSM),
          ...seasons.map((season) => _SeasonTile(season: season)),
        ],
      ),
    );
  }
}

class _SeasonTile extends StatelessWidget {
  const _SeasonTile({required this.season});

  final Season season;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: FlurreDimensions.spaceSM),
      padding: const EdgeInsets.all(FlurreDimensions.spaceMD),
      decoration: BoxDecoration(
        color: FlurreColors.surface,
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  season.title ?? 'Season ${season.seasonNumber}',
                  style: FlurreTextStyles.labelLarge,
                ),
                if (season.episodeCount != null)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: FlurreDimensions.spaceXXS,
                    ),
                    child: Text(
                      '${season.episodeCount} episodes',
                      style: FlurreTextStyles.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: FlurreColors.textDisabled,
          ),
        ],
      ),
    );
  }
}
