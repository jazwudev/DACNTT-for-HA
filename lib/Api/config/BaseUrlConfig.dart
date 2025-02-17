import 'dart:io';

import 'package:flutter/foundation.dart';

class BaseUrlConfig {
  static String getBaseUrl(String serviceName) {
    String baseUrl = '';
    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/$serviceName';
    } else if (Platform.isAndroid) {
      baseUrl = 'http://192.168.1.2:3000/$serviceName';
    } else if (Platform.isIOS) {
      baseUrl = 'http://192.168.1.6:3000/$serviceName';
    } else {
      baseUrl = 'http://192.168.1.13:3000/$serviceName';
    }
    // baseUrl = 'https://zapapp-nguyenhoanganh411-nguyenhoanganhs-projects.vercel.app/$serviceName';
    return baseUrl;
  }
}
