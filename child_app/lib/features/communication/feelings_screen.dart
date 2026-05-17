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

/// Feelings Screen — Animated colorful background with 2-column grid
class FeelingsScreen extends ConsumerStatefulWidget {
  const FeelingsScreen({super.key});

  @override
  ConsumerState<FeelingsScreen> createState() => _FeelingsScreenState();
}

class _FeelingsScreenState extends ConsumerState<FeelingsScreen> {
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
    _inactivityTimer = Timer(const Duration(seconds: 30), () {
      if (mounted && context.canPop()) {
        context.pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);

    return Scaffold(
      body: AnimatedBackground(
        colors: const [
          GentleSanctuaryTheme.secondaryContainer,
          GentleSanctuaryTheme.primaryContainer,
          Color(0xFFEAF6FF), // soft sky tint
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
                          ChildStrings.pickAFilling(currentLanguage),
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: GentleSanctuaryTheme.onSurface,
                                fontWeight: FontWeight.w900,
                                letterSpacing: currentLanguage.languageCode == 'ar' ? 0 : -1.5,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Communication Grid (6 feelings)
              Expanded(
                child: ref.watch(tilesProvider(TileCategory.feeling)).when(
                      data: (tiles) => ActionGrid(
                        tiles: tiles,
                        onInteraction: _resetTimer,
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('Error loading feelings: $e')),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
