import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_core/shared_core.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Kid-proof confirmation popup shown after a tile is tapped.
/// Auto-dismisses after [duration] and calls [onDismiss].
/// No manual dismiss — designed for kiosk/child mode.
class ActionConfirmationPopup {
  static Future<void> show(
    BuildContext context, {
    required CommunicationTile tile,
    required String languageCode,
    Duration duration = const Duration(milliseconds: 2500),
    VoidCallback? onDismiss,
    bool isReducedMotion = false,
  }) async {
    HapticFeedback.mediumImpact();
    
    final localizedLabel = tile.getLocalizedLabel(languageCode);

    await showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      transitionDuration: isReducedMotion ? Duration.zero : const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        // The duration is controlled by the caller awaiting this showGeneralDialog.
        // We use a local Future inside the builder to ensure it only fires once.
        return _PopupAutoDismiss(
          duration: duration,
          child: Semantics(
          label: (languageCode == 'ar' || languageCode == 'dz') ? 'تم اختيار $localizedLabel' : 'Success! You chose $localizedLabel',
          focused: true,
          container: true,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: ScaleTransition(
                scale: isReducedMotion 
                  ? const AlwaysStoppedAnimation(1.0)
                  : CurvedAnimation(
                      parent: animation,
                      curve: const Cubic(0.175, 0.885, 0.32, 1.275), // spring
                    ),
                child: FadeTransition(
                  opacity: animation,
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: tile.backgroundColor,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: tile.foregroundColor.withValues(alpha: 0.3),
                          blurRadius: 40,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon or Image
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: tile.foregroundColor.withValues(alpha: 0.2),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Center(
                            child: tile.imageUrl != null && tile.imageUrl!.isNotEmpty
                                ? ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: tile.imageUrl!,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => Icon(
                                        tile.icon,
                                        size: 64,
                                        color: tile.foregroundColor,
                                      ),
                                      errorWidget: (_, __, ___) => Icon(
                                        tile.icon,
                                        size: 64,
                                        color: tile.foregroundColor,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    tile.icon,
                                    size: 64,
                                    color: tile.foregroundColor,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Label
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            localizedLabel,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: tile.foregroundColor,
                              letterSpacing: (languageCode == 'ar' || languageCode == 'dz') ? 0 : -0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Animated checkmark
                        _AnimatedCheckmark(
                          color: tile.foregroundColor,
                          reducedMotion: isReducedMotion,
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
    },
  );

    onDismiss?.call();
  }
}

/// Helper widget to handle auto-dismiss timer lifecycle
class _PopupAutoDismiss extends StatefulWidget {
  final Duration duration;
  final Widget child;
  const _PopupAutoDismiss({required this.duration, required this.child});

  @override
  State<_PopupAutoDismiss> createState() => _PopupAutoDismissState();
}

class _PopupAutoDismissState extends State<_PopupAutoDismiss> {
  @override
  void initState() {
    super.initState();
    Future.delayed(widget.duration, () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _AnimatedCheckmark extends StatefulWidget {
  final Color color;
  final bool reducedMotion;
  const _AnimatedCheckmark({required this.color, this.reducedMotion = false});

  @override
  State<_AnimatedCheckmark> createState() => _AnimatedCheckmarkState();
}

class _AnimatedCheckmarkState extends State<_AnimatedCheckmark>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reducedMotion ? Duration.zero : const Duration(milliseconds: 800),
    );
    // Delay the checkmark animation slightly
    Future.delayed(widget.reducedMotion ? Duration.zero : const Duration(milliseconds: 300), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.15 * _controller.value),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 32 * _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}
