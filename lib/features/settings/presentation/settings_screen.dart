
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_error.dart';
import '../../home/presentation/home_notifier.dart';
import '../../library/presentation/library_notifier.dart';
import '../../library/presentation/playlists_notifier.dart';
import '../../media/data/providers/crunchyroll/crunchyroll_account_provider.dart';
import '../../media/domain/models/account_user.dart';
import '../../media/domain/providers/account_provider.dart';
import '../../media/di/media_providers.dart';

final accountUsersProvider = FutureProvider<Map<String, AccountUser?>>((
  ref,
) async {
  final registry = ref.watch(providerRegistryProvider);
  final map = <String, AccountUser?>{};
  for (final provider in registry.accountProviders) {
    // CrunchyrollAccountProvider.isAuthenticated is async; use the async check
    // for it, fall back to sync for others.
    bool authed;
    if (provider is CrunchyrollAccountProvider) {
      authed = await provider.isAuthenticatedAsync;
    } else {
      authed = provider.isAuthenticated;
    }
    if (authed) {
      try {
        map[provider.identity.providerId] = await provider.currentUser;
      } catch (_) {
        map[provider.identity.providerId] = null;
      }
    } else {
      map[provider.identity.providerId] = null;
    }
  }
  return map;
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(providerRegistryProvider);
    final accounts = registry.accountProviders;
    final accountState = ref.watch(accountUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Connected Accounts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (accounts.isEmpty) const Text('No account providers available.'),
          for (final provider in accounts)
            _buildProviderCard(context, ref, provider, accountState),
        ],
      ),
    );
  }

  Widget _buildProviderCard(
    BuildContext context,
    WidgetRef ref,
    AccountProvider provider,
    AsyncValue<Map<String, AccountUser?>> accountState,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              provider.identity.displayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            accountState.when(
              data: (map) {
                final user = map[provider.identity.providerId];
                final isConnected = user != null;
                if (isConnected) {
                  return _ConnectedView(
                    provider: provider,
                    user: user,
                    onDisconnect: () async {
                      if (provider is CrunchyrollAccountProvider) {
                        try {
                          final importService = ref.read(
                            crunchyrollImportServiceProvider,
                          );
                          await importService.clearAllImportedData();
                        } catch (_) {}
                      }
                      await provider.disconnect();
                      if (context.mounted) ref.invalidate(accountUsersProvider);
                    },
                    onImport: provider is CrunchyrollAccountProvider
                        ? () => _showImportDialog(context, ref)
                        : provider.identity.providerId == 'mal'
                        ? () => _runMalImport(context, ref)
                        : provider.identity.providerId == 'anilist'
                        ? () => _runAnilistImport(context, ref)
                        : null,
                  );
                } else {
                  return _DisconnectedView(
                    provider: provider,
                    onConnect: () => _handleConnect(context, ref, provider),
                  );
                }
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text(
                'Error loading account state: ${err is AppError ? err.message : err}',
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            Text(
              'Developer Options',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _handleConnect(
    BuildContext context,
    WidgetRef ref,
    AccountProvider provider,
  ) async {
    final scaffold = ScaffoldMessenger.of(context);
    try {
      if (provider is CrunchyrollAccountProvider) {
        await _showCrunchyrollCookieDialog(context, ref, provider);
      } else if (provider.identity.providerId == 'mal' ||
          provider.identity.providerId == 'anilist') {
        await (provider as dynamic).connect();
        ref.invalidate(accountUsersProvider);
        if (context.mounted) {
          scaffold.showSnackBar(
            SnackBar(
              content: Text('${provider.identity.displayName} connected!'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e.toString().replaceAll('Exception: ', '');
        scaffold.showSnackBar(
          SnackBar(content: Text('Failed to connect: $msg')),
        );
      }
    }
  }

  /// Shows the Crunchyroll cookie-import dialog.
  ///
  /// The `etp_rt` cookie is sensitive and must be treated with the same care
  /// as a password.  We never display it after submission, never log it, and
  /// pass it directly to [CrunchyrollAccountProvider.connectWithEtpRt] which
  /// exchanges it immediately for a bearer token.
  Future<void> _showCrunchyrollCookieDialog(
    BuildContext context,
    WidgetRef ref,
    CrunchyrollAccountProvider provider,
  ) async {
    final controller = TextEditingController();
    bool obscure = true;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Connect Crunchyroll'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const _CrunchyrollSecurityWarning(),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'etp_rt cookie value',
                    helperText:
                        'Open cr.com → DevTools → Application → Cookies',
                    helperMaxLines: 2,
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => obscure = !obscure),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Connect'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final etpRt = controller.text.trim();
    controller.clear(); // Clear from memory after reading

    if (etpRt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cookie value must not be empty.')),
      );
      return;
    }

    try {
      await provider.connectWithEtpRt(etpRt);
      ref.invalidate(accountUsersProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Crunchyroll connected!')));
      }
    } catch (e) {
      if (context.mounted) {
        final msg = e is AppError ? e.message : e.toString();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to connect: $msg')));
      }
    }
  }

  /// Shows the import preview dialog for Crunchyroll.
  Future<void> _showImportDialog(BuildContext context, WidgetRef ref) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _CrunchyrollImportDialog(),
    ).ignore();
  }

  Future<void> _runMalImport(BuildContext context, WidgetRef ref) async {
    final overwrite = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import from MAL'),
        content: const Text(
          'Do you want to overwrite existing matching entries in your library with MAL data (migration mode), or skip items already in your library?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Skip existing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Overwrite (Migrate)'),
          ),
        ],
      ),
    );

    if (overwrite == null) return;

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Starting MAL import...')));
    }
    try {
      final service = ref.read(malImportServiceProvider);
      final data = await service.fetchData();
      final result = await service.importData(data, overwrite: overwrite);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Imported ${result.importedWatchlistItems} MAL items. ${result.errors.length} errors.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('MAL Import failed: $e')));
      }
    }
  }

  Future<void> _runAnilistImport(BuildContext context, WidgetRef ref) async {
    final overwrite = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import from AniList'),
        content: const Text(
          'Do you want to overwrite existing matching entries in your library with AniList data (migration mode), or skip items already in your library?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Skip existing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Overwrite (Migrate)'),
          ),
        ],
      ),
    );

    if (overwrite == null) return;

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Starting AniList import...')),
      );
    }
    try {
      final service = ref.read(anilistImportServiceProvider);
      final data = await service.fetchData();
      final result = await service.importData(data, overwrite: overwrite);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Imported ${result.importedWatchlistItems} AniList items. ${result.errors.length} errors.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('AniList Import failed: $e')));
      }
    }
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _ConnectedView extends StatelessWidget {
  const _ConnectedView({
    required this.provider,
    required this.user,
    required this.onDisconnect,
    this.onImport,
  });

  final AccountProvider provider;
  final AccountUser user;
  final Future<void> Function() onDisconnect;
  final VoidCallback? onImport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (user.avatarUrl != null &&
                (user.avatarUrl!.startsWith('http://') ||
                    user.avatarUrl!.startsWith('https://'))) ...[
              CircleAvatar(
                backgroundImage: NetworkImage(user.avatarUrl!),
                onBackgroundImageError: (exception, stackTrace) {},
                radius: 16,
              ),
              const SizedBox(width: 8),
            ] else ...[
              CircleAvatar(
                radius: 16,
                child: Text(
                  user.displayName.trim().isNotEmpty
                      ? user.displayName.trim()[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text('Connected as ${user.displayName}')),
          ],
        ),
        if (provider.identity.providerId == 'crunchyroll') ...[
          const SizedBox(height: 8),
          const Text(
            'Read-only access (history, watchlist, Crunchylists)',
            style: TextStyle(fontSize: 12),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            if (onImport != null)
              OutlinedButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.download_outlined),
                label: Text('Import from ${provider.identity.displayName}'),
              ),
            ElevatedButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Disconnect ${provider.identity.displayName}?'),
                    content: Text(
                      'Disconnecting ${provider.identity.displayName} will stop account synchronization and remove '
                      'the saved session from Flurre. All imported library entries and watch progress '
                      'from this provider will be permanently deleted from your local database.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text(
                          'Disconnect',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) await onDisconnect();
              },
              child: const Text('Disconnect'),
            ),
          ],
        ),
      ],
    );
  }
}

