import 'dart:developer' as developer;
import 'package:workmanager/workmanager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../firebase_options.dart';
import 'api_service.dart';
import 'log_service.dart';

class BackgroundService {
  static const String taskName = "dailyTask";

  static void init() {
    Workmanager().initialize(callbackDispatcher, isInDebugMode: false);

    Workmanager().registerPeriodicTask(
      "uniqueTaskId",
      taskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );

    developer.log(
      'BackgroundService initialized — periodic task registered',
      name: 'BackgroundService',
      time: DateTime.now(),
    );
  }
}

// Background runs in separate isolate 
Future<void> _showBackgroundNotification() async {
  final plugin = FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings settings =
      InitializationSettings(android: androidSettings);
  await plugin.initialize(settings);

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'main_channel',
    'Main Channel',
    channelDescription: 'Main app notifications',
    importance: Importance.high,
    priority: Priority.high,
  );

  const NotificationDetails details =
      NotificationDetails(android: androidDetails);

  await plugin.show(
    2,
    '🔄 Background Sync',
    'App data synced successfully',
    details,
  );
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    developer.log(
      'Background task started: $task',
      name: 'BackgroundService',
      time: DateTime.now(),
    );

    try {
      // 1. Firebase init first
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // 2. Log task start
      await LogService.log(
        'Background task started: $task',
        name: 'BackgroundService',
      );

      // 3. Send API log
      await ApiService.sendBackgroundLog();

      // 4. Show phone notification — EVENT → NOTIFICATION
      await _showBackgroundNotification();

      // 5. Log completion
      await LogService.log(
        'Background task completed successfully: $task',
        name: 'BackgroundService',
      );

      developer.log(
        'Background task completed: $task',
        name: 'BackgroundService',
        time: DateTime.now(),
      );
    } catch (e) {
      developer.log(
        'Background task failed: $e',
        name: 'BackgroundService',
        level: 1000,
        time: DateTime.now(),
      );

      try {
        await LogService.log(
          'Background task failed: $e',
          name: 'BackgroundService',
          level: 1000,
        );
      } catch (_) {
        developer.log(
          'LogService also failed in background',
          name: 'BackgroundService',
        );
      }
    }

    return Future.value(true);
  });
}