import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'log_service.dart';

class ApiService {
  // ── Base URLs ──
  static const String _quoteBaseUrl = 'https://api.quotable.io';
  static const String _jsonPlaceholderUrl = 'https://jsonplaceholder.typicode.com';

  // ════════════════════════════════════════════════
  //  1. FETCH MOTIVATIONAL QUOTE (Real External API)
  // ════════════════════════════════════════════════
  static Future<Map<String, String>> fetchMotivationalQuote() async {
    developer.Timeline.startSync('fetchMotivationalQuote');
    try {
      await LogService.log('fetchMotivationalQuote started', name: 'ApiService');

      final response = await http
          .get(Uri.parse('$_quoteBaseUrl/random'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final quote = data['content'] ?? 'Keep learning every day!';
        final author = data['author'] ?? 'Unknown';

        await LogService.log(
          'Quote fetched successfully: "$quote" — $author',
          name: 'ApiService',
        );

        return {'quote': quote, 'author': author};
      } else {
        await LogService.log(
          'Quote API returned status: ${response.statusCode}',
          name: 'ApiService',
          level: 900, // WARNING
        );
        return _fallbackQuote();
      }
    } catch (e) {
      await LogService.log(
        'Quote API error: $e',
        name: 'ApiService',
        level: 1000, // ERROR
      );
      return _fallbackQuote();
    } finally {
      developer.Timeline.finishSync();
    }
  }

  // ── Fallback if no internet ──
  static Map<String, String> _fallbackQuote() {
    return {
      'quote':
          'Education is the most powerful weapon you can use to change the world.',
      'author': 'Nelson Mandela',
    };
  }

  // ════════════════════════════════════════════════
  //  2. FETCH REMOTE CONFIG
  // ════════════════════════════════════════════════
  static Future<void> fetchRemoteConfig() async {
    developer.Timeline.startSync('fetchRemoteConfig');
    try {
      await LogService.log('fetchRemoteConfig started', name: 'ApiService');

      final response = await http
          .get(Uri.parse('$_jsonPlaceholderUrl/posts/1'))
          .timeout(const Duration(seconds: 10));

      await LogService.log(
        'Remote config loaded — status: ${response.statusCode}',
        name: 'ApiService',
      );
    } catch (e) {
      await LogService.log(
        'Remote config error: $e',
        name: 'ApiService',
        level: 1000,
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }

  // ════════════════════════════════════════════════
  //  3. FETCH USER PROFILE
  // ════════════════════════════════════════════════
  static Future<void> fetchUserProfile(String userId) async {
    developer.Timeline.startSync('fetchUserProfile');
    try {
      await LogService.log(
        'fetchUserProfile started for userId=$userId',
        name: 'ApiService',
      );

      final response = await http
          .get(Uri.parse('$_jsonPlaceholderUrl/users/1'))
          .timeout(const Duration(seconds: 10));

      await LogService.log(
        'User profile loaded — status: ${response.statusCode}',
        name: 'ApiService',
      );
    } catch (e) {
      await LogService.log(
        'Profile API error: $e',
        name: 'ApiService',
        level: 1000,
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }

  // ════════════════════════════════════════════════
  //  4. SEND BACKGROUND LOG
  // ════════════════════════════════════════════════
  static Future<void> sendBackgroundLog() async {
    developer.Timeline.startSync('sendBackgroundLog');
    try {
      await LogService.log('sendBackgroundLog started', name: 'ApiService');

      final response = await http
          .post(
            Uri.parse('$_jsonPlaceholderUrl/posts'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'title': 'Background Log',
              'body': 'Background task executed at ${DateTime.now()}',
              'userId': 1,
            }),
          )
          .timeout(const Duration(seconds: 10));

      await LogService.log(
        'Background log sent — status: ${response.statusCode}',
        name: 'ApiService',
      );
    } catch (e) {
      await LogService.log(
        'Background log error: $e',
        name: 'ApiService',
        level: 1000,
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }
}