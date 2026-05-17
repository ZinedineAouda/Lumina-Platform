import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/router/child_router.dart';
import '../../shared/widgets/animated_background.dart';
import 'widgets/remote_support_overlay.dart';
import '../../core/providers/pairing_provider.dart';
import '../../core/providers/sensory_settings_provider.dart';
import '../../core/providers/language_provider.dart';

import '../../core/localization/child_strings.dart';
import '../../shared/widgets/admin_access_gate.dart';

/// Root State Screen — Animated Colorful Home
///
/// Features animated floating bubbles background and two large category tiles.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showSensorySettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(sensorySettingsProvider);
          final notifier = ref.read(sensorySettingsProvider.notifier);
          final currentLang = ref.watch(languageProvider);
          final langNotifier = ref.read(languageProvider.notifier);

          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ChildStrings.sensorySettings(currentLang),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                // Language Selection
                Text(
                  ChildStrings.language(currentLang),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: GentleSanctuaryTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                    Row(
                      children: [
                        _LangChip(
                          label: 'English',
                          selected: currentLang == AppLanguage.english,
                          onTap: () =>
                              langNotifier.setLanguage(AppLanguage.english),
                        ),
                        const SizedBox(width: 8),
                        _LangChip(
                          label: 'العربية',
                          selected: currentLang == AppLanguage.arabic,
                          onTap: () => langNotifier.setLanguage(AppLanguage.arabic),
                        ),
                        const SizedBox(width: 8),
                        _LangChip(
                          label: 'الدارجة',
                          selected: currentLang == AppLanguage.algerian,
                          onTap: () =>
                              langNotifier.setLanguage(AppLanguage.algerian),
                        ),
                      ],
                    ),
                const SizedBox(height: 24),
                SwitchListTile(
                  title: Text(ChildStrings.highContrast(currentLang)),
                  subtitle: Text(ChildStrings.highContrastDesc(currentLang)),
                  value: settings.isHighContrast,
                  onChanged: (_) => notifier.toggleHighContrast(),
                  activeColor: GentleSanctuaryTheme.primary,
                ),
                SwitchListTile(
                  title: Text(ChildStrings.reducedMotion(currentLang)),
                  subtitle: Text(ChildStrings.reducedMotionDesc(currentLang)),
                  value: settings.isReducedMotion,
                  onChanged: (_) => notifier.toggleReducedMotion(),
                  activeColor: GentleSanctuaryTheme.primary,
                ),
                const SizedBox(height: 24),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(ChildStrings.done(currentLang)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pairingState = ref.watch(pairingStateProvider);
    final sensorySettings = ref.watch(sensorySettingsProvider);
    final currentLanguage = ref.watch(languageProvider);

    if (pairingState.childId == null) {
      return Scaffold(
        body: Center(child: Text(ChildStrings.loading(currentLanguage))),
      );
    }

    // Localized Labels
    final String title = ChildStrings.appTitle(currentLanguage);
    final String needsLabel = ChildStrings.needs(currentLanguage);
    final String feelingsLabel = ChildStrings.feelings(currentLanguage);

    return RemoteSupportOverlay(
      childId: pairingState.childId!,
      child: Scaffold(
        body: AnimatedBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Editorial Header ──────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AdminAccessGate(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.headlineLarge
                                  ?.copyWith(
                                    color: GentleSanctuaryTheme.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing:
                                        currentLanguage.languageCode == 'ar'
                                        ? 0
                                        : -1.5,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showSensorySettings(context, ref),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: GentleSanctuaryTheme.primary.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Symbols.settings_accessibility,
                            color: GentleSanctuaryTheme.primary,
                          ),
                        ),
                        tooltip: ChildStrings.settings(currentLanguage),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // ── Main Buttons ──────────────────────────────
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _GentleTile(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              context.go(ChildRoutes.needs);
                            },
                            backgroundColor:
                                GentleSanctuaryTheme.primaryContainer,
                            foregroundColor:
                                GentleSanctuaryTheme.onPrimaryContainer,
                            icon: Symbols.restaurant,
                            label: needsLabel,
                            reducedMotion: sensorySettings.isReducedMotion,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: _GentleTile(
                            onTap: () {
                              HapticFeedback.heavyImpact();
                              context.go(ChildRoutes.feelings);
                            },
                            backgroundColor:
                                GentleSanctuaryTheme.secondaryContainer,
                            foregroundColor:
                                GentleSanctuaryTheme.onSecondaryContainer,
                            icon: Symbols.mood,
                            label: feelingsLabel,
                            reducedMotion: sensorySettings.isReducedMotion,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? GentleSanctuaryTheme.primary
              : GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? GentleSanctuaryTheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : GentleSanctuaryTheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _GentleTile extends ConsumerStatefulWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool reducedMotion;

  const _GentleTile({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
    required this.label,
    required this.onTap,
    this.reducedMotion = false,
  });

  @override
  ConsumerState<_GentleTile> createState() => _GentleTileState();
}

class _GentleTileState extends ConsumerState<_GentleTile> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = widget.reducedMotion ? 1.0 : (_isPressed ? 0.96 : 1.0);
    final duration = widget.reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 400);

    final sensorySettings = ref.watch(sensorySettingsProvider);
    final isHighContrast = sensorySettings.isHighContrast;
    final tileBackgroundColor = isHighContrast
        ? Colors.white
        : widget.backgroundColor;
    final tileForegroundColor = isHighContrast
        ? Colors.black
        : widget.foregroundColor;

    return Semantics(
      label: 'Open ${widget.label} category',
      button: true,
      onTap: widget.onTap,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanDown: (_) => setState(() => _isPressed = true),
        onPanCancel: () => setState(() => _isPressed = false),
        onPanEnd: (_) => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: scale,
          duration: duration,
          curve: SanctuaryCurves.spring,
          child: AnimatedContainer(
            duration: widget.reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            decoration: BoxDecoration(
              color: tileBackgroundColor,
              borderRadius: BorderRadius.circular(
                GentleSanctuaryTheme.cardBorderRadius,
              ),
              boxShadow: isHighContrast
                  ? null
                  : GentleSanctuaryTheme.ambientShadow,
              border: isHighContrast
                  ? Border.all(color: Colors.black, width: 4)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: isHighContrast
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                    border: isHighContrast
                        ? Border.all(color: Colors.black, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      widget.icon,
                      color: tileForegroundColor,
                      size: 48,
                      semanticLabel: '${widget.label} icon',
                    ),
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.label,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: tileForegroundColor,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                          ),
                    ),
                  ),
                ),
                Icon(
                  Symbols.chevron_right,
                  color: tileForegroundColor.withValues(alpha: 0.3),
                  size: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
