import 'package:json_annotation/json_annotation.dart';
import '../../turf/domain/turf.dart';

part 'booking.g.dart';

enum BookingStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('CONFIRMED')
  confirmed,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('REJECTED')
  rejected,
  @JsonValue('COMPLETED')
  completed,
}

@JsonSerializable()
class Booking {
  final String id;
  final String userId;
  final String turfId;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final BookingStatus status;
  final double totalAmount;
  final Turf? turf;

  Booking({
    required this.id,
    required this.userId,
    required this.turfId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalAmount,
    this.turf,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    if (json['totalAmount'] is String) {
      json['totalAmount'] =
          double.tryParse(json['totalAmount'] as String) ?? 0.0;
    }

    // Safety checks for required String fields
    json['id'] ??= '';
    json['userId'] ??= '';
    json['turfId'] ??= '';
    json['startTime'] ??= '';
    json['endTime'] ??= '';

    // Ensure status is valid or default
    if (json['status'] == null) {
      json['status'] = 'PENDING';
    }

    return _$BookingFromJson(json);
  }
  Map<String, dynamic> toJson() => _$BookingToJson(this);
}
