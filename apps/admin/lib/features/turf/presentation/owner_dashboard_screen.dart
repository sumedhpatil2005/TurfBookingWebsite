import 'package:admin/features/turf/presentation/owner_turf_details_screen.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch ONLY my turfs
    Future.microtask(
      () => ref.read(turfControllerProvider.notifier).getMyTurfs(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final turfState = ref.watch(turfControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(turfControllerProvider.notifier).getMyTurfs(),
        child: turfState.when(
          data: (turfs) => turfs.isEmpty
              ? const Center(child: Text('No Turfs Assigned Yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: turfs.length,
                  itemBuilder: (context, index) {
                    final turf = turfs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        title: Text(turf.name),
                        subtitle: Text(
                          '${turf.location} | \u20B9${turf.pricePerHour}/hr',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OwnerTurfDetailsScreen(
                                turf: turf,
                                preloadedBookings: turf.bookings,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ),
    );
  }
}
