import '../models/action_item.dart';

/// A deterministic prediction of a future action.
enum AnalysisTrend { stable, improving, sensory, biological }

class ScheduleItem {
  final String actionLabel;
  final DateTime predictedTime;
  final String reasonKey;
  final dynamic reasonParam;
  final double certainty;
  final ActionCategory? category;
  final int evidenceCount;

  ScheduleItem({
    required this.actionLabel,
    required this.predictedTime,
    required this.reasonKey,
    this.reasonParam,
    this.certainty = 0.8,
    this.category,
    this.evidenceCount = 0,
  });
}

/// The result of a behavioral analysis session.
class AnalysisResult {
  final String insightKey;
  final dynamic insightParam;
  final String suggestionKey;
  final List<ScheduleItem> learnedSchedule;
  final Map<String, DateTime> lastOccurrences;
  final Map<String, int> needFrequency;
  final Map<String, int> feelingFrequency;
  final double engagementChange;
  final AnalysisTrend trend;
  final Map<ActionCategory, double> categoryDistribution;
  final List<int> hourlyActivity;
  final Map<String, int> actionFrequency;
  final Map<ActionCategory, Map<String, int>> categoryFrequencies;
  final List<ScheduleItem> threeDayForecast;
  final int totalActions;
  final DateTime? firstActionAt;
  final DateTime? lastActionAt;

  AnalysisResult({
    required this.insightKey,
    this.insightParam,
    required this.suggestionKey,
    required this.learnedSchedule,
    required this.lastOccurrences,
    required this.needFrequency,
    required this.feelingFrequency,
    required this.engagementChange,
    required this.trend,
    required this.categoryDistribution,
    required this.hourlyActivity,
    this.actionFrequency = const {},
    this.categoryFrequencies = const {},
    this.threeDayForecast = const [],
    this.totalActions = 0,
    this.firstActionAt,
    this.lastActionAt,
  });
}

