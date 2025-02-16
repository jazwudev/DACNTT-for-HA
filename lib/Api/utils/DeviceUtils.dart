// import 'package:flutter/foundation.dart';
// import 'package:device_info_plus/device_info_plus.dart';

// class DeviceUtils {
//   static Future<bool> isEmulator() async {
//     if (kIsWeb) {
//       return false;
//     }
    
//     final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
//     if (defaultTargetPlatform == TargetPlatform.android) {
//       final androidInfo = await deviceInfo.androidInfo;
//       return androidInfo.isPhysicalDevice == false;
//     } else if (defaultTargetPlatform == TargetPlatform.iOS) {
//       final iosInfo = await deviceInfo.iosInfo;
//       return iosInfo.isPhysicalDevice == false;
//     }
    
//     return false;
//   }
// }
