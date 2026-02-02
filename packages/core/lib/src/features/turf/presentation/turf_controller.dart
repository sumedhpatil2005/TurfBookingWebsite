import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/turf_repository.dart';
import '../domain/turf.dart';

final turfControllerProvider =
    StateNotifierProvider<TurfController, AsyncValue<List<Turf>>>((ref) {
      return TurfController(ref.read(turfRepositoryProvider));
    });

class TurfController extends StateNotifier<AsyncValue<List<Turf>>> {
  final TurfRepository _repository;

  TurfController(this._repository) : super(const AsyncLoading()) {
    getTurfs();
  }

  bool _isAdminMode = false;

  Future<void> getTurfs() async {
    _isAdminMode = false;
    state = const AsyncLoading();
    try {
      final turfs = await _repository.getAllTurfs();
      state = AsyncData(turfs);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> getAdminTurfs() async {
    _isAdminMode = true;
    state = const AsyncLoading();
    try {
      final turfs = await _repository.getAllTurfsAdmin();
      state = AsyncData(turfs);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<Turf?> getTurfById(String id) async {
    try {
      return await _repository.getTurfById(id);
    } catch (e) {
      // state = AsyncError(e, StackTrace.current); // Don't replace list state
      return null;
    }
  }

  Future<void> getMyTurfs() async {
    _isAdminMode = false; // Owner logic distinct
    state = const AsyncLoading();
    try {
      final turfs = await _repository.getMyTurfs();
      state = AsyncData(turfs);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> createTurf(Map<String, dynamic> data) async {
    // Optimistic update or refresh? Refresh for now.
    try {
      await _repository.createTurf(data);
      if (_isAdminMode) {
        await getAdminTurfs();
      } else {
        await getTurfs();
      }
    } catch (e) {
      // Handle error in UI
      rethrow;
    }
  }

  Future<void> updateTurf(String id, Map<String, dynamic> data) async {
    try {
      await _repository.updateTurf(id, data);
      if (_isAdminMode) {
        await getAdminTurfs();
      } else {
        await getTurfs();
      }
    } catch (e) {
      rethrow;
    }
  }
}