/// Local Engine for Behavioral Pattern Discovery
/// Uses deterministic algorithms (Time Clustering, Interval Detection, Sequence Analysis)
/// to predict child needs without external AI dependencies.
class AnalysisEngine {
  static AnalysisResult analyze(
    List<ActionItem> history, [
    List<ActionItem>? previousHistory,
  ]) {
    if (history.isEmpty) {
      return AnalysisResult(
        insightKey: 'awaiting_data',
        suggestionKey: 'suggestion_default',
        learnedSchedule: [],
        lastOccurrences: {},
        needFrequency: {},
        feelingFrequency: {},
        engagementChange: 0.0,
        trend: AnalysisTrend.stable,
        categoryDistribution: {},
        hourlyActivity: List.filled(24, 0),
        actionFrequency: {},
        categoryFrequencies: {
          for (final category in ActionCategory.values) category: {},
        },
        threeDayForecast: [],
        totalActions: 0,
      );
    }

    final now = DateTime.now();
    final sortedByTime = List<ActionItem>.from(history)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final occurrences = <String, List<ActionItem>>{};
    final hourCounts = List.generate(24, (_) => 0);
    int sensoryCount = 0;
    int biologicalCount = 0;
    int highIntensityCount = 0;
    final actionFrequency = <String, int>{};
    final categoryFrequencies = <ActionCategory, Map<String, int>>{
      for (final category in ActionCategory.values) category: <String, int>{},
    };

    // 1. Group and Categorize
    for (var action in history) {
      occurrences.putIfAbsent(action.labelKey, () => []).add(action);
      hourCounts[action.createdAt.hour]++;
      actionFrequency[action.labelKey] =
          (actionFrequency[action.labelKey] ?? 0) + 1;
      final categoryMap = categoryFrequencies[action.category]!;
      categoryMap[action.labelKey] = (categoryMap[action.labelKey] ?? 0) + 1;

      if (action.category == ActionCategory.feeling ||
          _looksSensory(action.labelKey)) {
        sensoryCount++;
      }
      if (_looksBiological(action.labelKey)) {
        biologicalCount++;
      }
      if (action.intensity == ActionIntensity.high) highIntensityCount++;
    }

    // Identify Peak Hour
    int peakHour = 0;
    int maxCount = 0;
    for (int i = 0; i < 24; i++) {
      if (hourCounts[i] > maxCount) {
        maxCount = hourCounts[i];
        peakHour = i;
      }
    }

    // 2. Identify Periodic Biological Cycles (Intervals)
    final predictions = <ScheduleItem>[];
    final forecast = <ScheduleItem>[];
    final seenPredictions = <String>{};

    for (var label in occurrences.keys) {
      final sorted = occurrences[label]!
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final intervals = <int>[];
      for (int i = 1; i < sorted.length; i++) {
        intervals.add(
          sorted[i].createdAt.difference(sorted[i - 1].createdAt).inMinutes,
        );
      }

      if (intervals.length >= 3) {
        final avgInterval =
            intervals.reduce((a, b) => a + b) ~/ intervals.length;
        // Check if consistent (low variance)
        final variance =
            intervals
                .map((i) => (i - avgInterval).abs())
                .reduce((a, b) => a + b) /
            intervals.length;

        if (avgInterval >= 15 && variance < 30) {
          // Predict next occurrence relative to the LAST one seen
          final lastSeen = sorted.last.createdAt;
          DateTime nextPredicted = lastSeen.add(Duration(minutes: avgInterval));

          // If the prediction is in the past, keep adding intervals until it's in the future
          while (nextPredicted.isBefore(now)) {
            nextPredicted = nextPredicted.add(Duration(minutes: avgInterval));
          }

          final item = ScheduleItem(
            actionLabel: label,
            predictedTime: nextPredicted,
            reasonKey: 'reason_occurs_every',
            reasonParam: avgInterval,
            category: sorted.last.category,
            evidenceCount: intervals.length + 1,
            certainty: _certaintyFromEvidence(intervals.length + 1, 0.7),
          );
          predictions.add(item);
          _addForecastSeries(
            forecast,
            seenPredictions,
            seed: item,
            interval: Duration(minutes: avgInterval),
            now: now,
          );
        }
      }

      _addHourlyForecasts(
        forecast,
        seenPredictions,
        label: label,
        actions: sorted,
        now: now,
      );
    }

    // 3. Behavioral Sequence Analysis (Chains)
    final sequenceCounts = <String, int>{};
    final sequenceGaps = <String, List<int>>{};
    for (int i = 1; i < sortedByTime.length; i++) {
      final prev = sortedByTime[i - 1];
      final curr = sortedByTime[i];
      final timeDiff = curr.createdAt.difference(prev.createdAt).inMinutes;

      // Filter: Different actions within 15 mins
      if (prev.labelKey != curr.labelKey && timeDiff > 0 && timeDiff <= 15) {
        final chain = '${prev.labelKey}->${curr.labelKey}';
        sequenceCounts[chain] = (sequenceCounts[chain] ?? 0) + 1;
        sequenceGaps.putIfAbsent(chain, () => []).add(timeDiff);
      }
    }

    final bestSequences =
        sequenceCounts.entries.where((e) => e.value >= 2).toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in bestSequences.take(3)) {
      final labels = entry.key.split('->');
      final triggerLabel = labels[0];
      final targetLabel = labels[1];
      final avgGap =
          sequenceGaps[entry.key]!.reduce((a, b) => a + b) ~/ entry.value;

      // If the trigger just happened (within the last 2 hours), predict the target
      final triggerOccurrences = occurrences[triggerLabel] ?? [];
      if (triggerOccurrences.isNotEmpty) {
        final lastTrigger = triggerOccurrences.last.createdAt;
        var predictedTime = lastTrigger.add(Duration(minutes: avgGap));

        while (predictedTime.isBefore(now)) {
          predictedTime = predictedTime.add(const Duration(days: 1));
        }

        if (predictedTime.isAfter(now)) {
          final item = ScheduleItem(
            actionLabel: targetLabel,
            predictedTime: predictedTime,
            reasonKey: 'reason_often_follows',
            reasonParam: triggerLabel,
            category: occurrences[targetLabel]?.last.category,
            evidenceCount: entry.value,
            certainty: _certaintyFromEvidence(entry.value, 0.62),
          );
          predictions.add(item);
          _addForecastItem(forecast, seenPredictions, item, now);
        }
      }
    }

