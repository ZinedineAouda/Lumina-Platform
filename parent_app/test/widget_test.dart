// Autism Support System — Parent App Widget Tests

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parent_app/main.dart';

void main() {
  testWidgets('ParentApp smoke test — renders without crashing',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ParentApp()),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ParentApp), findsOneWidget);
  });
}
