import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drift/drift.dart' hide Column;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimensions.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../data/database/app_database.dart';
import '../../../data/di/database_providers.dart';
import '../../../presentation/widgets/error_state_view.dart';
import '../../../presentation/widgets/network_image_view.dart';
import '../domain/artwork.dart';
import '../domain/media.dart';
import '../domain/season.dart';
import '../domain/episode.dart';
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
      mediaDetailNotifierProvider((
        providerId: providerId,
        providerMediaId: providerMediaId,
      )),
    );

    return Scaffold(
      backgroundColor: FlurreColors.background,
      body: switch (detailState) {
        MediaDetailLoading() => const Center(
          child: CircularProgressIndicator(color: FlurreColors.primary),
        ),
        MediaDetailError(:final message) => ErrorStateView(
          message: message,
          showBackButton: true,
          onRetry: () => ref
              .read(
                mediaDetailNotifierProvider((
                  providerId: providerId,
                  providerMediaId: providerMediaId,
                )).notifier,
              )
              .retry(),
        ),
        MediaDetailLoaded(
          :final media,
          :final episodes,
          :final isFetchingSeason,
        ) =>
          RefreshIndicator(
            onRefresh: () async {
              // Force a refresh by invalidating the cache manually or retrying
              // But retry() just calls _load() which will hit the 24h cache if we don't clear it.
              // Actually, if we just want a simple force refresh, we can call a new method on Notifier.
              await ref
                  .read(
                    mediaDetailNotifierProvider((
                      providerId: providerId,
                      providerMediaId: providerMediaId,
                    )).notifier,
                  )
                  .forceRefresh();
            },
            child: _DetailContent(
              media: media,
              episodes: episodes,
              isFetchingSeason: isFetchingSeason,
              providerId: providerId,
              providerMediaId: providerMediaId,
            ),
          ),
      },
    );
  }
}

