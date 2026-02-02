import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key});

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Community Games')),
      body: gameState.when(
        data: (games) => games.isEmpty
            ? const Center(child: Text('No Upcoming Games'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: games.length,
                itemBuilder: (context, index) {
                  final game = games[index];
                  final needed = game.neededPlayers - game.joinedPlayersCount;
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(game.turf?.name ?? 'Unknown Turf',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              ),
                              Chip(
                                label: Text(needed > 0 ? '$needed Spots Left' : 'Full'),
                                backgroundColor: needed > 0 ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                              )
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${game.date.toLocal().toString().split(' ')[0]} | ${game.startTime} - ${game.endTime}'),
                          Text('Hosted by ${game.host?.name ?? "Unknown"}'),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: needed > 0 
                                  ? () => _joinGame(game.id)
                                  : null,
                              child: const Text('Join Game'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-game'),
        label: const Text('Host Game'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _joinGame(String gameId) async {
    try {
      await ref.read(gameControllerProvider.notifier).joinGame(gameId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Joined Game Successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
