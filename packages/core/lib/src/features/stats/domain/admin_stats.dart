import 'package:json_annotation/json_annotation.dart';

part 'admin_stats.g.dart';

@JsonSerializable()
class AdminStats {
  final int totalTurfs;
  final int activeTurfs;
  final int inactiveTurfs;
  final int activePlayers;
  final int totalBookings;
  final int activeBookings;
  final int totalGames;

  AdminStats({
    required this.totalTurfs,
    required this.activeTurfs,
    required this.inactiveTurfs,
    required this.activePlayers,
    required this.totalBookings,
    required this.activeBookings,
    required this.totalGames,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) =>
      _$AdminStatsFromJson(json);
  Map<String, dynamic> toJson() => _$AdminStatsToJson(this);
}
