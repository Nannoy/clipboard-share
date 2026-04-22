import '../entities/clipboard_item.dart';
import '../entities/peer_device.dart';
import '../repositories/clipboard_repository.dart';

class PushClipboard {
  final ClipboardRepository _clipboardRepository;

  PushClipboard(this._clipboardRepository);

  Future<void> call({
    required ClipboardItem item,
    required List<PeerDevice> peers,
  }) async {
    await _clipboardRepository.pushToPeers(item, peers);
  }
}