// ── Detail content ────────────────────────────────────────────────────────────

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.media,
    required this.episodes,
    required this.isFetchingSeason,
    required this.providerId,
    required this.providerMediaId,
  });

  final Media media;
  final List<Episode> episodes;
  final bool isFetchingSeason;
  final String providerId;
  final String providerMediaId;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Banner / header area
        SliverToBoxAdapter(child: _BannerSection(media: media)),
        // Metadata section
        SliverToBoxAdapter(
          child: _MetadataSection(media: media, episodes: episodes),
        ),
        // Description
        if (media.description != null && media.description!.isNotEmpty)
          SliverToBoxAdapter(
            child: _DescriptionSection(description: media.description!),
          ),
        // Genres
        if (media.genres.isNotEmpty)
          SliverToBoxAdapter(child: _GenresSection(genres: media.genres)),
        // Seasons / Episodes
        if (media.seasons.isNotEmpty || episodes.isNotEmpty)
          _SeasonsSection(
            media: media,
            seasons: media.seasons,
            episodes: episodes,
            isFetchingSeason: isFetchingSeason,
            providerId: providerId,
            providerMediaId: providerMediaId,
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
    final bannerUrl =
        _findArtworkUrl(media.artworks, ArtworkType.banner) ??
        _findArtworkUrl(media.artworks, ArtworkType.backdrop);
    final posterUrl = _findArtworkUrl(media.artworks, ArtworkType.poster);
    final fallbackUrl = bannerUrl ?? posterUrl;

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
                child: NetworkImageView(imageUrl: fallbackUrl),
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
                top:
                    MediaQuery.of(context).padding.top +
                    FlurreDimensions.spaceSM,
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
                        borderRadius: BorderRadius.circular(
                          FlurreDimensions.radiusMD,
                        ),
                        child: NetworkImageView(
                          imageUrl: posterUrl,
                          width: 100,
                          height: 150,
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
                            style: FlurreTextStyles.displayLarge.copyWith(
                              color: Colors.white,
                            ),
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
  const _MetadataSection({required this.media, required this.episodes});

  final Media media;
  final List<Episode> episodes;

  @override
  Widget build(BuildContext context) {
    // If the actual fetched episodes are more than the metadata total, show the actual count.
    final totalEpisodes = media.totalEpisodeCount != null
        ? (episodes.length > media.totalEpisodeCount!
              ? episodes.length
              : media.totalEpisodeCount!)
        : (episodes.isNotEmpty ? episodes.length : null);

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
          if (totalEpisodes != null)
            _MetadataChip(label: '$totalEpisodes episodes'),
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
  const _MetadataChip({required this.label, this.icon, this.iconColor});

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
            Icon(
              icon,
              size: 14,
              color: iconColor ?? FlurreColors.textSecondary,
            ),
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
          Text(description, style: FlurreTextStyles.bodyMedium),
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
                .map(
                  (genre) => Chip(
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
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Seasons section ───────────────────────────────────────────────────────────

class _SeasonsSection extends ConsumerStatefulWidget {
  const _SeasonsSection({
    required this.media,
    required this.seasons,
    required this.episodes,
    required this.isFetchingSeason,
    required this.providerId,
    required this.providerMediaId,
  });

  final Media media;
  final List<Season> seasons;
  final List<Episode> episodes;
  final bool isFetchingSeason;
  final String providerId;
  final String providerMediaId;

  @override
  ConsumerState<_SeasonsSection> createState() => _SeasonsSectionState();
}

class _SeasonsSectionState extends ConsumerState<_SeasonsSection> {
  String? _selectedSeasonId;
  bool _isNewestFirst = false;

  @override
  void initState() {
    super.initState();
    if (widget.seasons.isNotEmpty) {
      _selectedSeasonId = widget.seasons.first.id;
    }
  }

  @override
  void didUpdateWidget(covariant _SeasonsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedSeasonId == null && widget.seasons.isNotEmpty) {
      _selectedSeasonId = widget.seasons.first.id;
    } else if (_selectedSeasonId != null &&
        !widget.seasons.any((s) => s.id == _selectedSeasonId)) {
      _selectedSeasonId = widget.seasons.isNotEmpty
          ? widget.seasons.first.id
          : null;
    }
  }

  List<Season> get _effectiveSeasons {
    if (widget.seasons.isNotEmpty) return widget.seasons;
    final distinctIds = <String>{};
    for (final e in widget.episodes) {
      if (e.seasonId != null) distinctIds.add(e.seasonId!);
    }
    if (distinctIds.isEmpty) return const [];
    final sorted = distinctIds.toList()..sort();
    return sorted.asMap().entries.map((entry) {
      return Season(
        id: entry.value,
        mediaId: widget.media.id,
        seasonNumber: entry.key + 1,
        title: 'Season ${entry.key + 1}',
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final seasons = _effectiveSeasons;
    if (widget.episodes.isEmpty && seasons.isEmpty) {
      return const SizedBox.shrink();
    }

    // Filter out unaired episodes
    final now = DateTime.now();
    var airedEpisodes = widget.episodes.where((e) {
      if (e.airDate != null && e.airDate!.isAfter(now)) return false;
      return true;
    }).toList();

    String? effectiveSelectedId = _selectedSeasonId;
    if (effectiveSelectedId != null &&
        !seasons.any((s) => s.id == effectiveSelectedId)) {
      effectiveSelectedId = seasons.isNotEmpty ? seasons.first.id : null;
    } else if (effectiveSelectedId == null && seasons.isNotEmpty) {
      effectiveSelectedId = seasons.first.id;
    }
    if (effectiveSelectedId != _selectedSeasonId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedSeasonId = effectiveSelectedId);
      });
    }

    List<Episode> displayedEpisodes = airedEpisodes;
    if (seasons.isNotEmpty && effectiveSelectedId != null) {
      final season = seasons.firstWhere(
        (s) => s.id == effectiveSelectedId,
        orElse: () => seasons.first,
      );
      final seasonProviderId = season.providerIds.isNotEmpty
          ? season.providerIds.first.id
          : null;

      final hasSeasonMapping = airedEpisodes.any((e) => e.seasonId != null);

      if (hasSeasonMapping) {
        var matched = airedEpisodes
            .where(
              (e) =>
                  e.seasonId == effectiveSelectedId ||
                  (seasonProviderId != null &&
                      e.seasonId == seasonProviderId) ||
                  (season.title != null && season.title == e.seasonId),
            )
            .toList();

        displayedEpisodes = matched;
      }
    }

    final sortedEpisodes = _isNewestFirst
        ? displayedEpisodes.reversed.toList()
        : displayedEpisodes;

    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            FlurreDimensions.spaceMD,
            FlurreDimensions.spaceMD,
            FlurreDimensions.spaceMD,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Episodes', style: FlurreTextStyles.headlineMedium),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (seasons.length > 1)
                          DropdownButton<String>(
                            value: effectiveSelectedId,
                            dropdownColor: FlurreColors.surfaceVariant,
                            underline: const SizedBox(),
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: FlurreColors.textPrimary,
                            ),
                            items: seasons.map((s) {
                              return DropdownMenuItem(
                                value: s.id,
                                child: Text(
                                  s.title ?? 'Season ${s.seasonNumber}',
                                  style: FlurreTextStyles.labelMedium.copyWith(
                                    color: FlurreColors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedSeasonId = val;
                                });
                                // Fetch episodes lazily for this season!
                                ref
                                    .read(
                                      mediaDetailNotifierProvider((
                                        providerId: widget.providerId,
                                        providerMediaId: widget.providerMediaId,
                                      )).notifier,
                                    )
                                    .fetchSeason(val);
                              }
                            },
                          ),
                        if (seasons.length > 1)
                          const SizedBox(width: FlurreDimensions.spaceMD),
                        PopupMenuButton<String>(
                          color: FlurreColors.surfaceVariant,
                          icon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.sort,
                                color: FlurreColors.textPrimary,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isNewestFirst ? 'NEWEST' : 'OLDEST',
                                style: FlurreTextStyles.labelMedium.copyWith(
                                  color: FlurreColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          onSelected: (val) {
                            setState(() {
                              _isNewestFirst = val == 'newest';
                            });
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'oldest',
                              child: Text(
                                'Oldest',
                                style: FlurreTextStyles.labelMedium.copyWith(
                                  color: FlurreColors.textPrimary,
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'newest',
                              child: Text(
                                'Newest',
                                style: FlurreTextStyles.labelMedium.copyWith(
                                  color: FlurreColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        PopupMenuButton<String>(
                          color: FlurreColors.surfaceVariant,
                          icon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.more_vert,
                                color: FlurreColors.textPrimary,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'OPTIONS',
                                style: FlurreTextStyles.labelMedium.copyWith(
                                  color: FlurreColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          onSelected: (val) async {
                            if (val == 'mark_watched') {
                              final dao = ref.read(watchProgressDaoProvider);
                              final now = DateTime.now();
                              for (final ep in displayedEpisodes) {
                                await dao.upsertProgress(
                                  WatchProgressTableCompanion.insert(
                                    mediaId: widget.media.id,
                                    episodeId: ep.id,
                                    positionSeconds: ep.durationSeconds ?? 1000,
                                    durationSeconds: Value(ep.durationSeconds),
                                    completionState: 'completed',
                                    lastWatchedAt: now,
                                  ),
                                );
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Season marked as watched'),
                                  ),
                                );
                              }
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'mark_watched',
                              child: Text(
                                'Mark Season as Watched',
                                style: FlurreTextStyles.labelMedium.copyWith(
                                  color: FlurreColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: FlurreDimensions.spaceSM),
                if (widget.isFetchingSeason)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: FlurreDimensions.spaceMD,
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: FlurreColors.primary,
                      ),
                    ),
                  )
                else if (displayedEpisodes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: FlurreDimensions.spaceMD,
                    ),
                    child: Text(
                      'No episodes available.',
                      style: FlurreTextStyles.bodyMedium.copyWith(
                        color: FlurreColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (displayedEpisodes.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: FlurreDimensions.spaceMD,
            ),
            sliver: SliverList.builder(
              itemCount: sortedEpisodes.length,
              itemBuilder: (context, index) {
                return _EpisodeTile(
                  episode: sortedEpisodes[index],
                  media: widget.media,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode, required this.media});

  final Episode episode;
  final Media media;

  @override
  Widget build(BuildContext context) {
    String? durText;
    if (episode.durationSeconds != null) {
      final m = episode.durationSeconds! ~/ 60;
      durText = '${m}m';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: FlurreDimensions.spaceSM),
      decoration: BoxDecoration(
        color: FlurreColors.surface,
        borderRadius: BorderRadius.circular(FlurreDimensions.radiusMD),
      ),
      clipBehavior: Clip.hardEdge,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            height: 80,
            child: ColoredBox(
              color: FlurreColors.surfaceVariant,
              child: episode.thumbnail != null
                  ? NetworkImageView(imageUrl: episode.thumbnail!.source)
                  : const Center(
                      child: Icon(
                        Icons.movie,
                        color: FlurreColors.textDisabled,
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(FlurreDimensions.spaceMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Episode ${episode.episodeNumber}',
                        style: FlurreTextStyles.labelMedium.copyWith(
                          color: FlurreColors.textSecondary,
                        ),
                      ),
                      if (durText != null)
                        Text(
                          durText,
                          style: FlurreTextStyles.labelMedium.copyWith(
                            color: FlurreColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: FlurreDimensions.spaceXXS),
                  Text(
                    episode.title ?? 'Episode ${episode.episodeNumber}',
                    style: FlurreTextStyles.labelLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
