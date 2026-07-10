import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'Screens/auth/sign_in.dart';
import 'services/api_service.dart';
import 'services/background_service.dart';
import 'services/broadcast_service.dart';
import 'services/log_service.dart';
import 'services/notification_service.dart';
import 'services/permissions_service.dart';

bool get _isMobilePlatform {
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  developer.Timeline.startSync('AppStartup');

  // 1. Firebase first
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Ads
  try {
    await MobileAds.instance.initialize();
  } catch (error, stack) {
    developer.log('Mobile Ads initialization failed: $error',
        name: 'Main', stackTrace: stack);
  }

  if (_isMobilePlatform) {
    // 3. Notifications init (native-only)
    try {
      await NotificationService().init();
    } catch (error, stack) {
      developer.log('Notification init failed: $error',
          name: 'Main', stackTrace: stack);
    }

    // 3.5. Permissions request (native-only)
    try {
      await PermissionsService().requestAllPermissions();
    } catch (error, stack) {
      developer.log('Permissions request failed: $error',
          name: 'Main', stackTrace: stack);
    }

    // 6. Background service (native-only)
    try {
      BackgroundService.init();
    } catch (error, stack) {
      developer.log('Background service init failed: $error',
          name: 'Main', stackTrace: stack);
    }
  } else {
    developer.log('Skipping native-only init for web/desktop', name: 'Main');
  }

  // 4. Now safe to log
  await LogService.log(
    'App started — Firebase initialized',
    name: 'Main',
  );

  // 5. Remote config
  try {
    await ApiService.fetchRemoteConfig();
  } catch (error, stack) {
    developer.log('Remote config fetch failed: $error',
        name: 'Main', stackTrace: stack);
  }

  developer.Timeline.finishSync();

  await LogService.log(
    'App startup complete — launching UI',
    name: 'Main',
  );

  runApp(const MyApp());

  Future.microtask(() => BroadcastService.sendExplicitProfileBroadcast());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(),
      ),
    );
  }
}