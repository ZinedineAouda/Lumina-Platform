import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/router/parent_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/localization/parent_strings.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final currentLanguage = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: GentleSanctuaryTheme.surface,
      body: Container(
        decoration: GentleSanctuaryTheme.bubblyDecoration(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: GentleSanctuaryTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: GentleSanctuaryTheme.ambientShadow,
                        ),
                        child: const Icon(
                          Symbols.arrow_back_ios_new,
                          color: GentleSanctuaryTheme.primary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      ParentStrings.settings(currentLanguage),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),

                // ── Account Section ─────────────────────────────────────
                _buildSectionHeader(context, ParentStrings.account(currentLanguage)),
                const SizedBox(height: 16),
                _buildProfileCard(context, user),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Symbols.notifications_active,
                  label: ParentStrings.notificationPreferences(currentLanguage),
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (v) => setState(() => _notificationsEnabled = v),
                    activeColor: GentleSanctuaryTheme.primary,
                  ),
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _buildLanguageSelector(context, ref),
                const SizedBox(height: 32),

                // ── Security Section ────────────────────────────────────
                _buildSectionHeader(context, ParentStrings.legalSecurity(currentLanguage)),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Symbols.lock,
                  label: ParentStrings.securitySettings(currentLanguage),
                  onTap: () => _showComingSoon(context, ParentStrings.securitySettings(currentLanguage)),
                ),
                const SizedBox(height: 12),
                _SettingsTile(
                  icon: Symbols.policy,
                  label: ParentStrings.privacyPolicy(currentLanguage),
                  onTap: () => context.push(ParentRoutes.privacyPolicy),
                ),
                const SizedBox(height: 32),

                // ── Support Section ─────────────────────────────────────
                _buildSectionHeader(context, ParentStrings.support(currentLanguage)),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Symbols.help_center,
                  label: ParentStrings.helpCenter(currentLanguage),
                  onTap: () => context.push(ParentRoutes.helpCenter),
                ),
                const SizedBox(height: 12),
                _SettingsTile(
                  icon: Symbols.info,
                  label: ParentStrings.aboutLumina(currentLanguage),
                  onTap: () => context.push(ParentRoutes.about),
                ),
                const SizedBox(height: 48),

                // ── Actions ─────────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      _buildPillButton(
                        context,
                        label: ParentStrings.logOut(currentLanguage),
                        icon: Symbols.logout,
                        color: GentleSanctuaryTheme.primary,
                        onPressed: () async {
                          await Supabase.instance.client.auth.signOut();
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildPillButton(
                        context,
                        label: ParentStrings.deleteAccount(currentLanguage),
                        icon: Symbols.delete_forever,
                        color: GentleSanctuaryTheme.error,
                        isSecondary: true,
                        onPressed: () => _showDeleteConfirmation(context, currentLanguage),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 64),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.7),
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, User? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GentleSanctuaryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: GentleSanctuaryTheme.ambientShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: GentleSanctuaryTheme.primaryContainer,
            child: const Icon(Symbols.person, size: 32, color: GentleSanctuaryTheme.primary),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.email?.split('@').first ?? 'Parent User',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  user?.email ?? 'Not signed in',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: GentleSanctuaryTheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const Icon(Symbols.chevron_right, color: GentleSanctuaryTheme.onSurfaceVariant),
        ],
      ),
    );
  }

  Widget _buildPillButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSecondary ? Colors.transparent : color,
          foregroundColor: isSecondary ? color : Colors.white,
          elevation: isSecondary ? 0 : 4,
          shadowColor: color.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(vertical: 18),
          side: isSecondary ? BorderSide(color: color.withValues(alpha: 0.3)) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);

    return _SettingsTile(
      icon: Symbols.language,
      label: ParentStrings.appLanguage(currentLanguage),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          currentLanguage.displayName,
          style: const TextStyle(
            color: GentleSanctuaryTheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: GentleSanctuaryTheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: GentleSanctuaryTheme.onSurfaceVariant.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  ParentStrings.chooseLanguage(currentLanguage),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 24),
                ...AppLanguage.values.map((lang) {
                  final isSelected = lang == currentLanguage;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        ref.read(languageProvider.notifier).setLanguage(lang);
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? GentleSanctuaryTheme.primaryContainer.withValues(alpha: 0.3)
                              : GentleSanctuaryTheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? GentleSanctuaryTheme.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              lang.flag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                lang.displayName,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Symbols.check_circle,
                                color: GentleSanctuaryTheme.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    final currentLanguage = ref.read(languageProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ParentStrings.comingSoonMessage(currentLanguage, feature)),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: GentleSanctuaryTheme.primary,
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, AppLanguage lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ParentStrings.deleteAccountTitle(lang)),
        content: Text(ParentStrings.deleteAccountContent(lang)),
        actions: [
          TextButton(onPressed: () => context.pop(), child: Text(ParentStrings.cancel(lang))),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(ParentStrings.delete(lang), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: GentleSanctuaryTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: GentleSanctuaryTheme.ambientShadow,
        ),
        child: Row(
          children: [
            Icon(icon, color: GentleSanctuaryTheme.primary, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            trailing ?? const Icon(Symbols.chevron_right, size: 20, color: GentleSanctuaryTheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}


