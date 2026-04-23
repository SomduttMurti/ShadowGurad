import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shadowguard/main.dart';

void main() {
  testWidgets('ShadowGuard loads PIN screen', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const ShadowGuardApp());

    // Verify text exists
    expect(find.text('Enter PIN'), findsOneWidget);
    expect(find.text('ShadowGuard Security'), findsOneWidget);
  });
}
