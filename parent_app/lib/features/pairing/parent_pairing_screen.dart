import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/localization/parent_strings.dart';
import '../../core/providers/language_provider.dart';

class ParentPairingScreen extends ConsumerStatefulWidget {
  const ParentPairingScreen({super.key});

  @override
  ConsumerState<ParentPairingScreen> createState() => _ParentPairingScreenState();
}

class _ParentPairingScreenState extends ConsumerState<ParentPairingScreen> {
  String? _pairingCode;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateCode();
    });
  }

  Future<void> _generateCode() async {
    final lang = ref.read(languageProvider);
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(databaseRepositoryProvider);
      final code = await repo.children.generatePairingCode();
      if (mounted) {
        setState(() => _pairingCode = code);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${ParentStrings.errorPrefix(lang)}$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    
    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeaderAction(
                  icon: Symbols.arrow_back_ios_new,
                  onTap: () => context.pop(),
                ),
                const SizedBox(height: 48),
                Text(
                  ParentStrings.pairTitle(lang),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: GentleSanctuaryTheme.onSurface,
                        letterSpacing: -1,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  ParentStrings.pairSubtitle(lang),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 64),
                
                // ── Pairing Code Display ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  decoration: BoxDecoration(
                    color: GentleSanctuaryTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: GentleSanctuaryTheme.ambientShadow,
                  ),
                  child: Center(
                    child: _isLoading 
                      ? const CircularProgressIndicator()
                      : Text(
                          _pairingCode ?? '------',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 8,
                            color: GentleSanctuaryTheme.primary,
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                // ── Instruction Card ─────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: GentleSanctuaryTheme.tertiary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Row(
                    children: [
                      const Icon(Symbols.info, color: GentleSanctuaryTheme.tertiary),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          ParentStrings.pairingInstruction(lang),
                          style: const TextStyle(
                            color: GentleSanctuaryTheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // ── Action Button ────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 72,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _generateCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GentleSanctuaryTheme.onSurface,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                      elevation: 8,
                      shadowColor: GentleSanctuaryTheme.onSurface.withValues(alpha: 0.3),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            ParentStrings.pairDevice(lang).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Icon(icon, color: GentleSanctuaryTheme.onSurface, size: 20),
      ),
    );
  }
}
