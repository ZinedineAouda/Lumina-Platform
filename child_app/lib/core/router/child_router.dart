import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/communication/splash_screen.dart';
import '../../features/communication/home_screen.dart';
import '../../features/communication/needs_screen.dart';
import '../../features/communication/feelings_screen.dart';
import '../../features/communication/solutions_screen.dart';
import '../../features/pairing/pairing_screen.dart';
import '../../shared/widgets/kiosk_wrapper.dart';
import '../providers/pairing_provider.dart';

import '../../features/admin/admin_screen.dart';

// ─── Route Paths ──────────────────────────────────────────────────────────────

class ChildRoutes {
  ChildRoutes._();
  static const String splash = '/';
  static const String pairing = '/pairing';
  static const String root = '/root';
  static const String needs = '/root/needs';
  static const String feelings = '/root/feelings';
  static const String admin = '/admin';
}

// ─── Redirect Notifier ────────────────────────────────────────────────────────
// GoRouter listens to this so it re-evaluates its redirect callback
// WITHOUT recreating the entire GoRouter instance.

class PairingRedirectNotifier extends ChangeNotifier {
  PairingRedirectNotifier(this._ref) {
    _ref.listen<PairingState>(pairingStateProvider, (_, __) {
      debugPrint('[Router] Pairing state changed – re-evaluating redirect');
      notifyListeners();
    });
  }
  final Ref _ref;
}

final _redirectNotifierProvider = Provider<PairingRedirectNotifier>((ref) {
  return PairingRedirectNotifier(ref);
});

// ─── Router Provider ──────────────────────────────────────────────────────────

final childRouterProvider = Provider<GoRouter>((ref) {
  final redirectNotifier = ref.read(_redirectNotifierProvider);

  return GoRouter(
    initialLocation: ChildRoutes.splash,
    debugLogDiagnostics: true, // Enable logging so we can see what GoRouter does
    refreshListenable: redirectNotifier,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return KioskWrapper(child: child);
        },
        routes: [
          GoRoute(
            path: ChildRoutes.splash,
            name: 'splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: ChildRoutes.pairing,
            name: 'pairing',
            builder: (context, state) => const PairingScreen(),
          ),
          GoRoute(
            path: ChildRoutes.root,
            name: 'root',
            builder: (context, state) => const HomeScreen(),
            routes: [
              GoRoute(
                path: 'needs',
                name: 'needs',
                builder: (context, state) => const NeedsScreen(),
              ),
              GoRoute(
                path: 'feelings',
                name: 'feelings',
                builder: (context, state) => const FeelingsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: 'feeling_detail',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      final label = state.uri.queryParameters['label'] ?? 'Feeling';
                      return SolutionsScreen(feelingId: id, feelingLabel: label);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: ChildRoutes.admin,
            name: 'admin',
            builder: (context, state) => const AdminScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      // Use ref.read (NOT ref.watch) to avoid recreating the GoRouter
      final pairingState = ref.read(pairingStateProvider);
      final location = state.uri.toString();

      debugPrint('[Router] redirect check: location=$location, '
          'isPaired=${pairingState.isPaired}, '
          'isLoading=${pairingState.isLoading}, '
          'childId=${pairingState.childId}');

      // While loading initial state from SharedPreferences, don't redirect
      if (pairingState.isLoading) {
        debugPrint('[Router] Still loading – no redirect');
        return null;
      }

      final isPairing = location == ChildRoutes.pairing;
      final isSplash = location == ChildRoutes.splash;
      final isAdmin = location == ChildRoutes.admin;

      // Not paired → must go to pairing (unless already there, on splash, or admin)
      if (!pairingState.isPaired && !isPairing && !isSplash && !isAdmin) {
        debugPrint('[Router] Not paired → redirecting to /pairing');
        return ChildRoutes.pairing;
      }

      // Paired → get out of splash/pairing screens
      if (pairingState.isPaired && (isPairing || isSplash)) {
        debugPrint('[Router] Paired → redirecting to /root');
        return ChildRoutes.root;
      }

      debugPrint('[Router] No redirect needed');
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Navigation error: ${state.error}'),
      ),
    ),
  );
});
