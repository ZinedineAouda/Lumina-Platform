import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/language_provider.dart';
import 'dashboard_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(activityFeedProvider);

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Editorial Header ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: GentleSanctuaryTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: GentleSanctuaryTheme.ambientShadow,
                        ),
                        child: const Icon(
                          Symbols.arrow_back_ios_new,
                          color: GentleSanctuaryTheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      ParentStrings.timelineTitle(ref.watch(languageProvider)),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: activityAsync.when(
                  data: (actions) {
                    if (actions.isEmpty) {
                      return _buildEmptyState(context, ref);
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                      itemCount: actions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 20),
                      itemBuilder: (context, index) {
                        final action = actions[index];
                        return _HistoryCard(action: action);
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: GentleSanctuaryTheme.primary),
                  ),
                  error: (e, _) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('${ParentStrings.errorOccurred(ref.watch(languageProvider))}: $e'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: GentleSanctuaryTheme.surfaceContainerLowest,
              shape: BoxShape.circle,
              boxShadow: GentleSanctuaryTheme.ambientShadow,
            ),
            child: const Icon(Symbols.history, size: 64, color: GentleSanctuaryTheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Text(
            ParentStrings.noHistoryYet(lang),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            ParentStrings.interactionsAppearHere(lang),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: GentleSanctuaryTheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends ConsumerWidget {
  final ActionItem action;
  const _HistoryCard({required this.action});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final category = action.category;
    
    Color categoryColor;
    IconData icon;
    String categoryName;

    switch (category) {
      case ActionCategory.need:
        categoryColor = GentleSanctuaryTheme.primary;
        icon = action.iconName.isNotEmpty 
            ? CommunicationTile.iconFromName(action.iconName) 
            : Symbols.restaurant;
        categoryName = ParentStrings.catNeedLabel(lang);
        break;
      case ActionCategory.feeling:
        categoryColor = GentleSanctuaryTheme.secondary;
        icon = action.iconName.isNotEmpty 
            ? CommunicationTile.iconFromName(action.iconName) 
            : Symbols.favorite;
        categoryName = ParentStrings.catFeelingLabel(lang);
        break;
      case ActionCategory.solution:
        categoryColor = GentleSanctuaryTheme.tertiary;
        icon = action.iconName.isNotEmpty 
            ? CommunicationTile.iconFromName(action.iconName) 
            : Symbols.check_circle;
        categoryName = ParentStrings.catSolutionLabel(lang);
        break;
      case ActionCategory.support:
        categoryColor = Colors.purple;
        icon = Symbols.support_agent;
        categoryName = ParentStrings.catSupportLabel(lang);
        break;
    }


    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: categoryColor, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      categoryName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: categoryColor,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${action.createdAt.hour}:${action.createdAt.minute.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  action.labelKey,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: GentleSanctuaryTheme.onSurface,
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

