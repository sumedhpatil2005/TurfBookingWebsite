import 'package:flutter_test/flutter_test.dart';

import 'package:core/core.dart';

void main() {
  test('core package exports essential classes', () {
    // Smoke test to verify core package can be imported
    expect(User, isNotNull);
    expect(Turf, isNotNull);
    expect(Booking, isNotNull);
    expect(Game, isNotNull);
  });
}
