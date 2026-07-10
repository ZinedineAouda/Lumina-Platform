import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:async/async.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/router/parent_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/analytics_provider.dart';

/// Dashboard State Provider — Streams the current parent's children for real-time status.
final dashboardChildrenProvider = StreamProvider<List<Child>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return Stream.value([]);

  final repo = ref.watch(databaseRepositoryProvider);

  // Combine real-time stream with a periodic poll as a safety net (every 15s)
  final realTimeStream = repo.children
      .watchChildrenByParentId(user.id)
      .handleError((e) {
        debugPrint('[Dashboard] Children realtime error: $e');
      });
  final pollStream =
      Stream.periodic(const Duration(seconds: 15), (_) => user.id)
          .asyncMap(
            (id) => repo.children
                .getChildrenByParentId(id)
                .timeout(const Duration(seconds: 10)),
          )
          .handleError((e) {
            debugPrint('[Dashboard] Children poll error: $e');
          });

  // Merge streams: use real-time for immediate updates, and polling for recovery
  return StreamGroup.merge([
    Stream<List<Child>>.value(const []),
    realTimeStream,
    pollStream,
  ]).distinct((prev, next) {
    if (prev.length != next.length) return false;
    // Check for content changes or status updates
    for (int i = 0; i < prev.length; i++) {
      if (prev[i].id != next[i].id ||
          prev[i].lastSeenAt != next[i].lastSeenAt ||
          prev[i].name != next[i].name)
        return false;
    }
    return true;
  });
});

/// Dashboard Child IDs Provider — Emits only when the list of connected child IDs changes
final dashboardChildrenIdsProvider = StreamProvider<List<String>>((ref) {
  final user = ref.watch(userProvider);
  if (user == null) return Stream.value([]);

  final repo = ref.watch(databaseRepositoryProvider);

  final realTimeStream = repo.children
      .watchChildrenByParentId(user.id)
      .handleError((e) {
        debugPrint('[Dashboard] Children IDs realtime error: $e');
      });
  final pollStream =
      Stream.periodic(const Duration(seconds: 15), (_) => user.id)
          .asyncMap(
            (id) => repo.children
                .getChildrenByParentId(id)
                .timeout(const Duration(seconds: 10)),
          )
          .handleError((e) {
            debugPrint('[Dashboard] Children IDs poll error: $e');
          });

  return StreamGroup.merge([
    Stream<List<Child>>.value(const []),
    realTimeStream,
    pollStream,
  ]).map((children) => children.map((c) => c.id).toList()).distinct((
    prev,
    next,
  ) {
    if (prev.length != next.length) return false;
    for (int i = 0; i < prev.length; i++) {
      if (prev[i] != next[i]) return false;
    }
    return true;
  });
});

/// Top Need Today — Streams the most frequent need logged in the last 24 hours.
final topNeedTodayProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final childIdsAsync = ref.watch(dashboardChildrenIdsProvider);
  final childIds = childIdsAsync.valueOrNull;
  if (childIds == null || childIds.isEmpty) return Stream.value(null);

  final childId = childIds.first;
  final repo = ref.watch(databaseRepositoryProvider);

  // We watch child actions and re-calculate top need.
  // In a production app, this might be a specialized Supabase Function or a dedicated stats table.
  return repo.actions
      .watchRecentActions(childId)
      .map((_) async {
        final now = DateTime.now();
        final startOfDay = DateTime(now.year, now.month, now.day).toUtc();
        final actions = await repo.actions.getActionsByRange(
          childId,
          startOfDay,
          now,
        );

        final needs = actions
            .where((a) => a.category == ActionCategory.need)
            .toList();
        if (needs.isEmpty) return null;

        final Map<String, int> counts = {};
        for (var a in needs) {
          counts[a.labelKey] = (counts[a.labelKey] ?? 0) + 1;
        }

        final topEntry = counts.entries.reduce(
          (a, b) => a.value > b.value ? a : b,
        );
        return {'label': topEntry.key, 'count': topEntry.value};
      })
      .asyncMap((event) => event)
      .handleError((e) {
        debugPrint('[Dashboard] Top need stream error: $e');
      });
});

