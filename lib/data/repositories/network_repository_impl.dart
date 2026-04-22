import '../../domain/entities/peer_device.dart';
import '../../domain/repositories/network_repository.dart';
import '../datasources/network_datasource.dart';
import '../models/clipboard_item_model.dart';

class NetworkRepositoryImpl implements NetworkRepository {
  final NetworkDatasource _datasource;

  NetworkRepositoryImpl(this._datasource);

  @override
  Future<String?> getLocalIpAddress() => _datasource.getLocalIp();

  @override
  Future<void> startServer({
    required void Function(String content, String fromDevice, String fromPlatform) onReceive,
  }) async {
    await _datasource.startServer(
      onReceive: (ClipboardItemModel item) {
        onReceive(item.content, item.sourceDevice, item.sourcePlatform);
      },
    );
  }

  @override
  Future<void> stopServer() => _datasource.stopServer();

  @override
  Future<void> startBroadcasting(String deviceName, String platform) =>
      _datasource.startBroadcasting(deviceName, platform);

  @override
  Future<void> stopBroadcasting() => _datasource.stopBroadcasting();

  @override
  Stream<PeerDevice> discoverPeers() => _datasource.discoverPeers();

  @override
  Future<void> stopDiscovery() => _datasource.stopDiscovery();

  @override
  Future<List<PeerDevice>> scanSubnet() => _datasource.scanSubnet();

  @override
  bool get isServerRunning => _datasource.isServerRunning;
}
