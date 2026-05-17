import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';
import 'package:shared_core/services/analysis_engine.dart';

void main() {
  test('AnalysisEngine should detect periodic intervals and behavioral sequences', () {
    print('--- Testing Deterministic Pattern Engine ---');

    final now = DateTime(2024, 1, 1, 12, 0); // Fixed anchor
    final history = <ActionItem>[];

    // Helper to create basic action
    ActionItem createAction(String id, String label, DateTime time) {
      return ActionItem(
        id: id,
        childId: 'c1',
        category: ActionCategory.need,
        labelKey: label,
        iconName: 'icon',
        colorHex: '#000000',
        intensity: ActionIntensity.medium,
        isAcknowledged: true,
        createdAt: time,
      );
    }

    // 1. Pattern A: Periodic Interval (Water every 120 mins)
    // We add 5 occurrences to satisfy the interval threshold (>=3 intervals)
    for (int i = 0; i < 5; i++) {
      history.add(createAction('water_$i', 'Water', now.subtract(Duration(minutes: 120 * i))));
    }

    // 2. Pattern B: Sequence (Food followed by Nap within 10 mins)
    // We add 3 instances to satisfy the sequence threshold (>=2 occurrences)
    for (int i = 1; i <= 3; i++) {
      final foodTime = now.subtract(Duration(hours: i * 4)); // Space them out
      history.add(createAction('food_$i', 'Food', foodTime));
      history.add(createAction('nap_$i', 'Nap', foodTime.add(Duration(minutes: 5))));
    }

    print('Simulated ${history.length} events.');

    // 3. Run Analysis
    final result = AnalysisEngine.analyze(history);

    print('\n[Insights]');
    print('Main Key: ${result.insightKey}');
    print('Suggestion: ${result.suggestionKey}');

    print('\n[Learned Schedule]');
    for (var item in result.learnedSchedule) {
      print('- ${item.actionLabel} at ${item.predictedTime.hour}:${item.predictedTime.minute}');
      print('  Reason: ${item.reasonKey} (Param: ${item.reasonParam})');
    }

    // 4. Verification
    final waterPredictions = result.learnedSchedule.where((e) => e.actionLabel == 'Water');
    final napPredictions = result.learnedSchedule.where((e) => e.actionLabel == 'Nap');

    expect(waterPredictions.any((e) => e.reasonKey == 'reason_occurs_every' && e.reasonParam == 120), isTrue, 
      reason: 'Should detect Water repeating every 120 minutes');
    
    expect(napPredictions.any((e) => e.reasonKey == 'reason_often_follows' && e.reasonParam == 'Food'), isTrue,
      reason: 'Should detect Nap often following Food');

    print('\n✅ Test passed successfully.');
  });
}
