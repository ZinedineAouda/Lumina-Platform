import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import '../../shared/widgets/action_grid.dart';
import '../../shared/widgets/animated_background.dart';

import 'tiles_provider.dart';
import '../../core/providers/language_provider.dart';

import '../../core/localization/child_strings.dart';

/// Solutions Screen — The implicit next step after choosing a feeling.
class SolutionsScreen extends ConsumerStatefulWidget {
  final String feelingId;
  final String feelingLabel;

  const SolutionsScreen({
    super.key,
    required this.feelingId,
    required this.feelingLabel,
  });

  @override
  ConsumerState<SolutionsScreen> createState() => _SolutionsScreenState();
}

class _SolutionsScreenState extends ConsumerState<SolutionsScreen> {
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    _resetTimer();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _inactivityTimer?.cancel();
    // If no interaction for 15 seconds, go back to root
    _inactivityTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) {
        final location = GoRouterState.of(context).uri.toString();
        if (location.contains(widget.feelingId)) {
          context.go('/root');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);

    final String solutionsHeader = ChildStrings.canDo(currentLanguage, widget.feelingLabel);

    return Scaffold(
      body: AnimatedBackground(
        colors: const [
          GentleSanctuaryTheme.primaryContainer,
          GentleSanctuaryTheme.secondaryContainer,
          GentleSanctuaryTheme.tertiaryContainer,
          Color(0xFFFDF8F3), // surface base
        ],
        child: SafeArea(
          child: Column(
            children: [
              // ── Editorial Header ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Row(
                  children: [

                    GestureDetector(
                      onTap: () => context.go('/root'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: GentleSanctuaryTheme.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Symbols.home,
                          color: GentleSanctuaryTheme.primary,
                          size: 28,
                          weight: 700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          solutionsHeader,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: GentleSanctuaryTheme.onSurface,
                                fontWeight: FontWeight.w900,
                                letterSpacing: currentLanguage.languageCode == 'ar' ? 0 : -1.0,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Communication Grid for Solutions
              Expanded(
                child: ref.watch(subTilesProvider(widget.feelingId)).when(
                      data: (tiles) => ActionGrid(
                        tiles: tiles,
                        onInteraction: _resetTimer,
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('Error loading solutions: $e')),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
