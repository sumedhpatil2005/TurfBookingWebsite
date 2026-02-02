import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../network/api_client.dart';
import '../domain/booking.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.read(dioProvider));
});

class BookingRepository {
  final Dio _dio;

  BookingRepository(this._dio);

  Future<Booking> createBooking(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/bookings', data: data);
      return Booking.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to create booking';
    }
  }

  Future<List<Booking>> getMyBookings() async {
    try {
      final response = await _dio.get('/bookings/my');
      return (response.data as List).map((e) => Booking.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to fetch bookings';
    }
  }

  Future<List<Booking>> getBookingsForTurf(String turfId, String date) async {
    try {
      final response = await _dio.get(
        '/bookings/$turfId/slots',
        queryParameters: {'date': date},
      );
      // Response might be partial objects (only startTime, endTime), but Booking.fromJson expects all.
      // We should update Booking model to allow nullable or create a simpler DTO.
      // For MVP, if we return Booking objects, we assume backend returns enough.
      // My backend returns { startTime, endTime, status }.
      // This will crash Booking.fromJson if other fields are required.
      // Solution: Create a specific SlotAvailability model or make Booking fields nullable/default.
      // Better: Create SlotAvailability DTO here inside logic or use dynamic.
      // Let's create `SlotAvailability` in domain or use Map.
      // Using dynamic map for simplicity now.
      return (response.data as List)
          .map(
            (e) => Booking(
              id: 'temp',
              userId: '',
              turfId: turfId,
              bookingDate: DateTime.parse(date),
              startTime: e['startTime'],
              endTime: e['endTime'],
              status: BookingStatus.confirmed, // Treat as occupied
              totalAmount: 0,
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to check availability';
    }
  }

  // Helper for owner/admin to get actual booking objects
  // Ideally backend should support filtering /bookings by turfId if authorized.
  // Assuming a new endpoint or using existing list with filters.
  // For now, I'll add a quick endpoint or reuse something?
  // User can use /api/turfs/:id/bookings if I implement it, or filter in client?
  // Let's implement /api/turfs/:id (GET) with include bookings?
  // getTurfById in backend INCLUDES bookings if owner requests it?
  // Let's check backend turfController.ts
  // It only includes bookings in getMyTurfs, but that returns ALL.
  // Let's rely on getMyTurfs for now or add getBookingsByTurfId endpoint.
  // I will add getBookingsByTurfId to repository assuming I'll fix backend if needed.
  // But wait, getMyTurfs returns the list of turfs with their bookings included!
  // So we can just access it from the Turf object if we fetch it via getMyTurfs.
  // However, getMyTurfs includes "bookings: {select: {id, status, date}}".
  // It might be enough for a list. If we need full details, we need a dedicated endpoint.
  // Let's stick to what getMyTurfs provides for MVP.

  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _dio.patch('/bookings/$bookingId/status', data: {'status': status});
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Failed to update booking status';
    }
  }
}
