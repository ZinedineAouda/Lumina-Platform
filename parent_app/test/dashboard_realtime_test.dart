import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:parent_app/features/dashboard/dashboard_screen.dart';
import 'package:shared_core/shared_core.dart';

// Minimal Mock for Repository
class MockDatabaseRepository implements DatabaseRepository {
  @override
  final IActionRepository actions = MockActionRepository();
  @override
  final IChildRepository children = MockChildRepository();
  @override
  final ITileRepository tiles = MockTileRepository();

  @override
  bool get isReady => true;
  @override
  Future<void> initialize() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> setFcmToken(String token) async {}
}

class MockActionRepository implements IActionRepository {
  @override
  Future<List<ActionItem>> getActionsByRange(String childId, DateTime start, DateTime end) async => [];
  @override
  Future<ActionItem> logAction(ActionItem action) async => action;
  @override
  Future<List<ActionItem>> getRecentActions(String childId, {int limit = 20}) async => [];
  @override
  Future<void> acknowledgeAction(String actionId) async {}
  @override
  Stream<ActionItem> watchChildActions(String childId) => const Stream.empty();
  @override
  Stream<List<ActionItem>> watchRecentActions(String childId, {int limit = 20}) => const Stream.empty();
  @override
  Future<int> getUnacknowledgedCount(String childId) async => 0;
  @override
  Future<Map<String, int>> getAggregatedStats(String childId) async => {};
  @override
  Future<Map<String, int>> getStatsByPeriod(String childId, DateTime start, DateTime end) async => {};
  @override
  Future<void> clearHistory(String childId) async {}
}

class MockChildRepository implements IChildRepository {
  @override
  Future<Child?> getChild(String childId) async => null;
  @override
  Future<Child?> findByPairingCode(String pairingCode) async => null;
  @override
  Future<Child?> findByQrToken(String qrToken) async => null;
  @override
  Future<List<Child>> getChildrenByParentId(String parentId) async => [];
  @override
  Future<Child> createChild(Child child) async => child;
  @override
  Future<Child> updateChild(Child child) async => child;
  @override
  Future<void> deleteChild(String childId) async {}
  @override
  Future<void> updateLastSeen(String childId) async {}
  @override
  Future<void> updateSensorySettings(String childId, {bool? isHighContrast, bool? isReducedMotion}) async {}
  @override
  Stream<Child?> watchChild(String childId) => const Stream.empty();
  @override
  Stream<List<Child>> watchChildrenByParentId(String parentId) => const Stream.empty();
  @override
  Future<String> generatePairingCode() async => '123456';
  @override
  Future<Child?> verifyAndLinkCode(String code, String childName, {String? deviceId}) async => null;
}

class MockTileRepository implements ITileRepository {
  @override
  Future<List<CommunicationTile>> getTilesByChildId(String childId, TileCategory category) async => [];
  @override
  Stream<List<CommunicationTile>> watchTiles(String childId, TileCategory category) => const Stream.empty();
  @override
  Future<List<CommunicationTile>> getSubTiles(String childId, String parentTileId) async => [];
  @override
  Stream<List<CommunicationTile>> watchSubTiles(String childId, String parentTileId) => const Stream.empty();
  @override
  Future<CommunicationTile> createTile(String childId, CommunicationTile tile) async => tile;
  @override
  Future<CommunicationTile> updateTile(CommunicationTile tile) async => tile;
  @override
  Future<void> deleteTile(String tileId) async {}
  @override
  Future<void> resetToDefaults(String childId) async {}
  @override
  Future<String> uploadTileImage(String fileName, List<int> bytes) async => '';
  @override
  Future<String> uploadAudio(String fileName, List<int> bytes) async => '';
  @override
  Stream<List<CommunicationTile>> watchAllTiles(String childId) => const Stream.empty();
}

void main() {
  late StreamController<List<ActionItem>> feedController;

  setUp(() {
    feedController = StreamController<List<ActionItem>>.broadcast();
  });

  tearDown(() {
    feedController.close();
  });

  group('Dashboard Real-time Tests', () {
    testWidgets('Dashboard updates activity feed and shows alert on new action', (WidgetTester tester) async {
      final child = Child(
        id: 'c1',
        parentId: 'p1',
        name: 'Test Child',
        avatarUrl: '',
        pairingCode: '123456',
        qrToken: 'test-token',
        themeColor: '#FF0000',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseRepositoryProvider.overrideWithValue(MockDatabaseRepository()),
            dashboardChildrenProvider.overrideWith((ref) => Stream.value([child])),
            activityFeedProvider.overrideWith((ref) => feedController.stream),
            topNeedTodayProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: MaterialApp(
            theme: GentleSanctuaryTheme.lightTheme,
            home: const DashboardScreen(),
          ),
        ),
      );

      // Initial state
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Family Overview'), findsOneWidget);

      // Simulate new action
      final newAction = ActionItem(
        id: 'a1',
        childId: 'c1',
        category: ActionCategory.need,
        iconName: 'water_drop',
        colorHex: '#2196F3',
        labelKey: 'Water',
        intensity: ActionIntensity.medium,
        isAcknowledged: false,
        createdAt: DateTime.now(),
      );

      feedController.add([newAction]);
      
      // We need to pump enough for the listener to trigger and show the alert
      await tester.pump(); // Trigger listener
      await tester.pump(const Duration(milliseconds: 100)); // Animated entrance

      // Check if alert is shown (Look for the label text in the alert)
      expect(find.text('Water'), findsWidgets); // One in list, one in alert
    });
  });
}