/// Daily Stats Provider — Streams counts of needs and feelings for the last 24 hours.
final dailyStatsProvider = StreamProvider<Map<String, int>>((ref) {
  final childIdsAsync = ref.watch(dashboardChildrenIdsProvider);
  final childIds = childIdsAsync.valueOrNull;
  if (childIds == null || childIds.isEmpty)
    return Stream.value({'needs': 0, 'feelings': 0});

  final childId = childIds.first;
  final repo = ref.watch(databaseRepositoryProvider);

  return repo.actions
      .watchRecentActions(childId)
      .map((_) async {
        final now = DateTime.now();
        final startOfPeriod = now.subtract(const Duration(hours: 24));
        final stats = await repo.actions.getStatsByPeriod(
          childId,
          startOfPeriod,
          now,
        );
        return {'needs': stats['need'] ?? 0, 'feelings': stats['feeling'] ?? 0};
      })
      .asyncMap((event) => event)
      .handleError((e) {
        debugPrint('[Dashboard] Daily stats stream error: $e');
      });
});

/// Detailed Needs Breakdown — Streams counts and details for each type of need today.
final detailedNeedsTodayProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  final childIdsAsync = ref.watch(dashboardChildrenIdsProvider);
  final childIds = childIdsAsync.valueOrNull;
  if (childIds == null || childIds.isEmpty) return Stream.value([]);

  final childId = childIds.first;
  final repo = ref.watch(databaseRepositoryProvider);

  return repo.actions
      .watchRecentActions(childId)
      .map((_) async {
        final now = DateTime.now();
        final startOfDay = DateTime(now.year, now.month, now.day).toUtc();
        final actions = await repo.actions.getActionsByRange(
          childId,
          startOfDay,
          now,
        );

        final needs = actions
            .where((a) => a.category == ActionCategory.need)
            .toList();
        if (needs.isEmpty) return <Map<String, dynamic>>[];

        final Map<String, Map<String, dynamic>> breakdown = {};
        for (var a in needs) {
          if (!breakdown.containsKey(a.labelKey)) {
            breakdown[a.labelKey] = {
              'label': a.labelKey,
              'count': 0,
              'latest': a.createdAt,
              'icon': a.iconName,
            };
          }
          breakdown[a.labelKey]!['count']++;
          if (a.createdAt.isAfter(breakdown[a.labelKey]!['latest'])) {
            breakdown[a.labelKey]!['latest'] = a.createdAt;
          }
        }

        return breakdown.values.toList()
          ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
      })
      .asyncMap((event) => event)
      .handleError((e) {
        debugPrint('[Dashboard] Needs breakdown stream error: $e');
      });
});

/// Detailed Feelings Breakdown — Streams counts and details for each type of feeling today.
final detailedFeelingsTodayProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
      final childIdsAsync = ref.watch(dashboardChildrenIdsProvider);
      final childIds = childIdsAsync.valueOrNull;
      if (childIds == null || childIds.isEmpty) return Stream.value([]);

      final childId = childIds.first;
      final repo = ref.watch(databaseRepositoryProvider);

      return repo.actions
          .watchRecentActions(childId)
          .map((_) async {
            final now = DateTime.now();
            final startOfDay = DateTime(now.year, now.month, now.day).toUtc();
            final actions = await repo.actions.getActionsByRange(
              childId,
              startOfDay,
              now,
            );

            final feelings = actions
                .where((a) => a.category == ActionCategory.feeling)
                .toList();
            if (feelings.isEmpty) return <Map<String, dynamic>>[];

            final Map<String, Map<String, dynamic>> breakdown = {};
            for (var a in feelings) {
              if (!breakdown.containsKey(a.labelKey)) {
                breakdown[a.labelKey] = {
                  'label': a.labelKey,
                  'count': 0,
                  'latest': a.createdAt,
                  'icon': a.iconName,
                };
              }
              breakdown[a.labelKey]!['count']++;
              if (a.createdAt.isAfter(breakdown[a.labelKey]!['latest'])) {
                breakdown[a.labelKey]!['latest'] = a.createdAt;
              }
            }

            return breakdown.values.toList()..sort(
              (a, b) => (b['count'] as int).compareTo(a['count'] as int),
            );
          })
          .asyncMap((event) => event)
          .handleError((e) {
            debugPrint('[Dashboard] Feelings breakdown stream error: $e');
          });
    });

/// Provider to track when the activity feed was last cleared.
final lastClearedActivityProvider = StateProvider<DateTime>(
  (ref) => DateTime.fromMillisecondsSinceEpoch(0),
);

