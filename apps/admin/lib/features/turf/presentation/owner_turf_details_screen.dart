import 'package:admin/features/turf/presentation/edit_turf_screen.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OwnerTurfDetailsScreen extends ConsumerStatefulWidget {
  final Turf turf;
  final List<dynamic>? preloadedBookings; // From getMyTurfs include

  const OwnerTurfDetailsScreen({
    super.key,
    required this.turf,
    this.preloadedBookings,
  });

  @override
  ConsumerState<OwnerTurfDetailsScreen> createState() =>
      _OwnerTurfDetailsScreenState();
}

class _OwnerTurfDetailsScreenState
    extends ConsumerState<OwnerTurfDetailsScreen> {
  void _updateStatus(String bookingId, BookingStatus newStatus) async {
    try {
      await ref
          .read(bookingControllerProvider.notifier)
          .updateStatus(bookingId, newStatus);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Booking ${newStatus.name}')));
      // Refresh the turf data
      ref.read(turfControllerProvider.notifier).getMyTurfs();
      Navigator.of(context).pop(); // Go back to refresh list
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _editTurf() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditTurfScreen(turf: widget.turf),
      ),
    );

    if (result == true && mounted) {
      // Refresh the turf data
      await ref.read(turfControllerProvider.notifier).getMyTurfs();
      Navigator.of(context).pop(); // Go back to dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = (widget.preloadedBookings ?? [])
        .map(
          (e) => e is Booking ? e : Booking.fromJson(e as Map<String, dynamic>),
        )
        .toList();

    // Separate pending and other bookings
    final pendingBookings = bookings
        .where((b) => b.status == BookingStatus.pending)
        .toList();
    final otherBookings = bookings
        .where((b) => b.status != BookingStatus.pending)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.turf.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Turf',
            onPressed: _editTurf,
          ),
        ],
      ),
      body: bookings.isEmpty
          ? const Center(child: Text('No Bookings Yet'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Turf Info Card
                Card(
                  elevation: 2,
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
                            const Icon(Icons.location_on, size: 20),
                            const SizedBox(width: 8),
                            Text(widget.turf.location),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.currency_rupee, size: 20),
                            const SizedBox(width: 8),
                            Text('₹${widget.turf.pricePerHour}/hr'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Pending Bookings Section
                if (pendingBookings.isNotEmpty) ...[
                  Row(
                    children: [
                      Text(
                        'Pending Requests',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          '${pendingBookings.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...pendingBookings.map((b) => _buildBookingCard(b, true)),
                  const SizedBox(height: 24),
                ],

                // Other Bookings Section
                if (otherBookings.isNotEmpty) ...[
                  Text(
                    'Booking History',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...otherBookings.map((b) => _buildBookingCard(b, false)),
                ],
              ],
            ),
    );
  }

  Widget _buildBookingCard(Booking booking, bool isPending) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isPending ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isPending
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.bookingDate.toLocal().toString().split(' ')[0],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${booking.startTime} - ${booking.endTime}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(booking.status.name.toUpperCase()),
                  backgroundColor: _getStatusColor(booking.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '₹${booking.totalAmount}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (isPending) ...[
              const SizedBox(height: 12),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _updateStatus(booking.id, BookingStatus.rejected),
                      icon: const Icon(Icons.close, color: Colors.red),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _updateStatus(booking.id, BookingStatus.confirmed),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange.withOpacity(0.2);
      case BookingStatus.confirmed:
        return Colors.green.withOpacity(0.2);
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return Colors.red.withOpacity(0.2);
      case BookingStatus.completed:
        return Colors.blue.withOpacity(0.2);
    }
  }
}
