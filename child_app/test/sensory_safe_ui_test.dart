import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:child_app/shared/widgets/action_grid.dart';
import 'package:child_app/core/providers/sensory_settings_provider.dart';
import 'package:shared_core/shared_core.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/repositories/database_repository.dart';
import 'package:shared_core/repositories/i_child_repository.dart';
import 'package:shared_core/repositories/i_action_repository.dart';
import 'package:shared_core/repositories/i_tile_repository.dart';
import 'dart:async';

void main() {
  final testTiles = [
    CommunicationTile(
      id: '1',
      label: 'Hungry',
      icon: Symbols.restaurant,
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      category: TileCategory.need,
    ),
  ];

  group('Sensory Safe UI Tests', () {
    testWidgets('ActionGrid respects Reduced Motion - ON', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sensorySettingsProvider.overrideWith(() => MockSensorySettingsNotifier(isReducedMotion: true)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActionGrid(tiles: testTiles),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(AnimatedScale), findsOneWidget);
      AnimatedScale scaleWidget = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scaleWidget.duration, Duration.zero);
    });

    testWidgets('ActionGrid respects Reduced Motion - OFF', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sensorySettingsProvider.overrideWith(() => MockSensorySettingsNotifier(isReducedMotion: false)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActionGrid(tiles: testTiles),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(AnimatedScale), findsOneWidget);
      AnimatedScale scaleWidget = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scaleWidget.duration, isNot(Duration.zero));
    });

    testWidgets('ActionGrid tiles have semantic labels', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sensorySettingsProvider.overrideWith(() => MockSensorySettingsNotifier(isReducedMotion: false)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActionGrid(tiles: testTiles),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == 'Choose Hungry',
        ),
        findsOneWidget,
      );
    });

    testWidgets('ActionGrid enforces 3-second confirmation delay for Needs', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
             sensorySettingsProvider.overrideWith(() => MockSensorySettingsNotifier(isReducedMotion: false)),
             databaseRepositoryProvider.overrideWithValue(MockDatabaseRepo()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: ActionGrid(tiles: testTiles),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Hungry'));
      await tester.pump(); 
      
      expect(find.text('Success! You chose Hungry'), findsNothing); 
      
      // Pump enough time for the 3-second popup and any audio timeouts (up to 15s) to complete
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
    });
  });
}

class MockSensorySettingsNotifier extends SensorySettingsNotifier {
  final bool isReducedMotion;
  MockSensorySettingsNotifier({this.isReducedMotion = false});
  @override
  SensorySettings build() => SensorySettings(isReducedMotion: isReducedMotion);
}

class MockDatabaseRepo implements DatabaseRepository {
  @override
  IActionRepository get actions => throw UnimplementedError();
  @override
  IChildRepository get children => throw UnimplementedError();
  @override
  ITileRepository get tiles => throw UnimplementedError();
  @override
  Future<void> initialize() async {}
  @override
  Future<void> dispose() async {}
  @override
  bool get isReady => true;

  @override
  Future<void> setFcmToken(String token) async {}
}
