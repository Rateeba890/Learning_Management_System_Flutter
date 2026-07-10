import 'package:flutter/services.dart';

class BroadcastService {
  static const MethodChannel _channel = MethodChannel('com.example.flutter_application_2/broadcast');

  static Future<void> sendExplicitProfileBroadcast() async {
    try {
      await _channel.invokeMethod('sendExplicitBroadcast');
    } on PlatformException catch (e) {
      print('Explicit broadcast failed: ${e.message}');
    }
  }
}