    // 4. Generate Overall Insight
    String insightKey = 'insight_peak';
    dynamic insightParam = peakHour;
    String suggestionKey = 'suggestion_default';

    AnalysisTrend trend = history.length > 5
        ? AnalysisTrend.improving
        : AnalysisTrend.stable;

    if (sensoryCount >= 3 && sensoryCount >= history.length * 0.55) {
      insightKey = 'insight_sensory';
      insightParam = sensoryCount;
      suggestionKey = 'suggestion_sensory';
      trend = AnalysisTrend.sensory;
    } else if (highIntensityCount > 3) {
      insightKey = 'insight_high_intensity';
      suggestionKey = 'suggestion_calm_down';
      trend = AnalysisTrend.sensory;
    } else if (biologicalCount > history.length * 0.7) {
      insightKey = 'insight_biological';
      suggestionKey = 'suggestion_biological';
      trend = AnalysisTrend.biological;
    }

    // Sort schedule by time
    predictions.sort((a, b) => a.predictedTime.compareTo(b.predictedTime));
    forecast.sort((a, b) {
      final byTime = a.predictedTime.compareTo(b.predictedTime);
      if (byTime != 0) return byTime;
      return b.certainty.compareTo(a.certainty);
    });

    // 5. Track Last Occurrences
    final lastOccurMap = occurrences.map((key, list) {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return MapEntry(key, list.first.createdAt);
    });

    // 6. Calculate Frequencies
    final needFreq = <String, int>{};
    final feelingFreq = <String, int>{};
    final hourlyActivity = List.filled(24, 0);
    final catCounts = <ActionCategory, int>{};

    for (final action in history) {
      hourlyActivity[action.createdAt.hour]++;
      catCounts[action.category] = (catCounts[action.category] ?? 0) + 1;

      if (action.category == ActionCategory.need) {
        needFreq[action.labelKey] = (needFreq[action.labelKey] ?? 0) + 1;
      } else if (action.category == ActionCategory.feeling) {
        feelingFreq[action.labelKey] = (feelingFreq[action.labelKey] ?? 0) + 1;
      }
    }

    // 7. Calculate Distribution
    final catDist = catCounts.map((k, v) => MapEntry(k, v / history.length));

    // 8. Calculate Engagement Change
    double engagementChange = 0.0;
    if (previousHistory != null && previousHistory.isNotEmpty) {
      engagementChange =
          ((history.length - previousHistory.length) / previousHistory.length) *
          100;
    }

