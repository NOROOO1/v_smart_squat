import 'dart:async';
import 'package:flutter/services.dart';

/// UsbUpdatePlugin - Handles USB device detection and update display
class UsbUpdatePlugin {
  static const MethodChannel _channel =
      MethodChannel('com.smart_squat/usb_updates');

  /// Check if a USB device is connected
  static Future<Map<String, dynamic>?> checkUsbConnection() async {
    try {
      final Map<String, dynamic>? result =
          await _channel.invokeMethod('checkUsbConnection');
      return result;
    } on PlatformException catch (e) {
      print("Error checking USB connection: ${e.message}");
      return null;
    }
  }

  /// Get information about connected USB device
  static Future<Map<String, dynamic>?> getUsbDeviceInfo() async {
    try {
      final Map<String, dynamic>? result =
          await _channel.invokeMethod('getUsbDeviceInfo');
      return result;
    } on PlatformException catch (e) {
      print("Error getting USB device info: ${e.message}");
      return null;
    }
  }

  /// Enable USB debugging
  static Future<bool> enableUsbDebugging() async {
    try {
      final bool result = await _channel.invokeMethod('enableUsbDebugging');
      return result;
    } on PlatformException catch (e) {
      print("Error enabling USB debugging: ${e.message}");
      return false;
    }
  }

  /// Show update notification
  static Future<bool> showUpdateNotification({
    String title = 'Mise à jour disponible',
    String message =
        'Une nouvelle mise à jour est disponible pour votre application',
    String updateType = 'general',
  }) async {
    try {
      final Map<String, dynamic> args = {
        'title': title,
        'message': message,
        'updateType': updateType,
      };
      final bool result =
          await _channel.invokeMethod('showUpdateNotification', args);
      return result;
    } on PlatformException catch (e) {
      print("Error showing update notification: ${e.message}");
      return false;
    }
  }

  /// Monitor USB connection changes
  static Stream<Map<String, dynamic>?> usbConnectionStream() {
    const EventChannel eventChannel =
        EventChannel('com.smart_squat/usb_events');
    return eventChannel.receiveBroadcastStream().cast<Map<String, dynamic>?>();
  }
}
