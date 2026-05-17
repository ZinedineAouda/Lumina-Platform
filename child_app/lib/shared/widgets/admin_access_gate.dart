import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/child_router.dart';
import '../../features/admin/admin_config.dart';
import '../../core/providers/language_provider.dart';
import '../../core/localization/child_strings.dart';

class AdminAccessGate extends ConsumerStatefulWidget {
  final Widget child;

  const AdminAccessGate({super.key, required this.child});

  @override
  ConsumerState<AdminAccessGate> createState() => _AdminAccessGateState();
}

class _AdminAccessGateState extends ConsumerState<AdminAccessGate> {
  int _tapCount = 0;
  DateTime? _lastTapTime;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTapTime == null || now.difference(_lastTapTime!) > const Duration(milliseconds: 1000)) {
      _tapCount = 1;
    } else {
      _tapCount++;
    }
    _lastTapTime = now;

    if (_tapCount >= 5) {
      _tapCount = 0;
      showAdminAccessDialog(context, ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => showAdminAccessDialog(context, ref),
      onTap: _handleTap,
      child: widget.child,
    );
  }
}

Future<void> showAdminAccessDialog(BuildContext context, WidgetRef ref) async {
  HapticFeedback.mediumImpact();
  final controller = TextEditingController();
  final lang = ref.read(languageProvider);

  final verified = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(ChildStrings.adminAccess(lang)),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        obscureText: true,
        autofocus: true,
        decoration: InputDecoration(
          labelText: ChildStrings.enterAdminPin(lang),
          helperText: ChildStrings.parentAdminCode(lang),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(ChildStrings.cancel(lang)),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(
              dialogContext,
              controller.text.trim() == AdminConfig.adminPin,
            );
          },
          child: Text(ChildStrings.verify(lang)),
        ),
      ],
    ),
  );

  controller.dispose();

  if (!context.mounted) return;
  if (verified == true) {
    context.push(ChildRoutes.admin);
  } else if (verified == false) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(ChildStrings.invalidPin(lang))));
  }
}
