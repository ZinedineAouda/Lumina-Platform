import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';

void main() {
  group('AnalysisEngine Tests', () {
    final now = DateTime.now();

    test('analyze returns waiting message for empty actions', () {
      final result = AnalysisEngine.analyze([]);
      expect(result.insightKey, equals('awaiting_data'));
      expect(result.engagementChange, 0.0);
    });

    test('analyze calculates engagement change correctly', () {
      final current = List.generate(15, (i) => _mockAction(now));
      final previous = List.generate(10, (i) => _mockAction(now.subtract(const Duration(days: 7))));
      
      final result = AnalysisEngine.analyze(current, previous);
      
      // (15 - 10) / 10 * 100 = 50%
      expect(result.engagementChange, 50.0);
      expect(result.insightKey, contains('peak')); // Default insight if data is present
    });

    test('analyze detects sensory clustering', () {
      final actions = [
        _mockAction(now, label: 'loud noise'),
        _mockAction(now, label: 'bright lights'),
        _mockAction(now, label: 'itchy shirt'),
        _mockAction(now, label: 'hungry'), // non-sensory
      ];
      
      final result = AnalysisEngine.analyze(actions);
      
      expect(result.trend, equals(AnalysisTrend.sensory));
      expect(result.insightKey, equals('insight_sensory'));
    });

    test('analyze detects biological support needed', () {
      final actions = [
        _mockAction(now, label: 'hungry'),
        _mockAction(now, label: 'thirsty'),
        _mockAction(now, label: 'tired'),
        _mockAction(now, label: 'bathroom'),
        _mockAction(now, label: 'happy'), // non-biological
      ];
      
      final result = AnalysisEngine.analyze(actions);
      
      expect(result.trend, equals(AnalysisTrend.biological));
      expect(result.insightKey, equals('insight_biological'));
    });

    test('analyze detect peak hour', () {
      final actions = [
        _mockAction(DateTime(2024, 1, 1, 14, 0)),
        _mockAction(DateTime(2024, 1, 1, 14, 30)),
      ];
      
      final result = AnalysisEngine.analyze(actions);
      
      expect(result.insightKey, equals('insight_peak'));
      expect(result.insightParam, 14);
    });

    test('analyze calculates hourly activity', () {
      final actions = [
        _mockAction(DateTime(2024, 1, 1, 14, 0)), // 2 PM
        _mockAction(DateTime(2024, 1, 1, 14, 30)),
        _mockAction(DateTime(2024, 1, 1, 16, 0)), // 4 PM
      ];
      
      final result = AnalysisEngine.analyze(actions);
      
      expect(result.hourlyActivity[14], 2);
      expect(result.hourlyActivity[16], 1);
    });
  });
}

ActionItem _mockAction(
  DateTime time, {
  ActionCategory category = ActionCategory.need,
  String label = 'Default',
  ActionIntensity intensity = ActionIntensity.medium,
}) {
  return ActionItem(
    id: 'test-id',
    childId: 'child-id',
    category: category,
    iconName: 'icon',
    colorHex: '#FFFFFF',
    labelKey: label,
    intensity: intensity,
    isAcknowledged: false,
    createdAt: time,
  );
}
