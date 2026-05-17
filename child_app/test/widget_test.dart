// Autism Support System - Child App Widget Tests

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:child_app/main.dart';

void main() {
  testWidgets('ChildApp smoke test - renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ChildApp()),
    );
    await tester.pump(const Duration(seconds: 1));
    // App renders without throwing
    expect(find.byType(ChildApp), findsOneWidget);
  });
}
