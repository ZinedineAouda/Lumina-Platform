import 'dart:async';

import 'package:async/async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';

import '../services/analytics_cache_service.dart';

class AnalyticsSnapshotState {
  final String childId;
  final List<ActionItem> actions;
  final AnalysisResult analysis;
  final DateTime? cachedAt;
  final DateTime? refreshedAt;
  final bool isFromCache;
  final Object? refreshError;

  const AnalyticsSnapshotState({
    required this.childId,
    required this.actions,
    required this.analysis,
    this.cachedAt,
    this.refreshedAt,
    required this.isFromCache,
    this.refreshError,
  });

  AnalyticsSnapshotState copyWith({
    List<ActionItem>? actions,
    AnalysisResult? analysis,
    DateTime? cachedAt,
    DateTime? refreshedAt,
    bool? isFromCache,
    Object? refreshError,
  }) {
    return AnalyticsSnapshotState(
      childId: childId,
      actions: actions ?? this.actions,
      analysis: analysis ?? this.analysis,
      cachedAt: cachedAt ?? this.cachedAt,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      isFromCache: isFromCache ?? this.isFromCache,
      refreshError: refreshError,
    );
  }
}

final analyticsCacheServiceProvider = Provider<AnalyticsCacheService>((ref) {
  return AnalyticsCacheService();
});

final predictionAlertsEnabledProvider = FutureProvider.family<bool, String>((
  ref,
  childId,
) {
  return ref
      .read(analyticsCacheServiceProvider)
      .loadPredictionAlertsEnabled(childId);
});

Future<void> setPredictionAlertsEnabled(
  WidgetRef ref,
  String childId,
  bool enabled,
) async {
  await ref
      .read(analyticsCacheServiceProvider)
      .savePredictionAlertsEnabled(childId, enabled);
  ref.invalidate(predictionAlertsEnabledProvider(childId));
}

final fullAnalyticsProvider =
    StreamProvider.family<AnalyticsSnapshotState, String>((
      ref,
      childId,
    ) async* {
      final cache = ref.read(analyticsCacheServiceProvider);
      final repo = ref.watch(databaseRepositoryProvider).actions;
      AnalyticsSnapshotState? lastState;

      final cached = await cache.loadActions(childId);
      if (cached != null) {
        lastState = _buildState(
          childId: childId,
          actions: cached.actions,
          cachedAt: cached.savedAt,
          isFromCache: true,
        );
        yield lastState;
      }

      final realtimeTriggers = repo
          .watchChildActions(childId)
          .map<void>((_) {})
          .handleError((_) {});

      final triggers = StreamGroup.merge<void>([
        Stream<void>.value(null),
        Stream<void>.periodic(const Duration(seconds: 60), (_) {}),
        realtimeTriggers,
      ]);

      await for (final _ in triggers) {
        try {
          final now = DateTime.now().toUtc();
          final actions = await repo
              .getActionsByRange(
                childId,
                DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
                now.add(const Duration(minutes: 1)),
              )
              .timeout(const Duration(seconds: 15));

          await cache.saveActions(childId, actions);
          lastState = _buildState(
            childId: childId,
            actions: actions,
            cachedAt: DateTime.now().toUtc(),
            refreshedAt: DateTime.now().toUtc(),
            isFromCache: false,
          );
          yield lastState;
        } catch (e) {
          if (lastState != null) {
            yield lastState.copyWith(refreshError: e, isFromCache: true);
          } else {
            throw AppException(
              AppErrorCode.loadingFailed,
              originalError: e,
              customMessage:
                  'Unable to load analytics. Connect to the internet and try again.',
            );
          }
        }
      }
    });

AnalyticsSnapshotState _buildState({
  required String childId,
  required List<ActionItem> actions,
  required DateTime cachedAt,
  DateTime? refreshedAt,
  required bool isFromCache,
}) {
  final sorted = List<ActionItem>.from(actions)
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return AnalyticsSnapshotState(
    childId: childId,
    actions: sorted,
    analysis: AnalysisEngine.analyze(sorted),
    cachedAt: cachedAt,
    refreshedAt: refreshedAt,
    isFromCache: isFromCache,
  );
}
