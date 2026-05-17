import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/router/parent_router.dart';
import '../../core/providers/language_provider.dart';


class RealtimeActionObserver extends ConsumerStatefulWidget {
  final Widget child;

  const RealtimeActionObserver({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<RealtimeActionObserver> createState() => _RealtimeActionObserverState();
}

class _RealtimeActionObserverState extends ConsumerState<RealtimeActionObserver> {
  final Map<String, StreamSubscription> _childSubscriptions = {};
  StreamSubscription? _childrenSubscription;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupListener();
    });
  }

  @override
  void dispose() {
    _childrenSubscription?.cancel();
    for (var sub in _childSubscriptions.values) {
      sub.cancel();
    }
    _childSubscriptions.clear();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _setupListener() {
    final user = ref.read(userProvider);
    if (user == null) {
      print('RealtimeActionObserver: No user, skipping listener setup');
      return;
    }

    final repo = ref.read(databaseRepositoryProvider);
    print('RealtimeActionObserver: Setting up children listener for parent: ${user.id}');

    _childrenSubscription?.cancel();
    _childrenSubscription = repo.children.watchChildrenByParentId(user.id).listen((children) {
      print('RealtimeActionObserver: Children updated: ${children.length} children found');
      
      final currentChildIds = children.map((c) => c.id).whereType<String>().toSet();
      
      // Remove old subscriptions
      final removedIds = _childSubscriptions.keys.where((id) => !currentChildIds.contains(id)).toList();
      for (final id in removedIds) {
        print('RealtimeActionObserver: Canceling subscription for child $id');
        _childSubscriptions[id]?.cancel();
        _childSubscriptions.remove(id);
      }

      // Add new subscriptions
      for (final child in children) {
        if (child.id != null && !_childSubscriptions.containsKey(child.id)) {
          print('RealtimeActionObserver: Starting subscription for child ${child.name} (${child.id})');
          final sub = repo.actions.watchChildActions(child.id!).listen(
            (action) {
              print('RealtimeActionObserver: RECEIVED ACTION: ${action.labelKey} from ${child.name}');
              _showActionOverlay(action, child.name);
            },
            onError: (error) {
              print('RealtimeActionObserver: Error in action stream for ${child.name}: $error');
            },
          );
          _childSubscriptions[child.id!] = sub;
        }
      }
    }, onError: (error) {
      print('RealtimeActionObserver: Error in children stream: $error');
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<User?>(userProvider, (previous, next) {
      if (next?.id != previous?.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _setupListener();
        });
      }
    });

    return widget.child;
  }

  void _showActionOverlay(ActionItem action, String childName) {
    if (!mounted) return;

    // Play a gentle sound based on category
    final soundFile = action.category == ActionCategory.need 
        ? 'sounds/urgent_notification.mp3' 
        : 'sounds/notification.mp3';
        
    _audioPlayer.play(AssetSource(soundFile)).catchError((_) {});
    
    // Get the overlay from the navigator key instead of context
    // This is necessary because the observer is above the navigator in the builder
    final navigatorKey = ref.read(parentRouterProvider).configuration.navigatorKey;
    final overlay = navigatorKey.currentState?.overlay;
    
    if (overlay == null) {
      debugPrint('[Realtime] ERROR: No overlay found via navigator key');
      return;
    }
    
    late OverlayEntry entry;

    Color accentColor;
    try {
      final hex = action.colorHex.replaceFirst('#', '');
      // If it's RRGGBB, add FF for alpha
      final colorInt = int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
      accentColor = Color(colorInt);
    } catch (e) {
      debugPrint('[Realtime] Error parsing color: ${action.colorHex}');
      accentColor = const Color(0xFF10B981); // Default green
    }

    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 20,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.up,
            onDismissed: (_) => entry.remove(),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, (1 - value) * -50),
                  child: Opacity(
                    opacity: value,
                    child: child,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.9),
                      accentColor.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          action.category == ActionCategory.feeling 
                              ? Symbols.sentiment_satisfied 
                              : Symbols.favorite,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              childName.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _getLocalizedLabel(action),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => entry.remove(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Symbols.close, color: Colors.white, size: 20),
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
    );

    overlay.insert(entry);
    
    // Auto-remove after 6 seconds
    Future.delayed(const Duration(seconds: 6), () {
      if (entry.mounted) entry.remove();
    });
  }

  String _getLocalizedLabel(ActionItem action) {
    final languageCode = ref.read(languageProvider).languageCode;
    
    if (languageCode == 'ar' && action.labelAr != null && action.labelAr!.isNotEmpty) {
      return action.labelAr!;
    }
    
    // Fallback to labelKey (strip 'action.need.' etc if present for better display)
    final key = action.labelKey;
    if (key.contains('.')) {
      final parts = key.split('.');
      return parts.last.toUpperCase();
    }
    return key;
  }
}
