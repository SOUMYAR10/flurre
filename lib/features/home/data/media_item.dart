import 'package:flutter/material.dart';

/// Lightweight UI model for a single media title.
///
/// Uses a [Color] as a placeholder thumbnail until real artwork
/// is supplied by a repository in a later phase.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.thumbnailColor,
    this.genre = '',
    this.contentRating = '',
    this.year = '',
  });

  final String id;
  final String title;

  /// Short description shown in hero banners and detail views.
  final String subtitle;

  /// Placeholder fill color used until real artwork is available.
  final Color thumbnailColor;

  final String genre;
  final String contentRating;
  final String year;
}

/// Lightweight UI model for a continue-watching entry.
class ContinueWatchingItem {
  const ContinueWatchingItem({
    required this.media,
    required this.episodeLabel,
    required this.episodeTitle,
    required this.progress,
  });

  final MediaItem media;

  /// Human-readable episode identifier, e.g. "S2 E7".
  final String episodeLabel;

  final String episodeTitle;

  /// Watch progress in the range 0.0 – 1.0.
  final double progress;
}
