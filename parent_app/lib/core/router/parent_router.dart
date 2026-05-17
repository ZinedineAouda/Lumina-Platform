import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/pairing/parent_pairing_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/settings/account_screen.dart';
import '../../features/reports/insights_screen.dart';
import '../../features/settings/tile_management_screen.dart';
import '../../features/dashboard/history_screen.dart';
import '../../features/settings/support_content_screen.dart';
import '../localization/parent_strings.dart';
import '../providers/language_provider.dart';

class ParentRoutes {
  ParentRoutes._();
  static const String dashboard = '/';
  static const String pairing = '/pairing';
  static const String aiInsights = '/insights';
  static const String reports = '/reports';
  static const String account = '/account';
  static const String auth = '/auth';
  static const String manageTiles = '/manage-tiles/:childId';
  static const String history = '/history';
  static const String privacyPolicy = '/privacy-policy';
  static const String helpCenter = '/help-center';
  static const String about = '/about';
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final rootNavigatorKey = GlobalKey<NavigatorState>();

final parentRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: ParentRoutes.dashboard,
    debugLogDiagnostics: false,
    refreshListenable: GoRouterRefreshStream(
      // Safely access auth state change stream
      () {
        try {
          return Supabase.instance.client.auth.onAuthStateChange;
        } catch (_) {
          return const Stream.empty();
        }
      }(),
    ),
    routes: [
      GoRoute(
        path: ParentRoutes.dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: ParentRoutes.pairing,
        name: 'pairing',
        builder: (context, state) => const ParentPairingScreen(),
      ),
      GoRoute(
        path: ParentRoutes.auth,
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: ParentRoutes.aiInsights,
        name: 'insights',
        builder: (context, state) => const InsightsScreen(),
      ),
      GoRoute(
        path: ParentRoutes.reports,
        name: 'reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: ParentRoutes.account,
        name: 'account',
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: '/manage-tiles/:childId',
        name: 'manageTiles',
        builder: (context, state) {
          final childId = state.pathParameters['childId']!;
          return TileManagementScreen(childId: childId);
        },
      ),
      GoRoute(
        path: ParentRoutes.history,
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: ParentRoutes.privacyPolicy,
        name: 'privacyPolicy',
        builder: (context, state) {
          final lang = ref.watch(languageProvider);
          return SupportContentScreen(
            title: ParentStrings.privacyPolicyTitle(lang),
            icon: Symbols.policy,
            content: ParentStrings.privacyPolicyContent(lang),
          );
        },
      ),
      GoRoute(
        path: ParentRoutes.helpCenter,
        name: 'helpCenter',
        builder: (context, state) {
          final lang = ref.watch(languageProvider);
          return SupportContentScreen(
            title: ParentStrings.helpCenterTitle(lang),
            icon: Symbols.help_center,
            content: ParentStrings.helpCenterContent(lang),
          );
        },
      ),
      GoRoute(
        path: ParentRoutes.about,
        name: 'about',
        builder: (context, state) {
          final lang = ref.watch(languageProvider);
          return SupportContentScreen(
            title: ParentStrings.aboutLuminaTitle(lang),
            icon: Symbols.info,
            content: ParentStrings.aboutLuminaContent(lang),
          );
        },
      ),
    ],
    // ── Redirect Logic: If not logged in, force to /auth ─────────────────────
    redirect: (context, state) {
      final session = () {
        try {
          return Supabase.instance.client.auth.currentSession;
        } catch (_) {
          return null;
        }
      }();
      
      final isLoggingIn = state.uri.toString() == ParentRoutes.auth;

      if (session == null && !isLoggingIn) {
        return ParentRoutes.auth;
      }
      if (session != null && isLoggingIn) {
        return ParentRoutes.dashboard;
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Navigation error: ${state.error}')),
    ),
  );
});

