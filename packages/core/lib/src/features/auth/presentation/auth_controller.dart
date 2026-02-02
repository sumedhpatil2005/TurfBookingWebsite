import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../domain/user.dart';
import '../../turf/presentation/turf_controller.dart';
import '../../booking/presentation/booking_controller.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<User?>>((ref) {
      return AuthController(ref.read(authRepositoryProvider), ref);
    });

class AuthController extends StateNotifier<AsyncValue<User?>> {
  final AuthRepository _repository;
  final Ref _ref;

  AuthController(this._repository, this._ref) : super(const AsyncData(null));

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.login(email, password);
      // Wait for user to be set
      state = AsyncData(user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> register(String email, String password, String name) async {
    state = const AsyncLoading();
    try {
      final user = await _repository.register(email, password, name);
      state = AsyncData(user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void logout() {
    state = const AsyncData(null);
    // Invalidate providers to prevent data leaks between sessions
    _ref.invalidate(turfControllerProvider);
    _ref.invalidate(bookingControllerProvider);
  }
}
