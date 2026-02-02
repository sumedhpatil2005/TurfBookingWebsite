import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/stats_repository.dart';
import '../domain/admin_stats.dart';

class StatsController extends StateNotifier<AsyncValue<AdminStats>> {
  final StatsRepository _repository;

  StatsController(this._repository) : super(const AsyncValue.loading());

  Future<void> getAdminStats() async {
    state = const AsyncValue.loading();
    try {
      final stats = await _repository.getAdminStats();
      state = AsyncValue.data(stats);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final statsControllerProvider =
    StateNotifierProvider<StatsController, AsyncValue<AdminStats>>((ref) {
      final repository = ref.watch(statsRepositoryProvider);
      return StatsController(repository);
    });
