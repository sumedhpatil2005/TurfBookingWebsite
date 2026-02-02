// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminStats _$AdminStatsFromJson(Map<String, dynamic> json) => AdminStats(
  totalTurfs: (json['totalTurfs'] as num).toInt(),
  activeTurfs: (json['activeTurfs'] as num).toInt(),
  inactiveTurfs: (json['inactiveTurfs'] as num).toInt(),
  activePlayers: (json['activePlayers'] as num).toInt(),
  totalBookings: (json['totalBookings'] as num).toInt(),
  activeBookings: (json['activeBookings'] as num).toInt(),
  totalGames: (json['totalGames'] as num).toInt(),
);

Map<String, dynamic> _$AdminStatsToJson(AdminStats instance) =>
    <String, dynamic>{
      'totalTurfs': instance.totalTurfs,
      'activeTurfs': instance.activeTurfs,
      'inactiveTurfs': instance.inactiveTurfs,
      'activePlayers': instance.activePlayers,
      'totalBookings': instance.totalBookings,
      'activeBookings': instance.activeBookings,
      'totalGames': instance.totalGames,
    };
