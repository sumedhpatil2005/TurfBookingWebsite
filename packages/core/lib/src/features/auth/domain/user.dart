import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

enum UserRole {
  @JsonValue('PLAYER')
  player,
  @JsonValue('TURF_OWNER')
  turfOwner,
  @JsonValue('SUPER_ADMIN')
  superAdmin,
}

@JsonSerializable()
class User {
  final String id;
  final String email;
  final String? name;
  final UserRole role;

  User({required this.id, required this.email, this.name, required this.role});

  factory User.fromJson(Map<String, dynamic> json) {
    // Safety checks
    json['id'] ??= '';
    json['email'] ??= '';

    // Ensure role is valid or default if missing (though unlikely)
    if (json['role'] == null) {
      json['role'] = 'PLAYER';
    }

    return _$UserFromJson(json);
  }
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
