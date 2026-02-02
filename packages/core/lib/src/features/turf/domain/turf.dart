// import 'package:json_annotation/json_annotation.dart';
// import '../../auth/domain/user.dart';

// part 'turf.g.dart';

// @JsonSerializable()
// class Turf {
//   final String id;
//   final String name;
//   final String? description;
//   final String location;
//   final double? latitude;
//   final double? longitude;
//   final List<String> images;
//   final double pricePerHour;
//   final String ownerId;
//   final bool isActive;
//   final User? owner;

//   Turf({
//     required this.id,
//     required this.name,
//     this.description,
//     required this.location,
//     this.latitude,
//     this.longitude,
//     required this.images,
//     required this.pricePerHour,
//     required this.ownerId,
//     required this.isActive,
//     this.owner,
//   });

//   factory Turf.fromJson(Map<String, dynamic> json) => _$TurfFromJson(json);
//   Map<String, dynamic> toJson() => _$TurfToJson(this);
// }
import 'package:json_annotation/json_annotation.dart';
import '../../auth/domain/user.dart';
import '../../booking/domain/booking.dart'; // adjust path if needed

part 'turf.g.dart';

@JsonSerializable(explicitToJson: true)
class Turf {
  final String id;
  final String name;
  final String? description;
  final String location;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final double pricePerHour;
  final String ownerId;
  final bool isActive;
  final User? owner;

  /// ✅ OPTIONAL – only present when explicitly loaded
  @JsonKey(defaultValue: [])
  final List<Booking> bookings;

  Turf({
    required this.id,
    required this.name,
    this.description,
    required this.location,
    this.latitude,
    this.longitude,
    required this.images,
    required this.pricePerHour,
    required this.ownerId,
    required this.isActive,
    this.owner,
    this.bookings = const [], // ✅ prevents null crashes
  });

  factory Turf.fromJson(Map<String, dynamic> json) {
    if (json['pricePerHour'] is String) {
      json['pricePerHour'] =
          double.tryParse(json['pricePerHour'] as String) ?? 0.0;
    }
    if (json['latitude'] is String) {
      json['latitude'] = double.tryParse(json['latitude'] as String);
    }
    if (json['longitude'] is String) {
      json['longitude'] = double.tryParse(json['longitude'] as String);
    }

    // Safety checks for required String fields
    json['id'] ??= '';
    json['name'] ??= 'Unknown Turf';
    json['location'] ??= '';
    json['ownerId'] ??= '';

    // Safety for List - Sanitise content
    if (json['images'] != null && json['images'] is List) {
      json['images'] = (json['images'] as List)
          .where((e) => e != null && e is String)
          .map((e) => e as String)
          .toList();
    } else {
      json['images'] = <String>[];
    }

    // Safety for bool
    json['isActive'] ??= true;

    return _$TurfFromJson(json);
  }
  Map<String, dynamic> toJson() => _$TurfToJson(this);
}
