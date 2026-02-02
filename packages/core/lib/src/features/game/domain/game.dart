import 'package:json_annotation/json_annotation.dart';
import '../../turf/domain/turf.dart';
import '../../auth/domain/user.dart';

part 'game.g.dart';

@JsonSerializable()
class Game {
  final String id;
  final String hostId;
  final String turfId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final int neededPlayers;
  final int joinedPlayersCount;
  final User? host;
  final Turf? turf;

  Game({
    required this.id,
    required this.hostId,
    required this.turfId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.neededPlayers,
    required this.joinedPlayersCount,
    this.host,
    this.turf,
  });

  factory Game.fromJson(Map<String, dynamic> json) => _$GameFromJson(json);
  Map<String, dynamic> toJson() => _$GameToJson(this);
}
