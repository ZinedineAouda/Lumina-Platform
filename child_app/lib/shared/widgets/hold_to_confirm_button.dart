import 'dart:math' show pi;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:shared_core/shared_core.dart';

/// HoldToConfirmButton — Section 2.2.2 Intent Verification (FR-03)
///
/// All high-impact actions require a deliberate 800ms Press-and-Hold.
/// This filters out stimming / accidental rapid touches.
///
/// Physics (exact blueprint spec):
/// - Squish to 0.92 scale over 75ms using Cubic(0.25, 1.0, 0.5, 1.0)
/// - Rebound via SpringSimulation(mass:1, stiffness:200, damping:15)
/// - Radial circular progress ring appears around finger during hold
class HoldToConfirmButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onConfirmed;
  final Color progressColor;
  final Duration holdDuration;

  const HoldToConfirmButton({
    super.key,
    required this.child,
    required this.onConfirmed,
    this.progressColor = GentleSanctuaryTheme.primary,
    this.holdDuration = const Duration(milliseconds: 800),
  });

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with TickerProviderStateMixin {
  /// Drives the 0.92 squish scale.
  late AnimationController _squishController;
  late Animation<double> _scaleAnimation;

  /// Drives the circular progress ring (0.0 → 1.0 over holdDuration).
  late AnimationController _progressController;

  Timer? _holdTimer;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _squishController = AnimationController(vsync: this, value: 0.0);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      _squishController,
    );
    _progressController = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    );
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _squishController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  // ── Press Down ─────────────────────────────────────────────────────────────

  Future<void> _onPressDown() async {
    _isHolding = true;
    HapticFeedback.lightImpact();

    // Phase 1: Squish — 75ms with Ease-Out-Quart cubic curve (exact blueprint)
    await _squishController.animateTo(
      1.0,
      duration: const Duration(milliseconds: 75),
      curve: const Cubic(0.25, 1.0, 0.5, 1.0),
    );

    if (!_isHolding || !mounted) return;

    // Start progress ring
    _progressController.forward();

    // Schedule confirmed callback after 800ms
    _holdTimer = Timer(widget.holdDuration, () {
      if (_isHolding && mounted) _onHoldComplete();
    });
  }

  // ── Press Release (early, cancelled) ──────────────────────────────────────

  void _onPressUp() {
    if (!_isHolding) return;
    _isHolding = false;
    _holdTimer?.cancel();
    _progressController.reverse();
    _springRebound();
  }

  // ── Hold Complete (800ms elapsed) ─────────────────────────────────────────

  void _onHoldComplete() {
    _isHolding = false;
    _progressController.reset();
    HapticFeedback.heavyImpact();

    // Spring rebound then trigger action
    _squishController
        .animateWith(
          SpringSimulation(
            SpringDescription(mass: 1, stiffness: 200, damping: 15),
            _squishController.value, // start from current (≈1.0)
            0.0, // settle at normal (no squish)
            -8.0, // initial kick velocity toward 0
          ),
        )
        .whenComplete(() {
      if (mounted) widget.onConfirmed();
    });
  }

  // ── Spring Rebound ─────────────────────────────────────────────────────────

  void _springRebound() {
    _squishController.animateWith(
      SpringSimulation(
        SpringDescription(mass: 1, stiffness: 200, damping: 15),
        _squishController.value,
        0.0,
        0.0,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onPressDown(),
      onTapUp: (_) => _onPressUp(),
      onTapCancel: () => _onPressUp(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_squishController, _progressController]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: CustomPaint(
              foregroundPainter: _HoldProgressPainter(
                progress: _progressController.value,
                color: widget.progressColor,
              ),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

// ─── Circular Progress Painter ─────────────────────────────────────────────────

/// Paints a radial arc progress ring around the widget during hold.
/// The ring surrounds the finger (8px outside the widget bounds).
class _HoldProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _HoldProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Track (full ring background at 15% opacity)
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) + 10; // 10px outside the widget

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Draw track
    canvas.drawArc(rect, 0, 2 * pi, false, trackPaint);

    // Draw progress arc (starts from top, -pi/2)
    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(_HoldProgressPainter old) =>
      old.progress != progress || old.color != color;
}
