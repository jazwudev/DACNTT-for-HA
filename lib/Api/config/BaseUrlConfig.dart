import 'package:universal_io/io.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class BaseUrlConfig {
  static String getBaseUrl(String serviceName) {
    String baseUrl = '';

    if (kIsWeb) {
      baseUrl = 'http://localhost:3000/$serviceName';
    } else {
      if (Platform.isAndroid) {
        baseUrl = 'http://192.168.101.8:3000/$serviceName';
      } else if (Platform.isIOS) {
        baseUrl = 'http://172.20.10.2:3000/$serviceName';
      } else {
        baseUrl = 'http://192.168.1.13:3000/$serviceName';
      }
    }
    return baseUrl;
  }
}