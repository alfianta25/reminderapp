import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static bool _isRequesting = false;
  
  static Future<void> requestAllPermissions() async {
    if (_isRequesting) return;
    _isRequesting = true;
    
    try {
      if (Platform.isAndroid) {
        await [Permission.notification, Permission.location, Permission.locationWhenInUse, Permission.ignoreBatteryOptimizations].request();
      } else if (Platform.isIOS) {
        await [Permission.notification, Permission.location, Permission.locationWhenInUse].request();
      }
    } finally {
      _isRequesting = false;
    }
  }

  static Future<bool> hasLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  static Future<bool> requestLocationPermission() async {
    if (_isRequesting) {
      await Future.delayed(const Duration(milliseconds: 100));
      return await hasLocationPermission();
    }
    _isRequesting = true;
    try {
      final status = await Permission.location.request();
      return status.isGranted;
    } finally {
      _isRequesting = false;
    }
  }

  static Future<bool> hasNotificationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.status;
      return status.isGranted;
    }
    return true;
  }

  static Future<bool> requestNotificationPermission() async {
    if (Platform.isAndroid) {
      if (_isRequesting) {
        await Future.delayed(const Duration(milliseconds: 100));
        return await hasNotificationPermission();
      }
      _isRequesting = true;
      try {
        final status = await Permission.notification.request();
        return status.isGranted;
      } finally {
        _isRequesting = false;
      }
    }
    return true;
  }
}