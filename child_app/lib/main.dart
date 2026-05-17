import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:shared_core/shared_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kiosk_mode/kiosk_mode.dart';
import 'package:flutter_volume_controller/flutter_volume_controller.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/router/child_router.dart';
import 'core/providers/sensory_settings_provider.dart';
import 'core/providers/pairing_provider.dart';
import 'core/providers/language_provider.dart';
import 'features/communication/widgets/remote_support_overlay.dart';

final appInitializedProvider = StateProvider<bool>((ref) => false);

Future<void> main() async {
  // Ensure Flutter is ready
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

  // 2. Firebase/Notifications
  try {
    final notificationService = NotificationService();
    await notificationService.initialize();
    debugPrint('[Main] Firebase/Notifications initialized');
  } catch (e) {
    debugPrint('[Main] Firebase initialization failed: $e');
  }

  runApp(
    const ProviderScope(
      child: ChildApp(),
    ),
  );
}

class ChildApp extends ConsumerStatefulWidget {
  const ChildApp({super.key});

  @override
  ConsumerState<ChildApp> createState() => _ChildAppState();
}

class _ChildAppState extends ConsumerState<ChildApp> {
  @override
  void initState() {
    super.initState();
    // Start initialization as soon as the app starts
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      debugPrint('[Init] Starting service initialization...');
      
      // 1. Basic UI Setup
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      await WakelockPlus.enable();

      // 2. Volume Control
      const double defaultVolume = 0.75;
      await FlutterVolumeController.setVolume(defaultVolume);
      FlutterVolumeController.addListener((volume) {
        if (volume < 0.3 || volume > 0.9) {
          FlutterVolumeController.setVolume(defaultVolume);
        }
      });

      // 3. Kiosk Setup (Fire and forget)
      _setupKiosk();

      debugPrint('[Init] Initialization complete');
    } catch (e) {
      debugPrint('[Init] Critical initialization error: $e');
    } finally {
      if (mounted) {
        ref.read(appInitializedProvider.notifier).state = true;
      }
    }
  }

  void _setupKiosk() {
    try {
      watchKioskMode().listen((mode) {
        if (mode == KioskMode.disabled) startKioskMode();
      });
      getKioskMode().then((mode) {
        if (mode == KioskMode.disabled) startKioskMode();
      });
    } catch (e) {
      debugPrint('[Init] Kiosk setup error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized = ref.watch(appInitializedProvider);
    
    if (!isInitialized) {
      // Return a very simple loading screen to avoid white screen
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: GentleSanctuaryTheme.playfulTheme,
        home: const Scaffold(
          backgroundColor: Color(0xFF10B981), // Nabra Primary
          body: Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      );
    }

    final router = ref.watch(childRouterProvider);
    final sensorySettings = ref.watch(sensorySettingsProvider);
    final pairingState = ref.watch(pairingStateProvider);
    final currentLanguage = ref.watch(languageProvider);

    return MaterialApp.router(
      title: 'Nabra',
      debugShowCheckedModeBanner: false,
      locale: Locale(currentLanguage.languageCode),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: sensorySettings.isHighContrast 
          ? GentleSanctuaryTheme.highContrastTheme 
          : GentleSanctuaryTheme.playfulTheme,
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const Center(child: CircularProgressIndicator());
        
        Widget content = child;
        if (pairingState.childId != null) {
          content = RemoteSupportOverlay(
            childId: pairingState.childId!,
            child: content,
          );
        }

        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: sensorySettings.isReducedMotion,
          ),
          child: content,
        );
      },
    );
  }
}
