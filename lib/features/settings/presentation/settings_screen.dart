import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../media/domain/models/account_user.dart';
import '../../media/domain/providers/account_provider.dart';
import '../../media/di/media_providers.dart';

final accountUsersProvider = FutureProvider<Map<String, AccountUser?>>((ref) async {
  final registry = ref.watch(providerRegistryProvider);
  final map = <String, AccountUser?>{};
  for (final provider in registry.accountProviders) {
    if (provider.isAuthenticated) {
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
          if (accounts.isEmpty)
            const Text('No account providers available.'),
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
                if (provider.isAuthenticated) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (user?.avatarUrl != null) ...[
                            CircleAvatar(
                              backgroundImage: NetworkImage(user!.avatarUrl!),
                              radius: 16,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text('Connected as ${user?.displayName ?? 'Unknown User'}'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Sync Status: Active', style: TextStyle(color: Colors.green)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Disconnect ${provider.identity.displayName}?'),
                              content: Text(
                                'Disconnecting ${provider.identity.displayName} will stop account synchronization and remove the saved ${provider.identity.displayName} session from Flurre. Your local library and watch history will not be deleted.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Disconnect', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );

                          if (confirmed == true) {
                            await provider.disconnect();
                            if (context.mounted) {
                              ref.invalidate(accountUsersProvider);
                            }
                          }
                        },
                        child: const Text('Disconnect'),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Not connected.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            if (provider.identity.providerId == 'mal') {
                              // We know MalProvider has a connect method (from our implementation)
                              // We import mal_provider to cast. Wait, let's just cast dynamically for simplicity to avoid direct dependency if we can.
                              // Actually, direct cast to MalProvider is fine.
                              // But wait, it's better to avoid importing data layer in presentation directly if not needed.
                              // Since Dart allows dynamic dispatch or we can just import. Let's use dynamic.
                              await (provider as dynamic).connect();
                              ref.invalidate(accountUsersProvider);
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to connect: $e')),
                              );
                            }
                          }
                        },
                        child: Text('Connect ${provider.identity.displayName}'),
                      ),
                    ],
                  );
                }
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, stack) => Text('Error loading account state: $err'),
            ),
          ],
        ),
      ),
    );
  }
}