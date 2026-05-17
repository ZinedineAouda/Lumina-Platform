import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../core/providers/sensory_settings_provider.dart';

/// Tinted frosted-glass back button that works on colorful backgrounds.
/// Respects accessibility semantics and reduced motion settings.
class ColorfulBackButton extends ConsumerStatefulWidget {
  final VoidCallback onTap;
  final Color tintColor;
  final String? label;
  
  const ColorfulBackButton({
    super.key,
    required this.onTap,
    required this.tintColor,
    this.label,
  });

  @override
  ConsumerState<ColorfulBackButton> createState() => _ColorfulBackButtonState();
}

class _ColorfulBackButtonState extends ConsumerState<ColorfulBackButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(sensorySettingsProvider);
    final isReducedMotion = settings.isReducedMotion;

    final isHighContrast = settings.isHighContrast;
    final backColor = isHighContrast ? Colors.black : widget.tintColor;

    return Semantics(
      label: widget.label ?? 'Back',
      hint: 'Go back to previous screen',
      button: true,
      onTap: widget.onTap,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: isReducedMotion ? 1.0 : (_isPressed ? 0.90 : 1.0),
          duration: isReducedMotion ? Duration.zero : const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: isHighContrast ? null : [
                BoxShadow(
                  color: widget.tintColor.withValues(alpha: 0.2),
                  offset: const Offset(0, 6),
                  blurRadius: 16,
                ),
              ],
              border: Border.all(
                color: isHighContrast ? Colors.black : widget.tintColor.withValues(alpha: 0.1),
                width: isHighContrast ? 3 : 1,
              ),
            ),
            child: Icon(
              Symbols.arrow_back,
              color: backColor,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
