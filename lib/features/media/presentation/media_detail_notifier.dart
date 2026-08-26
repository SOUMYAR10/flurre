import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/media_providers.dart';
import '../domain/repositories/metadata_repository.dart';
import 'media_detail_state.dart';

/// Creates a family of notifiers keyed by (providerId, providerMediaId).
final mediaDetailNotifierProvider = NotifierProvider.family<
    MediaDetailNotifier, MediaDetailState, ({String providerId, String providerMediaId})>(
  MediaDetailNotifier.new,
);

/// Presentation-layer notifier that drives the media detail screen.
///
/// Depends on [MetadataRepository] through Riverpod — never calls
/// AniList or any provider directly.
class MediaDetailNotifier
    extends FamilyNotifier<MediaDetailState, ({String providerId, String providerMediaId})> {
  @override
  MediaDetailState build(({String providerId, String providerMediaId}) arg) {
    // Auto-load on creation
    _load();
    return const MediaDetailLoading();
  }

  MetadataRepository get _repository => ref.read(metadataRepositoryProvider);

  Future<void> _load() async {
    try {
      final media = await _repository.getMedia(
        arg.providerId,
        arg.providerMediaId,
      );
      if (media != null) {
        state = MediaDetailLoaded(media: media);
      } else {
        state = const MediaDetailError(
          message: 'Media not found. It may have been removed.',
        );
      }
    } catch (e) {
      state = MediaDetailError(
        message: 'Failed to load details. Please try again.',
      );
    }
  }

  /// Retry loading after an error.
  Future<void> retry() async {
    state = const MediaDetailLoading();
    await _load();
  }
}
