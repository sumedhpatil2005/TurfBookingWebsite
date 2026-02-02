import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(bookingControllerProvider.notifier).getMyBookings());
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed: return Colors.green;
      case BookingStatus.pending: return Colors.orange;
      case BookingStatus.cancelled: return Colors.red;
      case BookingStatus.rejected: return Colors.red;
      case BookingStatus.completed: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: bookingState.when(
        data: (bookings) => bookings.isEmpty
            ? const Center(child: Text('No Bookings yet'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final booking = bookings[index];
                  // Date formatting is manual for MVP or use intl
                  final date = booking.bookingDate.toLocal().toString().split(' ')[0];
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      title: Text(booking.turf?.name ?? 'Unknown Turf'),
                      subtitle: Text('$date | ${booking.startTime} - ${booking.endTime}'),
                      trailing: Chip(
                        label: Text(booking.status.toString().split('.').last.toUpperCase()),
                        backgroundColor: _getStatusColor(booking.status).withOpacity(0.2),
                        labelStyle: TextStyle(color: _getStatusColor(booking.status)),
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
