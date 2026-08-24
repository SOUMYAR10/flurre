import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/services/metadata_search_orchestrator.dart';
import '../domain/services/provider_registry.dart';

/// Riverpod providers for the media feature's infrastructure layer.
///
/// The domain services themselves are pure Dart — Riverpod is used here
/// only for lifecycle management and dependency injection.

/// Singleton [ProviderRegistry] for the application lifetime.
final providerRegistryProvider = Provider<ProviderRegistry>(
  (ref) => ProviderRegistry(),
);

/// [MetadataSearchOrchestrator] wired to the registry.
///
/// Provider preference defaults to null (all eligible providers queried
/// in registration order).
final metadataSearchOrchestratorProvider =
    Provider<MetadataSearchOrchestrator>(
  (ref) => MetadataSearchOrchestrator(
    registry: ref.watch(providerRegistryProvider),
  ),
);