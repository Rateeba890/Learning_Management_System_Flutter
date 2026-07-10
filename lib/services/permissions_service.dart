import 'dart:developer' as developer;
import 'package:permission_handler/permission_handler.dart';
import 'log_service.dart';

class PermissionsService {
  // Singleton
  static final PermissionsService _instance = PermissionsService._internal();
  factory PermissionsService() => _instance;
  PermissionsService._internal();

  // ════════════════════════════════════════════════
  //  REQUEST ALL PERMISSIONS AT APP STARTUP
  // ════════════════════════════════════════════════
  Future<void> requestAllPermissions() async {
    developer.Timeline.startSync('requestAllPermissions');
    try {
      await LogService.log(
        'Requesting all permissions...',
        name: 'PermissionsService',
      );

      final statuses = await [
        Permission.camera,
        Permission.microphone,
        Permission.storage,
        Permission.location,
        Permission.contacts,
      ].request();

      // Log each permission status
      statuses.forEach((permission, status) {
        final statusStr = status.isDenied
            ? 'DENIED'
            : status.isGranted
                ? 'GRANTED'
                : status.isPermanentlyDenied
                    ? 'PERMANENTLY DENIED'
                    : 'RESTRICTED';

        developer.log(
          '${permission.toString()}: $statusStr',
          name: 'PermissionsService',
          level: 0,
        );
      });

      await LogService.log(
        'Permissions request completed. Summary: '
        'Camera=${statuses[Permission.camera]?.isGranted}, '
        'Microphone=${statuses[Permission.microphone]?.isGranted}, '
        'Storage=${statuses[Permission.storage]?.isGranted}, '
        'Location=${statuses[Permission.location]?.isGranted}, '
        'Contacts=${statuses[Permission.contacts]?.isGranted}',
        name: 'PermissionsService',
      );
    } catch (e) {
      await LogService.log(
        'Error requesting permissions: $e',
        name: 'PermissionsService',
        level: 1000, // ERROR
      );
    } finally {
      developer.Timeline.finishSync();
    }
  }

  // ════════════════════════════════════════════════
  //  CHECK INDIVIDUAL PERMISSIONS
  // ════════════════════════════════════════════════
  Future<bool> isCameraGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  Future<bool> isMicrophoneGranted() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  Future<bool> isStorageGranted() async {
    final status = await Permission.storage.status;
    return status.isGranted;
  }

  Future<bool> isLocationGranted() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  Future<bool> isContactsGranted() async {
    final status = await Permission.contacts.status;
    return status.isGranted;
  }

  // ════════════════════════════════════════════════
  //  REQUEST SPECIFIC PERMISSION
  // ════════════════════════════════════════════════
  Future<bool> requestCamera() async {
    try {
      final status = await Permission.camera.request();
      await LogService.log(
        'Camera permission: ${status.isGranted ? "GRANTED" : "DENIED"}',
        name: 'PermissionsService',
      );
      return status.isGranted;
    } catch (e) {
      await LogService.log(
        'Camera permission error: $e',
        name: 'PermissionsService',
        level: 1000,
      );
      return false;
    }
  }

  Future<bool> requestMicrophone() async {
    try {
      final status = await Permission.microphone.request();
      await LogService.log(
        'Microphone permission: ${status.isGranted ? "GRANTED" : "DENIED"}',
        name: 'PermissionsService',
      );
      return status.isGranted;
    } catch (e) {
      await LogService.log(
        'Microphone permission error: $e',
        name: 'PermissionsService',
        level: 1000,
      );
      return false;
    }
  }

  Future<bool> requestStorage() async {
    try {
      final status = await Permission.storage.request();
      await LogService.log(
        'Storage permission: ${status.isGranted ? "GRANTED" : "DENIED"}',
        name: 'PermissionsService',
      );
      return status.isGranted;
    } catch (e) {
      await LogService.log(
        'Storage permission error: $e',
        name: 'PermissionsService',
        level: 1000,
      );
      return false;
    }
  }

  Future<bool> requestLocation() async {
    try {
      final status = await Permission.location.request();
      await LogService.log(
        'Location permission: ${status.isGranted ? "GRANTED" : "DENIED"}',
        name: 'PermissionsService',
      );
      return status.isGranted;
    } catch (e) {
      await LogService.log(
        'Location permission error: $e',
        name: 'PermissionsService',
        level: 1000,
      );
      return false;
    }
  }

  Future<bool> requestContacts() async {
    try {
      final status = await Permission.contacts.request();
      await LogService.log(
        'Contacts permission: ${status.isGranted ? "GRANTED" : "DENIED"}',
        name: 'PermissionsService',
      );
      return status.isGranted;
    } catch (e) {
      await LogService.log(
        'Contacts permission error: $e',
        name: 'PermissionsService',
        level: 1000,
      );
      return false;
    }
  }

  // ════════════════════════════════════════════════
  //  OPEN APP SETTINGS (for permanently denied)
  // ════════════════════════════════════════════════
  Future<void> openPermissionSettings() async {
    try {
      await openAppSettings();
      await LogService.log(
        'Opened app settings',
        name: 'PermissionsService',
      );
    } catch (e) {
      await LogService.log(
        'Error opening app settings: $e',
        name: 'PermissionsService',
        level: 1000,
      );
    }
  }

  // ════════════════════════════════════════════════
  //  GET PERMISSION STATUS SUMMARY
  // ════════════════════════════════════════════════
  Future<Map<String, bool>> getAllPermissionStatuses() async {
    return {
      'camera': await isCameraGranted(),
      'microphone': await isMicrophoneGranted(),
      'storage': await isStorageGranted(),
      'location': await isLocationGranted(),
      'contacts': await isContactsGranted(),
    };
  }
}
