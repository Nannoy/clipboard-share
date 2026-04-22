import 'package:uuid/uuid.dart';
import '../../core/utils/device_utils.dart';
import '../../domain/entities/clipboard_item.dart';
import '../../domain/entities/peer_device.dart';
import '../../domain/repositories/clipboard_repository.dart';
import '../datasources/clipboard_local_datasource.dart';
import '../datasources/network_datasource.dart';
import '../models/clipboard_item_model.dart';

class ClipboardRepositoryImpl implements ClipboardRepository {
  final ClipboardLocalDatasource _localDatasource;
  final NetworkDatasource _networkDatasource;
  final _uuid = const Uuid();

  ClipboardRepositoryImpl(this._localDatasource, this._networkDatasource);

  @override
  Future<String?> readLocalClipboard() {
    return _localDatasource.readText();
  }

  @override
  Future<void> writeLocalClipboard(String text) {
    return _localDatasource.writeText(text);
  }

  @override
  Future<void> pushToPeers(ClipboardItem item, List<PeerDevice> peers) async {
    final model = ClipboardItemModel.fromEntity(item);
    final futures = peers.map((peer) async {
      try {
        await _networkDatasource.pushToDevice(peer, model);
      } catch (_) {
        // silently skip unreachable peers
      }
    });
    await Future.wait(futures);
  }

  @override
  Future<ClipboardItem?> fetchFromPeer(PeerDevice peer) async {
    return _networkDatasource.fetchFromDevice(peer);
  }

  Future<ClipboardItem> buildItemFromLocal(String content) async {
    final deviceName = await DeviceUtils.getDeviceName();
    final platform = DeviceUtils.getPlatformName();
    return ClipboardItemModel(
      id: _uuid.v4(),
      content: content,
      timestamp: DateTime.now(),
      sourceDevice: deviceName,
      sourcePlatform: platform,
    );
  }
}
