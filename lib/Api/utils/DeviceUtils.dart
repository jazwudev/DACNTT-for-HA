import 'dart:io';

class DeviceUtils {
  static bool isEmulator() {
    if (!Platform.isAndroid) return false;

    const List<String> emulatorIndicators = [
      'generic',
      'unknown',
      'emulator',
      'sdk_gphone',
      'goldfish',
      'ranchu'
    ];

    return emulatorIndicators.any((indicator) => Platform.localeName.toLowerCase().contains(indicator));
  }
}
