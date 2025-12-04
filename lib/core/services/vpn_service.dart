import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class VpnService {
  static const MethodChannel _channel = MethodChannel('com.appnetgate/vpn');

  /// Request VPN permission from the user
  /// Returns true if permission is granted, false otherwise
  Future<bool> requestVpnPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestVpnPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint("Failed to request VPN permission: '${e.message}'.");
      return false;
    }
  }

  /// Check if VPN service is prepared (permission granted)
  Future<bool> isVpnPrepared() async {
    try {
      final result = await _channel.invokeMethod<bool>('isVpnPrepared');
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint("Failed to check VPN status: '${e.message}'.");
      return false;
    }
  }

  Future<void> startVpn() async {
    try {
      await _channel.invokeMethod('startVpn');
    } on PlatformException catch (e) {
      debugPrint("Failed to start VPN: '${e.message}'.");
      rethrow;
    }
  }

  Future<void> stopVpn() async {
    try {
      await _channel.invokeMethod('stopVpn');
    } on PlatformException catch (e) {
      debugPrint("Failed to stop VPN: '${e.message}'.");
    }
  }

  Future<void> blockApp(String packageName) async {
    try {
      await _channel.invokeMethod('blockApp', {'packageName': packageName});
    } on PlatformException catch (e) {
      debugPrint("Failed to block app: '${e.message}'.");
      rethrow;
    }
  }

  Future<void> unblockApp(String packageName) async {
    try {
      await _channel.invokeMethod('unblockApp', {'packageName': packageName});
    } on PlatformException catch (e) {
      debugPrint("Failed to unblock app: '${e.message}'.");
    }
  }

  Future<void> syncBlockedApps(List<String> packages) async {
    try {
      await _channel.invokeMethod('syncBlockedApps', {'packages': packages});
    } on PlatformException catch (e) {
      debugPrint("Failed to sync blocked apps: '${e.message}'.");
      rethrow;
    }
  }
}
