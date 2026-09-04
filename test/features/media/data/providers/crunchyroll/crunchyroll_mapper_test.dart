import 'package:flutter_test/flutter_test.dart';

import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_mapper.dart';
import 'package:flurre/features/media/data/providers/crunchyroll/crunchyroll_models.dart';
import 'package:flurre/features/media/domain/models/media_list_entry.dart';
import 'package:flurre/features/media/domain/watch_progress.dart';

// ── Helpers ────────────────────────────────────────────────────────────────────

CrunchyrollProfile _profile({
  String accountId = 'acc-1',
  String profileId = 'prof-1',
  String? username = 'AnimeFan',
  String? avatar = 'https://img.example.com/avatar.png',
}) => CrunchyrollProfile(
  accountId: accountId,
  profileId: profileId,
  username: username,
  avatar: avatar,
);

CrunchyrollHistoryItem _histItem({
  String id = 'ep-1',
  String? seriesId = 'series-1',
  String? seriesTitle = 'My Anime',
  bool fullyWatched = true,
  int? playhead = 1380,
  int? duration = 1440,
  DateTime? lastModified,
  String? episodeId,
  String? episodeNumber = '1',
  int? seasonNumber = 1,
}) => CrunchyrollHistoryItem(
  id: id,
  fullyWatched: fullyWatched,
  playheadSeconds: playhead,
  durationSeconds: duration,
  lastModified: lastModified ?? DateTime.utc(2024, 3, 10),
  seriesId: seriesId,
  seriesTitle: seriesTitle,
  episodeId: episodeId ?? id,
  episodeNumber: episodeNumber,
  seasonNumber: seasonNumber,
);

CrunchyrollWatchlistItem _wlItem({
  String id = 'series-1',
  String? title = 'Show A',
}) => CrunchyrollWatchlistItem(id: id, title: title, seriesId: id);

// ── Tests ──────────────────────────────────────────────────────────────────────

