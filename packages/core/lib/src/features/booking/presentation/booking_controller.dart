import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/booking.dart';
import '../data/booking_repository.dart';

final bookingControllerProvider = StateNotifierProvider<BookingController, AsyncValue<List<Booking>>>((ref) {
  return BookingController(ref.read(bookingRepositoryProvider));
});

class BookingController extends StateNotifier<AsyncValue<List<Booking>>> {
  final BookingRepository _repository;

  BookingController(this._repository) : super(const AsyncData([]));

  Future<void> createBooking(Map<String, dynamic> data) async {
    // We don't necessarily update the list state here, might depend on UI flow
    // Usually we just return or throw
    try {
      await _repository.createBooking(data);
      // await getMyBookings(); // Optionally refresh
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getMyBookings() async {
    state = const AsyncLoading();
    try {
      final bookings = await _repository.getMyBookings();
      state = AsyncData(bookings);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<List<Booking>> getBookingsForTurf(String turfId, DateTime date) async {
    // Return list for UI to process
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      return await _repository.getBookingsForTurf(turfId, dateStr);
    } catch (e) {
      return [];
    }
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    try {
      // Convert enum to string expected by backend
      // PENDING, CONFIRMED, CANCELLED, REJECTED, COMPLETED
      // Enum toString() gives 'BookingStatus.pending', we want 'PENDING'
      final statusStr = status.toString().split('.').last.toUpperCase();
      
      await _repository.updateBookingStatus(bookingId, statusStr);
      // await getMyBookings(); // If we are on my bookings screen
    } catch (e) {
      rethrow;
    }
  }
}
