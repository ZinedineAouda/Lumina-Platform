import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/analytics_provider.dart';
import '../dashboard/dashboard_screen.dart';

final patternInsightProvider = FutureProvider.family<AnalysisResult, String>((
  ref,
  childId,
) async {
  try {
    final actions = await ref
        .read(databaseRepositoryProvider)
        .actions
        .getActionsByRange(
          childId,
          DateTime.now().subtract(const Duration(days: 7)),
          DateTime.now(),
        );

    return AnalysisEngine.analyze(actions);
  } catch (e) {
    throw AppException(
      AppErrorCode.unknown,
      originalError: e,
      customMessage: 'Failed to generate local pattern analysis.',
    );
  }
});

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final childrenAsync = ref.watch(dashboardChildrenProvider);

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ───────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    _HeaderAction(
                      icon: Symbols.arrow_back_ios_new,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      ParentStrings.patternAnalysis(lang),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: childrenAsync.when(
                  data: (children) => children.isEmpty
                      ? Center(child: Text(ParentStrings.noData(lang)))
                      : _buildInsightsContent(
                          context,
                          ref,
                          children.first,
                          lang,
                        ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text('${ParentStrings.errorPrefix(lang)}$e'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsContent(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AppLanguage lang,
  ) {
    return ref
        .watch(fullAnalyticsProvider(child.id))
        .when(
          data: (snapshot) {
            final analysis = snapshot.analysis;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Status Banner ───────────────────────────────────────────────
                  _StatusBanner(lang: lang),
                  if (snapshot.isFromCache) ...[
                    const SizedBox(height: 12),
                    Text(
                      ParentStrings.cachedAnalytics(lang),
                      style: const TextStyle(
                        color: GentleSanctuaryTheme.tertiary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  // ── Behavioral Insights ─────────────────────────────────────────
                  _buildSectionHeader(
                    context,
                    ParentStrings.behaviorAnalysis(lang),
                    Symbols.psychology,
                  ),
                  const SizedBox(height: 16),
                  _InsightCard(
                    title: ParentStrings.observation(lang),
                    content: ParentStrings.translateAnalysisKey(
                      lang,
                      analysis.insightKey,
                      analysis.insightParam,
                    ),
                    icon: Symbols.visibility,
                    color: GentleSanctuaryTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  _InsightCard(
                    title: ParentStrings.suggestion(lang),
                    content: ParentStrings.translateAnalysisKey(
                      lang,
                      analysis.suggestionKey,
                    ),
                    icon: Symbols.lightbulb,
                    color: GentleSanctuaryTheme.secondary,
                  ),

                  const SizedBox(height: 32),

                  // ── Predicted Schedule ──────────────────────────────────────────
                  _buildSectionHeader(
                    context,
                    ParentStrings.learnedSchedule(lang),
                    Symbols.calendar_clock,
                  ),
                  const SizedBox(height: 16),
                  if (analysis.learnedSchedule.isEmpty)
                    _EmptyScheduleCard(lang: lang)
                  else
                    _PredictedScheduleList(
                      schedule: analysis.threeDayForecast.isNotEmpty
                          ? analysis.threeDayForecast.take(8).toList()
                          : analysis.learnedSchedule,
                      lang: lang,
                    ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: _InsightCard(
              title: ParentStrings.errorPrefix(lang),
              content: e.toString(),
              icon: Symbols.error,
              color: GentleSanctuaryTheme.error,
            ),
          ),
        );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.5),
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.6),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Icon(icon, color: GentleSanctuaryTheme.onSurface, size: 20),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final AppLanguage lang;
  const _StatusBanner({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GentleSanctuaryTheme.secondary,
            GentleSanctuaryTheme.secondary.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Row(
        children: [
          const Icon(Symbols.auto_awesome, color: Colors.white, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ParentStrings.patternEngineActive(lang),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  ParentStrings.lastUpdatedJustNow(lang),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;
  final Color color;

  const _InsightCard({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                    alpha: 0.4,
                  ),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: const TextStyle(
              height: 1.5,
              color: GentleSanctuaryTheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictedScheduleList extends StatelessWidget {
  final List<ScheduleItem> schedule;
  final AppLanguage lang;

  const _PredictedScheduleList({required this.schedule, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: schedule
          .map((item) => _PredictedScheduleItem(item: item, lang: lang))
          .toList(),
    );
  }
}

class _PredictedScheduleItem extends StatelessWidget {
  final ScheduleItem item;
  final AppLanguage lang;

  const _PredictedScheduleItem({required this.item, required this.lang});

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${item.predictedTime.hour.toString().padLeft(2, '0')}:${item.predictedTime.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Row(
        children: [
          // Time Bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              timeStr,
              style: TextStyle(
                color: GentleSanctuaryTheme.primary,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ParentStrings.translateTileLabel(lang, item.actionLabel),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Text(
                  ParentStrings.translateAnalysisKey(
                    lang,
                    item.reasonKey,
                    item.reasonParam,
                  ),
                  style: TextStyle(
                    color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                      alpha: 0.6,
                    ),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Symbols.chevron_right,
            color: GentleSanctuaryTheme.onSurfaceVariant,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _EmptyScheduleCard extends StatelessWidget {
  final AppLanguage lang;
  const _EmptyScheduleCard({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      width: double.infinity,
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: GentleSanctuaryTheme.onSurface.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Symbols.pending_actions,
            color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.3),
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            ParentStrings.learningBehavior(lang),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                alpha: 0.6,
              ),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
