import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared_core/shared_core.dart';
import '../../core/localization/child_strings.dart';
import '../../core/providers/language_provider.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  static const channel = MethodChannel('com.autismassist.child_app/kiosk');

  @override
  void initState() {
    super.initState();
    _unlockKiosk();
  }

  Future<void> _unlockKiosk() async {
    try {
      await channel.invokeMethod('stopKiosk');
    } catch (e) {
      debugPrint('Error unlocking kiosk: $e');
    }
  }

  Future<void> _lockKioskAndReturn() async {
    try {
      await channel.invokeMethod('startKiosk');
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      debugPrint('Error locking kiosk: $e');
      if (mounted) {
        context.pop();
      }
    }
  }

  Future<void> _openWiFi() async {
    try {
      await channel.invokeMethod('openWiFiSettings');
    } catch (e) {
      debugPrint('Error opening Wi-Fi: $e');
    }
  }

  Future<void> _removeDeviceOwner() async {
    try {
      final lang = ref.read(languageProvider);
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(ChildStrings.removeConfirmTitle(lang)),
          content: Text(ChildStrings.removeConfirmDesc(lang)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(ChildStrings.cancel(lang).toUpperCase()),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(lang == AppLanguage.algerian ? 'نحي' : 
                          lang == AppLanguage.arabic ? 'إزالة' : 'REMOVE'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await channel.invokeMethod('clearDeviceOwner');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Device Owner removed. You can now uninstall.')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error clearing device owner: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          ChildStrings.adminTitle(lang),
          style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        backgroundColor: GentleSanctuaryTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              GentleSanctuaryTheme.primary.withValues(alpha: 0.05),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          children: [
            _buildStatusHeader(lang),
            const SizedBox(height: 32),
            _buildAdminAction(
              icon: Symbols.wifi,
              title: ChildStrings.networkConfig(lang),
              subtitle: ChildStrings.networkConfigDesc(lang),
              onTap: _openWiFi,
            ),
            const SizedBox(height: 16),
            _buildAdminAction(
              icon: Symbols.delete_forever,
              title: ChildStrings.removeDeviceOwner(lang),
              subtitle: ChildStrings.removeDeviceOwnerDesc(lang),
              onTap: _removeDeviceOwner,
              isDestructive: true,
            ),
            const SizedBox(height: 48),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _lockKioskAndReturn,
                  icon: const Icon(Symbols.lock_clock, size: 28),
                  label: Text(
                    ChildStrings.reEnableKiosk(lang),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GentleSanctuaryTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 4,
                    shadowColor: GentleSanctuaryTheme.primary.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Nabra Child v1.0.1-admin',
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(AppLanguage lang) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Symbols.admin_panel_settings, size: 64, color: GentleSanctuaryTheme.primary),
          const SizedBox(height: 16),
          Text(
            ChildStrings.adminPrivilegesActive(lang),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              ChildStrings.kioskPaused(lang),
              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : GentleSanctuaryTheme.primary;
    
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16,
                        color: isDestructive ? Colors.red[700] : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Icon(Symbols.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
