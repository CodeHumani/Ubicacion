import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class DeviceService {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  static Future<String> getDeviceId() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return 'ANDROID_${androidInfo.id.substring(0, 10).toUpperCase()}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return 'IOS_${iosInfo.identifierForVendor?.substring(0, 10).toUpperCase() ?? "UNKNOWN"}';
      } else {
        return 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error obteniendo device ID: $e');
      }
      return 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  static Future<Map<String, String>> getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return {
          'platform': 'Android',
          'model': androidInfo.model,
          'manufacturer': androidInfo.manufacturer,
          'version': androidInfo.version.release,
          'sdkInt': androidInfo.version.sdkInt.toString(),
        };
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return {
          'platform': 'iOS',
          'model': iosInfo.model,
          'name': iosInfo.name,
          'version': iosInfo.systemVersion,
        };
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error obteniendo info del dispositivo: $e');
      }
    }
    return {
      'platform': 'Unknown',
      'model': 'Unknown',
    };
  }
}
