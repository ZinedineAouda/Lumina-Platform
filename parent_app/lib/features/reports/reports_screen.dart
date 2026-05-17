import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../dashboard/dashboard_screen.dart';
import '../../core/utils/pdf_generator.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/analytics_provider.dart';

class SelectedPeriodNotifier extends Notifier<Duration> {
  @override
  Duration build() => const Duration(days: 36500);

  void set(Duration period) => state = period;
}

final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, Duration>(
      () => SelectedPeriodNotifier(),
    );

class SelectedDateTimeRangeNotifier extends Notifier<DateTimeRange?> {
  @override
  DateTimeRange? build() => null;

  void set(DateTimeRange range) => state = range;

  void clear() => state = null;
}

final selectedDateTimeRangeProvider =
    NotifierProvider<SelectedDateTimeRangeNotifier, DateTimeRange?>(
      () => SelectedDateTimeRangeNotifier(),
    );

final reportsDataProvider =
    StreamProvider.family<Map<String, List<ActionItem>>, String>((
      ref,
      childId,
    ) async* {
      final period = ref.watch(selectedPeriodProvider);
      final repo = ref.read(databaseRepositoryProvider).actions;

      // Initial data fetch
      Future<Map<String, List<ActionItem>>> fetchData() async {
        final now = DateTime.now();
        final start = now.subtract(period);
        final prevStart = start.subtract(period);

        final results = await Future.wait([
          repo.getActionsByRange(childId, start, now),
          repo.getActionsByRange(childId, prevStart, start),
        ]);
        return {'current': results[0], 'previous': results[1]};
      }

      yield await fetchData();

      // Watch for changes and re-fetch. watchChildActions returns a stream of new actions.
      await for (final _ in repo.watchChildActions(childId)) {
        yield await fetchData();
      }
    });

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final childrenAsync = ref.watch(dashboardChildrenProvider);

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: childrenAsync.when(
          data: (children) {
            if (children.isEmpty) return _buildEmptyState(context, lang);
            final child = children.first;
            final analyticsAsync = ref.watch(fullAnalyticsProvider(child.id));

            return analyticsAsync.when(
              data: (snapshot) =>
                  _buildContent(context, ref, child, snapshot, lang),
              loading: () => const _ReportsShimmer(),
              error: (e, _) =>
                  Center(child: Text('${ParentStrings.errorPrefix(lang)}$e')),
            );
          },
          loading: () => const _ReportsShimmer(),
          error: (e, _) =>
              Center(child: Text('${ParentStrings.errorPrefix(lang)}$e')),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    Child child,
    AnalyticsSnapshotState snapshot,
    AppLanguage lang,
  ) {
    final period = ref.watch(selectedPeriodProvider);
    final customRange = ref.watch(selectedDateTimeRangeProvider);

    final data = customRange != null
        ? _splitActionsForRange(snapshot.actions, customRange)
        : _splitActionsForPeriod(snapshot.actions, period);
    final currentActions = data['current'] ?? [];
    final previousActions = data['previous'] ?? [];
    final analysis = AnalysisEngine.analyze(currentActions, previousActions);

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _HeaderAction(
                        icon: Symbols.arrow_back_ios_new,
                        color: GentleSanctuaryTheme.secondary,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      _HeaderAction(
                        icon: Symbols.delete_sweep,
                        color: GentleSanctuaryTheme.error,
                        onTap: () => _showClearHistoryDialog(
                          context,
                          ref,
                          child.id,
                          lang,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildTitle(context, child.name, lang),
                  const SizedBox(height: 32),
                  _buildTimeSelector(context, ref, lang),
                  if (customRange != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: GentleSanctuaryTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: GentleSanctuaryTheme.ambientShadow,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Symbols.schedule,
                            size: 18,
                            color: GentleSanctuaryTheme.secondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${DateFormat('MMM dd, yyyy HH:mm').format(customRange.start)}  →  ${DateFormat('MMM dd, yyyy HH:mm').format(customRange.end)}',
                              style: TextStyle(
                                color: GentleSanctuaryTheme.onSurfaceVariant
                                    .withValues(alpha: 0.8),
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (snapshot.isFromCache) ...[
                    const SizedBox(height: 16),
                    _buildCacheNotice(context, snapshot, lang),
                  ],
                ],
              ),
            ),
          ),

          // ── Bento Grid ──────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              delegate: SliverChildListDelegate([
                _BentoCard(
                  title: ParentStrings.engagement(lang).toUpperCase(),
                  content: _buildEngagementStat(context, analysis),
                  color: GentleSanctuaryTheme.primary,
                ),
                _BentoCard(
                  title: ParentStrings.coreTrend(lang).toUpperCase(),
                  content: _buildTrendTag(context, analysis, lang),
                  color: GentleSanctuaryTheme.secondary,
                ),
              ]),
            ),
          ),

          // ── Full Width Cards ──────────────────────
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _BentoCard(
                  title: ParentStrings.interactionMix(lang).toUpperCase(),
                  content: _buildDistributionChart(context, analysis, lang),
                  color: GentleSanctuaryTheme.tertiary,
                ),
                const SizedBox(height: 16),
                _buildSectionLabel(
                  context,
                  ParentStrings.learnedSchedule(lang).toUpperCase(),
                ),
                const SizedBox(height: 16),
                _buildPredictiveForecast(context, analysis, lang),
                const SizedBox(height: 16),
                _buildCalculationExplainer(context, lang),
                const SizedBox(height: 32),
                _buildSectionLabel(
                  context,
                  ParentStrings.detailedAnalysis(lang).toUpperCase(),
                ),
                const SizedBox(height: 16),
                _buildFrequencyBreakdown(
                  context,
                  analysis,
                  currentActions,
                  lang,
                ),
                const SizedBox(height: 32),
                _buildSectionLabel(
                  context,
                  ParentStrings.activityPatterns(lang).toUpperCase(),
                ),
                const SizedBox(height: 16),
                _buildFeelingChart(context, analysis, lang),
                const SizedBox(height: 32),
                _buildSectionLabel(
                  context,
                  ParentStrings.clinicalObservations(lang).toUpperCase(),
                ),
                const SizedBox(height: 16),
                _buildInsightCard(
                  context,
                  title: ParentStrings.patternInsight(lang),
                  value: ParentStrings.translateAnalysisKey(
                    lang,
                    analysis.insightKey,
                    analysis.insightParam,
                  ),
                  icon: Symbols.query_stats,
                  color: GentleSanctuaryTheme.secondary,
                ),
                const SizedBox(height: 12),
                _buildInsightCard(
                  context,
                  title: ParentStrings.recommendedIntervention(lang),
                  value: ParentStrings.translateAnalysisKey(
                    lang,
                    analysis.suggestionKey,
                  ),
                  icon: Symbols.clinical_notes,
                  color: GentleSanctuaryTheme.primary,
                ),
                const SizedBox(height: 48),
                _ExportButton(
                  label: ParentStrings.exportReport(lang),
                  onPressed: () => _showExportSheet(
                    context,
                    ref,
                    child.name,
                    currentActions,
                    analysis,
                    lang,
                  ),
                ),
                const SizedBox(height: 64),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, List<ActionItem>>> _fetchComparisonData(
    WidgetRef ref,
    String childId,
    DateTime start,
    DateTime end,
    DateTime prevStart,
  ) async {
    final repo = ref.read(databaseRepositoryProvider).actions;
    final results = await Future.wait([
      repo.getActionsByRange(childId, start, end),
      repo.getActionsByRange(childId, prevStart, start),
    ]);
    return {'current': results[0], 'previous': results[1]};
  }

  Future<void> _pickCustomRange(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) async {
    final now = DateTime.now();
    final existing = ref.read(selectedDateTimeRangeProvider);

    final initialStart = existing?.start ?? now.subtract(const Duration(days: 7));
    final initialEnd = existing?.end ?? now;

    final pickedDates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: DateTime(initialStart.year, initialStart.month, initialStart.day),
        end: DateTime(initialEnd.year, initialEnd.month, initialEnd.day),
      ),
      helpText: ParentStrings.selectDateRange(lang),
      saveText: ParentStrings.apply(lang),
    );

    if (!context.mounted) return;
    if (pickedDates == null) return;

    final startTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialStart),
      helpText: ParentStrings.selectStartTime(lang),
    );
    if (!context.mounted) return;
    if (startTime == null) return;

    final endTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialEnd),
      helpText: ParentStrings.selectEndTime(lang),
    );
    if (!context.mounted) return;
    if (endTime == null) return;

    final start = DateTime(
      pickedDates.start.year,
      pickedDates.start.month,
      pickedDates.start.day,
      startTime.hour,
      startTime.minute,
    );
    final end = DateTime(
      pickedDates.end.year,
      pickedDates.end.month,
      pickedDates.end.day,
      endTime.hour,
      endTime.minute,
    );

    if (!end.isAfter(start)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ParentStrings.invalidRange(lang)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    ref.read(selectedDateTimeRangeProvider.notifier).set(
          DateTimeRange(start: start, end: end),
        );
  }

  Map<String, List<ActionItem>> _splitActionsForPeriod(
    List<ActionItem> actions,
    Duration period,
  ) {
    final now = DateTime.now();
    final start = now.subtract(period);
    final previousStart = start.subtract(period);

    return {
      'current': actions.where((action) {
        return !action.createdAt.isBefore(start) &&
            !action.createdAt.isAfter(now);
      }).toList(),
      'previous': actions.where((action) {
        return !action.createdAt.isBefore(previousStart) &&
            action.createdAt.isBefore(start);
      }).toList(),
    };
  }

  Map<String, List<ActionItem>> _splitActionsForRange(
    List<ActionItem> actions,
    DateTimeRange range,
  ) {
    final start = range.start;
    final end = range.end;
    final duration = range.duration;
    final previousStart = start.subtract(duration);

    return {
      'current': actions.where((action) {
        return !action.createdAt.isBefore(start) &&
            !action.createdAt.isAfter(end);
      }).toList(),
      'previous': actions.where((action) {
        return !action.createdAt.isBefore(previousStart) &&
            action.createdAt.isBefore(start);
      }).toList(),
    };
  }

  Widget _buildTitle(BuildContext context, String name, AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ParentStrings.clinicalOutlook(lang),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.6),
            fontWeight: FontWeight.w300,
          ),
        ),
        Text(
          name,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: GentleSanctuaryTheme.onSurface,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }

  Widget _buildEngagementStat(BuildContext context, AnalysisResult analysis) {
    final change = analysis.engagementChange;
    final isUp = change >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${analysis.totalActions}',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: GentleSanctuaryTheme.primary,
            fontWeight: FontWeight.w900,
            fontSize: 32,
          ),
        ),
        Row(
          children: [
            Icon(
              isUp ? Symbols.trending_up : Symbols.trending_down,
              size: 14,
              color: isUp
                  ? const Color(0xFF6FCF97)
                  : GentleSanctuaryTheme.error,
            ),
            const SizedBox(width: 4),
            Text(
              '${change.abs().toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isUp
                    ? const Color(0xFF6FCF97)
                    : GentleSanctuaryTheme.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrendTag(
    BuildContext context,
    AnalysisResult analysis,
    AppLanguage lang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: GentleSanctuaryTheme.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            analysis.trend.name.toUpperCase(),
            style: const TextStyle(
              color: GentleSanctuaryTheme.secondary,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ParentStrings.translateTrend(lang, analysis.trend),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: GentleSanctuaryTheme.onSurface,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildDistributionChart(
    BuildContext context,
    AnalysisResult analysis,
    AppLanguage lang,
  ) {
    final dist = analysis.categoryDistribution;
    return Row(
      children: dist.entries.map((e) {
        return Expanded(
          flex: (e.value * 100).toInt().clamp(1, 1000),
          child: Container(
            height: 64,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: _getColorForCat(e.key).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _getColorForCat(e.key).withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(e.value * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: _getColorForCat(e.key),
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  ParentStrings.translateCategory(lang, e.key).toUpperCase(),
                  style: TextStyle(
                    color: _getColorForCat(e.key).withValues(alpha: 0.6),
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getColorForCat(ActionCategory cat) {
    switch (cat) {
      case ActionCategory.need:
        return GentleSanctuaryTheme.primary;
      case ActionCategory.feeling:
        return GentleSanctuaryTheme.secondary;
      case ActionCategory.solution:
        return GentleSanctuaryTheme.tertiary;
      case ActionCategory.support:
        return const Color(0xFF6366F1); // Indigo
    }
  }

  Widget _buildSectionLabel(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.4),
        letterSpacing: 2,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildTimeSelector(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
  ) {
    final period = ref.watch(selectedPeriodProvider);
    final customRange = ref.watch(selectedDateTimeRangeProvider);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _PeriodChip(
            label: '24H',
            value: const Duration(days: 1),
            current: customRange == null ? period : const Duration(days: -1),
          ),
          const SizedBox(width: 12),
          _PeriodChip(
            label: '7D',
            value: const Duration(days: 7),
            current: customRange == null ? period : const Duration(days: -1),
          ),
          const SizedBox(width: 12),
          _PeriodChip(
            label: '30D',
            value: const Duration(days: 30),
            current: customRange == null ? period : const Duration(days: -1),
          ),
          const SizedBox(width: 12),
          _PeriodChip(
            label: ParentStrings.allTime(lang),
            value: const Duration(days: 36500),
            current: customRange == null ? period : const Duration(days: -1),
          ),
          const SizedBox(width: 12),
          Consumer(
            builder: (context, ref, _) {
              final isSelected = customRange != null;
              return GestureDetector(
                onTap: () async => _pickCustomRange(context, ref, lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? GentleSanctuaryTheme.secondary
                        : GentleSanctuaryTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow:
                        isSelected ? GentleSanctuaryTheme.ambientShadow : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Symbols.calendar_month,
                        size: 16,
                        color: isSelected
                            ? Colors.white
                            : GentleSanctuaryTheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ParentStrings.customRange(lang),
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : GentleSanctuaryTheme.onSurfaceVariant,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(selectedDateTimeRangeProvider.notifier)
                                .clear();
                            ref
                                .read(selectedPeriodProvider.notifier)
                                .set(const Duration(days: 36500));
                          },
                          child: const Icon(
                            Symbols.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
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
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: GentleSanctuaryTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeelingChart(
    BuildContext context,
    AnalysisResult analysis,
    AppLanguage lang,
  ) {
    final entries = analysis.feelingFrequency.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 240,
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 12),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY:
              (analysis.feelingFrequency.values.isEmpty
                      ? 0
                      : analysis.feelingFrequency.values.reduce(
                          (a, b) => a > b ? a : b,
                        ))
                  .toDouble() +
              1,
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < entries.length) {
                    final label = ParentStrings.translateTileLabel(
                      lang,
                      entries[value.toInt()].key,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        label.length > 3 ? label.substring(0, 3) : label,
                        style: TextStyle(
                          color: GentleSanctuaryTheme.onSurfaceVariant
                              .withValues(alpha: 0.3),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          barGroups: List.generate(entries.length, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: entries[index].value.toDouble(),
                  color: index % 2 == 0
                      ? GentleSanctuaryTheme.secondary
                      : GentleSanctuaryTheme.primary,
                  width: 20,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPredictiveForecast(
    BuildContext context,
    AnalysisResult analysis,
    AppLanguage lang,
  ) {
    final predictions = analysis.threeDayForecast.isNotEmpty
        ? analysis.threeDayForecast
        : analysis.learnedSchedule;

    if (predictions.isEmpty) {
      return _buildInsightCard(
        context,
        title: ParentStrings.status(lang),
        value: ParentStrings.awaitingData(lang),
        icon: Symbols.hourglass_bottom,
        color: GentleSanctuaryTheme.onSurfaceVariant,
      );
    }

    return Column(
      children: predictions.take(6).map((prediction) {
        final certainty = (prediction.certainty * 100).toInt();
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: GentleSanctuaryTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: GentleSanctuaryTheme.ambientShadow,
            border: Border.all(
              color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Symbols.calendar_today,
                  color: GentleSanctuaryTheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ParentStrings.translateTileLabel(
                        lang,
                        prediction.actionLabel,
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      ParentStrings.likelyAround(
                        lang,
                        '${prediction.predictedTime.hour}:${prediction.predictedTime.minute.toString().padLeft(2, '0')}',
                      ),
                      style: TextStyle(
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$certainty%',
                    style: const TextStyle(
                      color: GentleSanctuaryTheme.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    ParentStrings.patternCertainty(lang).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFrequencyBreakdown(
    BuildContext context,
    AnalysisResult analysis,
    List<ActionItem> actions,
    AppLanguage lang,
  ) {
    return Column(
      children: [
        _buildFrequencyList(
          context,
          title: ParentStrings.allCommunications(lang),
          data: analysis.actionFrequency,
          color: GentleSanctuaryTheme.tertiary,
          lang: lang,
          analysis: analysis,
          actions: actions,
        ),
        const SizedBox(height: 16),
        _buildFrequencyList(
          context,
          title: ParentStrings.frequentNeeds(lang),
          data: analysis.needFrequency,
          color: GentleSanctuaryTheme.primary,
          lang: lang,
          analysis: analysis,
          actions: actions,
        ),
        const SizedBox(height: 16),
        _buildFrequencyList(
          context,
          title: ParentStrings.feelingsBreakdown(lang),
          data: analysis.feelingFrequency,
          color: GentleSanctuaryTheme.secondary,
          lang: lang,
          analysis: analysis,
          actions: actions,
        ),
        const SizedBox(height: 16),
        _buildFrequencyList(
          context,
          title: ParentStrings.solutions(lang),
          data:
              analysis.categoryFrequencies[ActionCategory.solution] ?? const {},
          color: GentleSanctuaryTheme.success,
          lang: lang,
          analysis: analysis,
          actions: actions,
        ),
        const SizedBox(height: 16),
        _buildFrequencyList(
          context,
          title: ParentStrings.remoteSupport(lang),
          data:
              analysis.categoryFrequencies[ActionCategory.support] ?? const {},
          color: const Color(0xFF6366F1),
          lang: lang,
          analysis: analysis,
          actions: actions,
        ),
      ],
    );
  }

  Widget _buildCacheNotice(
    BuildContext context,
    AnalyticsSnapshotState snapshot,
    AppLanguage lang,
  ) {
    final cachedAt = snapshot.cachedAt;
    final detail = cachedAt == null
        ? ParentStrings.cachedAnalytics(lang)
        : '${ParentStrings.cachedAnalytics(lang)} ${DateFormat('MMM d, HH:mm').format(cachedAt.toLocal())}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.tertiary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: GentleSanctuaryTheme.tertiary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Symbols.offline_bolt,
            color: GentleSanctuaryTheme.tertiary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              detail,
              style: const TextStyle(
                color: GentleSanctuaryTheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationExplainer(BuildContext context, AppLanguage lang) {
    return _buildInsightCard(
      context,
      title: ParentStrings.howCalculationsWork(lang),
      value: ParentStrings.analyticsExplanation(lang),
      icon: Symbols.info,
      color: GentleSanctuaryTheme.tertiary,
    );
  }

  Widget _buildFrequencyList(
    BuildContext context, {
    required String title,
    required Map<String, int> data,
    required Color color,
    required AppLanguage lang,
    required AnalysisResult analysis,
    required List<ActionItem> actions,
  }) {
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) return const SizedBox.shrink();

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
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: color,
            ),
          ),
          const SizedBox(height: 16),
          ...entries.take(5).map((e) {
            final max = entries.first.value;
            final percent = e.value / max;
            final lastShared = analysis.lastOccurrences[e.key];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ParentStrings.translateTileLabel(lang, e.key),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${e.value} ${ParentStrings.times(lang)}',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  if (lastShared != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 6),
                      child: Text(
                        '${ParentStrings.lastShared(lang)} ${DateFormat('HH:mm').format(lastShared)}',
                        style: TextStyle(
                          color: GentleSanctuaryTheme.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  const SizedBox(height: 2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      backgroundColor: color.withValues(alpha: 0.1),
                      color: color,
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            );
          }),
          if (entries.length > 5) ...[
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () => _showFullFrequencySheet(
                  context,
                  title,
                  entries,
                  color,
                  lang,
                  analysis,
                  actions,
                ),
                icon: const Icon(Symbols.expand_more, size: 18),
                label: Text(ParentStrings.viewAll(lang)),
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showFullFrequencySheet(
    BuildContext context,
    String title,
    List<MapEntry<String, int>> entries,
    Color color,
    AppLanguage lang,
    AnalysisResult analysis,
    List<ActionItem> actions,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GentleSanctuaryTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: GentleSanctuaryTheme.onSurfaceVariant.withValues(
                    alpha: 0.2,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Symbols.list, color: color, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final e = entries[index];
                    final max = entries.first.value;
                    final percent = e.value / max;
                    final itemActions =
                        actions.where((a) => a.labelKey == e.key).toList()
                          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                ParentStrings.translateTileLabel(lang, e.key),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${e.value} ${ParentStrings.times(lang)}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: percent,
                              backgroundColor: color.withValues(alpha: 0.1),
                              color: color,
                              minHeight: 12,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...itemActions.map(
                            (action) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    DateFormat(
                                      'HH:mm',
                                    ).format(action.createdAt.toLocal()),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      color: GentleSanctuaryTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    DateFormat(
                                      'd MMMM',
                                    ).format(action.createdAt.toLocal()),
                                    style: TextStyle(
                                      color:
                                          GentleSanctuaryTheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color:
                                            GentleSanctuaryTheme.outlineVariant,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      action.intensity.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: GentleSanctuaryTheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showExportSheet(
    BuildContext context,
    WidgetRef ref,
    String childName,
    List<ActionItem> actions,
    AnalysisResult analysis,
    AppLanguage lang,
  ) async {
    final range = ref.read(selectedDateTimeRangeProvider);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: BoxDecoration(
              color: GentleSanctuaryTheme.surfaceContainerLowest,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: GentleSanctuaryTheme.ambientShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: GentleSanctuaryTheme.outlineVariant
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Symbols.ios_share,
                      size: 20,
                      color: GentleSanctuaryTheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ParentStrings.exportOptionsTitle(lang),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Symbols.share,
                    color: GentleSanctuaryTheme.primary,
                  ),
                  title: Text(ParentStrings.sharePdf(lang)),
                  subtitle: Text(ParentStrings.sharePdfDescription(lang)),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await PdfGenerator.shareAnalyticsReport(
                      childName: childName,
                      actions: actions,
                      analysis: analysis,
                      lang: lang,
                      range: range,
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Symbols.download,
                    color: GentleSanctuaryTheme.secondary,
                  ),
                  title: Text(ParentStrings.savePdf(lang)),
                  subtitle: Text(ParentStrings.savePdfDescription(lang)),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final path = await PdfGenerator.saveAnalyticsReportPdf(
                      childName: childName,
                      actions: actions,
                      analysis: analysis,
                      lang: lang,
                      range: range,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          path == null
                              ? ParentStrings.pdfSaveFailed(lang)
                              : ParentStrings.pdfSaved(lang),
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showClearHistoryDialog(
    BuildContext context,
    WidgetRef ref,
    String childId,
    AppLanguage lang,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GentleSanctuaryTheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        title: Text(
          ParentStrings.clearHistoryTitle(lang),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(ParentStrings.clearHistoryContent(lang)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(ParentStrings.cancel(lang)),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(databaseRepositoryProvider)
                  .actions
                  .clearHistory(childId);
              await ref
                  .read(analyticsCacheServiceProvider)
                  .clearActions(childId);
              ref.invalidate(fullAnalyticsProvider(childId));
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(
              ParentStrings.clear(lang),
              style: const TextStyle(color: GentleSanctuaryTheme.error),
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
            Symbols.analytics,
            size: 64,
            color: GentleSanctuaryTheme.secondary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            ParentStrings.noData(lang),
            style: TextStyle(
              color: GentleSanctuaryTheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsShimmer extends StatefulWidget {
  const _ReportsShimmer();

  @override
  State<_ReportsShimmer> createState() => _ReportsShimmerState();
}

class _ReportsShimmerState extends State<_ReportsShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final gradient = LinearGradient(
          colors: [Colors.grey[300]!, Colors.grey[100]!, Colors.grey[300]!],
          stops: const [0.1, 0.5, 0.9],
          transform: _SlidingGradientTransform(offset: _controller.value),
        );

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 150, height: 24, gradient: gradient),
                const SizedBox(height: 8),
                _shimmerBox(width: 200, height: 48, gradient: gradient),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: _shimmerBox(height: 120, gradient: gradient),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _shimmerBox(height: 120, gradient: gradient),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _shimmerBox(height: 200, gradient: gradient),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerBox({
    double? width,
    required double height,
    required Gradient gradient,
  }) {
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(bounds),
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double offset;
  const _SlidingGradientTransform({required this.offset});

  @override
  Matrix4? transform(Rect bounds, {ui.TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (offset * 2 - 1), 0, 0);
  }
}

class _BentoCard extends StatelessWidget {
  final String title;
  final Widget content;
  final Color color;

  const _BentoCard({
    required this.title,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color.withValues(alpha: 0.5),
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HeaderAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final Duration value;
  final Duration current;

  const _PeriodChip({
    required this.label,
    required this.value,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == current;
    return Consumer(
      builder: (context, ref, _) {
        return GestureDetector(
          onTap: () {
            ref.read(selectedDateTimeRangeProvider.notifier).clear();
            ref.read(selectedPeriodProvider.notifier).set(value);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? GentleSanctuaryTheme.secondary
                  : GentleSanctuaryTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: isSelected ? GentleSanctuaryTheme.ambientShadow : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : GentleSanctuaryTheme.onSurfaceVariant,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ExportButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ExportButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.onSurface,
          borderRadius: BorderRadius.circular(32),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Symbols.ios_share, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
