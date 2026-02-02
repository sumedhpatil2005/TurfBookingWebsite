import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:player/features/auth/presentation/register_screen.dart';
import 'package:core/core.dart';
import 'package:go_router/go_router.dart';

// Fake Repository
class FakeAuthRepository extends Fake implements AuthRepository {
  @override
  Future<User> register(String email, String password, String name) async {
    if (email == 'fail@test.com') {
      throw 'Registration failed';
    }
    return User(id: '123', email: email, name: name, role: UserRole.player);
  }
}

void main() {
  testWidgets('Registration flow success navigates to home', (
    WidgetTester tester,
  ) async {
    final fakeRepo = FakeAuthRepository();

    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              const Scaffold(body: Text('Home Screen')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    // Enter details
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Test User',
    ); // Name
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'test@test.com',
    ); // Email
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'password123',
    ); // Password

    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(); // Start loading
    await tester.pump(const Duration(seconds: 1)); // Finish loading
    await tester.pumpAndSettle(); // Navigate

    // Verify navigation to home
    expect(find.text('Home Screen'), findsOneWidget);
  });
}
