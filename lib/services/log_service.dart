import 'dart:developer' as developer;
import 'package:cloud_firestore/cloud_firestore.dart';

class LogService {
  static final _db = FirebaseFirestore.instance;

  /// Logs to both dart:developer (Flutter DevTools) AND Firestore (visible on screen)
  static Future<void> log(
    String message, {
    String name = 'App',
    int level = 0, // 0 = INFO, 900 = WARNING, 1000 = ERROR
  }) async {
    final levelLabel = level == 0
        ? 'INFO'
        : level == 900
            ? 'WARNING'
            : 'ERROR';

    // 1. dart:developer log — visible in Flutter DevTools timeline
    developer.log(
      message,
      name: name,
      level: level,
      time: DateTime.now(),
    );

    // 2. Firestore log — persistent, shown in NotificationsScreen
    try {
      await _db.collection('system_logs').add({
        'message': message,
        'source': name,
        'level': levelLabel,
        'time': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      developer.log(
        'LogService: Firestore write failed: $e',
        name: 'LogService',
      );
    }
  }
}