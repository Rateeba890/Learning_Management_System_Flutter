import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:developer' as developer;

class NotificationService {
  // Singleton — one instance for whole app
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ════════════════════════════════════════════════
  //  INITIALIZE — call once in main.dart
  // ════════════════════════════════════════════════
  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings);

    developer.log(
      'NotificationService initialized',
      name: 'NotificationService',
      time: DateTime.now(),
    );
  }

  Future<bool> requestPermission() async {
    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final granted = await androidImplementation?.requestNotificationsPermission() ?? false;

    developer.log(
      'Notification permission requested: ${granted ? 'GRANTED' : 'DENIED'}',
      name: 'NotificationService',
      time: DateTime.now(),
    );

    return granted;

  }

  // ════════════════════════════════════════════════
  //  SHOW NOTIFICATION
  // ════════════════════════════════════════════════
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'main_channel',      // channel id
      'Main Channel',      // channel name
      channelDescription: 'Main app notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.show(id, title, body, details);

    developer.log(
      'Notification shown — $title: $body',
      name: 'NotificationService',
      time: DateTime.now(),
    );
  }

  // ════════════════════════════════════════════════
  //  PRESET NOTIFICATIONS — call these from anywhere
  // ════════════════════════════════════════════════

  /// Called when user logs in
  Future<void> showLoginNotification(String role) async {
    await showNotification(
      id: 1,
      title: '👋 Welcome Back!',
      body: 'You are logged in as $role',
    );
  }

  /// Called when background task completes
  Future<void> showBackgroundSyncNotification() async {
    await showNotification(
      id: 2,
      title: '🔄 Background Sync',
      body: 'App data synced successfully',
    );
  }

  /// Called when student dashboard loads
  Future<void> showDashboardReadyNotification() async {
    await showNotification(
      id: 3,
      title: '📚 Dashboard Ready',
      body: 'Your student data has been loaded',
    );
  }
}