class _DisconnectedView extends StatelessWidget {
  const _DisconnectedView({required this.provider, required this.onConnect});

  final AccountProvider provider;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Not connected.'),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onConnect,
          child: Text('Connect ${provider.identity.displayName}'),
        ),
      ],
    );
  }
}

/// Security warning shown when the user is about to paste their etp_rt cookie.
class _CrunchyrollSecurityWarning extends StatelessWidget {
  const _CrunchyrollSecurityWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withAlpha(0x33),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.amber, size: 18),
              SizedBox(width: 6),
              Text(
                'Security notice',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            'Your Crunchyroll session cookie (etp_rt) is sensitive — '
            'it can provide access to your account. '
            'Flurre stores it only in encrypted secure storage and never '
            'shares it. Never share it with anyone else.',
            style: TextStyle(fontSize: 12),
          ),
          SizedBox(height: 6),
          Text(
            'Crunchyroll does not offer an official third-party API. '
            'This connection uses an unofficial mechanism that may break '
            'without notice.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Import preview dialog for Crunchyroll.
class _CrunchyrollImportDialog extends ConsumerStatefulWidget {
  const _CrunchyrollImportDialog();

  @override
  ConsumerState<_CrunchyrollImportDialog> createState() =>
      _CrunchyrollImportDialogState();
}

class _CrunchyrollImportDialogState
    extends ConsumerState<_CrunchyrollImportDialog> {
  _ImportPhase _phase = _ImportPhase.loading;
  String? _error;
  dynamic _preview;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    try {
      final service = ref.read(crunchyrollImportServiceProvider);
      final preview = await service.buildPreview();
      if (mounted) {
        setState(() {
          _preview = preview;
          _phase = _ImportPhase.preview;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is AppError ? e.message : e.toString();
          _phase = _ImportPhase.error;
        });
      }
    }
  }

  Future<void> _runImport() async {
    setState(() => _phase = _ImportPhase.importing);
    try {
      final service = ref.read(crunchyrollImportServiceProvider);
      final data = await service.fetchData();
      final result = await service.importData(data);
      // Refresh Home so watchlist appears in Library/Home immediately
      try {
        ref.invalidate(homeNotifierProvider);
        ref.invalidate(libraryNotifierProvider);
        ref.invalidate(playlistsNotifierProvider);
      } catch (_) {}
      if (mounted) {
        setState(() {
          _preview = result;
          _phase = _ImportPhase.done;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is AppError ? e.message : e.toString();
          _phase = _ImportPhase.error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crunchyroll Import'),
      content: _buildContent(),
      actions: _buildActions(),
    );
  }

  Widget _buildContent() {
    switch (_phase) {
      case _ImportPhase.loading:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Fetching account data…'),
          ],
        );
      case _ImportPhase.preview:
        final p = _preview;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Found:'),
            const SizedBox(height: 8),
            _Row('Series', '${p.totalSeries}'),
            _Row('Watched episodes', '${p.watchedEpisodes}'),
            _Row('Currently watching', '${p.currentlyWatching}'),
            _Row('Completed', '${p.completed}'),
            _Row('Watchlist items', '${p.watchlistItems}'),
            _Row('Crunchylists', '${p.crunchylists}'),
            if (p.needsReview > 0) ...[
              const SizedBox(height: 8),
              Text(
                '${p.needsReview} titles need review',
                style: const TextStyle(color: Colors.orange),
              ),
            ],
          ],
        );
      case _ImportPhase.importing:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Importing…'),
          ],
        );
      case _ImportPhase.done:
        final r = _preview;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Import complete!'),
            const SizedBox(height: 8),
            _Row('Series imported', '${r.importedSeries}'),
            _Row('Episodes imported', '${r.importedEpisodes}'),
            _Row('Watchlist items', '${r.importedWatchlistItems}'),
            _Row('Crunchylists', '${r.importedCrunchylists}'),
            if (r.unmatchedCount > 0)
              _Row('Needs review', '${r.unmatchedCount}'),
          ],
        );
      case _ImportPhase.error:
        return Text('Error: ${_error ?? "Unknown error"}');
    }
  }

  List<Widget> _buildActions() {
    switch (_phase) {
      case _ImportPhase.loading:
      case _ImportPhase.importing:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ];
      case _ImportPhase.preview:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(onPressed: _runImport, child: const Text('Import All')),
        ];
      case _ImportPhase.done:
      case _ImportPhase.error:
        return [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ];
    }
  }
}

enum _ImportPhase { loading, preview, importing, done, error }

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}


