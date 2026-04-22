import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class DeviceUtils {
  DeviceUtils._();

  static Future<String> getDeviceName() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.deviceNameKey);
    if (saved != null && saved.isNotEmpty) return saved;

    String name = Platform.localHostname;
    if (name.isEmpty) {
      name = '${AppConstants.serviceName}-Device';
    }
    return name;
  }

  static Future<void> saveDeviceName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.deviceNameKey, name);
  }

  static String getPlatformName() {
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }
}
