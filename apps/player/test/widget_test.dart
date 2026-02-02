import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:player/main.dart';

void main() {
  testWidgets('Player app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: PlayerApp()));

    // Verify that the app renders without crashing
    expect(find.byType(PlayerApp), findsOneWidget);
  });
}
