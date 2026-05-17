import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'dart:typed_data';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/action_item.dart';

/// Service to handle both local and push notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool _timezonesInitialized = false;

  /// Initializes the notification service.
  /// Set [showInForeground] to true for parent app to see alerts while open.
  Future<void> initialize({bool showInForeground = true}) async {
    if (_isInitialized) return;

    // 1. Initialize Local Notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
          requestCriticalPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 2. Setup High Priority Channels for Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      const urgentChannel = AndroidNotificationChannel(
        'urgent_needs',
        'Urgent Needs',
        description:
            'Critical requests from the child that require immediate attention',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        showBadge: true,
      );

      const activityChannel = AndroidNotificationChannel(
        'child_activity',
        'Child Activity',
        description: 'General notifications for child interactions',
        importance: Importance.high,
        playSound: true,
      );

      const predictionChannel = AndroidNotificationChannel(
        'prediction_alerts',
        'Prediction Alerts',
        description:
            'Learned future needs predicted from child communication patterns',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      await androidPlugin?.createNotificationChannel(urgentChannel);
      await androidPlugin?.createNotificationChannel(activityChannel);
      await androidPlugin?.createNotificationChannel(predictionChannel);
    }

    // 3. Initialize Firebase (Gracefully)
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp().timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            debugPrint('Firebase initialization timed out after 5s');
            throw TimeoutException('Firebase init timeout');
          },
        );
      }

      final messaging = FirebaseMessaging.instance;

      // Request permissions
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: true,
      );

      // Set foreground notification options
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _showLocalNotificationFromRemote(message);
      });

      // Handle background message clicks
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('Notification clicked: ${message.data}');
      });

      // Get token (useful for debugging/backend)
      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');
    } catch (e) {
      debugPrint('Firebase initialization skipped or failed: $e');
    }
    _isInitialized = true;
  }

  void _ensureTimezonesInitialized() {
    if (_timezonesInitialized) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    _timezonesInitialized = true;
  }

  /// Gets the current FCM token.
  Future<String?> getToken() async {
    try {
      debugPrint('[NotificationService] Requesting FCM token...');
      final token = await FirebaseMessaging.instance.getToken().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint('[NotificationService] getToken timed out');
          return null;
        },
      );
      if (token == null) {
        debugPrint('[NotificationService] getToken returned null');
      } else {
        debugPrint(
          '[NotificationService] getToken success: ${token.substring(0, 10)}...',
        );
      }
      return token;
    } catch (e) {
      debugPrint('[NotificationService] getToken error: $e');
      return null;
    }
  }

  /// Stream of FCM token refreshes.
  Stream<String> get onTokenRefresh =>
      FirebaseMessaging.instance.onTokenRefresh;

  /// Shows a local notification immediately.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    ActionCategory? category,
  }) async {
    String channelId = 'child_activity';
    Importance importance = Importance.high;
    Priority priority = Priority.high;

    if (category == ActionCategory.need) {
      channelId = 'urgent_needs';
      importance = Importance.max;
      priority = Priority.max;
    }

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelId == 'urgent_needs' ? 'Urgent Needs' : 'Child Activity',
          channelDescription: category == ActionCategory.need
              ? 'Critical requests from the child'
              : 'Notifications for child interactions',
          importance: importance,
          priority: priority,
          showWhen: true,
          enableLights: true,
          playSound: true,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 200, 500, 200, 500]),
          fullScreenIntent: category == ActionCategory.need,
          styleInformation: const BigTextStyleInformation(''),
          color: category == ActionCategory.need
              ? const Color(0xFFEB5757)
              : const Color(0xFF10B981),
        );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        interruptionLevel: category == ActionCategory.need
            ? InterruptionLevel.critical
            : InterruptionLevel.active,
      ),
    );

    await _localNotifications.show(id, title, body, details, payload: payload);
  }

  Future<void> schedulePredictionNotification({
    required String childId,
    required int index,
    required DateTime scheduledAt,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    _ensureTimezonesInitialized();

    if (!scheduledAt.isAfter(DateTime.now())) return;

    final id = predictionNotificationId(childId, index);
    final utcSchedule = tz.TZDateTime.from(scheduledAt.toUtc(), tz.UTC);

    const androidDetails = AndroidNotificationDetails(
      'prediction_alerts',
      'Prediction Alerts',
      channelDescription:
          'Learned future needs predicted from child communication patterns',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      showWhen: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        interruptionLevel: InterruptionLevel.active,
      ),
    );

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      utcSchedule,
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  Future<void> cancelPredictionNotifications(
    String childId, {
    int maxScheduled = 24,
  }) async {
    await initialize();
    for (int i = 0; i < maxScheduled; i++) {
      await _localNotifications.cancel(predictionNotificationId(childId, i));
    }
  }

  int predictionNotificationId(String childId, int index) {
    final bucket = childId.codeUnits.fold<int>(0, (value, code) {
      return (value * 31 + code) % 100000;
    });
    return 700000000 + (bucket * 100) + index;
  }

  void _showLocalNotificationFromRemote(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;

    // Use data payload if notification payload is missing (common for background messages)
    final title = notification?.title ?? data['title'] ?? 'Daily Spark Alert';
    final body =
        notification?.body ?? data['body'] ?? 'New activity from child';

    ActionCategory? category;
    final type = (data['type'] ?? data['category'] ?? '')
        .toString()
        .toLowerCase();
    if (type == 'need' || type == 'urgent') category = ActionCategory.need;
    if (type == 'feeling') category = ActionCategory.feeling;

    showNotification(
      id: notification?.hashCode ?? DateTime.now().millisecond,
      title: title,
      body: body,
      category: category,
      payload: data.toString(),
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Local notification tapped: ${response.payload}');
  }
}

/// Global background message handler for FCM
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized for the background isolate
  try {
    await Firebase.initializeApp();

    // Initialize notification service for the background isolate
    final notificationService = NotificationService();
    await notificationService.initialize();

    debugPrint('Handling background message: ${message.messageId}');
    notificationService._showLocalNotificationFromRemote(message);
  } catch (e) {
    debugPrint('Error in background message handler: $e');
  }
}
