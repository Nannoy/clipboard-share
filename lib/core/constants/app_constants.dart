class AppConstants {
  AppConstants._();

  static const int serverPort = 54321;
  static const String serviceName = 'ClipShare';
  static const String serviceType = '_clipshare._tcp';
  static const String clipboardEndpoint = '/clipboard';
  static const String pingEndpoint = '/ping';
  static const int discoveryTimeoutSeconds = 5;
  static const int maxClipboardItems = 50;
  static const String deviceNameKey = 'device_name';
}
