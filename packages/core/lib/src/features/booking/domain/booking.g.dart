// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Booking _$BookingFromJson(Map<String, dynamic> json) => Booking(
  id: json['id'] as String,
  userId: json['userId'] as String,
  turfId: json['turfId'] as String,
  bookingDate: DateTime.parse(json['bookingDate'] as String),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  status: $enumDecode(_$BookingStatusEnumMap, json['status']),
  totalAmount: (json['totalAmount'] as num).toDouble(),
  turf: json['turf'] == null
      ? null
      : Turf.fromJson(json['turf'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingToJson(Booking instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'turfId': instance.turfId,
  'bookingDate': instance.bookingDate.toIso8601String(),
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'status': _$BookingStatusEnumMap[instance.status]!,
  'totalAmount': instance.totalAmount,
  'turf': instance.turf,
};

const _$BookingStatusEnumMap = {
  BookingStatus.pending: 'PENDING',
  BookingStatus.confirmed: 'CONFIRMED',
  BookingStatus.cancelled: 'CANCELLED',
  BookingStatus.rejected: 'REJECTED',
  BookingStatus.completed: 'COMPLETED',
};
