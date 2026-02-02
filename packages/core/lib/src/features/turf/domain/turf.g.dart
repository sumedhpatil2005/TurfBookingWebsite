// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'turf.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Turf _$TurfFromJson(Map<String, dynamic> json) => Turf(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  location: json['location'] as String,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  pricePerHour: (json['pricePerHour'] as num).toDouble(),
  ownerId: json['ownerId'] as String,
  isActive: json['isActive'] as bool,
  owner: json['owner'] == null
      ? null
      : User.fromJson(json['owner'] as Map<String, dynamic>),
  bookings:
      (json['bookings'] as List<dynamic>?)
          ?.map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$TurfToJson(Turf instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'location': instance.location,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'images': instance.images,
  'pricePerHour': instance.pricePerHour,
  'ownerId': instance.ownerId,
  'isActive': instance.isActive,
  'owner': instance.owner?.toJson(),
  'bookings': instance.bookings.map((e) => e.toJson()).toList(),
};
