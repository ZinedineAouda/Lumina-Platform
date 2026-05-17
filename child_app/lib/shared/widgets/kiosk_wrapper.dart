import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/providers/language_provider.dart';
import '../../core/localization/child_strings.dart';

/// KioskWrapper — Section 2.2.3 Kiosk Lockdown Engine
///
/// Implements the full hardware + software guard:
/// 1. WakelockPlus: screen never sleeps
/// 2. System back button → Completely Locked (No exit challenge)
/// 3. Persistent Home Anchor — locked top-left, never moves
/// 4. Volume lock scaffold (native channel, Android/iOS implementation required)
///
/// Wrap all child-facing screens with this widget OR apply via MaterialApp.builder.
class KioskWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const KioskWrapper({super.key, required this.child});

  @override
  ConsumerState<KioskWrapper> createState() => _KioskWrapperState();
}

class _KioskWrapperState extends ConsumerState<KioskWrapper> with WidgetsBindingObserver {
  /// Volume lock — native platform channel.
  /// Android: requires AudioManager; iOS: requires AVAudioSession.
  static const _volumeChannel = MethodChannel('com.autismassist.child_app/kiosk');

  /// Parent-defined safe volume ceiling (65% per Section 2.2.3).
  static const int _safeVolumeCeiling = 65;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initKioskMode();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _initKioskMode() async {
    // 1. Prevent screen sleep
    await WakelockPlus.enable();

    // 2. Lock to full immersive kiosk mode
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // 3. Attempt volume lock via platform channel (graceful fallback)
    try {
      await _volumeChannel.invokeMethod('lockVolume', {
        'maxVolumePercent': _safeVolumeCeiling,
      });
    } catch (_) {
      // Native channel not yet implemented — continues gracefully.
      // TODO: Implement in android/app/src/.../MainActivity.kt
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-apply immersive mode if app resumes (e.g., after notification shade)
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Back button is completely ignored.
        // User must use Admin Menu to exit if needed.
      },
      child: Stack(
        children: [
          widget.child,
          // ── Persistent Home Anchor (Section 2.1.1) ──────────────────────
          // Always top-left. Never moves. Never changes size.
          // Only hidden when already on the root screen.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 16, left: 16),
              child: _PersistentHomeAnchor(),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Persistent Home Anchor ────────────────────────────────────────────────────

class _PersistentHomeAnchor extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PersistentHomeAnchor> createState() => _PersistentHomeAnchorState();
}

class _PersistentHomeAnchorState extends ConsumerState<_PersistentHomeAnchor>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    // Subtle idle pulse to attract attention ("I'm always here")
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hide home anchor when already at the root binary state
    final location = GoRouterState.of(context).uri.toString();
    if (location == '/root' || location == '/' || location == '/pairing' || location == '/admin') {
      return const SizedBox.shrink();
    }

    return Semantics(
      label: ChildStrings.goHome(ref.watch(languageProvider)),
      button: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          context.go('/root');
        },
        child: ScaleTransition(
          scale: _pulseScale,
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: GentleSanctuaryTheme.ambientShadow,
            ),
            child: const Center(
              child: Icon(
                Symbols.home,
                size: 32,
                color: GentleSanctuaryTheme.primary,
                fill: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
