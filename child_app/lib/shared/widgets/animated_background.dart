import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/sensory_settings_provider.dart';

/// Animated colorful floating bubbles background for the child app.
/// Provides a vibrant, engaging, sensory-friendly environment.
class AnimatedBackground extends ConsumerStatefulWidget {
  final Widget child;
  final List<Color>? colors;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.colors,
  });

  static const _defaultColors = [
    Color(0xFFB7EEDD), // Mint
    Color(0xFFBFEAF1), // Sky
    Color(0xFFFAD3FD), // Lavender
    Color(0xFFFFF8E1), // Warm Yellow
    Color(0xFFFFE0E6), // Soft Pink
    Color(0xFFD4F4DD), // Fresh Green
    Color(0xFFDAE8FC), // Periwinkle
    Color(0xFFFFE8D6), // Peach
  ];

  @override
  ConsumerState<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends ConsumerState<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Bubble> _bubbles;
  final _random = Random(42);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    // Initial bubbles generation
    final colors = widget.colors ?? AnimatedBackground._defaultColors;
    _bubbles = List.generate(14, (i) {
      return _Bubble(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 80 + 40,
        color: colors[i % colors.length].withValues(alpha: 0.25 + _random.nextDouble() * 0.15),
        speedX: (_random.nextDouble() - 0.5) * 0.02,
        speedY: (_random.nextDouble() - 0.5) * 0.015,
        phase: _random.nextDouble() * 2 * pi,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = ref.watch(sensorySettingsProvider);
    if (settings.isReducedMotion) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient base
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF0F7FF), // Soft blue-white
                Color(0xFFF5F0FF), // Lavender mist
                Color(0xFFFFF5F0), // Warm peach mist
                Color(0xFFEFFFF5), // Mint mist
              ],
              stops: [0.0, 0.35, 0.65, 1.0],
            ),
          ),
        ),
        // Animated bubbles
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _BubblePainter(
                bubbles: _bubbles,
                progress: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class _Bubble {
  double x;
  double y;
  final double radius;
  final Color color;
  final double speedX;
  final double speedY;
  final double phase;

  _Bubble({
    required this.x,
    required this.y,
    required this.radius,
    required this.color,
    required this.speedX,
    required this.speedY,
    required this.phase,
  });
}

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  final double progress;

  _BubblePainter({required this.bubbles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final bubble in bubbles) {
      final t = progress * 2 * pi;
      final dx = sin(t + bubble.phase) * bubble.speedX * size.width;
      final dy = cos(t + bubble.phase * 1.3) * bubble.speedY * size.height;

      final cx = (bubble.x * size.width + dx) % size.width;
      final cy = (bubble.y * size.height + dy) % size.height;

      final paint = Paint()
        ..color = bubble.color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, bubble.radius * 0.6);

      canvas.drawCircle(Offset(cx, cy), bubble.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) => true;
}
