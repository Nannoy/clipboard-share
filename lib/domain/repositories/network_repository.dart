import '../entities/peer_device.dart';

abstract class NetworkRepository {
  /// Get this device's local IP address
  Future<String?> getLocalIpAddress();

  /// Start the HTTP server to receive clipboard pushes
  Future<void> startServer({
    required void Function(String content, String fromDevice, String fromPlatform) onReceive,
  });

  /// Stop the HTTP server
  Future<void> stopServer();

  /// Start broadcasting this device via mDNS/Bonjour
  Future<void> startBroadcasting(String deviceName, String platform);

  /// Stop broadcasting
  Future<void> stopBroadcasting();

  /// Start discovering peers on the network
  Stream<PeerDevice> discoverPeers();

  /// Stop discovery
  Future<void> stopDiscovery();

  /// Fallback: scan subnet for peers running our server
  Future<List<PeerDevice>> scanSubnet();

  bool get isServerRunning;
}
