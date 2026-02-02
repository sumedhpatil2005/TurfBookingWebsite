// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Game _$GameFromJson(Map<String, dynamic> json) => Game(
  id: json['id'] as String,
  hostId: json['hostId'] as String,
  turfId: json['turfId'] as String,
  date: DateTime.parse(json['date'] as String),
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  neededPlayers: (json['neededPlayers'] as num).toInt(),
  joinedPlayersCount: (json['joinedPlayersCount'] as num).toInt(),
  host: json['host'] == null
      ? null
      : User.fromJson(json['host'] as Map<String, dynamic>),
  turf: json['turf'] == null
      ? null
      : Turf.fromJson(json['turf'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GameToJson(Game instance) => <String, dynamic>{
  'id': instance.id,
  'hostId': instance.hostId,
  'turfId': instance.turfId,
  'date': instance.date.toIso8601String(),
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'neededPlayers': instance.neededPlayers,
  'joinedPlayersCount': instance.joinedPlayersCount,
  'host': instance.host,
  'turf': instance.turf,
};
