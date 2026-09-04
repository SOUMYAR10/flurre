import 'package:flutter/material.dart';

import 'media_item.dart';

/// Static mock data for the Home screen.
///
/// All data is local – no network requests are made.
/// Replace each list with a call to its corresponding repository
/// when the data layer is implemented in a later phase.
abstract final class HomeMockData {
  // ── Hero / featured ──────────────────────────────────────────────────────
  static const List<MediaItem> featured = [
    MediaItem(
      id: 'feat_1',
      title: 'Celestial Vanguard',
      subtitle:
          'Warriors from a forgotten dimension must unite against an ancient '
          'cosmic threat before the stars go dark forever.',
      thumbnailColor: Color(0xFF0D1B4B),
      genre: 'Action · Adventure',
      contentRating: 'TV-14',
      year: '2024',
    ),
  ];

  // ── Continue Watching ────────────────────────────────────────────────────
  static const List<ContinueWatchingItem> continueWatching = [
    ContinueWatchingItem(
      media: MediaItem(
        id: 'cw_1',
        title: 'Iron Resonance',
        subtitle: '',
        thumbnailColor: Color(0xFF1A0A3D),
      ),
      episodeLabel: 'S2 E7',
      episodeTitle: 'The Shattered Gate',
      progress: 0.62,
    ),
    ContinueWatchingItem(
      media: MediaItem(
        id: 'cw_2',
        title: 'Phantom Circuit',
        subtitle: '',
        thumbnailColor: Color(0xFF062A2A),
      ),
      episodeLabel: 'S1 E11',
      episodeTitle: 'Frequency Zero',
      progress: 0.33,
    ),
    ContinueWatchingItem(
      media: MediaItem(
        id: 'cw_3',
        title: 'Void Runners',
        subtitle: '',
        thumbnailColor: Color(0xFF2D0A0A),
      ),
      episodeLabel: 'S3 E2',
      episodeTitle: 'New World Order',
      progress: 0.88,
    ),
    ContinueWatchingItem(
      media: MediaItem(
        id: 'cw_4',
        title: 'Signal Lost',
        subtitle: '',
        thumbnailColor: Color(0xFF0A2D1A),
      ),
      episodeLabel: 'S1 E5',
      episodeTitle: 'Dead Zone',
      progress: 0.15,
    ),
  ];

  // ── Watchlist / My List ──────────────────────────────────────────────────
  static const List<MediaItem> watchlist = [
    MediaItem(
      id: 'wl_1',
      title: 'Solar Drift',
      subtitle: '',
      thumbnailColor: Color(0xFF1A2D0A),
    ),
    MediaItem(
      id: 'wl_2',
      title: 'Echo Protocol',
      subtitle: '',
      thumbnailColor: Color(0xFF1A1A0A),
    ),
    MediaItem(
      id: 'wl_3',
      title: 'Dark Meridian',
      subtitle: '',
      thumbnailColor: Color(0xFF0A0A2D),
    ),
    MediaItem(
      id: 'wl_4',
      title: 'Twin Harbors',
      subtitle: '',
      thumbnailColor: Color(0xFF2D1A0A),
    ),
    MediaItem(
      id: 'wl_5',
      title: 'Fracture Point',
      subtitle: '',
      thumbnailColor: Color(0xFF1A0A1A),
    ),
    MediaItem(
      id: 'wl_6',
      title: 'Nova Circuit',
      subtitle: '',
      thumbnailColor: Color(0xFF0A1A2D),
    ),
  ];

  // ── Recently Watched ─────────────────────────────────────────────────────
  static const List<MediaItem> recentlyWatched = [
    MediaItem(
      id: 'rw_1',
      title: 'Midnight Cipher',
      subtitle: '',
      thumbnailColor: Color(0xFF0A1628),
    ),
    MediaItem(
      id: 'rw_2',
      title: 'Storm Protocol',
      subtitle: '',
      thumbnailColor: Color(0xFF280A16),
    ),
    MediaItem(
      id: 'rw_3',
      title: 'Crystal Nexus',
      subtitle: '',
      thumbnailColor: Color(0xFF0A2816),
    ),
    MediaItem(
      id: 'rw_4',
      title: 'Null Vector',
      subtitle: '',
      thumbnailColor: Color(0xFF16280A),
    ),
    MediaItem(
      id: 'rw_5',
      title: 'Riftborne',
      subtitle: '',
      thumbnailColor: Color(0xFF28160A),
    ),
  ];

  // ── Discover ──────────────────────────────────────────────────────────────
  static const List<MediaItem> discover = [
    MediaItem(
      id: 'd_1',
      title: 'Ember Throne',
      subtitle: 'Fantasy · Drama',
      thumbnailColor: Color(0xFF2D1500),
    ),
    MediaItem(
      id: 'd_2',
      title: 'Silent Array',
      subtitle: 'Thriller · Mystery',
      thumbnailColor: Color(0xFF001528),
    ),
    MediaItem(
      id: 'd_3',
      title: 'Deep Signal',
      subtitle: 'Drama · Adventure',
      thumbnailColor: Color(0xFF002815),
    ),
    MediaItem(
      id: 'd_4',
      title: 'Iron Bloom',
      subtitle: 'Action · Romance',
      thumbnailColor: Color(0xFF280015),
    ),
    MediaItem(
      id: 'd_5',
      title: 'Cascade Unit',
      subtitle: 'Sci-Fi · Action',
      thumbnailColor: Color(0xFF001515),
    ),
    MediaItem(
      id: 'd_6',
      title: 'Mirror Arc',
      subtitle: 'Mystery · Thriller',
      thumbnailColor: Color(0xFF151500),
    ),
    MediaItem(
      id: 'd_7',
      title: 'Apex Core',
      subtitle: 'Sci-Fi · Comedy',
      thumbnailColor: Color(0xFF150028),
    ),
    MediaItem(
      id: 'd_8',
      title: 'Hollow Sun',
      subtitle: 'Drama · Sci-Fi',
      thumbnailColor: Color(0xFF002828),
    ),
  ];
}