void main() {
  group('CrunchyrollMapper — AccountUser', () {
    test('41. maps profile to AccountUser with correct fields', () {
      final user = CrunchyrollMapper.toAccountUser(_profile());
      expect(user.providerId, 'crunchyroll');
      expect(user.displayName, 'AnimeFan');
      expect(user.avatarUrl, 'https://img.example.com/avatar.png');
      expect(user.userId, isNotEmpty);
    });

    test('42. falls back to email when username is null', () {
      final prof = CrunchyrollProfile(
        accountId: 'acc-1',
        profileId: 'prof-1',
        username: null,
        email: 'user@example.com',
      );
      final user = CrunchyrollMapper.toAccountUser(prof);
      expect(user.displayName, 'user@example.com');
    });

    test(
      '43. falls back to default name when both username and email are null',
      () {
        final prof = CrunchyrollProfile(
          accountId: 'acc-1',
          profileId: 'prof-1',
        );
        final user = CrunchyrollMapper.toAccountUser(prof);
        expect(user.displayName, isNotEmpty);
      },
    );
  });

  group('CrunchyrollMapper — ProviderId', () {
    test('44. creates ProviderId with crunchyroll provider', () {
      final pid = CrunchyrollMapper.toProviderId('series-123');
      expect(pid.provider, 'crunchyroll');
      expect(pid.id, 'series-123');
      expect(pid.url, contains('series-123'));
    });
  });

  group('CrunchyrollMapper — historyToListEntry', () {
    test('45. completed series status when all episodes fully watched', () {
      final items = [
        _histItem(seriesId: 's1', fullyWatched: true),
        _histItem(id: 'ep-2', seriesId: 's1', fullyWatched: true),
      ];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show A',
        episodes: items,
        totalEpisodeCount: 2,
      );
      expect(entry.status, MediaListStatus.completed);
      expect(entry.episodesWatched, 2);
    });

    test('46. watching status when not all episodes are done', () {
      final items = [
        _histItem(seriesId: 's1', fullyWatched: true),
        _histItem(id: 'ep-2', seriesId: 's1', fullyWatched: false),
      ];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show B',
        episodes: items,
        totalEpisodeCount: 12,
      );
      expect(entry.status, MediaListStatus.watching);
    });

    test('47. startedAt is the earliest timestamp', () {
      final early = DateTime.utc(2023, 1, 1);
      final late = DateTime.utc(2024, 6, 1);
      final items = [
        _histItem(seriesId: 's1', lastModified: late),
        _histItem(id: 'ep-2', seriesId: 's1', lastModified: early),
      ];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show',
        episodes: items,
      );
      expect(entry.startedAt, early);
    });

    test('48. completedAt is the latest timestamp when completed', () {
      final early = DateTime.utc(2023, 1, 1);
      final late = DateTime.utc(2024, 6, 1);
      final items = [
        _histItem(seriesId: 's1', lastModified: early, fullyWatched: true),
        _histItem(
          id: 'ep-2',
          seriesId: 's1',
          lastModified: late,
          fullyWatched: true,
        ),
      ];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show',
        episodes: items,
        totalEpisodeCount: 2,
      );
      expect(entry.completedAt, late);
    });

    test('49. completedAt is null when not completed', () {
      final items = [_histItem(seriesId: 's1', fullyWatched: true)];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show',
        episodes: items,
        totalEpisodeCount: 12,
      );
      expect(entry.completedAt, isNull);
    });

    test('50. planning status for empty episode list', () {
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Empty Show',
        episodes: [],
      );
      expect(entry.status, MediaListStatus.planning);
    });

    test('51. real dates NOT replaced with DateTime.now()', () {
      final historical = DateTime.utc(2022, 4, 15);
      final items = [_histItem(seriesId: 's1', lastModified: historical)];
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Old Show',
        episodes: items,
      );
      // startedAt must be the historical date, not a date close to now.
      expect(entry.startedAt, historical);
      final diff = DateTime.now().difference(historical).abs();
      expect(diff.inDays, greaterThan(300));
    });

    test('52. providerId is crunchyroll', () {
      final entry = CrunchyrollMapper.historyToListEntry(
        seriesId: 's1',
        seriesTitle: 'Show',
        episodes: [_histItem(seriesId: 's1')],
      );
      expect(entry.providerId, 'crunchyroll');
      expect(entry.providerMediaId, 's1');
    });
  });

  group('CrunchyrollMapper — historyItemToWatchProgress', () {
    test('53. completed episode maps to completed state', () {
      final progress = CrunchyrollMapper.historyItemToWatchProgress(
        _histItem(fullyWatched: true),
      );
      expect(progress, isNotNull);
      expect(progress!.completionState, WatchCompletionState.completed);
    });

    test('54. partial episode maps to inProgress state', () {
      final progress = CrunchyrollMapper.historyItemToWatchProgress(
        _histItem(fullyWatched: false, playhead: 600),
      );
      expect(progress, isNotNull);
      expect(progress!.completionState, WatchCompletionState.inProgress);
      expect(progress.positionSeconds, 600);
    });

    test('55. mediaId is namespaced crunchyroll:<seriesId>', () {
      final progress = CrunchyrollMapper.historyItemToWatchProgress(
        _histItem(seriesId: 'series-42'),
      );
      expect(progress!.mediaId, 'crunchyroll:series-42');
    });

    test('56. returns null when seriesId is missing', () {
      final item = _histItem(seriesId: null);
      final progress = CrunchyrollMapper.historyItemToWatchProgress(item);
      expect(progress, isNull);
    });

    test('57. lastWatchedAt is preserved from source', () {
      final ts = DateTime.utc(2024, 5, 20, 14, 0);
      final progress = CrunchyrollMapper.historyItemToWatchProgress(
        _histItem(lastModified: ts),
      );
      expect(progress!.lastWatchedAt, ts);
    });
  });

  group('CrunchyrollMapper — watchlistItemToListEntry', () {
    test('58. maps watchlist item to planning status', () {
      final entry = CrunchyrollMapper.watchlistItemToListEntry(
        _wlItem(id: 'series-99', title: 'Plan To Watch'),
      );
      expect(entry.status, MediaListStatus.planning);
      expect(entry.title, 'Plan To Watch');
      expect(entry.providerId, 'crunchyroll');
    });
  });

  group('CrunchyrollMapper — toCrunchyList', () {
    test('59. maps summary and items to CrunchyList', () {
      final summary = CrunchyrollListSummary(
        listId: 'list-1',
        title: 'Favorites',
        modifiedAt: DateTime.utc(2024, 1, 1),
        total: 2,
      );
      final items = [
        CrunchyrollListItemDto(
          listItemId: 'item-1',
          seriesId: 's-1',
          title: 'Anime A',
        ),
        CrunchyrollListItemDto(
          listItemId: 'item-2',
          seriesId: 's-2',
          title: 'Anime B',
        ),
      ];
      final list = CrunchyrollMapper.toCrunchyList(summary, items);
      expect(list.id, 'list-1');
      expect(list.title, 'Favorites');
      expect(list.items, hasLength(2));
      expect(list.items.first.seriesId, 's-1');
    });
  });

  group('CrunchyrollMapper — groupHistoryBySeries', () {
    test('60. groups items by seriesId correctly', () {
      final items = [
        _histItem(id: 'ep-1', seriesId: 'series-A'),
        _histItem(id: 'ep-2', seriesId: 'series-B'),
        _histItem(id: 'ep-3', seriesId: 'series-A'),
      ];
      final grouped = CrunchyrollMapper.groupHistoryBySeries(items);
      expect(grouped.keys, containsAll(['series-A', 'series-B']));
      expect(grouped['series-A'], hasLength(2));
      expect(grouped['series-B'], hasLength(1));
    });

    test('61. skips items with null seriesId', () {
      final items = [
        _histItem(id: 'ep-1', seriesId: 'series-A'),
        _histItem(id: 'ep-2', seriesId: null),
      ];
      final grouped = CrunchyrollMapper.groupHistoryBySeries(items);
      expect(grouped.keys, contains('series-A'));
      expect(grouped.keys, hasLength(1));
    });

    test('62. no duplicate canonical media for same series', () {
      final items = List.generate(
        5,
        (i) => _histItem(id: 'ep-$i', seriesId: 'series-X'),
      );
      final grouped = CrunchyrollMapper.groupHistoryBySeries(items);
      // Only one key for the series — no duplicate entries.
      expect(grouped.keys, hasLength(1));
      expect(grouped['series-X'], hasLength(5));
    });
  });
}