final activityFeedProvider = StreamProvider<List<ActionItem>>((ref) {
  final childIdsAsync = ref.watch(dashboardChildrenIdsProvider);
  final childIds = childIdsAsync.valueOrNull ?? [];
  final clearedAt = ref.watch(lastClearedActivityProvider);

  if (childIds.isEmpty) return Stream.value([]);

  final repo = ref.watch(databaseRepositoryProvider);

  final controller = StreamController<List<ActionItem>>();
  final latestActions = <String, List<ActionItem>>{};
  final subscriptions = <String, StreamSubscription>{};

  void updateController() {
    if (controller.isClosed) return;
    final all = latestActions.values.expand((element) => element).toList();

    // Filter by clearedAt timestamp
    final filtered = all.where((a) => a.createdAt.isAfter(clearedAt)).toList();

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    controller.add(filtered.take(50).toList());
  }

  // Effect to manage subscriptions when children list changes
  void syncSubscriptions(List<String> currentIdsList) {
    final currentIds = currentIdsList.toSet();

    // Remove stale subscriptions
    subscriptions.keys.where((id) => !currentIds.contains(id)).toList().forEach(
      (id) {
        subscriptions[id]?.cancel();
        subscriptions.remove(id);
        latestActions.remove(id);
      },
    );

    // Add new subscriptions
    for (final id in currentIdsList) {
      if (!subscriptions.containsKey(id)) {
        subscriptions[id] = repo.actions
            .watchRecentActions(id, limit: 30)
            .listen(
              (actions) {
                latestActions[id] = actions;
                updateController();
              },
              onError: (e) =>
                  debugPrint('[Dashboard] Error watching actions for $id: $e'),
            );
      }
    }
    updateController();
  }

  // Initial sync
  syncSubscriptions(childIds);

  ref.onDispose(() {
    for (var s in subscriptions.values) {
      s.cancel();
    }
    controller.close();
  });

  return controller.stream;
});

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[Dashboard] App resumed - refreshing data');
      ref.invalidate(dashboardChildrenProvider);
      ref.invalidate(activityFeedProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final activityAsync = ref.watch(activityFeedProvider);
    final childrenAsync = ref.watch(dashboardChildrenProvider);

    // Track the last notified action to avoid repeats
    final lastActionId = ref.watch(_lastNotifiedActionIdProvider);

    // Listen for new actions and show a prominent stitch-style alert
    ref.listen<AsyncValue<List<ActionItem>>>(activityFeedProvider, (
      previous,
      next,
    ) {
      if (next.hasValue && next.value != null && next.value!.isNotEmpty) {
        final action = next.value!.first;

        // Only alert if it's truly new (different ID than what we last alerted)
        if (action.id != lastActionId) {
          ref.read(_lastNotifiedActionIdProvider.notifier).set(action.id);

          String title = ParentStrings.newActionTitle(lang);
          String body = ParentStrings.wasRequested(
            lang,
            ParentStrings.translateTileLabel(lang, action.labelKey),
          );

          final children = ref.read(dashboardChildrenProvider).valueOrNull;
          final child = children?.firstWhere(
            (c) => c.id == action.childId,
            orElse: () => children.first,
          );
          final childName = child?.name ?? 'Child';

          switch (action.category) {
            case ActionCategory.need:
              title = ParentStrings.newNeedAlert(lang);
              body = ParentStrings.childRequested(
                lang,
                childName,
                ParentStrings.translateTileLabel(lang, action.labelKey),
              );
              break;
            case ActionCategory.feeling:
              title = ParentStrings.howTheyFeelAlert(lang);
              body = ParentStrings.childSharedFeel(
                lang,
                childName,
                ParentStrings.translateTileLabel(lang, action.labelKey),
              );
              break;
            case ActionCategory.solution:
              title = ParentStrings.solutionUsedAlert(lang);
              body = ParentStrings.childSelectedSolution(
                lang,
                childName,
                ParentStrings.translateTileLabel(lang, action.labelKey),
              );
              break;
            case ActionCategory.support:
              title = ParentStrings.supportSentAlert(lang);
              body = ParentStrings.parentIntervention(
                lang,
                ParentStrings.translateTileLabel(lang, action.labelKey),
              );
              break;
          }

          // Show the Stitch-style Alert
          _showActionAlert(context, action, lang);

          // Trigger System Notification
          NotificationService().showNotification(
            id: action.id.hashCode,
            title: title,
            body: body,
            category: action.category,
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      extendBody: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(ParentRoutes.pairing),
        backgroundColor: GentleSanctuaryTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Symbols.add_link),
        label: Text(ParentStrings.pairTitle(lang).toUpperCase()),
        elevation: 8,
      ),
      appBar: AppBar(
        backgroundColor: GentleSanctuaryTheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 0, // Keep it hidden but provides status bar styling
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(databaseRepositoryProvider);
            ref.invalidate(dashboardChildrenProvider);
            ref.invalidate(activityFeedProvider);
            ref.invalidate(topNeedTodayProvider);
            ref.invalidate(dailyStatsProvider);
            await ref.read(dashboardChildrenProvider.future);
          },
          color: GentleSanctuaryTheme.primary,
          child: childrenAsync.when(
            data: (children) {
              if (children.isEmpty) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildTopHeader(context, lang),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: _buildNoDevicesState(context, lang),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildTopHeader(context, lang),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          _buildSummaryPulse(context, lang),
                          const SizedBox(height: 32),
                          _buildPredictionAlertsSection(
                            context,
                            ref,
                            children.first,
                            lang,
                          ),
                          const SizedBox(height: 32),
                          _buildDailySummary(context, ref, lang),
                          const SizedBox(height: 32),
                          _buildNeedsBreakdown(context, ref, lang),
                          const SizedBox(height: 32),
                          _buildFeelingsBreakdown(context, ref, lang),
                          const SizedBox(height: 32),
                          _buildFeelingsOverview(context, ref, lang),
                          const SizedBox(height: 40),
                          _buildRemoteSupport(context, ref, lang),
                          const SizedBox(height: 40),
                          _buildDevicesSection(context, children, lang),
                          const SizedBox(height: 40),
                          _buildActivityFeedSection(
                            context,
                            activityAsync,
                            lang,
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => _buildErrorState(context, lang, e),
          ),
        ),
      ),
    );
  }

  Widget _buildPredictionAlertsSection(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AppLanguage lang,
  ) {
    final analyticsAsync = ref.watch(fullAnalyticsProvider(child.id));
    final enabledAsync = ref.watch(predictionAlertsEnabledProvider(child.id));
    final enabled = enabledAsync.valueOrNull ?? false;

    return analyticsAsync.when(
      data: (snapshot) {
        final predictions = snapshot.analysis.threeDayForecast;
        final topPredictions = predictions.take(3).toList();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: GentleSanctuaryTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(36),
            boxShadow: GentleSanctuaryTheme.ambientShadow,
            border: Border.all(
              color: enabled
                  ? GentleSanctuaryTheme.primary.withValues(alpha: 0.18)
                  : GentleSanctuaryTheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: GentleSanctuaryTheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Symbols.notifications_active,
                      color: GentleSanctuaryTheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ParentStrings.predictionAlerts(lang).toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          ParentStrings.predictionAlertsDescription(lang),
                          style: TextStyle(
                            color: GentleSanctuaryTheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: enabled,
                    activeColor: GentleSanctuaryTheme.primary,
                    onChanged: (value) => _setPredictionAlerts(
                      context,
                      ref,
                      child,
                      snapshot.analysis,
                      value,
                      lang,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (snapshot.isFromCache)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    ParentStrings.cachedAnalytics(lang),
                    style: TextStyle(
                      color: GentleSanctuaryTheme.tertiary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              if (topPredictions.isEmpty)
                Text(
                  ParentStrings.awaitingData(lang),
                  style: TextStyle(
                    color: GentleSanctuaryTheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                ...topPredictions.map((prediction) {
                  final label = ParentStrings.translateTileLabel(
                    lang,
                    prediction.actionLabel,
                  );
                  final time = _formatPredictionTime(prediction.predictedTime);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: GentleSanctuaryTheme.primary.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Symbols.schedule,
                            color: GentleSanctuaryTheme.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ParentStrings.predictionLine(
                                  lang,
                                  child.name,
                                  label,
                                  time,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                ParentStrings.translateAnalysisKey(
                                  lang,
                                  prediction.reasonKey,
                                  prediction.reasonParam,
                                ),
                                style: TextStyle(
                                  color: GentleSanctuaryTheme.onSurfaceVariant
                                      .withValues(alpha: 0.65),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(36),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _buildErrorState(context, lang, e),
    );
  }

  Future<void> _setPredictionAlerts(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AnalysisResult analysis,
    bool enabled,
    AppLanguage lang,
  ) async {
    await setPredictionAlertsEnabled(ref, child.id, enabled);

    final notificationService = NotificationService();
    await notificationService.cancelPredictionNotifications(child.id);

    if (enabled) {
      final predictions = analysis.threeDayForecast.take(12).toList();
      for (var i = 0; i < predictions.length; i++) {
        final prediction = predictions[i];
        final label = ParentStrings.translateTileLabel(
          lang,
          prediction.actionLabel,
        );
        final time = _formatPredictionTime(prediction.predictedTime);
        final reason = ParentStrings.translateAnalysisKey(
          lang,
          prediction.reasonKey,
          prediction.reasonParam,
        );
        await notificationService.schedulePredictionNotification(
          childId: child.id,
          index: i,
          scheduledAt: prediction.predictedTime,
          title: ParentStrings.predictionNotificationTitle(lang, child.name),
          body: ParentStrings.predictionNotificationBody(
            lang,
            child.name,
            label,
            time,
            reason,
          ),
          payload: 'prediction:${child.id}:${prediction.actionLabel}',
        );
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? ParentStrings.predictionAlertsEnabled(lang)
                : ParentStrings.predictionAlertsDisabled(lang),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatPredictionTime(DateTime time) {
    final local = time.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildTopHeader(BuildContext context, AppLanguage lang) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(
                Symbols.bubble_chart,
                color: GentleSanctuaryTheme.primary,
                size: 32,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GestureDetector(
                    onTap: () {
                      ref.invalidate(dashboardChildrenProvider);
                      ref.invalidate(activityFeedProvider);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ParentStrings.syncing(lang))),
                      );
                    },
                    child: Text(
                      ParentStrings.appName(lang).toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        letterSpacing: 2,
                        color: GentleSanctuaryTheme.onSurface.withValues(
                          alpha: 0.4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              _HeaderAction(
                icon: Symbols.add_link,
                onTap: () => context.push(ParentRoutes.pairing),
              ),
              const SizedBox(width: 8),
              _HeaderAction(
                icon: Symbols.account_circle,
                onTap: () => context.push(ParentRoutes.account),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            ParentStrings.dashboardTitle(lang),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                alpha: 0.7,
              ),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ParentStrings.dailyOverview(lang),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: GentleSanctuaryTheme.onSurface,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryPulse(BuildContext context, AppLanguage lang) {
    return ref
        .watch(topNeedTodayProvider)
        .when(
          data: (topNeed) {
            if (topNeed == null) return _buildAIInsightsPromo(context, lang);
            return GestureDetector(
              onTap: () => context.push(ParentRoutes.reports),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(44),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Symbols.star, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          ParentStrings.primaryFocus(lang).toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                                letterSpacing: 2,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      ParentStrings.translateTileLabel(lang, topNeed['label']),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ParentStrings.requestedTimes(
                              lang,
                              topNeed['count'],
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Symbols.chevron_right, color: Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => _buildAIInsightsPromo(context, lang),
        );
  }

  Widget _buildAIInsightsPromo(BuildContext context, AppLanguage lang) {
    return GestureDetector(
      onTap: () => context.push(ParentRoutes.aiInsights),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDFA),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFFCCFBF1)),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF14B8A6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Symbols.psychology_alt,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ParentStrings.aiInsights(lang).toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF0F766E),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ParentStrings.analyzePatterns(lang),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF115E59),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Symbols.arrow_forward, color: Color(0xFF14B8A6)),
          ],
        ),
      ),
    );
  }

  Widget _buildDevicesSection(
    BuildContext context,
    List<Child> children,
    AppLanguage lang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              ParentStrings.linkedDevices(lang),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: children.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              if (index == children.length) {
                return GestureDetector(
                  onTap: () => context.push(ParentRoutes.pairing),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: GentleSanctuaryTheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: GentleSanctuaryTheme.primary.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Symbols.add_link,
                          color: GentleSanctuaryTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          ParentStrings.pairDevice(lang),
                          style: const TextStyle(
                            color: GentleSanctuaryTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final child = children[index];
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: GentleSanctuaryTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: GentleSanctuaryTheme.ambientShadow,
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/manage-tiles/${child.id}'),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: GentleSanctuaryTheme.primary.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Symbols.tablet_mac,
                              color: GentleSanctuaryTheme.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                child.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                              _buildStatusIndicator(child, lang),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: const Icon(
                        Symbols.edit,
                        size: 18,
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                      ),
                      onPressed: () =>
                          _showRenameDialog(context, ref, child, lang),
                    ),
                    IconButton(
                      icon: const Icon(
                        Symbols.delete,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      onPressed: () =>
                          _showDeleteDeviceDialog(context, ref, child, lang),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 32),
        _buildSensoryCare(context, ref, children, lang),
      ],
    );
  }

  Widget _buildActivityFeedSection(
    BuildContext context,
    AsyncValue<List<ActionItem>> activityAsync,
    AppLanguage lang,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                ParentStrings.realTimeActivity(lang),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    ref.read(lastClearedActivityProvider.notifier).state =
                        DateTime.now();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(ParentStrings.cleared(lang)),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: GentleSanctuaryTheme.primary,
                      ),
                    );
                  },
                  icon: const Icon(
                    Symbols.mop,
                    color: GentleSanctuaryTheme.primary,
                  ),
                  tooltip: 'Clean Activity',
                ),
                TextButton(
                  onPressed: () => context.push(ParentRoutes.history),
                  child: Text(ParentStrings.viewAll(lang)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        activityAsync.when(
          data: (actions) {
            if (actions.isEmpty) return _buildEmptyState(context, lang);
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: actions.take(5).length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _ActionCard(action: actions[index], lang: lang),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
        ),
      ],
    );
  }

  Widget _buildDailySummary(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final statsAsync = ref.watch(dailyStatsProvider);

    return statsAsync.when(
      data: (stats) {
        final needs = stats['needs'] ?? 0;
        final feelings = stats['feelings'] ?? 0;

        return Row(
          children: [
            _buildSummaryItem(
              context,
              ParentStrings.needsToday(lang),
              needs.toString(),
              Symbols.shopping_basket,
              GentleSanctuaryTheme.primary,
            ),
            const SizedBox(width: 16),
            _buildSummaryItem(
              context,
              ParentStrings.statusShared(lang),
              feelings.toString(),
              Symbols.mood,
              GentleSanctuaryTheme.secondary,
            ),
          ],
        );
      },
      loading: () => Row(
        children: [
          _buildSummaryItem(
            context,
            ParentStrings.needsToday(lang),
            '...',
            Symbols.shopping_basket,
            GentleSanctuaryTheme.primary,
          ),
          const SizedBox(width: 16),
          _buildSummaryItem(
            context,
            ParentStrings.statusShared(lang),
            '...',
            Symbols.mood,
            GentleSanctuaryTheme.secondary,
          ),
        ],
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNeedsBreakdown(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final breakdownAsync = ref.watch(detailedNeedsTodayProvider);

    return breakdownAsync.when(
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                ParentStrings.needsBreakdown(lang),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: GentleSanctuaryTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: GentleSanctuaryTheme.ambientShadow,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  indent: 64,
                  endIndent: 16,
                  color: GentleSanctuaryTheme.onSurface.withValues(alpha: 0.05),
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final label = ParentStrings.translateTileLabel(
                    lang,
                    item['label'],
                  );
                  final count = item['count'];
                  final latest = item['latest'] as DateTime;
                  final iconName = item['icon'] as String;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: GentleSanctuaryTheme.primary.withValues(
                          alpha: 0.1,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CommunicationTile.iconFromName(iconName),
                        color: GentleSanctuaryTheme.primary,
                        size: 24,
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: GentleSanctuaryTheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      '${ParentStrings.lastRequested(lang)} ${_formatTime(latest)}',
                      style: TextStyle(
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildFeelingsBreakdown(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final breakdownAsync = ref.watch(detailedFeelingsTodayProvider);

    return breakdownAsync.when(
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                ParentStrings.feelingsBreakdown(lang),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: GentleSanctuaryTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                boxShadow: GentleSanctuaryTheme.ambientShadow,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  indent: 64,
                  endIndent: 16,
                  color: GentleSanctuaryTheme.onSurface.withValues(alpha: 0.05),
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final label = ParentStrings.translateTileLabel(
                    lang,
                    item['label'],
                  );
                  final count = item['count'];
                  final latest = item['latest'] as DateTime;
                  final iconName = item['icon'] as String;

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: GentleSanctuaryTheme.secondary.withValues(
                          alpha: 0.1,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        CommunicationTile.iconFromName(iconName),
                        color: GentleSanctuaryTheme.secondary,
                        size: 24,
                      ),
                    ),
                    title: Row(
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: GentleSanctuaryTheme.secondary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(
                      '${ParentStrings.lastShared(lang)} ${_formatTime(latest)}',
                      style: TextStyle(
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildFeelingsOverview(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            ParentStrings.recentFeelings(lang),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ref
              .watch(activityFeedProvider)
              .when(
                data: (actions) {
                  final feelings = actions
                      .where((a) => a.category == ActionCategory.feeling)
                      .toList();
                  if (feelings.isEmpty) {
                    return Center(child: Text(ParentStrings.noData(lang)));
                  }
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: feelings.length,
                    itemBuilder: (context, index) {
                      final feeling = feelings[index];
                      return Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: GentleSanctuaryTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: GentleSanctuaryTheme.ambientShadow,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              CommunicationTile.iconFromName(feeling.iconName),
                              color: GentleSanctuaryTheme.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              feeling.labelKey,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
        ),
      ],
    );
  }

  Widget _buildRemoteSupport(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            ParentStrings.remoteSupport(lang),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildCommandChip(
                context,
                ref,
                ParentStrings.wait(lang),
                Symbols.hourglass_top,
                MessageType.wait,
              ),
              const SizedBox(width: 12),
              _buildCommandChip(
                context,
                ref,
                ParentStrings.goodJob(lang),
                Symbols.star,
                MessageType.reward,
              ),
              const SizedBox(width: 12),
              _buildCommandChip(
                context,
                ref,
                ParentStrings.coming(lang),
                Symbols.directions_run,
                MessageType.info,
              ),
              const SizedBox(width: 12),
              _buildCommandChip(
                context,
                ref,
                ParentStrings.quietTime(lang),
                Symbols.volume_off,
                MessageType.info,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommandChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    IconData icon,
    MessageType type,
  ) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: GentleSanctuaryTheme.primary),
      label: Text(label),
      onPressed: () => _sendQuickCommand(context, ref, label, type),
      backgroundColor: GentleSanctuaryTheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  void _sendQuickCommand(
    BuildContext context,
    WidgetRef ref,
    String text,
    MessageType type,
  ) async {
    final children = ref.read(dashboardChildrenProvider).value ?? [];
    if (children.isEmpty) return;
    final childId = children.first.id;

    try {
      final messageRepo = ref.read(messageRepositoryProvider);
      await messageRepo.sendMessage(childId, text, type);
      if (context.mounted) {
        final lang = ref.read(languageProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ParentStrings.sent(lang, text)),
            backgroundColor: GentleSanctuaryTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final lang = ref.read(languageProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ParentStrings.failedToSend(lang, e.toString())),
          ),
        );
      }
    }
  }

  Widget _buildStatusIndicator(Child child, AppLanguage lang) {
    final lastSeen = child.lastSeenAt ?? child.updatedAt;
    final isOnline = DateTime.now().difference(lastSeen).inMinutes < 5;
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: isOnline ? Colors.green : Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          isOnline
              ? ParentStrings.statusOnline(lang)
              : ParentStrings.statusOffline(lang),
          style: TextStyle(
            fontSize: 10,
            color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.6),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSensoryCare(
    BuildContext context,
    WidgetRef ref,
    List<Child> children,
    AppLanguage lang,
  ) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(44),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Symbols.accessibility_new,
                color: GentleSanctuaryTheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                ParentStrings.sensoryAccessibility(lang).toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SensorySwitch(
            label: ParentStrings.highContrast(lang),
            value: children.first.isHighContrast,
            onChanged: (val) =>
                _updateSensorySetting(ref, children.first, 'highContrast', val),
          ),
          const Divider(height: 32),
          _SensorySwitch(
            label: ParentStrings.reducedMotion(lang),
            value: children.first.isReducedMotion,
            onChanged: (val) => _updateSensorySetting(
              ref,
              children.first,
              'reducedMotion',
              val,
            ),
          ),
        ],
      ),
    );
  }

  void _updateSensorySetting(
    WidgetRef ref,
    Child child,
    String key,
    bool value,
  ) {
    final repo = ref.read(databaseRepositoryProvider);
    if (key == 'highContrast') {
      repo.children.updateSensorySettings(child.id, isHighContrast: value);
    } else {
      repo.children.updateSensorySettings(child.id, isReducedMotion: value);
    }
  }

  void _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AppLanguage lang,
  ) {
    final controller = TextEditingController(text: child.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ParentStrings.renameDevice(lang)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: ParentStrings.labelHint(lang)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ParentStrings.cancel(lang)),
          ),
          TextButton(
            onPressed: () async {
              final repo = ref.read(databaseRepositoryProvider);
              await repo.children.updateChild(
                child.copyWith(name: controller.text),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(ParentStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDeviceDialog(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ParentStrings.deleteTile(lang)), // Reusing delete label
        content: Text(ParentStrings.deleteConfirm(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ParentStrings.cancel(lang)),
          ),
          TextButton(
            onPressed: () async {
              final repo = ref.read(databaseRepositoryProvider);
              await repo.children.deleteChild(child.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(
              ParentStrings.delete(lang),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearHistoryDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final children = ref.read(dashboardChildrenProvider).value ?? [];
    if (children.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ParentStrings.clearHistoryTitle(lang)),
        content: Text(ParentStrings.clearHistoryContent(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ParentStrings.cancel(lang)),
          ),
          TextButton(
            onPressed: () async {
              final repo = ref.read(databaseRepositoryProvider);
              await repo.actions.clearHistory(children.first.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(
              ParentStrings.clear(lang),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionAlert(
    BuildContext context,
    ActionItem action,
    AppLanguage lang,
  ) {
    final color = switch (action.category) {
      ActionCategory.need => GentleSanctuaryTheme.secondary,
      ActionCategory.feeling => GentleSanctuaryTheme.primary,
      ActionCategory.solution => GentleSanctuaryTheme.success,
      ActionCategory.support => GentleSanctuaryTheme.tertiary,
    };

    String title = ParentStrings.newActionTitle(lang);
    switch (action.category) {
      case ActionCategory.need:
        title = ParentStrings.newNeedAlert(lang);
        break;
      case ActionCategory.feeling:
        title = ParentStrings.howTheyFeelAlert(lang);
        break;
      case ActionCategory.solution:
        title = ParentStrings.solutionUsedAlert(lang);
        break;
      case ActionCategory.support:
        title = ParentStrings.supportSentAlert(lang);
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CommunicationTile.iconFromName(action.iconName),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      ParentStrings.translateTileLabel(lang, action.labelKey),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    AppLanguage lang,
    Object error,
  ) {
    String errorMessage = error.toString();
    if (error is AppException) {
      errorMessage =
          '[${error.code.code}] ${error.customMessage ?? error.code.messageKey}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(44),
        border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          const Icon(Symbols.error, color: Colors.redAccent, size: 40),
          const SizedBox(height: 16),
          Text(
            ParentStrings.errorPrefix(lang),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () {
              ref.invalidate(dashboardChildrenProvider);
            },
            icon: const Icon(Symbols.refresh),
            label: const Text('Try Again'),
          ),
          const SizedBox(height: 16),
          // Still allow pairing even if children load fails
          ElevatedButton.icon(
            onPressed: () => context.push(ParentRoutes.pairing),
            icon: const Icon(Symbols.add_link),
            label: Text(ParentStrings.pairDevice(lang).toUpperCase()),
            style: ElevatedButton.styleFrom(
              backgroundColor: GentleSanctuaryTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDevicesState(BuildContext context, AppLanguage lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(44),
        border: Border.all(
          color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Symbols.tablet_mac,
              color: GentleSanctuaryTheme.primary,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            ParentStrings.noDeviceConnected(lang),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: GentleSanctuaryTheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            ParentStrings.readyToConnect(lang),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push(ParentRoutes.pairing),
              icon: const Icon(Symbols.add_link),
              label: Text(ParentStrings.pairDevice(lang).toUpperCase()),
              style: ElevatedButton.styleFrom(
                backgroundColor: GentleSanctuaryTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLanguage lang) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Symbols.sentiment_neutral,
            size: 64,
            color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 16),
          Text(
            ParentStrings.noData(lang),
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                alpha: 0.4,
              ),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isLarge;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.isLarge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: isLarge ? 2 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(32),
            boxShadow: GentleSanctuaryTheme.ambientShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foregroundColor, size: 28),
              const Spacer(),
              Text(
                label,
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final ActionItem action;
  final AppLanguage lang;
  const _ActionCard({required this.action, required this.lang});

  @override
  Widget build(BuildContext context) {
    final color = switch (action.category) {
      ActionCategory.need => GentleSanctuaryTheme.secondary,
      ActionCategory.feeling => GentleSanctuaryTheme.primary,
      ActionCategory.solution => GentleSanctuaryTheme.success,
      ActionCategory.support => GentleSanctuaryTheme.tertiary,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              CommunicationTile.iconFromName(action.iconName),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ParentStrings.translateTileLabel(lang, action.labelKey),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  ParentStrings.translateCategory(
                    lang,
                    action.category,
                  ).toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${action.createdAt.hour}:${action.createdAt.minute.toString().padLeft(2, '0')}',
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                alpha: 0.4,
              ),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorySwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SensorySwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: GentleSanctuaryTheme.primary,
        ),
      ],
    );
  }
}

final _lastNotifiedActionIdProvider =
    StateNotifierProvider<_LastActionNotifier, String?>(
      (ref) => _LastActionNotifier(),
    );

class _LastActionNotifier extends StateNotifier<String?> {
  _LastActionNotifier() : super(null);
  void set(String id) => state = id;
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: GentleSanctuaryTheme.onSurface, size: 24),
      ),
    );
  }
}
