import '../episode.dart';
import '../media.dart';
import '../media_source.dart';
import 'provider_identity.dart';

/// Contract for a provider that can locate available sources for media
/// or episodes.
///
/// A [SourceProvider] returns [MediaSource] records describing available
/// sources. It does NOT return playback URLs, perform scraping, or bypass
/// access controls. The playback layer resolves stream details separately.
abstract class SourceProvider implements ProviderIdentity {
  /// Find available sources for a logical [Media] item.
  Future<List<MediaSource>> findSources(Media media);

  /// Find available sources for a specific [Episode].
  Future<List<MediaSource>> findEpisodeSources(Episode episode);
}