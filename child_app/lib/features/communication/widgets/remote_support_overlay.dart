import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';
import 'dart:async';
import '../../../core/providers/pairing_provider.dart';
import '../../../core/providers/sensory_settings_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/localization/child_strings.dart';


class RemoteSupportOverlay extends ConsumerStatefulWidget {
  final String childId;
  final Widget child;

  const RemoteSupportOverlay({
    super.key,
    required this.childId,
    required this.child,
  });

  @override
  ConsumerState<RemoteSupportOverlay> createState() => _RemoteSupportOverlayState();
}

class _RemoteSupportOverlayState extends ConsumerState<RemoteSupportOverlay> {
  AppMessage? _currentMessage;
  Timer? _dismissTimer;
  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    _listenToMessages();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _listenToMessages() {
    final pairing = ref.read(pairingStateProvider);
    if (!pairing.isPaired || pairing.childId == null) return;

    _subscription = ref.read(messageRepositoryProvider).watchMessages(pairing.childId!).listen((messages) {

      if (messages.isEmpty) return;

      final latest = messages.first;
      // Only show if it's new (not yet seen locally)
      if (latest.id != _currentMessage?.id) {
        if (mounted) {
          setState(() {
            _currentMessage = latest;
          });
          _startDismissTimer();
        }
      }
    });
  }

  void _startDismissTimer() {
    _dismissTimer?.cancel();
    _dismissTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) {
        setState(() {
          _currentMessage = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensorySettings = ref.watch(sensorySettingsProvider);
    final isHighContrast = sensorySettings.isHighContrast;
    final isReducedMotion = sensorySettings.isReducedMotion;
    final currentLanguage = ref.watch(languageProvider);

    return Stack(
      children: [
        widget.child,
        if (_currentMessage != null)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => _currentMessage = null),
              child: Container(
                color: Colors.black.withValues(alpha: isHighContrast ? 0.9 : 0.6),
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    duration: isReducedMotion ? Duration.zero : const Duration(milliseconds: 800),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(48),
                        boxShadow: isHighContrast ? null : [
                          BoxShadow(
                            color: GentleSanctuaryTheme.primary.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                        border: isHighContrast ? Border.all(color: Colors.black, width: 6) : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: isHighContrast ? Colors.white : GentleSanctuaryTheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                              border: isHighContrast ? Border.all(color: Colors.black, width: 3) : null,
                            ),
                            child: Icon(
                              _getIconForType(_currentMessage!.type),
                              size: 80,
                              color: isHighContrast ? Colors.black : GentleSanctuaryTheme.primary,
                            ),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            _currentMessage!.content,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                              letterSpacing: -1,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            ChildStrings.messageFromParent(currentLanguage),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: isHighContrast ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  IconData _getIconForType(MessageType type) {
    switch (type) {
      case MessageType.text:
        return Icons.chat_bubble_rounded;
      case MessageType.action:
        return Icons.touch_app_rounded;
      case MessageType.reminder:
        return Icons.notification_important_rounded;
      case MessageType.info:
        return Icons.info_outline_rounded;
      case MessageType.wait:
        return Icons.hourglass_top_rounded;
      case MessageType.reward:
        return Icons.star_rounded;
    }

  }
}