    return AnalysisResult(
      insightKey: insightKey,
      insightParam: insightParam,
      suggestionKey: suggestionKey,
      learnedSchedule: predictions,
      lastOccurrences: lastOccurMap,
      needFrequency: needFreq,
      feelingFrequency: feelingFreq,
      engagementChange: engagementChange,
      trend: trend,
      categoryDistribution: catDist,
      hourlyActivity: hourlyActivity,
      actionFrequency: actionFrequency,
      categoryFrequencies: categoryFrequencies,
      threeDayForecast: forecast.take(24).toList(),
      totalActions: history.length,
      firstActionAt: sortedByTime.first.createdAt,
      lastActionAt: sortedByTime.last.createdAt,
    );
  }

  static bool _looksSensory(String label) {
    final value = label.toLowerCase();
    return value.contains('noise') ||
        value.contains('loud') ||
        value.contains('light') ||
        value.contains('bright') ||
        value.contains('itch') ||
        value.contains('overwhelm') ||
        value.contains('too much') ||
        value.contains('scared') ||
        value.contains('angry');
  }

  static bool _looksBiological(String label) {
    final value = label.toLowerCase();
    return value.contains('water') ||
        value.contains('thirst') ||
        value.contains('food') ||
        value.contains('hungry') ||
        value.contains('toilet') ||
        value.contains('bathroom') ||
        value.contains('sleep') ||
        value.contains('tired') ||
        value.contains('pain');
  }

  static double _certaintyFromEvidence(int count, double base) {
    final certainty = base + (count.clamp(0, 10) * 0.03);
    return certainty.clamp(0.5, 0.95).toDouble();
  }

  static void _addForecastSeries(
    List<ScheduleItem> forecast,
    Set<String> seen, {
    required ScheduleItem seed,
    required Duration interval,
    required DateTime now,
  }) {
    final forecastEnd = now.add(const Duration(days: 3));
    var next = seed.predictedTime;

    while (next.isBefore(forecastEnd) && forecast.length < 100) {
      _addForecastItem(
        forecast,
        seen,
        ScheduleItem(
          actionLabel: seed.actionLabel,
          predictedTime: next,
          reasonKey: seed.reasonKey,
          reasonParam: seed.reasonParam,
          certainty: seed.certainty,
          category: seed.category,
          evidenceCount: seed.evidenceCount,
        ),
        now,
      );
      next = next.add(interval);
    }
  }

  static void _addHourlyForecasts(
    List<ScheduleItem> forecast,
    Set<String> seen, {
    required String label,
    required List<ActionItem> actions,
    required DateTime now,
  }) {
    if (actions.length < 3) return;

    final byHour = <int, List<ActionItem>>{};
    for (final action in actions) {
      byHour.putIfAbsent(action.createdAt.toLocal().hour, () => []).add(action);
    }

    final strongHours =
        byHour.entries
            .where(
              (entry) =>
                  entry.value.length >= 3 &&
                  entry.value.length >= actions.length * 0.35,
            )
            .toList()
          ..sort((a, b) => b.value.length.compareTo(a.value.length));

    for (final entry in strongHours.take(2)) {
      final minutes =
          entry.value.map((a) => a.createdAt.toLocal().minute).toList()..sort();
      final minute = minutes[minutes.length ~/ 2];

      for (int day = 0; day < 3; day++) {
        var predicted = DateTime(
          now.year,
          now.month,
          now.day + day,
          entry.key,
          minute,
        );
        if (!predicted.isAfter(now)) {
          predicted = predicted.add(const Duration(days: 1));
        }
        if (predicted.isAfter(now.add(const Duration(days: 3)))) continue;

        _addForecastItem(
          forecast,
          seen,
          ScheduleItem(
            actionLabel: label,
            predictedTime: predicted,
            reasonKey: 'reason_frequent_around',
            reasonParam: entry.key,
            category: entry.value.last.category,
            evidenceCount: entry.value.length,
            certainty: _certaintyFromEvidence(entry.value.length, 0.6),
          ),
          now,
        );
      }
    }
  }

  static void _addForecastItem(
    List<ScheduleItem> forecast,
    Set<String> seen,
    ScheduleItem item,
    DateTime now,
  ) {
    if (!item.predictedTime.isAfter(now)) return;
    if (item.predictedTime.isAfter(now.add(const Duration(days: 3)))) return;

    final key =
        '${item.actionLabel}|${item.reasonKey}|'
        '${item.predictedTime.year}-${item.predictedTime.month}-${item.predictedTime.day}-'
        '${item.predictedTime.hour}-${item.predictedTime.minute}';
    if (seen.add(key)) {
      forecast.add(item);
    }
  }
}
