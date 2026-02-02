import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyHostedGamesScreen extends ConsumerStatefulWidget {
  const MyHostedGamesScreen({super.key});

  @override
  ConsumerState<MyHostedGamesScreen> createState() =>
      _MyHostedGamesScreenState();
}

class _MyHostedGamesScreenState extends ConsumerState<MyHostedGamesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(hostedGamesControllerProvider.notifier).getMyHostedGames(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hostedGamesState = ref.watch(hostedGamesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Hosted Games'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref
                  .read(hostedGamesControllerProvider.notifier)
                  .getMyHostedGames();
            },
          ),
        ],
      ),
      body: hostedGamesState.when(
        data: (games) => games.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.sports_soccer, size: 80, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No hosted games yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Create a game to get started!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: () => ref
                    .read(hostedGamesControllerProvider.notifier)
                    .getMyHostedGames(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    final needed = game.neededPlayers - game.joinedPlayersCount;
                    final isFull = needed <= 0;
                    final isPast = game.date.isBefore(DateTime.now());

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        game.turf?.name ?? 'Unknown Turf',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        game.turf?.location ?? '',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    isPast
                                        ? 'Completed'
                                        : isFull
                                        ? 'Full'
                                        : '$needed Spots Left',
                                  ),
                                  backgroundColor: isPast
                                      ? Colors.grey.withOpacity(0.2)
                                      : isFull
                                      ? Colors.red.withOpacity(0.2)
                                      : Colors.green.withOpacity(0.2),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  game.date.toLocal().toString().split(' ')[0],
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(width: 16),
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${game.startTime} - ${game.endTime}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.people,
                                  size: 16,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${game.joinedPlayersCount}/${game.neededPlayers} players',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $err'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(hostedGamesControllerProvider.notifier)
                      .getMyHostedGames();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
