import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/child_strings.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/pairing_provider.dart';
import '../../shared/widgets/admin_access_gate.dart';

class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController(
    text: 'My Tablet',
  );
  bool _isVerifying = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onKeyPress(String value) {
    if (_codeController.text.length < 6) {
      HapticFeedback.lightImpact();
      setState(() {
        _codeController.text += value;
        _error = null;
      });

      if (_codeController.text.length == 6) {
        _verify();
      }
    }
  }

  void _onBackspace() {
    if (_codeController.text.isNotEmpty) {
      HapticFeedback.lightImpact();
      setState(() {
        _codeController.text = _codeController.text.substring(
          0,
          _codeController.text.length - 1,
        );
        _error = null;
      });
    }
  }

  Future<void> _verify() async {
    final currentLanguage = ref.read(languageProvider);
    setState(() {
      _isVerifying = true;
      _error = null;
    });

    final success = await ref
        .read(pairingStateProvider.notifier)
        .verifyAndPair(_codeController.text, _nameController.text);

    if (success) {
      HapticFeedback.heavyImpact();
      if (mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Symbols.check_circle, color: Colors.green, size: 32),
                const SizedBox(width: 12),
                Text(ChildStrings.connected(currentLanguage)),
              ],
            ),
            content: Text(ChildStrings.successMessage(currentLanguage)),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(ChildStrings.startPlaying(currentLanguage)),
              ),
            ],
          ),
        );
        if (mounted) context.go('/root');
      }
    } else {
      HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() {
          _error =
              ref.read(pairingStateProvider).error ??
              ChildStrings.invalidCode(currentLanguage);
          _codeController.clear();
          _isVerifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = ref.watch(languageProvider);
    final isAr = currentLanguage.languageCode == 'ar';

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Row(
        children: [
          // Left Side: Branding and Info
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(48),
              color: GentleSanctuaryTheme.primary.withValues(alpha: 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AdminAccessGate(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Icon(
                        Symbols.favorite,
                        size: 80,
                        color: GentleSanctuaryTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const AdminAccessGate(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'NABRA',
                        style: TextStyle(
                          color: GentleSanctuaryTheme.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ChildStrings.welcome(currentLanguage),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            color: GentleSanctuaryTheme.primary,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: isAr ? 0 : -2,
                          ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    ChildStrings.pairingInstruction(currentLanguage),
                    style: const TextStyle(
                      fontSize: 20,
                      color: GentleSanctuaryTheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right Side: Keypad and Input
          Expanded(
            flex: 3,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    // Code Display
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(6, (index) {
                          final hasValue = _codeController.text.length > index;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 60,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: GentleSanctuaryTheme.ambientShadow,
                              border: Border.all(
                                color: hasValue
                                    ? GentleSanctuaryTheme.primary
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                hasValue ? _codeController.text[index] : '',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Numeric Keypad
                    _buildKeypad(),

                    if (_isVerifying)
                      const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: CircularProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        for (var row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row
                  .map((val) => Expanded(child: _buildKey(val)))
                  .toList(),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Expanded(child: SizedBox(height: 80)), // Spacer
            Expanded(child: _buildKey('0')),
            Expanded(child: _buildKey('backspace', isAction: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(String val, {bool isAction = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        onTap: () => isAction ? _onBackspace() : _onKeyPress(val),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: isAction ? Colors.grey.shade200 : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: GentleSanctuaryTheme.ambientShadow,
          ),
          child: Center(
            child: isAction
                ? const Icon(Symbols.backspace, size: 32)
                : Text(
                    val,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
