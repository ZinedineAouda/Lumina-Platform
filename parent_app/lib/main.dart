import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/router/parent_router.dart';
import 'core/providers/language_provider.dart';
import 'core/localization/parent_strings.dart';
import 'shared/widgets/realtime_action_observer.dart';

final appInitializedProvider = StateProvider<bool>((ref) => false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Supabase
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://ckfqpfvacorodsjxckja.supabase.co');
  const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZnFwZnZhY29yb2Rzanhja2phIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY3NDgyNDUsImV4cCI6MjA5MjMyNDI0NX0.7x0vMnZdrZ1p-lDkSxEzc0hChsDeh_pae2CXH430iSA');

  try {
    await Supabase.initialize(
      url: supabaseUrl, 
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    debugPrint('[Main] Supabase initialized');
  } catch (e) {
    debugPrint('[Main] Supabase initialization failed: $e');
  }

  // 2. Firebase
  try {
    final notificationService = NotificationService();
    await notificationService.initialize();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    debugPrint('[Main] Firebase/Notifications initialized');
  } catch (e) {
    debugPrint('[Main] Firebase initialization failed: $e');
  }

  runApp(
    const ProviderScope(
      child: ParentApp(),
    ),
  );
}

class ParentApp extends ConsumerStatefulWidget {
  const ParentApp({super.key});

  @override
  ConsumerState<ParentApp> createState() => _ParentAppState();
}

class _ParentAppState extends ConsumerState<ParentApp> {
  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  StreamSubscription<AuthState>? _authSubscription;

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initializeServices() async {
    try {
      debugPrint('[Init] Starting Parent service listeners...');

      final notificationService = NotificationService();
      
      // Listen for auth changes to register token
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        final event = data.event;
        final session = data.session;
        
        debugPrint('[Init] Auth event: $event, session: ${session != null ? 'active' : 'null'}');
        
        if (session != null && (
          event == AuthChangeEvent.signedIn || 
          event == AuthChangeEvent.initialSession || 
          event == AuthChangeEvent.tokenRefreshed
        )) {
          final token = await notificationService.getToken();
          if (token != null) {
            _updateFcmToken(token);
          }
        }
      });

      // FCM Token registration (immediate check if already logged in)
      if (Supabase.instance.client.auth.currentSession != null) {
        _registerToken(notificationService);
      }
      
      // Listen for token refreshes
      notificationService.onTokenRefresh.listen((token) {
        debugPrint('[Init] Token refreshed: ${token.substring(0, 10)}...');
        _updateFcmToken(token);
      });
      
      debugPrint('[Init] Parent service listeners ready');
    } catch (e) {
      debugPrint('[Init] Critical Parent error: $e');
    } finally {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(appInitializedProvider.notifier).state = true;
          }
        });
      }
    }
  }

  Future<void> _registerToken(NotificationService service) async {
    final token = await service.getToken();
    if (token != null) {
      await _updateFcmToken(token);
    }
  }

  Future<void> _updateFcmToken(String token) async {
    try {
      final repo = SupabaseDatabaseRepository();
      debugPrint('[Init] Attempting to update FCM token in DB...');
      await repo.setFcmToken(token).timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('[Init] FCM registration update failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized = ref.watch(appInitializedProvider);
    
    if (!isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: GentleSanctuaryTheme.lightTheme,
        home: const Scaffold(
          backgroundColor: Color(0xFF6366F1), // Nabra brand color
          body: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    final router = ref.watch(parentRouterProvider);
    final currentLanguage = ref.watch(languageProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => ParentStrings.appName(currentLanguage),
      debugShowCheckedModeBanner: false,
      locale: Locale(currentLanguage.languageCode),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: GentleSanctuaryTheme.lightTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const Center(child: CircularProgressIndicator());
        return RealtimeActionObserver(child: child);
      },
    );
  }
}
